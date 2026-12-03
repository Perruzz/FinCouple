<div align="center">

# 💑 FinCouple

**Finanze personali e di coppia, full‑optional.**
Conti "Mio, Tuo, Nostro" con privacy granulare, reverse budgeting, capacità PAC,
calendario previsionale, scanner scontrini on‑device e sincronizzazione in tempo
reale tra Android e iPhone.

![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/Riverpod-3.5%20%2B%20codegen-5A67D8)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%C2%B7%20Firestore%20%C2%B7%20Storage-FFCA28?logo=firebase&logoColor=black)
![Drift](https://img.shields.io/badge/Drift-SQLite%20offline--first-4B8BBE)
![ML Kit](https://img.shields.io/badge/ML%20Kit-OCR%20on--device-FF6F00?logo=google&logoColor=white)
![Platforms](https://img.shields.io/badge/piattaforme-Android%20%7C%20iOS-lightgrey)
![Tests](https://img.shields.io/badge/test-55%20Flutter%20%2B%2025%20regole-success)

</div>

---

## Indice

1. [Panoramica](#-panoramica)
2. [Funzionalità](#-funzionalità)
3. [L'architettura "Mio, Tuo, Nostro"](#-larchitettura-mio-tuo-nostro)
4. [I motori di calcolo](#-i-motori-di-calcolo)
5. [Architettura tecnica](#-architettura-tecnica)
6. [Struttura del repository](#-struttura-del-repository)
7. [Avvio rapido (modalità Demo)](#-avvio-rapido-modalità-demo)
8. [Configurazione di Firebase](#-configurazione-di-firebase)
9. [Installazione sui due telefoni senza store](#-installazione-sui-due-telefoni-senza-store)
10. [Qualità del codice e test](#-qualità-del-codice-e-test)
11. [Scelte progettuali e limiti noti](#-scelte-progettuali-e-limiti-noti)

---

## ✨ Panoramica

FinCouple è un'app **Flutter** (un'unica codebase per Android e iOS) pensata per
l'uso privato di una coppia: ognuno installa l'app sul proprio telefono e i dati
restano sincronizzati in tempo reale tramite **Firebase** (Authentication, Cloud
Firestore e Cloud Storage). Non è destinata agli store pubblici: il repository
mostra come si costruisce un'app fintech completa, con architettura pulita, motori
di calcolo testati e privacy garantita lato server dalle regole di sicurezza.

L'app funziona in tre modalità, scelte al primo avvio:

| Modalità | A cosa serve | Dove vivono i dati |
|---|---|---|
| 🧪 **Demo** | Esplorare subito l'app: una coppia di esempio con **12 mesi** di stipendi, spese, obiettivi, scontrini e spese "da definire" | SQLite locale (Drift) |
| 📱 **Locale** | Usare l'app su un solo telefono, configurando entrambi i partner | SQLite locale (Drift) |
| ☁️ **Cloud** | Due telefoni, due account, sincronizzazione in tempo reale | SQLite locale **+** Cloud Firestore (offline‑first) |

Interfaccia, macroaree, messaggi e formati sono interamente in **italiano**, con
importi in euro formattati come `€ 1.250,50`.

---

## 🧩 Funzionalità

### 1 · Onboarding, conti e privacy ("Mio, Tuo, Nostro")
- **Pairing di coppia**: il partner A crea lo spazio e mostra **codice invito + QR code**; il partner B si unisce digitando il codice o scansionandolo con la fotocamera. Il telefono di A mostra in tempo reale "Marco si è unito! 🎉".
- **Stipendi e ricorrenze**: netto mensile, giorno di accredito (es. il 27), **13ª e 14ª**, entrate variabili; registrazione automatica dell'accredito nel giorno di paga.
- **Multi‑conto**: N conti individuali (conto corrente, prepagata, contanti, conto deposito, conto titoli/PAC, carta di credito, prestito/mutuo) e uno o più **conti cointestati**.
- **Matrice privacy** per ogni conto individuale: *Privato*, *Solo saldo*, *Trasparente*.
- **Riconfigurabilità totale** senza corrompere lo storico: gli stipendi sono **versionati** (un aumento chiude la versione precedente), i conti si **archiviano** invece di essere cancellati, le quote delle spese condivise sono **congelate** al momento della registrazione.

### 2 · Obiettivi, reverse budgeting e capacità PAC
- Salvadanai **individuali o di coppia** (anche **privati**, ad esempio per un regalo a sorpresa) con target, data, quota mensile automatica o personalizzata e stato *In linea / In ritardo / Raggiunto*.
- **Budget libero spendibile (Safe‑to‑Spend)** del mese e **del giorno**, per me, per il partner e per la coppia.
- **Surplus investibile (Capacità PAC)** calcolato al netto della spesa variabile attesa e di un cuscinetto di sicurezza configurabile.
- **Simulatore What‑If** con slider: "se aumento il risparmio per l'auto di 150 €/mese, di quanti mesi anticipo l'acquisto e quanto mi resta per il PAC?".
- **Patrimonio netto** con grafico storico a 12 mesi: liquidità + salvadanai + PAC/investimenti − debiti.
- Animazione celebrativa (coriandoli disegnati con `CustomPainter`) al raggiungimento di un traguardo.

### 3 · Movimenti, macroaree e scanner scontrini
- **Inserimento rapido in meno di 5 secondi**: tastierino dedicato, ultima macroarea e ultimo conto ricordati, suggerimento automatico della macroarea dal nome dell'esercente.
- Tipologia **individuale / di coppia** e regole di ripartizione: **50/50, proporzionale agli stipendi (es. 46/54), percentuale personalizzata, importi esatti, 100% a carico di uno**.
- **9 macroaree** con sottocategorie: Casa & Utenze, Alimentari & Supermercato, Ristoranti & Svago, Trasporti & Auto, Viaggi & Vacanze, Salute & Benessere, Abbonamenti & Servizi, Shopping & Personale, Risparmio & Investimenti (PAC).
- **Scanner OCR on‑device** (Google ML Kit): foto o galleria → ritaglio → compressione → estrazione di **totale, data, esercente** e **macroarea suggerita** tramite dizionario semantico e regex pensate per gli scontrini italiani ("documento commerciale", `TOTALE COMPLESSIVO`, `1.024,50`, `15.11.26`, `2 dic 2026`…).
- Conferma del conto da cui diminuire la liquidità e **promemoria di fine garanzia** (12/24/36 mesi, suggerito per elettronica ed elettrodomestici).
- **Archivio scontrini e fatture** ricercabile per esercente, prodotto, macroarea o data, con stato della garanzia.

### 4 · Calendario finanziario e spese "Da Definire"
- Calendario mensile/settimanale (`table_calendar` personalizzato) con indicatori per stipendi, addebiti ricorrenti, spese programmate, scadenze degli obiettivi e garanzie; vista **timeline a 90 giorni** e **proiezione di liquidità a 60 giorni** (scenario prudenziale e ottimistico).
- **Indicatore "Liquidità reale"** in Home per me, il partner e il conto cointestato:
  `saldo attuale − spese programmate imminenti = liquidità reale`, con barra cromatica (*Tranquillo / Attenzione / Allerta*) e orizzonte configurabile (7–90 giorni).
- **Spese a importo incerto**: "Viaggio estivo ad agosto — non ancora prenotato" con **range min–max** (es. 1.200–1.600 €). Il motore accantona la **stima prudenziale** e, all'avvicinarsi della data, un promemoria invita a **convertire la stima nella spesa reale**.

### 5 · Coppia, patrimonio, wishlist e report
- **Ledger "Chi deve cosa"**: ogni spesa di coppia pagata da un conto personale crea un credito pari alla quota dell'altro; **"Salda il conto"** registra il bonifico di pareggio.
- **Wishlist e idee regalo** (nascoste al destinatario 🤫) convertibili con un tocco in **obiettivo** o in **spesa**; **lista della spesa condivisa** in tempo reale.
- **Report**: KPI del mese, spese per macroarea in % delle uscite **e del reddito**, confronto mese su mese, rapporto fisse/variabili, tasso di risparmio, esercenti principali, andamento a 6 mesi.
- **Export** in **CSV** (separatore `;`, compatibile Excel italiano), **Excel .xlsx** (fogli Movimenti, Mensile, Macroaree, Obiettivi, Conti) e **PDF** impaginato, più anteprima di stampa nativa.

### Design system, sicurezza e UX
- **Motore temi pastello** con 5 palette — *Matcha Sage, Lavender Mist, Peach Blossom, Sky Serene, Buttercream Sand* — ognuna in variante **Light Pastel** e **Soft Dark Pastel**, con anteprima dal vivo e transizione animata.
- Card con angoli da 20 px e ombre morbide, bottom sheet fluidi, numeri animati (`TweenAnimationBuilder`), barre e anelli di avanzamento animati, transizioni di pagina e tab dedicate, feedback aptico.
- **Sblocco biometrico** (Face ID / Touch ID / impronta) all'avvio e dopo 30 s in background.
- **Privacy Occhio**: un tocco sull'occhio sfoca tutti gli importi.
- **Promemoria intelligenti** in Home e come notifiche locali: stime da convertire, spese in arrivo, garanzie in scadenza, conti da saldare, obiettivi in ritardo, liquidità in tensione, stipendio in arrivo.

---

## 🔐 L'architettura "Mio, Tuo, Nostro"

Ogni conto ha un **proprietario** (o è cointestato) e un **livello di visibilità**
deciso dal proprietario. La stessa regola è applicata due volte: dalle **regole di
sicurezza di Cloud Firestore** ([`firestore.rules`](firestore.rules): il server non
consegna ciò che il partner non deve vedere) e dal livello di dominio dell'app
(`FinanceData`), che fa da seconda linea di difesa e rende possibile la modalità
locale/demo.

| Cosa vede il partner | 🔒 Privato | 👁️ Solo saldo | 🔍 Trasparente | 🏠 Cointestato |
|---|:---:|:---:|:---:|:---:|
| Esistenza del conto | ❌ | ✅ | ✅ | ✅ |
| Saldo (anche nei totali di coppia) | ❌ | ✅ | ✅ | ✅ |
| Movimenti personali | ❌ | ❌ | ✅ | ✅ |
| Spese **di coppia** pagate da quel conto | ✅ *(conto anonimo)* | ✅ | ✅ | ✅ |
| Pareggi ("Salda il conto") | ✅ | ✅ | ✅ | ✅ |
| Giroconti verso un conto che vede / versamenti su obiettivi visibili | ✅ | ✅ | ✅ | ✅ |

### Modello dati su Firestore

I **metadati del conto** sono separati dalla **sottocollezione dei movimenti**: le
regole possono così consegnare al partner il saldo di un conto *Solo saldo* e,
nello stesso tempo, bloccare la lettura dei singoli movimenti.

```text
users/{uid}                              coppia e profilo collegati all'account
invites/{codice}                         codice invito (6 caratteri) → coppia
couples/{coupleId}                       spazio di coppia + members {uid: partnerId}
├── partners/{partnerId}                 i due profili
├── accounts/{accountId}                 nome, proprietario, privacy, saldo attuale (balance_cache_cents)
│   └── transactions/{txId}              movimenti del conto → leggibili solo se il conto è
│                                        proprio, cointestato o "Trasparente"
├── shared_transactions/{txId}           copie dei movimenti visibili a entrambi
│                                        (spese di coppia, pareggi, giroconti, obiettivi)
├── incomes · goals · recurring_rules · scheduled_expenses
└── receipts · wishlist_items            (+ foto su Storage: couples/{id}/receipts/{id}/photo.jpg)
```

Altre regole:

- Il **saldo attuale** dei conti viene pubblicato dal telefono del **proprietario** (`balance_cache_cents`, calcolato con la stessa formula di `FinanceData`): il partner vede il totale di un conto *Solo saldo* senza ricevere i movimenti.
- Le spese che devono restare visibili a entrambi (ledger "Chi deve cosa") vengono copiate in `shared_transactions`; se un movimento smette di esserlo, la copia viene **revocata** (documento senza dati) e il telefono del partner la elimina.
- Se un movimento cambia conto, nel vecchio percorso resta una **lapide** senza dati: nessuna informazione resta leggibile dove non deve.
- Gli **obiettivi personali privati** e le **idee regalo** destinate al partner non gli arrivano proprio; le **foto degli scontrini** seguono la visibilità del movimento collegato ([`storage.rules`](storage.rules)).
- Gli **stipendi** sono condivisi, perché servono alla ripartizione proporzionale.
- Se un conto diventa privato o *Solo saldo*, la **riconciliazione** del motore di sync rimuove dal telefono del partner le copie locali non più visibili.
- In modalità Demo/Locale il pulsante **"vista di…"** in Home permette di guardare l'app con gli occhi dell'altro partner e verificare la matrice privacy.

---

## 🧮 I motori di calcolo

Tutti i calcoli sono **funzioni pure in Dart**, senza dipendenze dalla UI, e sono
coperti da test. Gli importi sono sempre **interi in centesimi** per evitare errori
di arrotondamento in virgola mobile.

**Reverse budgeting** (`features/goals_pac/domain/budget_engine.dart`)

```
  Entrate mensili                       (13ª/14ª opzionalmente spalmate su 12 mesi)
− Spese fisse e ricorrenti              (equivalente mensile, rate dei debiti incluse)
− Investimenti automatici               (trasferimenti ricorrenti verso PAC / conto deposito)
− Accantonamento obiettivi              (quota scelta o (target − accantonato) / mesi residui)
− Accantonamento spese programmate      (stima prudenziale / mesi alla scadenza)
= Budget libero spendibile del mese

Puoi spendere oggi  = (budget libero − spesa variabile del mese) / giorni rimanenti
Capacità PAC        = max(0, budget libero − spesa variabile attesa) × (1 − cuscinetto)
```

Ogni voce viene ripartita tra i partner con la stessa regola delle spese
condivise; la "spesa variabile attesa" è la media degli ultimi 3 mesi (o la
proiezione del mese in corso, se più alta).

**Simulatore What‑If** (`goal_math.dart`): ricalcola mesi necessari, data di arrivo,
rispetto della scadenza e PAC residuo al variare della quota mensile.

**Motore previsionale** (`calendar_forecast/domain/forecast_engine.dart`): genera
gli eventi del calendario (stipendi versionati, ricorrenze con scadenze "clampate"
a fine mese, spese programmate, obiettivi, garanzie), calcola la liquidità reale
per ambito e la proiezione giornaliera prudenziale/ottimistica.

**Ledger** (`couple_sync/domain/ledger_engine.dart`): saldo progressivo dare/avere
basato sulle quote congelate di ogni spesa condivisa e sui pareggi.

**Registrazione automatica idempotente**: stipendi e ricorrenze maturati vengono
registrati con **UUID v5 deterministici** (`id = uuid5(regola + data)`): se entrambi
i telefoni registrano lo stesso addebito mentre sono offline, la scrittura su
Firestore converge su un unico documento.

---

## 🏗️ Architettura tecnica

```mermaid
flowchart TB
    subgraph UI["Presentation · Flutter (material_ui) + go_router"]
        Screens["Schermate per feature<br/>dashboard · transactions · calendar_forecast<br/>goals_pac · couple_sync · ocr_scanner · analytics · settings · onboarding"]
    end

    subgraph State["Application · Riverpod 3 + riverpod_generator"]
        Session["SessionController<br/>SettingsController"]
        FD["financeData<br/>(fotografia filtrata per privacy)"]
        EngineProviders["budget · forecast · ledger<br/>reminders · analytics · netWorth"]
    end

    subgraph Domain["Domain · Dart puro (testato)"]
        Entities["Entità + enum<br/>(importi in centesimi)"]
        Engines["BudgetEngine · ForecastEngine · LedgerEngine<br/>AnalyticsEngine · NetWorthEngine · ReminderEngine<br/>ReceiptParser · WhatIfSimulator"]
    end

    subgraph Data["Data · offline-first"]
        Repo["FinanceRepository"]
        Drift[("Drift / SQLite<br/>fonte di verità della UI")]
        Outbox[("Outbox")]
        Sync["SyncEngine<br/>push · listener in tempo reale · riconciliazione"]
    end

    subgraph Device["Servizi del dispositivo"]
        MLKit["ML Kit OCR"]
        Notif["Notifiche locali"]
        Bio["local_auth"]
        Export["CSV · XLSX · PDF"]
    end

    subgraph Cloud["Firebase"]
        Auth["Authentication<br/>Email/Password"]
        FS[("Cloud Firestore<br/>regole di sicurezza · persistenza offline")]
        Storage[("Cloud Storage<br/>foto scontrini")]
    end

    Screens --> Session & FD & EngineProviders
    EngineProviders --> Engines
    FD --> Entities
    FD --> Repo
    Repo --> Drift
    Repo --> Outbox
    Outbox --> Sync
    Sync -- "set / batch (conti prima dei movimenti)" --> FS
    FS -- "snapshot in tempo reale (cursore updated_at)" --> Sync
    Sync -- "applyRemote (LWW)" --> Drift
    Sync --> Storage
    Sync --> Auth
    Screens --> MLKit & Bio & Export
    EngineProviders --> Notif
```

```mermaid
sequenceDiagram
    autonumber
    participant A as 📱 Telefono di A
    participant S as ☁️ Firestore
    participant B as 📱 Telefono di B
    A->>S: batch: coppia + profilo + invito + users/{uid}
    S-->>A: codice invito + QR
    B->>S: legge invites/{codice}, batch: si aggiunge a members (regole)
    S-->>A: listener: nuovo partner 🎉
    A->>A: spesa di coppia da conto privato → SQLite + outbox
    A->>S: batch: accounts/{id}/transactions + shared_transactions
    A->>S: saldo attuale del conto (balance_cache_cents)
    S-->>B: listener: shared_transactions e conti visibili
    B->>B: applyRemote → UI aggiornata
```

**Punti chiave**

- **Offline‑first**: la UI legge solo dal database locale tramite stream Drift; in cloud ogni scrittura finisce anche nell'**outbox** e il `SyncEngine` la pubblica su Firestore senza bloccare l'app. La **persistenza offline nativa** di Firestore tiene in coda le scritture senza rete (anche dopo un riavvio) e le invia appena il telefono torna online.
- **Tempo reale, a costo contenuto**: listener Firestore su ogni collezione; movimenti, profili ed entrate si leggono in modo **incrementale** con un cursore su `updated_at`, quindi un nuovo avvio scarica solo le modifiche. Le collezioni piccole (conti, obiettivi, ricorrenze…) usano query complete e vengono **riconciliate** con il database locale.
- **Conflitti**: last‑write‑wins con `updated_at` impostato **dal server** (un solo orologio di riferimento); cancellazioni *soft* con `deleted_at` per propagarle all'altro telefono. Le righe con modifiche locali non ancora inviate non vengono sovrascritte.
- **Integrità**: le regole verificano chi scrive (`updated_by`), cosa può modificare e la forma dei dati (importi interi, quote di coppia che sommano al totale, enum, date); un movimento arrivato da un altro percorso sostituisce la copia locale solo se l'autore poteva modificarla.
- **Generazione del codice**: `riverpod_generator` per i provider e `drift_dev` per il database (le entità di dominio sono usate come *custom row class*, quindi il dominio non dipende da Drift).
- **Material decoupled**: il progetto usa già `package:material_ui` introdotto con Flutter 3.47+.

---

## 📁 Struttura del repository

```text
fincouple/
├── lib/
│   ├── main.dart                     # bootstrap: locale it_IT, Firebase opzionale, notifiche
│   ├── app.dart                      # MaterialApp.router, temi, blocco biometrico, manutenzione
│   ├── core/
│   │   ├── data/                     # Drift (tabelle, database) + FinanceRepository
│   │   ├── domain/                   # entità, enum, macroaree, FinanceData (privacy), ripartizioni
│   │   ├── providers/                # sessione, impostazioni, flussi di dati
│   │   ├── router/                   # go_router + transizioni animate
│   │   ├── services/                 # Firebase (Auth, pairing, Storage), biometria, notifiche
│   │   ├── sync/                     # SyncEngine Firestore, percorsi/codec, visibilità "Mio, Tuo, Nostro"
│   │   ├── theme/                    # Pastel Theme Engine (5 palette × light/dark)
│   │   ├── utils/                    # euro, date, haptics
│   │   └── widgets/                  # card, importi animati, grafici, tastierino, celebrazioni…
│   └── features/
│       ├── onboarding/               # benvenuto, modalità, wizard, cloud, pairing, dati demo
│       ├── dashboard/                # Home, promemoria intelligenti
│       ├── transactions/             # inserimento rapido, elenco, dettaglio
│       ├── ocr_scanner/              # ML Kit, parser scontrini, archivio e garanzie
│       ├── calendar_forecast/        # calendario, spese "da definire", previsioni
│       ├── goals_pac/                # reverse budgeting, obiettivi, What-If, patrimonio
│       ├── couple_sync/              # ledger, salda il conto, wishlist, lista spesa, invito
│       ├── analytics/                # report ed export CSV/XLSX/PDF
│       └── settings/                 # conti, stipendi, ricorrenze, tema, sicurezza, cloud, dati
├── android/app/google-services.json  # config Firebase Android (NON versionato, vedi sotto)
├── ios/Runner/GoogleService-Info.plist  # config Firebase iOS (NON versionato, vedi sotto)
├── firestore.rules                   # regole di sicurezza Firestore ("Mio, Tuo, Nostro")
├── storage.rules                     # regole di sicurezza Storage (foto scontrini)
├── firebase.json                     # regole + emulatori per i test (Firebase CLI)
├── firebase/rules.test.mjs           # 25 test delle regole sugli emulatori
├── test/                             # test dei motori, privacy, sync Firestore, parser, demo e smoke test E2E
└── README.md
```

---

## 🚀 Avvio rapido (modalità Demo)

**Prerequisiti**

| Strumento | Versione | Note |
|---|---|---|
| Flutter | 3.50 stable o successiva | `flutter doctor` deve essere verde per le piattaforme che usi |
| Xcode | 16+ (sviluppato con Xcode 27) | solo per iOS, su macOS |
| CocoaPods | recente | `brew install cocoapods` — serve per il plugin `printing` (gli altri usano Swift Package Manager) |
| Android SDK | platform 37 | il progetto compila con `compileSdk 37` |
| JDK | 21 | richiesto dal lint di Android Gradle Plugin 9.3; incluso in Android Studio, oppure via Homebrew (vedi sotto) |

Su un Mac senza Android Studio, il JDK si installa senza privilegi di
amministratore e si collega a Flutter così:

```bash
brew install openjdk@21 cocoapods
flutter config --jdk-dir="$(brew --prefix openjdk@21)/libexec/openjdk.jdk/Contents/Home"
flutter doctor
```

> La **prima** build Android scarica in automatico NDK, piattaforme SDK e CMake
> richiesti dai plugin: può richiedere 20–30 minuti; le successive sono rapide.

```bash
git clone <url-del-repository> fincouple
cd fincouple
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Al primo avvio scegli **"Esplora la demo"**: in un istante trovi Giulia e Marco
con un anno di movimenti, tre conti con privacy diverse, un conto cointestato,
sei obiettivi (uno raggiunto, uno in ritardo, uno privato), scontrini con
garanzia in scadenza e un viaggio estivo "da definire".

> **La Demo non richiede Firebase.** I file di configurazione Firebase non sono
> nel repository: su **Android** l'app compila comunque (solo Demo/Locale); su
> **iOS** il progetto Xcode li referenzia, quindi serve un
> `ios/Runner/GoogleService-Info.plist` (quello del tuo progetto, vedi sotto).

---

## ☁️ Configurazione di Firebase

FinCouple usa un progetto Firebase personale (sviluppato su `fincouple-bdb66`).
Il pacchetto delle app registrate deve essere **`com.fincouple.app`** sia per
Android (`applicationId`) sia per iOS (`PRODUCT_BUNDLE_IDENTIFIER`).

1. **App e file di configurazione** — in *Firebase Console → Impostazioni progetto → Le tue app* registra l'app Android e l'app iOS con `com.fincouple.app`, poi copia:
   - `google-services.json` in `android/app/google-services.json`;
   - `GoogleService-Info.plist` in `ios/Runner/GoogleService-Info.plist` (è già referenziato nel progetto Xcode e incluso nel bundle).

   Entrambi sono esclusi da Git (contengono le API key del progetto): ognuno usa i propri. Il plugin Gradle `com.google.gms.google-services` viene applicato solo se il file Android è presente.
2. **Authentication** — *Build → Authentication → Sign-in method*: abilita **Email/Password** (nessuna impronta SHA‑1 necessaria). Ogni partner si registra dall'app con la propria email.
3. **Cloud Firestore** — *Build → Firestore Database → Crea database* in **modalità produzione** (scegli una località europea, es. `eur3` o `europe-west8` Milano). Poi apri la scheda **Regole**, incolla l'intero contenuto di [`firestore.rules`](firestore.rules) e premi **Pubblica**. Non servono indici personalizzati.
4. **Cloud Storage** (foto degli scontrini) — *Build → Storage → Inizia*; apri **Regole**, incolla [`storage.rules`](storage.rules) e **Pubblica**. Alla prima pubblicazione la console chiede di autorizzare Storage a leggere Firestore (le regole verificano che l'utente sia membro della coppia): conferma.
   > Per i progetti nuovi Google richiede il piano **Blaze** per attivare Storage (con una quota gratuita ampiamente sufficiente per una coppia). Senza Storage l'app funziona lo stesso: i dati degli scontrini si sincronizzano e la foto resta sul telefono che l'ha scattata.
5. **Pairing** — sul primo telefono *Sincronizza con il partner → Registrati → Crea lo spazio* (compaiono codice e QR); sul secondo *Registrati → Unisciti → Scansiona QR*. Ognuno configura poi solo i propri stipendi e conti. Su un telefono nuovo basta accedere: lo spazio di coppia viene ritrovato e riscaricato.

**In alternativa alla console**, con la [Firebase CLI](https://firebase.google.com/docs/cli):

```bash
firebase deploy --only firestore:rules,storage --project <id-progetto>
```

**Test delle regole sugli emulatori locali** (Node.js 20+ e JDK 21; nessun dato
inviato al progetto reale grazie al progetto `demo-`):

```bash
npm --prefix firebase install
firebase emulators:exec --project demo-fincouple --only firestore,storage "npm --prefix firebase test"
```

---

## 📲 Installazione sui due telefoni senza store

### 🤖 Android (APK)

```bash
flutter build apk --release
```

L'APK si trova in `build/app/outputs/flutter-apk/app-release.apk`. Per installarlo:

- **via USB**: attiva *Opzioni sviluppatore → Debug USB* e lancia `flutter install` (oppure `adb install -r build/app/outputs/flutter-apk/app-release.apk`);
- **via file**: invia l'APK al telefono (Drive, cavo, e‑mail), aprilo e consenti *Installa app sconosciute* per l'app che lo apre.

Per APK più leggeri, uno per architettura: `flutter build apk --release --split-per-abi` (sui telefoni recenti usa `app-arm64-v8a-release.apk`).

**Firma.** Per comodità il build release è firmato con la chiave di debug. Per
una firma stabile (aggiornamenti senza disinstallare su più computer) crea una
keystore con `keytool -genkey -v -keystore ~/fincouple.jks -keyalg RSA -keysize 2048 -validity 10000 -alias fincouple`,
descrivila in `android/key.properties` (escluso da Git) e configura un
`signingConfig` dedicato in `android/app/build.gradle.kts`.

### 🍎 iOS

Il Bundle ID è `com.fincouple.app`, lo stesso registrato in Firebase. Se Xcode
lo segnala come già in uso dal tuo Apple ID gratuito, scegline uno univoco (es.
`com.<tuonome>.fincouple`), **registra in Firebase una nuova app iOS** con quel
Bundle ID e sostituisci `ios/Runner/GoogleService-Info.plist`.

**Opzione A · Xcode + Apple ID gratuito** (consigliata per iniziare)
1. Collega l'iPhone al Mac, attiva *Impostazioni → Privacy e sicurezza → Modalità sviluppatore*.
2. `open ios/Runner.xcworkspace` → target **Runner** → *Signing & Capabilities* → seleziona il tuo *Team* (Personal Team).
3. Dalla cartella del progetto: `flutter run --release` (oppure *Product → Run* in Xcode dopo `flutter build ios --release`).
4. Sul telefono: *Impostazioni → Generali → VPN e gestione dispositivi* → autorizza il tuo profilo sviluppatore.
5. Con un Apple ID gratuito il certificato **scade dopo 7 giorni**: basta ricollegare il telefono e ripetere il punto 3 (i dati restano).

**Opzione B · AltStore / SideStore** (rinnovo automatico dei 7 giorni)
```bash
flutter build ios --release --no-codesign
mkdir -p Payload && cp -r build/ios/iphoneos/Runner.app Payload/
zip -r FinCouple.ipa Payload && rm -rf Payload
```
Apri `FinCouple.ipa` con AltStore o SideStore sul telefono: firma l'app con il
tuo Apple ID e la rinnova in background ogni settimana.

**Opzione C · TestFlight interno** (richiede Apple Developer Program, 99 €/anno)
```bash
flutter build ipa --release
```
Carica `build/ios/ipa/*.ipa` con l'app *Transporter* (o da Xcode → *Organizer*),
aggiungi il partner come tester interno in App Store Connect: niente scadenze
settimanali e aggiornamenti con un tocco.

---

## ✅ Qualità del codice e test

```bash
flutter analyze        # nessun problema con le regole di flutter_lints + regole aggiuntive
flutter test           # 55 test (motori, privacy, sync Firestore, parser, demo, 3 flussi E2E)
```

L'app è stata inoltre compilata ed eseguita su **emulatore Android 16 (API 36)**
e **simulatore iPhone 18 Pro (iOS 27.2)**, percorrendo onboarding, demo, Home,
Movimenti, Calendario con previsione, Obiettivi e Coppia.

| Suite | Cosa verifica |
|---|---|
| `test/core/money_and_dates_test.dart` | formattazione e parsing degli euro, date con fine mese e ora legale, ripartizioni, mapping enum ⇄ snake_case, round‑trip JSON |
| `test/core/privacy_and_balances_test.dart` | matrice privacy, saldo pubblicato per i conti *Solo saldo*, idee regalo e obiettivi privati, saldi e salvadanai, stipendi versionati |
| `test/core/firestore_sync_test.dart` | visibilità "Mio, Tuo, Nostro" delle copie condivise, codec Firestore e **due telefoni** su un Firestore simulato (`fake_cloud_firestore`): pubblicazione sotto il conto, `shared_transactions`, saldo attuale, lapidi e revoche, conto reso privato, idee regalo, conflitti con modifiche offline |
| `firebase/rules.test.mjs` | **25 test delle regole** sugli emulatori Firebase: pairing con codice invito, conti *Privato / Solo saldo / Trasparente*, lettura dei movimenti, copie condivise, lapidi, vincoli sugli importi, obiettivi, ricorrenze, scontrini, idee regalo, foto su Storage |
| `test/features/engines_test.dart` | reverse budgeting voce per voce, capacità PAC, ledger e pareggi, ricorrenze, liquidità reale, proiezioni, What‑If |
| `test/features/receipt_parser_test.dart` | scontrini reali italiani: supermercato, ristorante, elettronica, carburante |
| `test/features/demo_seed_test.dart` | coerenza dei 12 mesi demo e privacy tra i due punti di vista |
| `test/integration/app_smoke_test.dart` | avvio della demo e apertura di **23 schermate** su un display da smartphone senza eccezioni né overflow, onboarding, inserimento rapido dal tastierino |

---

## 🧠 Scelte progettuali e limiti noti

- **Centesimi interi ovunque**: nessun `double` per il denaro; le quote condivise assegnano il centesimo di resto in modo deterministico.
- **Storico immutabile**: stipendi versionati, conti archiviati, quote congelate e ricorrenze che modificano solo le scadenze future.
- **Salvadanai come buste virtuali**: un versamento su un obiettivo riduce la liquidità disponibile del conto e aumenta il salvadanaio, coerentemente con la formula del patrimonio netto.
- **Animazioni** realizzate con `flutter_animate` e animazioni esplicite (`CustomPainter`), senza file Lottie esterni: nessun asset da scaricare, 60/120 fps.
- **Fuso orario** delle notifiche fissato su `Europe/Rome`, coerente con un'app pensata per una coppia in Italia.
- **Avvisi di build noti** (non bloccanti oggi): il plugin `printing` non supporta ancora Swift Package Manager e passa da CocoaPods; `flutter_image_compress_common` applica ancora il Kotlin Gradle Plugin, che le future versioni di Flutter rifiuteranno. Conviene aggiornarli appena gli autori pubblicano versioni compatibili.
- **Niente Cloud Functions**: tutto funziona con il piano gratuito di Firestore; il saldo attuale dei conti *Solo saldo* è calcolato e pubblicato dal telefono del proprietario, quindi il partner lo vede aggiornato quando quel telefono si sincronizza.
- **Limiti noti**: il passaggio da modalità Locale a Cloud crea un nuovo spazio (i dati locali non vengono migrati); in cloud ognuno può modificare solo i propri conti, entrate e obiettivi personali; per i conti *Solo saldo* del partner lo storico del patrimonio è stimato con il saldo attuale; il caricamento delle foto richiede Cloud Storage attivo (piano Blaze).

---

<div align="center">
Fatto con 💚 in Flutter · i dati restano vostri: on‑device, oppure nel vostro progetto Firebase.
</div>
