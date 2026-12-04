#!/bin/bash
# =============================================================================
#  FinCouple — rinnovo automatico via Wi-Fi della firma iOS (Personal Team)
# =============================================================================
#  Con un Apple ID gratuito il profilo di provisioning dura 7 giorni: alla
#  scadenza l'app sull'iPhone non si apre più. Questo script, lanciato da un
#  LaunchAgent a ogni cambio di rete e ogni 2 ore, ricompila l'ultima release
#  e la reinstalla via Wi-Fi quando l'iPhone è nella stessa rete del Mac e
#  sono passati almeno 4 giorni dall'ultimo rinnovo.
#
#  Uso (dalla cartella del progetto):
#    tool/renew_iphone_wifi.sh --install    copia lo script fuori dal Desktop
#                                           e carica il LaunchAgent
#    tool/renew_iphone_wifi.sh --dry-run    verifica strumenti, iPhone,
#                                           portachiavi e notifiche (non compila)
#    tool/renew_iphone_wifi.sh --force      rinnova subito, anche prima dei 4 giorni
#    tool/renew_iphone_wifi.sh --uninstall  rimuove il LaunchAgent
#    tool/renew_iphone_wifi.sh              controllo normale (quello dell'agent)
#
#  iPhone: l'unico iPhone fisico abbinato al Mac, rilevato con xcrun devicectl,
#  oppure quello indicato con FINCOUPLE_IPHONE_UDID=<udid>. Passata a
#  --install, la variabile fissa l'iPhone anche per il LaunchAgent.
#
#  Scelte importanti
#  * L'agent esegue la copia installata in ~/Library/Application Support/
#    FinCouple/renew: macOS (TCC) vieta ai LaunchAgent di leggere ~/Desktop.
#    Dopo aver modificato questo file rilancia --install.
#  * Compila l'ultimo tag vX.Y.Z del repository GitHub in un clone privato
#    (FINCOUPLE_RENEW_REF=main per un'altra ref), mai la cartella di lavoro:
#    modifiche non rilasciate (es. una migrazione Drift a metà) non finiscono
#    sull'iPhone e i file del progetto non vengono toccati.
#  * Installa con `xcrun devicectl device install app`, che aggiorna l'app
#    sul posto e ne conserva i dati. `flutter install` invece disinstalla
#    prima la versione presente, cancellando database e preferenze.
#  * Non installa mai una build più vecchia di quella presente sull'iPhone.
#  * Stato in ~/.fincouple_last_ios_renewal: riga 1 = epoch dell'ultimo
#    rinnovo, riga 2 = epoch di scadenza del profilo installato.
# =============================================================================

set -u
set -o pipefail

readonly BUNDLE_ID="com.perruzz.fincouple"
readonly REPO_URL="${FINCOUPLE_RENEW_REPO:-https://github.com/Perruzz/FinCouple.git}"
readonly REF_OVERRIDE="${FINCOUPLE_RENEW_REF:-}"

readonly RENEW_AFTER_SECONDS=$((4 * 24 * 3600))   # rinnovo dopo 4 giorni
readonly EXPIRY_MARGIN_SECONDS=$((48 * 3600))     # ultime 48 ore di validità...
readonly EXPIRY_RETRY_SECONDS=$((20 * 3600))      # ...un tentativo ogni 20 ore
readonly ALERT_EVERY_SECONDS=$((6 * 3600))        # avvisi di errore: 1 ogni 6 ore
readonly DEVICE_WAIT_SECONDS=90                   # attesa dell'iPhone dopo un cambio di rete
readonly BUILD_TIMEOUT_SECONDS=$((60 * 60))
readonly INSTALL_TIMEOUT_SECONDS=$((15 * 60))

readonly STATE_FILE="$HOME/.fincouple_last_ios_renewal"
readonly LOG_FILE="$HOME/Library/Logs/fincouple_renew.log"
readonly LAUNCHD_LOG="$HOME/Library/Logs/fincouple_renew.launchd.log"
readonly SUPPORT_DIR="$HOME/Library/Application Support/FinCouple/renew"
readonly INSTALLED_SCRIPT="$SUPPORT_DIR/renew_iphone_wifi.sh"
readonly FIREBASE_PLIST="$SUPPORT_DIR/GoogleService-Info.plist"
readonly SRC_DIR="$SUPPORT_DIR/src"
readonly BUILD_LOG="$SUPPORT_DIR/last_build.log"
readonly LOCK_DIR="$SUPPORT_DIR/run.lock"
readonly ALERT_STAMP="$SUPPORT_DIR/last_alert"
readonly UDID_FILE="$SUPPORT_DIR/iphone_udid"   # solo se fissato con --install
readonly AGENT_LABEL="com.perruzz.fincouple.renew"
readonly AGENT_PLIST="$HOME/Library/LaunchAgents/$AGENT_LABEL.plist"
readonly XCODE_PROFILES="$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles"
readonly LEGACY_PROFILES="$HOME/Library/MobileDevice/Provisioning Profiles"

# launchd parte con PATH=/usr/bin:/bin:/usr/sbin:/sbin: servono Homebrew
# (flutter, pod) e un locale UTF-8 per CocoaPods.
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:/usr/local/bin:$PATH"
export LANG="en_US.UTF-8" LC_ALL="en_US.UTF-8"
export GIT_TERMINAL_PROMPT=0 GIT_HTTP_LOW_SPEED_LIMIT=1000 GIT_HTTP_LOW_SPEED_TIME=60

usage() {
  cat <<'USAGE'
Uso: tool/renew_iphone_wifi.sh [--install | --dry-run | --force | --uninstall]

  --install    copia lo script in ~/Library/Application Support/FinCouple/renew
               e carica il LaunchAgent com.perruzz.fincouple.renew
  --dry-run    verifica strumenti, iPhone, portachiavi e notifiche (non compila)
  --force      rinnova subito, anche se non sono passati 4 giorni
  --uninstall  scarica e rimuove il LaunchAgent
  (nessuna)    controllo normale: rinnova solo se serve e se l'iPhone è in rete

L'iPhone è l'unico iPhone fisico abbinato al Mac (xcrun devicectl). Con più
iPhone scegli quale: FINCOUPLE_IPHONE_UDID=<udid> tool/renew_iphone_wifi.sh --install

Log: ~/Library/Logs/fincouple_renew.log · Stato: ~/.fincouple_last_ios_renewal
USAGE
}

MODE="run"
for arg in "$@"; do
  case "$arg" in
    --force) MODE="force" ;;
    --dry-run | --check) MODE="dry-run" ;;
    --install) MODE="install" ;;
    --uninstall) MODE="uninstall" ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      echo "Opzione sconosciuta: $arg" >&2
      usage >&2
      exit 2
      ;;
  esac
done

mkdir -p "$SUPPORT_DIR" "$(dirname "$LOG_FILE")"

# Dall'agent (MODE=run, nessun terminale) si scrive solo nel log.
ECHO=0
if [ -t 1 ] || [ "$MODE" != "run" ]; then ECHO=1; fi

# ----------------------------------------------------------------- utilità
log() {
  local line
  line="$(date '+%Y-%m-%d %H:%M:%S') $*"
  printf '%s\n' "$line" >>"$LOG_FILE"
  if [ "$ECHO" = 1 ]; then printf '%s\n' "$line"; fi
}

die() {
  log "ERRORE: $*"
  exit 1
}

rotate_log() {
  local size
  size=$(stat -f %z "$LOG_FILE" 2>/dev/null || echo 0)
  if [ "$size" -gt $((2 * 1024 * 1024)) ]; then
    mv -f "$LOG_FILE" "$LOG_FILE.1"
    log "Log ruotato (il precedente è in $LOG_FILE.1)."
  fi
}

is_number() {
  case "${1:-}" in
    '' | *[!0-9]*) return 1 ;;
    *) return 0 ;;
  esac
}

now_epoch() { date +%s; }

fmt_epoch() { date -r "$1" '+%d/%m/%Y %H:%M'; }

fmt_span() {
  local s="$1"
  if [ "$s" -lt 0 ]; then s=$((-s)); fi
  printf '%d g %d h' $((s / 86400)) $((s % 86400 / 3600))
}

iso_to_epoch() { date -j -u -f '%Y-%m-%dT%H:%M:%SZ' "${1:-}" +%s 2>/dev/null; }

# Notifica nativa di macOS (mostrata come "Script Editor").
notify() { # titolo sottotitolo messaggio
  if /usr/bin/osascript - "$1" "$2" "$3" >/dev/null 2>>"$LOG_FILE" <<'APPLESCRIPT'
on run argv
  display notification (item 3 of argv) with title (item 1 of argv) subtitle (item 2 of argv) sound name "Glass"
end run
APPLESCRIPT
  then
    log "Notifica inviata: $2 — $3"
  else
    log "Avviso: osascript non ha potuto inviare la notifica."
  fi
}

# Come notify, per i problemi: dall'agent al massimo un avviso ogni 6 ore.
alert() { # titolo sottotitolo messaggio
  local now last
  now=$(now_epoch)
  last=$(cat "$ALERT_STAMP" 2>/dev/null)
  is_number "$last" || last=0
  if [ "$MODE" != "run" ] || [ $((now - last)) -ge "$ALERT_EVERY_SECONDS" ]; then
    notify "$1" "$2" "$3"
    echo "$now" >"$ALERT_STAMP"
  else
    log "Notifica non ripetuta (già inviata da meno di 6 ore): $2 — $3"
  fi
}

kill_tree() { # pid segnale
  local child
  for child in $(pgrep -P "$1" 2>/dev/null); do
    kill_tree "$child" "$2"
  done
  kill "-$2" "$1" 2>/dev/null
}

# macOS non ha `timeout`: esegue un comando con un limite di tempo e
# restituisce 124 se il limite scade (chiudendo anche i processi figli).
run_with_timeout() { # secondi comando...
  local secs="$1" pid watchdog rc flag
  shift
  flag="$SUPPORT_DIR/.timeout.$$.$RANDOM"
  "$@" &
  pid=$!
  (
    sleep "$secs"
    : >"$flag"
    kill_tree "$pid" TERM
    sleep 10
    kill_tree "$pid" KILL
  ) >/dev/null 2>&1 &
  watchdog=$!
  wait "$pid"
  rc=$?
  kill_tree "$watchdog" TERM
  wait "$watchdog" 2>/dev/null
  if [ -e "$flag" ]; then
    rm -f "$flag"
    return 124
  fi
  return "$rc"
}

acquire_lock() {
  local pid
  if ! mkdir "$LOCK_DIR" 2>/dev/null; then
    pid=$(cat "$LOCK_DIR/pid" 2>/dev/null)
    if is_number "$pid" && kill -0 "$pid" 2>/dev/null; then return 1; fi
    rm -rf "$LOCK_DIR"
    mkdir "$LOCK_DIR" 2>/dev/null || return 1
  fi
  echo "$$" >"$LOCK_DIR/pid"
  trap 'rm -rf "$LOCK_DIR"' EXIT
  trap 'exit 143' TERM INT HUP
}

# ------------------------------------------------------------------ iPhone
DEVICE_NOTE=""
IPHONE_UDID=""
UDID_SOURCE=""

# iPhone fisici abbinati a questo Mac (anche se ora non raggiungibili):
# "udid<TAB>nome", uno per riga. I simulatori sono esclusi.
paired_iphones() {
  xcrun devicectl list devices --timeout 30 --json-output - 2>/dev/null |
    jq -r '.result.devices[]?
      | select(.hardwareProperties.reality == "physical"
          and .hardwareProperties.deviceType == "iPhone"
          and .connectionProperties.pairingState == "paired"
          and (.hardwareProperties.udid // "") != "")
      | [.hardwareProperties.udid, (.deviceProperties.name // "iPhone")]
      | @tsv' 2>/dev/null
}

# Sceglie l'iPhone da rinnovare senza UDID scritti nello script:
# FINCOUPLE_IPHONE_UDID, poi quello fissato da --install, infine l'unico
# iPhone fisico abbinato a questo Mac.
resolve_iphone_udid() {
  local found count
  IPHONE_UDID=""
  UDID_SOURCE=""
  if [ -n "${FINCOUPLE_IPHONE_UDID:-}" ]; then
    IPHONE_UDID="$FINCOUPLE_IPHONE_UDID"
    UDID_SOURCE="indicato da FINCOUPLE_IPHONE_UDID"
    return 0
  fi
  if [ -s "$UDID_FILE" ]; then
    IPHONE_UDID=$(head -n 1 "$UDID_FILE" | tr -d '[:space:]')
    if [ -n "$IPHONE_UDID" ]; then
      UDID_SOURCE="fissato con --install"
      return 0
    fi
  fi
  found=$(paired_iphones)
  count=$(printf '%s\n' "$found" | grep -c .)
  if [ "$count" -eq 1 ]; then
    IPHONE_UDID=$(printf '%s\n' "$found" | cut -f1)
    UDID_SOURCE="rilevato con devicectl ($(printf '%s\n' "$found" | cut -f2))"
    return 0
  fi
  if [ "$count" -eq 0 ]; then
    DEVICE_NOTE="nessun iPhone fisico abbinato a questo Mac (collegalo una volta via cavo e autorizza il computer)"
  else
    DEVICE_NOTE="$count iPhone abbinati a questo Mac: scegli quale con FINCOUPLE_IPHONE_UDID=<udid> tool/renew_iphone_wifi.sh --install"
  fi
  return 1
}

# Stato CoreDevice dell'iPhone: tunnel, trasporto, abbinamento, Developer Mode.
device_snapshot() {
  xcrun devicectl list devices --timeout 30 --json-output - 2>/dev/null |
    jq -r --arg udid "$IPHONE_UDID" '
      [.result.devices[]? | select(.hardwareProperties.udid == $udid)][0] // empty
      | [(.connectionProperties.tunnelState // "unknown"),
         (.connectionProperties.transportType // "none"),
         (.connectionProperties.pairingState // "unknown"),
         (.deviceProperties.developerModeStatus // "unknown")]
      | @tsv' 2>/dev/null
}

device_reachable() {
  local snap tunnel transport pairing devmode
  snap=$(device_snapshot)
  if [ -z "$snap" ]; then
    DEVICE_NOTE="iPhone $IPHONE_UDID sconosciuto a questo Mac (collegalo una volta via cavo e autorizza il computer)"
    return 1
  fi
  IFS=$'\t' read -r tunnel transport pairing devmode <<<"$snap"
  if [ "$pairing" != "paired" ]; then
    DEVICE_NOTE="iPhone non abbinato a questo Mac (stato: $pairing)"
    return 1
  fi
  if [ "$tunnel" = "unavailable" ] || [ "$transport" = "none" ]; then
    DEVICE_NOTE="iPhone non raggiungibile (fuori dalla rete del Mac, spento o in standby)"
    return 1
  fi
  if [ "$devmode" = "disabled" ]; then
    DEVICE_NOTE="Modalità sviluppatore disattivata sull'iPhone"
    return 1
  fi
  case "$transport" in
    localNetwork) DEVICE_NOTE="iPhone raggiungibile via Wi-Fi (tunnel: $tunnel)" ;;
    wired) DEVICE_NOTE="iPhone collegato via cavo (tunnel: $tunnel)" ;;
    *) DEVICE_NOTE="iPhone raggiungibile (trasporto: $transport, tunnel: $tunnel)" ;;
  esac
  return 0
}

# Dopo un cambio di rete l'iPhone può comparire con qualche secondo di ritardo.
wait_for_device() {
  local waited=0
  until device_reachable; do
    if [ "$waited" -ge "$DEVICE_WAIT_SECONDS" ]; then return 1; fi
    sleep 15
    waited=$((waited + 15))
  done
  return 0
}

# Dopo un riavvio l'iPhone va sbloccato almeno una volta prima di installare.
device_unlocked_since_boot() {
  local value
  value=$(xcrun devicectl device info lockState --device "$IPHONE_UDID" --timeout 60 \
    --json-output - 2>/dev/null | jq -r '.result.unlockedSinceBoot // empty' 2>/dev/null)
  [ "$value" != "false" ]
}

# "versione<TAB>build" dell'app sull'iPhone (vuoto se assente o non rilevabile).
installed_version() {
  xcrun devicectl device info apps --device "$IPHONE_UDID" --bundle-id "$BUNDLE_ID" \
    --timeout 60 --json-output - 2>/dev/null |
    jq -r '.result.apps[0]? // empty | [(.version // ""), (.bundleVersion // "")] | @tsv' 2>/dev/null
}

# Vero se la versione $1 (es. 1.3.0.4) è più recente di $2.
version_newer() {
  [ "$1" != "$2" ] && [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | tail -n 1)" = "$1" ]
}

# -------------------------------------------------------- profili e stato
profile_value() { # file chiave [formato plutil]
  security cms -D -i "$1" 2>/dev/null | plutil -extract "$2" "${3:-raw}" -o - - 2>/dev/null
}

# "creazione<TAB>scadenza" (epoch) del profilo Xcode più recente per l'app.
newest_local_profile() {
  local dir f app created expires best_created=0 best_expires=0
  for dir in "$XCODE_PROFILES" "$LEGACY_PROFILES"; do
    [ -d "$dir" ] || continue
    for f in "$dir"/*.mobileprovision; do
      [ -f "$f" ] || continue
      app=$(profile_value "$f" Entitlements.application-identifier)
      case "$app" in
        *".$BUNDLE_ID") ;;
        *) continue ;;
      esac
      created=$(iso_to_epoch "$(profile_value "$f" CreationDate)")
      expires=$(iso_to_epoch "$(profile_value "$f" ExpirationDate)")
      is_number "$created" && is_number "$expires" || continue
      if [ "$created" -gt "$best_created" ]; then
        best_created=$created
        best_expires=$expires
      fi
    done
  done
  if [ "$best_created" -gt 0 ]; then printf '%s\t%s\n' "$best_created" "$best_expires"; fi
}

LAST_RENEWAL=""
LAST_EXPIRY=""

read_state() {
  if [ -f "$STATE_FILE" ]; then
    LAST_RENEWAL=$(sed -n 1p "$STATE_FILE" | tr -dc '0-9')
    LAST_EXPIRY=$(sed -n 2p "$STATE_FILE" | tr -dc '0-9')
  fi
  is_number "$LAST_RENEWAL" || LAST_RENEWAL=""
  is_number "$LAST_EXPIRY" || LAST_EXPIRY=""
}

write_state() { # rinnovo scadenza descrizione
  local tmp="$STATE_FILE.tmp"
  {
    echo "$1"
    echo "$2"
    echo "# FinCouple iOS: ultimo rinnovo $(fmt_epoch "$1"), firma valida fino al $(fmt_epoch "$2") ($3)"
  } >"$tmp" && mv -f "$tmp" "$STATE_FILE"
}

# Primo avvio senza stato: l'ultima firma è quella del profilo Xcode più
# recente per l'app (con il quale è stata installata l'ultima build).
bootstrap_state() { # salva: 1 = scrive il file di stato
  local profile
  [ -n "$LAST_RENEWAL" ] && return 0
  profile=$(newest_local_profile)
  if [ -z "$profile" ]; then
    log "Nessun rinnovo registrato né profilo Xcode per $BUNDLE_ID: rinnovo alla prima occasione."
    return 0
  fi
  LAST_RENEWAL=$(printf '%s' "$profile" | cut -f1)
  LAST_EXPIRY=$(printf '%s' "$profile" | cut -f2)
  log "Stato iniziale dal profilo Xcode: firmato il $(fmt_epoch "$LAST_RENEWAL"), valido fino al $(fmt_epoch "$LAST_EXPIRY")."
  if [ "$1" = 1 ]; then
    write_state "$LAST_RENEWAL" "$LAST_EXPIRY" "stato iniziale dal profilo Xcode"
  fi
}

DUE=0
DUE_REASON=""
NEXT_DUE=""

compute_due() {
  local now age retry_from
  now=$(now_epoch)
  DUE=0
  DUE_REASON=""
  NEXT_DUE=""
  if [ "$MODE" = "force" ]; then
    DUE=1
    DUE_REASON="avviato con --force"
    return
  fi
  if [ -z "$LAST_RENEWAL" ]; then
    DUE=1
    DUE_REASON="nessun rinnovo registrato"
    return
  fi
  age=$((now - LAST_RENEWAL))
  if [ "$age" -ge "$RENEW_AFTER_SECONDS" ]; then
    DUE=1
    DUE_REASON="ultimo rinnovo $(fmt_span "$age") fa"
    return
  fi
  NEXT_DUE=$((LAST_RENEWAL + RENEW_AFTER_SECONDS))
  if [ -n "$LAST_EXPIRY" ]; then
    if [ "$now" -ge "$LAST_EXPIRY" ]; then
      DUE=1
      DUE_REASON="firma scaduta il $(fmt_epoch "$LAST_EXPIRY")"
      return
    fi
    # Se Xcode ha riusato il profilo, l'ultimo rinnovo non l'ha prolungato:
    # nelle ultime 48 ore si riprova, al massimo una volta ogni 20 ore.
    if [ $((LAST_EXPIRY - now)) -le "$EXPIRY_MARGIN_SECONDS" ] &&
      [ "$age" -ge "$EXPIRY_RETRY_SECONDS" ]; then
      DUE=1
      DUE_REASON="firma in scadenza il $(fmt_epoch "$LAST_EXPIRY")"
      return
    fi
    retry_from=$((LAST_EXPIRY - EXPIRY_MARGIN_SECONDS))
    if [ "$retry_from" -lt $((LAST_RENEWAL + EXPIRY_RETRY_SECONDS)) ]; then
      retry_from=$((LAST_RENEWAL + EXPIRY_RETRY_SECONDS))
    fi
    if [ "$retry_from" -lt "$NEXT_DUE" ]; then NEXT_DUE=$retry_from; fi
    if [ "$LAST_EXPIRY" -lt "$NEXT_DUE" ]; then NEXT_DUE=$LAST_EXPIRY; fi
  fi
}

# ------------------------------------------------------ portachiavi e firma
KEYCHAIN_PROBLEM=""

screen_locked() {
  ioreg -n Root -d1 -a 2>/dev/null |
    plutil -extract IOConsoleUsers.0.CGSSessionScreenIsLocked raw -o - - 2>/dev/null |
    grep -qi true
}

signing_identity() {
  security find-identity -v -p codesigning 2>/dev/null |
    awk '/"Apple Development/ { print $2; exit }'
}

# Firma un file di prova: fallisce (o va in timeout) se il portachiavi è
# bloccato o se codesign aspetta un "Consenti" nella finestra del portachiavi.
keychain_ready() {
  local identity probe rc
  KEYCHAIN_PROBLEM=""
  identity=$(signing_identity)
  if [ -z "$identity" ]; then
    KEYCHAIN_PROBLEM="nessun certificato «Apple Development» valido nel portachiavi (Xcode → Impostazioni → Account)"
    return 1
  fi
  probe=$(mktemp "$SUPPORT_DIR/codesign-probe.XXXXXX") || return 1
  printf 'FinCouple\n' >"$probe"
  run_with_timeout 60 codesign --force --sign "$identity" --timestamp=none "$probe" >>"$LOG_FILE" 2>&1
  rc=$?
  rm -f "$probe"
  if [ "$rc" -eq 0 ]; then return 0; fi
  if [ "$rc" -eq 124 ]; then
    KEYCHAIN_PROBLEM="codesign è in attesa del portachiavi: sblocca il Mac e scegli «Consenti sempre»"
  else
    KEYCHAIN_PROBLEM="codesign non può usare la chiave di firma: sblocca il Mac o il portachiavi «login»"
  fi
  if screen_locked; then KEYCHAIN_PROBLEM="$KEYCHAIN_PROBLEM (schermo bloccato)"; fi
  return 1
}

# ------------------------------------------------------- sorgenti e build
# Ultimo tag vX.Y.Z pubblicato (oppure la ref scelta con FINCOUPLE_RENEW_REF).
resolve_ref() {
  if [ -n "$REF_OVERRIDE" ]; then
    printf '%s\n' "$REF_OVERRIDE"
    return 0
  fi
  git ls-remote --tags --refs "$REPO_URL" 'refs/tags/v*' 2>>"$LOG_FILE" |
    sed 's#.*refs/tags/##' |
    grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' |
    sort -V |
    tail -n 1
}

# Clone privato della release, con le cache di build conservate tra un
# rinnovo e l'altro. Il repository sul Desktop non viene mai letto.
prepare_sources() { # ref
  local ref="$1"
  if [ -d "$SRC_DIR/.git" ]; then
    git -C "$SRC_DIR" remote set-url origin "$REPO_URL" &&
      git -C "$SRC_DIR" fetch --quiet --depth 1 --force origin "$ref" &&
      git -C "$SRC_DIR" reset --quiet --hard FETCH_HEAD &&
      git -C "$SRC_DIR" clean -ffdxq -e /build/ -e /ios/Pods/ -e /.dart_tool/ ||
      return 1
  else
    rm -rf "$SRC_DIR"
    git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$ref" \
      "$REPO_URL" "$SRC_DIR" || return 1
  fi
  cp "$FIREBASE_PLIST" "$SRC_DIR/ios/Runner/GoogleService-Info.plist"
}

build_app() {
  local rc
  : >"$BUILD_LOG"
  (cd "$SRC_DIR" &&
    run_with_timeout "$BUILD_TIMEOUT_SECONDS" flutter --suppress-analytics build ios --release) \
    >>"$BUILD_LOG" 2>&1
  rc=$?
  cat "$BUILD_LOG" >>"$LOG_FILE"
  return "$rc"
}

# Traduce i fallimenti più comuni in un'azione per l'utente.
explain_build_failure() {
  if grep -q -e errSecInternalComponent -e "User interaction is not allowed" \
    -e "unable to build chain" "$BUILD_LOG"; then
    echo "codesign non ha accesso al portachiavi: sblocca il Mac, poi rilancia con --force"
  elif grep -q -i -e "No Account for Team" -e "session has expired" -e "No Accounts" \
    -e "sign in with your Apple ID" "$BUILD_LOG"; then
    echo "Xcode non è collegato all'Apple ID: Xcode → Impostazioni → Account, poi rilancia con --force"
  elif grep -q -e "No profiles for" -e "requires a provisioning profile" "$BUILD_LOG"; then
    echo "Xcode non ha generato il profilo di provisioning: controlla Signing & Capabilities"
  elif grep -q "Timeout" "$BUILD_LOG" || [ ! -s "$BUILD_LOG" ]; then
    echo "compilazione interrotta: dettagli in $LOG_FILE"
  else
    echo "compilazione fallita: dettagli in $LOG_FILE"
  fi
}

APP_PATH=""
APP_VERSION=""
APP_BUILD=""
APP_EXPIRY=""

# Controlla la build: firma valida, bundle giusto, iPhone nel profilo.
inspect_app() {
  local app="$SRC_DIR/build/ios/iphoneos/Runner.app" bundle
  if [ ! -d "$app" ]; then
    log "Runner.app non trovato dopo la build."
    return 1
  fi
  if ! codesign --verify --deep --strict "$app" >>"$LOG_FILE" 2>&1; then
    log "Firma di Runner.app non valida."
    return 1
  fi
  bundle=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Info.plist" 2>/dev/null)
  if [ "$bundle" != "$BUNDLE_ID" ]; then
    log "Bundle ID inatteso nella build: $bundle."
    return 1
  fi
  APP_VERSION=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Info.plist" 2>/dev/null)
  APP_BUILD=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$app/Info.plist" 2>/dev/null)
  APP_EXPIRY=$(iso_to_epoch "$(profile_value "$app/embedded.mobileprovision" ExpirationDate)")
  if ! is_number "$APP_EXPIRY"; then
    log "Profilo di provisioning della build illeggibile."
    return 1
  fi
  if ! profile_value "$app/embedded.mobileprovision" ProvisionedDevices json |
    jq -e --arg udid "$IPHONE_UDID" 'any(.[]; . == $udid)' >/dev/null 2>&1; then
    log "Il profilo della build non include l'iPhone $IPHONE_UDID."
    return 1
  fi
  APP_PATH="$app"
}

install_app() {
  run_with_timeout "$INSTALL_TIMEOUT_SECONDS" \
    xcrun devicectl device install app --device "$IPHONE_UDID" --timeout 600 "$APP_PATH" \
    >>"$LOG_FILE" 2>&1
}

# ------------------------------------------------------------------- modi
do_run() {
  local ref installed inst_ver inst_build reason now
  if ! acquire_lock; then
    log "Un altro rinnovo è già in corso: esco."
    exit 0
  fi
  rotate_log
  if [ "$MODE" = "force" ]; then log "=== Rinnovo forzato (--force) ==="; fi
  read_state
  bootstrap_state 1
  compute_due
  if [ "$DUE" = 0 ]; then
    log "Firma ok (scade il $(fmt_epoch "${LAST_EXPIRY:-$NEXT_DUE}")): prossimo rinnovo dal $(fmt_epoch "$NEXT_DUE")."
    exit 0
  fi
  log "Rinnovo necessario: $DUE_REASON."

  if [ ! -f "$FIREBASE_PLIST" ]; then
    alert "FinCouple" "Rinnovo iPhone non configurato" \
      "Manca GoogleService-Info.plist: rilancia tool/renew_iphone_wifi.sh --install."
    exit 1
  fi
  if ! resolve_iphone_udid; then
    log "iPhone da rinnovare non determinato: $DEVICE_NOTE."
    alert "FinCouple" "Rinnovo iPhone non configurato" "$DEVICE_NOTE."
    exit 1
  fi
  log "iPhone da rinnovare: $UDID_SOURCE."
  if ! wait_for_device; then
    log "$DEVICE_NOTE: riprovo al prossimo cambio di rete o tra 2 ore."
    exit 0
  fi
  log "$DEVICE_NOTE."
  if ! device_unlocked_since_boot; then
    alert "FinCouple" "Sblocca l'iPhone" \
      "L'iPhone è stato riavviato e non è ancora stato sbloccato: sbloccalo per il rinnovo."
    exit 1
  fi
  if ! keychain_ready; then
    log "Portachiavi non pronto: $KEYCHAIN_PROBLEM."
    alert "FinCouple" "Sblocca il Mac per firmare l'app" "$KEYCHAIN_PROBLEM."
    exit 1
  fi
  ref=$(resolve_ref)
  if [ -z "$ref" ]; then
    log "Nessuna release leggibile da $REPO_URL (rete assente?): riprovo più tardi."
    exit 1
  fi

  # Niente stop per inattività durante build e installazione.
  caffeinate -i -w $$ >/dev/null 2>&1 &

  log "Preparo $ref in $SRC_DIR…"
  if ! prepare_sources "$ref" >>"$LOG_FILE" 2>&1; then
    alert "FinCouple" "Rinnovo iPhone non riuscito" \
      "Download di $ref da GitHub non riuscito: riprovo più tardi."
    exit 1
  fi
  log "Compilo $ref (flutter build ios --release): richiede qualche minuto…"
  if ! build_app; then
    reason=$(explain_build_failure)
    log "Build non riuscita: $reason."
    alert "FinCouple" "Rinnovo iPhone non riuscito" "$reason."
    exit 1
  fi
  if ! inspect_app; then
    alert "FinCouple" "Rinnovo iPhone non riuscito" \
      "La build di $ref non è installabile: dettagli in $LOG_FILE."
    exit 1
  fi

  installed=$(installed_version)
  if [ -n "$installed" ]; then
    inst_ver=$(printf '%s' "$installed" | cut -f1)
    inst_build=$(printf '%s' "$installed" | cut -f2)
    log "Sull'iPhone: $inst_ver ($inst_build); da installare: $APP_VERSION ($APP_BUILD)."
    if [ -n "$inst_ver" ] &&
      version_newer "$inst_ver.${inst_build:-0}" "$APP_VERSION.${APP_BUILD:-0}"; then
      log "Downgrade evitato: sull'iPhone c'è una build più recente di $ref."
      alert "FinCouple" "Rinnovo saltato" \
        "Sull'iPhone c'è FinCouple $inst_ver ($inst_build), più recente di $ref: reinstallala dal Mac o pubblica la release."
      exit 1
    fi
  else
    log "Versione installata sull'iPhone non rilevata: procedo."
  fi

  log "Installo via devicectl (aggiornamento sul posto: i dati dell'app restano)…"
  if ! install_app; then
    alert "FinCouple" "Rinnovo iPhone non riuscito" \
      "Installazione via Wi-Fi interrotta: riprovo al prossimo controllo."
    exit 1
  fi

  now=$(now_epoch)
  if [ -n "$LAST_EXPIRY" ] && [ "$APP_EXPIRY" -le "$LAST_EXPIRY" ]; then
    write_state "$now" "$APP_EXPIRY" "release $ref, profilo riusato da Xcode"
    log "Installata $ref, ma Xcode ha riusato il profilo: la firma scade comunque il $(fmt_epoch "$APP_EXPIRY")."
    notify "FinCouple" "App reinstallata, firma invariata" \
      "Xcode ha riusato il profilo esistente (scade il $(fmt_epoch "$APP_EXPIRY")): riproverò prima della scadenza."
  else
    write_state "$now" "$APP_EXPIRY" "release $ref"
    log "Rinnovo completato: $ref installata, firma valida fino al $(fmt_epoch "$APP_EXPIRY")."
    notify "FinCouple" "Firma rinnovata sull'iPhone" \
      "Release $ref installata via Wi-Fi: valida fino al $(fmt_epoch "$APP_EXPIRY")."
  fi
}

do_dry_run() {
  local tool problems=0 ref installed bundle
  log "=== Verifica (dry-run): nessun download, compilazione o installazione ==="
  for tool in flutter pod git jq xcrun codesign security plutil osascript caffeinate; do
    if command -v "$tool" >/dev/null 2>&1; then
      log "ok  $tool → $(command -v "$tool")"
    else
      log "KO  manca $tool"
      problems=1
    fi
  done
  if xcrun --find devicectl >/dev/null 2>&1; then
    log "ok  devicectl → $(xcrun --find devicectl)"
  else
    log "KO  manca devicectl (serve Xcode 15 o successivo)"
    problems=1
  fi
  log "    $(xcodebuild -version 2>/dev/null | head -n 1) · $(flutter --suppress-analytics --version 2>/dev/null | head -n 1)"

  if [ -f "$FIREBASE_PLIST" ]; then
    bundle=$(/usr/libexec/PlistBuddy -c 'Print :BUNDLE_ID' "$FIREBASE_PLIST" 2>/dev/null)
    log "ok  GoogleService-Info.plist installato (bundle $bundle)"
  else
    log "KO  manca $FIREBASE_PLIST: esegui --install dal progetto"
    problems=1
  fi
  if launchctl print "gui/$(id -u)/$AGENT_LABEL" >/dev/null 2>&1; then
    log "ok  LaunchAgent $AGENT_LABEL caricato"
  else
    log "--  LaunchAgent $AGENT_LABEL non caricato"
  fi

  read_state
  bootstrap_state 0
  compute_due
  if [ -n "$LAST_EXPIRY" ]; then
    log "    firma attuale valida fino al $(fmt_epoch "$LAST_EXPIRY") (tra $(fmt_span $((LAST_EXPIRY - $(now_epoch)))))"
  fi
  if [ "$DUE" = 1 ]; then
    log "    rinnovo DOVUTO ora: $DUE_REASON"
  else
    log "    rinnovo non ancora necessario: il primo controllo utile sarà dal $(fmt_epoch "$NEXT_DUE")"
  fi

  ref=$(resolve_ref)
  if [ -n "$ref" ]; then
    log "ok  release da compilare: $ref ($REPO_URL)"
  else
    log "KO  nessuna release leggibile da $REPO_URL"
    problems=1
  fi

  if keychain_ready; then
    log "ok  codesign usa la chiave «Apple Development» senza richieste del portachiavi"
  else
    log "KO  portachiavi: $KEYCHAIN_PROBLEM"
    problems=1
  fi

  if resolve_iphone_udid; then
    log "ok  iPhone da rinnovare: $UDID_SOURCE"
    if device_reachable; then
      log "ok  $DEVICE_NOTE"
      if device_unlocked_since_boot; then
        log "ok  iPhone sbloccato almeno una volta dall'accensione"
      else
        log "--  iPhone da sbloccare (riavviato e mai sbloccato)"
      fi
      installed=$(installed_version)
      if [ -n "$installed" ]; then
        log "ok  FinCouple sull'iPhone: $(printf '%s' "$installed" | tr '\t' ' ')"
      else
        log "--  versione di FinCouple sull'iPhone non rilevata"
      fi
    else
      log "--  $DEVICE_NOTE"
    fi
  else
    log "KO  $DEVICE_NOTE"
    problems=1
  fi

  notify "FinCouple" "Test notifica del rinnovo iPhone" \
    "Se leggi questo avviso, le notifiche del rinnovo automatico funzionano."
  if [ "$problems" = 0 ]; then
    log "=== Verifica completata: nessun problema ==="
  else
    log "=== Verifica completata con problemi (vedi sopra) ==="
  fi
  return "$problems"
}

write_agent_plist() {
  cat >"$AGENT_PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>$AGENT_LABEL</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/bash</string>
    <string>$INSTALLED_SCRIPT</string>
  </array>
  <key>WatchPaths</key>
  <array>
    <string>/private/var/run/resolv.conf</string>
    <string>/Library/Preferences/SystemConfiguration/com.apple.airport.preferences.plist</string>
    <string>/Library/Preferences/com.apple.wifi.known-networks.plist</string>
    <string>/Library/Preferences/SystemConfiguration/preferences.plist</string>
  </array>
  <key>StartInterval</key>
  <integer>7200</integer>
  <key>RunAtLoad</key>
  <false/>
  <key>ThrottleInterval</key>
  <integer>60</integer>
  <key>ProcessType</key>
  <string>Standard</string>
  <key>LimitLoadToSessionType</key>
  <string>Aqua</string>
  <key>StandardOutPath</key>
  <string>$LAUNCHD_LOG</string>
  <key>StandardErrorPath</key>
  <string>$LAUNCHD_LOG</string>
</dict>
</plist>
PLIST
}

do_install() {
  local self repo_root repo_plist bundle uid attempt
  self="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"
  if [ "$self" = "$INSTALLED_SCRIPT" ]; then
    die "Esegui --install dalla copia nel progetto (tool/renew_iphone_wifi.sh)."
  fi
  repo_root="$(cd "$(dirname "$self")/.." && pwd)"
  repo_plist="$repo_root/ios/Runner/GoogleService-Info.plist"
  [ -f "$repo_plist" ] || die "Non trovo $repo_plist (configurazione Firebase dell'app iOS)."
  bundle=$(/usr/libexec/PlistBuddy -c 'Print :BUNDLE_ID' "$repo_plist" 2>/dev/null)
  [ "$bundle" = "$BUNDLE_ID" ] || die "GoogleService-Info.plist è per '$bundle', non per $BUNDLE_ID."

  mkdir -p "$SUPPORT_DIR" "$(dirname "$AGENT_PLIST")" || die "Impossibile creare le cartelle di lavoro."
  install -m 755 "$self" "$INSTALLED_SCRIPT" || die "Copia dello script non riuscita."
  install -m 600 "$repo_plist" "$FIREBASE_PLIST" || die "Copia di GoogleService-Info.plist non riuscita."

  # Nessun UDID nello script: si fissa solo se indicato esplicitamente,
  # altrimenti l'agent rileva l'iPhone abbinato a ogni rinnovo.
  if [ -n "${FINCOUPLE_IPHONE_UDID:-}" ]; then
    printf '%s\n' "$FINCOUPLE_IPHONE_UDID" >"$UDID_FILE" || die "Salvataggio dell'iPhone scelto non riuscito."
    chmod 600 "$UDID_FILE"
    log "iPhone fissato da FINCOUPLE_IPHONE_UDID (salvato in $UDID_FILE)."
  else
    rm -f "$UDID_FILE"
    if resolve_iphone_udid; then
      log "iPhone $UDID_SOURCE: l'agent lo rileverà di nuovo a ogni rinnovo."
    else
      log "Attenzione: $DEVICE_NOTE."
    fi
  fi
  write_agent_plist || die "Scrittura di $AGENT_PLIST non riuscita."
  plutil -lint "$AGENT_PLIST" >/dev/null || die "$AGENT_PLIST non è un plist valido."

  # `launchctl bootstrap` è l'equivalente moderno di `launchctl load -w`.
  uid=$(id -u)
  launchctl bootout "gui/$uid/$AGENT_LABEL" >/dev/null 2>&1
  for attempt in 1 2 3; do
    if launchctl bootstrap "gui/$uid" "$AGENT_PLIST" 2>>"$LOG_FILE"; then
      log "LaunchAgent $AGENT_LABEL caricato: controllo a ogni cambio di rete e ogni 2 ore."
      log "Script eseguito dall'agent: $INSTALLED_SCRIPT"
      log "Log: $LOG_FILE · Stato: $STATE_FILE"
      return 0
    fi
    sleep "$attempt"
  done
  die "launchctl bootstrap non riuscito (dettagli in $LOG_FILE)."
}

do_uninstall() {
  launchctl bootout "gui/$(id -u)/$AGENT_LABEL" >/dev/null 2>&1
  rm -f "$AGENT_PLIST"
  log "LaunchAgent $AGENT_LABEL rimosso. Restano log, stato e $SUPPORT_DIR (clone e copie)."
}

case "$MODE" in
  install) do_install ;;
  uninstall) do_uninstall ;;
  dry-run) do_dry_run ;;
  run | force) do_run ;;
esac
