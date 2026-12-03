<div align="center">

# FinCouple

### Le finanze di coppia, senza fogli Excel: trasparenza dove serve, privacy dove conta.

App **Flutter** per **Android e iOS** che riunisce conti personali e di coppia
("Mio, Tuo, Nostro"), reverse budgeting, capacità PAC, calendario previsionale,
scanner OCR degli scontrini e sincronizzazione in tempo reale con **Firebase**.

[![Flutter](https://img.shields.io/badge/Flutter-3.50%2B-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Auth%20%C2%B7%20Firestore%20%C2%B7%20Storage-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com)
[![Piattaforme](https://img.shields.io/badge/piattaforme-Android%20%26%20iOS-6E7F80)](#installazione-sui-due-telefoni)
[![Licenza](https://img.shields.io/badge/licenza-MIT-3F8F5E)](LICENSE)
[![Release](https://img.shields.io/github/v/release/Perruzz/FinCouple?label=release&color=8FB8A8)](https://github.com/Perruzz/FinCouple/releases/latest)
[![Test](https://img.shields.io/badge/test-82%20Flutter%20%2B%2025%20regole-success)](#qualità-del-codice-e-test)

[Visione](#visione-e-problema-risolto) ·
[Privacy](#architettura-privacy-mio-tuo-nostro) ·
[Funzionalità](#panoramica-funzionale) ·
[Installazione](#installazione-sui-due-telefoni) ·
[Aggiornamenti](#rilascio-nuove-versioni-e-aggiornamenti)

</div>

---

## Indice

1. [Visione e problema risolto](#visione-e-problema-risolto)
2. [In breve](#in-breve)
3. [Architettura privacy "Mio, Tuo, Nostro"](#architettura-privacy-mio-tuo-nostro)
4. [Panoramica funzionale](#panoramica-funzionale)
5. [Design system: temi, icone e animazioni](#design-system-temi-icone-e-animazioni)
6. [I motori di calcolo](#i-motori-di-calcolo)
7. [Architettura tecnica](#architettura-tecnica)
8. [Struttura del repository](#struttura-del-repository)
9. [Avvio rapido (modalità Demo)](#avvio-rapido-modalità-demo)
10. [Configurazione di Firebase](#configurazione-di-firebase)
11. [Installazione sui due telefoni](#installazione-sui-due-telefoni)
12. [Rilascio nuove versioni e aggiornamenti](#rilascio-nuove-versioni-e-aggiornamenti)
13. [Qualità del codice e test](#qualità-del-codice-e-test)
14. [Scelte progettuali e limiti noti](#scelte-progettuali-e-limiti-noti)
15. [Crediti e licenza](#crediti-e-licenza)

---

## Visione e problema risolto

Molte coppie gestiscono i soldi con un **foglio Excel condiviso**: una colonna
per lui, una per lei, formule fragili per dividere le spese e un "chi deve
cosa" ricalcolato a mano a fine mese. Funziona finché tutto è in comune, ma
crolla appena entrano in gioco le esigenze reali:

| Il problema del foglio condiviso | Come lo risolve FinCouple |
|---|---|
| **Tutto o niente**: o il partner vede ogni movimento, o non vede nulla | Ogni conto personale ha il suo livello di visibilità: *Privato*, *Solo saldo* o *Trasparente* |
| Divisioni 50/50 rigide anche con stipendi diversi | Ripartizione **proporzionale agli stipendi**, percentuale, importi esatti o 100% a carico di uno |
| "Chi deve cosa" calcolato a mano | **Ledger dare/avere** automatico e pulsante *Salda il conto* |
| Si scopre a fine mese di aver speso troppo | **Budget libero di oggi** calcolato all'indietro da obiettivi, fisse e spese future |
| Le spese future incerte (vacanze, regali) non esistono finché non arrivano | Spese **a importo incerto** con range min–max e stima prudenziale accantonata |
| Scontrini e garanzie persi | **Scanner OCR on-device** con archivio e promemoria di fine garanzia |
| Un solo file, un solo dispositivo | **Due telefoni, due account**, sincronizzazione in tempo reale e offline-first |

L'obiettivo è unire **trasparenza condivisa** (ciò che riguarda la coppia è
sempre chiaro a entrambi) e **privacy individuale** (ciò che è personale resta
personale), con la garanzia applicata **lato server** dalle regole di sicurezza
di Firestore, non solo dall'interfaccia.

FinCouple è pensata per l'uso privato di una coppia (un telefono Android e un
iPhone) e come progetto portfolio: non è pubblicata sugli store. Interfaccia,
messaggi e formati sono interamente in **italiano**, con importi in euro come
`€ 1.250,50`.

---

## In breve

| | |
|---|---|
| **Tre modalità** | *Demo* (12 mesi di dati di esempio), *Locale* (un telefono, offline), *Cloud* (due telefoni sincronizzati) |
| **Privacy granulare** | Matrice "Mio, Tuo, Nostro" applicata da `firestore.rules`, `storage.rules` e dal dominio dell'app |
| **Reverse budgeting** | Budget libero del mese e del giorno, capacità PAC, simulatore What-If |
| **Offline-first** | Drift/SQLite è la fonte di verità della UI, outbox + `SyncEngine` verso Firestore |
| **Design premium** | 5 palette pastello Light/Soft Dark, icone vettoriali Phosphor, micro-interazioni aptiche |
| **Auto-updater** | Controllo giornaliero delle GitHub Releases, notifica locale e banner in Home |
| **Qualità** | 0 problemi con `flutter analyze`, 82 test Flutter (3 flussi E2E) + 25 test delle regole sugli emulatori |

---

## Architettura privacy "Mio, Tuo, Nostro"

Ogni conto ha un **proprietario** (oppure è cointestato) e un **livello di
visibilità** deciso dal proprietario. La regola è applicata due volte: dalle
**regole di sicurezza** di Cloud Firestore ([`firestore.rules`](firestore.rules):
il server non consegna ciò che il partner non deve vedere) e dal livello di
dominio dell'app (`FinanceData`), che fa da seconda linea di difesa e rende
possibili le modalità Locale e Demo.

### I tre livelli dei conti personali

| Livello | Cosa vede il partner | Esempio d'uso |
|---|---|---|
| **Privato** | Niente: il conto non esiste per lui, nemmeno nei totali | Il conto per i propri hobby o per un regalo |
| **Solo saldo** | Il saldo attuale, incluso nei totali di coppia, ma nessun movimento | Il conto stipendio, per pianificare insieme senza dettagli |
| **Trasparente** | Saldo e movimenti completi | Il conto usato per le spese di casa |
| *Cointestato* | Tutto, per entrambi (il "Nostro") | Il conto casa |

### Matrice completa

| Cosa vede il partner | Privato | Solo saldo | Trasparente | Cointestato |
|---|:---:|:---:|:---:|:---:|
| Esistenza del conto | No | Sì | Sì | Sì |
| Saldo (anche nei totali di coppia) | No | Sì | Sì | Sì |
| Movimenti personali | No | No | Sì | Sì |
| Spese **di coppia** pagate da quel conto | Sì *(conto anonimo)* | Sì | Sì | Sì |
| Pareggi ("Salda il conto") | Sì | Sì | Sì | Sì |
| Giroconti verso conti visibili, versamenti su obiettivi visibili | Sì | Sì | Sì | Sì |

### Flusso di sincronizzazione

```mermaid
flowchart LR
    subgraph A["Telefono di Giulia"]
        UIA["UI"] --> DriftA[("Drift / SQLite")]
        DriftA --> OutboxA[("Outbox")]
        OutboxA --> SyncA["SyncEngine"]
    end

    subgraph FS["Cloud Firestore · couples/{id}"]
        Accounts["accounts/{accountId}<br/>metadati + balance_cache_cents"]
        Tx["accounts/{accountId}/transactions<br/>movimenti del conto"]
        Shared["shared_transactions<br/>spese di coppia, pareggi, giroconti"]
        Rules{{"firestore.rules<br/>matrice Mio, Tuo, Nostro"}}
    end

    subgraph B["Telefono di Marco"]
        SyncB["SyncEngine<br/>listener in tempo reale"] --> DriftB[("Drift / SQLite")]
        DriftB --> UIB["UI filtrata<br/>da FinanceData"]
    end

    SyncA -- "batch: movimento + copia condivisa" --> Tx
    SyncA -- "saldo attuale (dal proprietario)" --> Accounts
    SyncA --> Shared
    Accounts --> Rules
    Tx --> Rules
    Shared --> Rules
    Rules -- "Privato: nulla<br/>Solo saldo: solo il saldo<br/>Trasparente: tutto" --> SyncB
```

### Modello dati su Firestore

I **metadati del conto** sono separati dalla **sottocollezione dei movimenti**:
le regole possono così consegnare al partner il saldo di un conto *Solo saldo* e,
nello stesso tempo, bloccare la lettura dei singoli movimenti.

```text
users/{uid}                              coppia e profilo collegati all'account
invites/{codice}                         codice invito (6 caratteri) → coppia
couples/{coupleId}                       spazio di coppia + members {uid: partnerId}
├── partners/{partnerId}                 i due profili (nome, avatar vettoriale)
├── accounts/{accountId}                 nome, proprietario, privacy, saldo attuale (balance_cache_cents)
│   └── transactions/{txId}              movimenti del conto → leggibili solo se il conto è
│                                        proprio, cointestato o "Trasparente"
├── shared_transactions/{txId}           copie dei movimenti visibili a entrambi
│                                        (spese di coppia, pareggi, giroconti, obiettivi)
├── incomes · goals · recurring_rules · scheduled_expenses
└── receipts · wishlist_items            (+ foto su Storage: couples/{id}/receipts/{id}/photo.jpg)
```

- Il **saldo attuale** dei conti viene pubblicato dal telefono del **proprietario** (`balance_cache_cents`, stessa formula di `FinanceData`): il partner vede il totale di un conto *Solo saldo* senza ricevere i movimenti.
- Le spese visibili a entrambi (ledger "Chi deve cosa") sono copiate in `shared_transactions`; se un movimento smette di esserlo, la copia viene **revocata** e il telefono del partner la elimina.
- Se un movimento cambia conto, nel vecchio percorso resta una **lapide** senza dati: nessuna informazione resta leggibile dove non deve.
- Gli **obiettivi personali privati** e le **idee regalo** destinate al partner non gli arrivano proprio; le **foto degli scontrini** seguono la visibilità del movimento collegato ([`storage.rules`](storage.rules)).
- Gli **stipendi** sono condivisi, perché servono alla ripartizione proporzionale.
- Se un conto diventa privato o *Solo saldo*, la **riconciliazione** del motore di sync rimuove dal telefono del partner le copie locali non più visibili.
- In Demo e Locale il pulsante **"vista di…"** in Home mostra l'app con gli occhi dell'altro partner, per verificare la matrice privacy.

---

## Panoramica funzionale

### Onboarding dinamico
- Tre slide di benvenuto e scelta della modalità: **Esplora la demo**, **Solo su questo telefono**, **Sincronizza con il partner**.
- Wizard a passi: nomi e **avatar vettoriali**, stipendi (netto, giorno di accredito, **13ª e 14ª**, entrate variabili), conti con privacy, conto cointestato, regola di ripartizione, palette e tema.
- **Pairing di coppia**: il partner A crea lo spazio e mostra **codice invito + QR code**; il partner B si unisce digitando il codice o scansionandolo. Il telefono di A mostra in tempo reale l'arrivo del partner.
- **Riconfigurabilità totale** senza corrompere lo storico: stipendi **versionati** (un aumento chiude la versione precedente), conti **archiviati** invece che cancellati, quote delle spese condivise **congelate** al momento della registrazione.

### Reverse budgeting e capacità PAC
- Salvadanai **individuali o di coppia** (anche **privati**, ad esempio per un regalo a sorpresa) con icona, colore, target, data, quota mensile automatica o personalizzata e stato *In linea / In ritardo / Raggiunto*.
- **Budget libero (Safe-to-Spend)** del mese e **del giorno**, per me, per il partner e per la coppia.
- **Capacità PAC**: surplus investibile al netto della spesa variabile attesa e di un cuscinetto di sicurezza configurabile.
- **Simulatore What-If**: "se aumento il risparmio per l'auto di 150 €/mese, di quanti mesi anticipo l'acquisto e quanto mi resta per il PAC?".
- **Patrimonio netto** con storico a 12 mesi: liquidità + salvadanai + PAC/investimenti − debiti.

### Movimenti e scanner OCR degli scontrini
- **Inserimento rapido in meno di 5 secondi**: tastierino dedicato con feedback aptico, ultima macroarea e ultimo conto ricordati, macroarea suggerita dal nome dell'esercente.
- Spese **individuali o di coppia** con ripartizione **50/50, proporzionale agli stipendi (es. 46/54), percentuale, importi esatti o 100% a carico di uno**.
- **9 macroaree** con sottocategorie: Casa & Utenze, Alimentari & Supermercato, Ristoranti & Svago, Trasporti & Auto, Viaggi & Vacanze, Salute & Benessere, Abbonamenti & Servizi, Shopping & Personale, Risparmio & Investimenti (PAC).
- **Scanner OCR on-device** (Google ML Kit): foto o galleria → ritaglio → compressione → estrazione di **totale, data, esercente** e **macroarea suggerita** con regex pensate per gli scontrini italiani (`TOTALE COMPLESSIVO`, `1.024,50`, `15.11.26`, `2 dic 2026`…).
- **Promemoria di fine garanzia** (12/24/36 mesi) e **archivio scontrini** ricercabile per esercente, prodotto, macroarea o data.

### Calendario e spese a importo incerto
- Calendario mensile/settimanale con stipendi, addebiti ricorrenti, spese programmate, scadenze degli obiettivi e garanzie; **timeline a 90 giorni** e **proiezione di liquidità a 60 giorni** (scenario prudenziale e ottimistico).
- **Liquidità reale** in Home per me, il partner e il conto cointestato: `saldo attuale − spese programmate imminenti`, con barra cromatica (*Tranquillo / Attenzione / Allerta*) e orizzonte configurabile (7–90 giorni).
- **Spese a importo incerto**: "Viaggio estivo ad agosto, non ancora prenotato" con **range Min–Max** (es. 1.200–1.600 €). Il motore accantona la **stima prudenziale** e, all'avvicinarsi della data, un promemoria invita a **convertire la stima nella spesa reale**.

### Ledger di coppia
- **"Chi deve cosa"**: ogni spesa di coppia pagata da un conto personale crea un credito pari alla quota dell'altro, con storico e ripartizione del mese per chi ha pagato.
- **"Salda il conto"** registra il bonifico di pareggio (anche parziale) e, al pareggio completo, parte la **celebrazione animata**.
- **Wishlist e idee regalo** (nascoste al destinatario) convertibili in **obiettivo** o in **spesa**; **lista della spesa condivisa** in tempo reale.

### Report ed export CSV / XLSX / PDF
- KPI del mese, spese per macroarea in % delle uscite **e del reddito**, confronto mese su mese, fisse/variabili, tasso di risparmio, esercenti principali, andamento a 6 mesi.
- Export in **CSV** (separatore `;`, compatibile con Excel italiano), **Excel .xlsx** (fogli Movimenti, Mensile, Macroaree, Obiettivi, Conti) e **PDF** impaginato, con anteprima di stampa nativa.

### Aggiornamenti automatici da GitHub
- Card **Impostazioni → App → Aggiornamenti App** con versione installata, data e ora dell'ultimo controllo, pulsante **"Controlla aggiornamenti"** e interruttore del controllo automatico.
- Bottom sheet con numero di versione, **note di rilascio** (il Markdown della release GitHub) e pulsante **"Scarica aggiornamento su GitHub"**: APK diretto su Android se allegato, altrimenti pagina della release.
- **Controllo automatico ogni 24 ore**: task periodico `workmanager` su Android (anche ad app chiusa) e controllo all'avvio/ritorno in primo piano su entrambe le piattaforme; **notifica locale una sola volta per versione** e **banner discreto in Home**. Dettagli in [Rilascio nuove versioni e aggiornamenti](#rilascio-nuove-versioni-e-aggiornamenti).

### Sicurezza e promemoria
- **Sblocco biometrico** (Face ID / Touch ID / impronta) all'avvio e dopo 30 s in background.
- **Privacy Occhio**: un tocco sull'occhio sfoca tutti gli importi.
- **Promemoria intelligenti** in Home e come notifiche locali: stime da convertire, spese in arrivo, garanzie in scadenza, conti da saldare, obiettivi in ritardo, liquidità in tensione, stipendio in arrivo.

---

## Design system: temi, icone e animazioni

### 5 temi pastello
*Matcha Sage, Lavender Mist, Peach Blossom, Sky Serene, Buttercream Sand*, ognuno
in variante **Light** e **Soft Dark**. Il cambio di palette o di luminosità è
una **transizione cromatica continua**: `MaterialApp` anima il tema con
`AnimatedTheme` (550 ms, `easeInOutCubic`) e i colori semantici dell'app
(`FinColors`, una `ThemeExtension`) vengono interpolati con `lerp`.

### Icone vettoriali, zero emoji
- Un unico set, **[Phosphor Icons](https://phosphoricons.com)** negli stili *Regular* (UI di servizio), *Fill* (stati attivi), *Bold* (glifi piccoli) e *Duotone* (soggetti: macroaree, conti, obiettivi, azioni rapide, stati vuoti).
- Registro semantico unico in [`app_icons.dart`](lib/core/theme/app_icons.dart): nessuna icona Material e **nessuna emoji** nel codice dell'app, verificato da un test automatico (`\p{Extended_Pictographic}` su tutto `lib/`).
- **Icon badge squircle** (`RoundedSuperellipseBorder`, raggio 14/16) con sfondo pastello calibrato sul tema attivo e icona duotone ad alto contrasto.
- Avatar dei partner e icone degli obiettivi sono **chiavi stabili** (`flower`, `car`…): le emoji salvate dalle versioni precedenti vengono convertite al volo, senza migrazioni del database.
- Flutter 3.50 rende `IconData` una classe `final` con argomenti costanti, quindi il pacchetto `phosphor_flutter` non compila più: i font Phosphor (MIT) sono inclusi in `assets/fonts/phosphor` e i glifi usati sono costanti tipizzate in [`phosphor_glyphs.dart`](lib/core/theme/phosphor_glyphs.dart). Il tree shaking dei font resta attivo nelle build release.

### Micro-interazioni e animazioni (60/120 fps)
- **`BouncyTap`**: compressione elastica alla pressione con molla sotto-smorzata (`SpringSimulation`) e feedback aptico (`lightImpact` / `selectionClick`) su card, tastierino, filtri, avatar e pulsanti; gli interruttori vibrano a ogni cambio.
- **Transizioni di navigazione** con `CustomTransitionPage` di `go_router`: dissolvenza e scorrimento verticale morbido, la pagina sottostante si attenua e arretra appena; tra le tab, *fade through* con leggero scorrimento.
- **Ingressi scaglionati** (`flutter_animate`) per le card della Dashboard, i movimenti recenti e gli obiettivi.
- **Numeri vivi**: contatori animati (`TweenAnimationBuilder`) per saldi, Budget libero, Capacità PAC, dare/avere di coppia e percentuali degli obiettivi.
- **Grafici vivi**: barre segmentate che crescono e si ridistribuiscono in modo fluido, barre e anelli di avanzamento animati, grafici `fl_chart` (linee, barre, ciambelle) che si disegnano all'ingresso.
- **Celebrazioni** con `CustomPainter`, senza dipendenze esterne: esplosione radiale di particelle pastello con gravità e attrito, pioggia di coriandoli e aloni pulsanti, al completamento di un obiettivo e al pareggio dei conti.
- **Stati vuoti illustrati**: scena vettoriale disegnata a codice (nuvola organica, orbita tratteggiata, scintille che fluttuano) con call-to-action chiare ("Crea obiettivo", "Spesa veloce", "Scansiona").
- Le animazioni continue rispettano l'impostazione di sistema **Riduci movimento**.

---

## I motori di calcolo

Tutti i calcoli sono **funzioni pure in Dart**, senza dipendenze dalla UI, e sono
coperti da test. Gli importi sono sempre **interi in centesimi** per evitare
errori di arrotondamento in virgola mobile.

**Reverse budgeting** (`features/goals_pac/domain/budget_engine.dart`)

```text
  Entrate mensili                       (13ª/14ª opzionalmente spalmate su 12 mesi)
− Spese fisse e ricorrenti              (equivalente mensile, rate dei debiti incluse)
− Investimenti automatici               (trasferimenti ricorrenti verso PAC / conto deposito)
− Accantonamento obiettivi              (quota scelta o (target − accantonato) / mesi residui)
− Accantonamento spese programmate      (stima prudenziale / mesi alla scadenza)
= Budget libero spendibile del mese

Puoi spendere oggi  = (budget libero − spesa variabile del mese) / giorni rimanenti
Capacità PAC        = max(0, budget libero − spesa variabile attesa) × (1 − cuscinetto)
Liquidità reale     = saldo attuale − spese programmate imminenti
```

Ogni voce viene ripartita tra i partner con la stessa regola delle spese
condivise; la "spesa variabile attesa" è la media degli ultimi 3 mesi (o la
proiezione del mese in corso, se più alta).

- **Simulatore What-If** (`goal_math.dart`): ricalcola mesi necessari, data di arrivo, rispetto della scadenza e PAC residuo al variare della quota mensile.
- **Motore previsionale** (`calendar_forecast/domain/forecast_engine.dart`): eventi del calendario (stipendi versionati, ricorrenze con scadenze riportate a fine mese, spese programmate, obiettivi, garanzie), liquidità reale per ambito e proiezione giornaliera prudenziale/ottimistica con i range Min–Max.
- **Ledger** (`couple_sync/domain/ledger_engine.dart`): saldo progressivo dare/avere basato sulle quote congelate di ogni spesa condivisa e sui pareggi.
- **Registrazione automatica idempotente**: stipendi e ricorrenze maturati vengono registrati con **UUID v5 deterministici** (`id = uuid5(regola + data)`): se entrambi i telefoni registrano lo stesso addebito offline, Firestore converge su un unico documento.

---

## Architettura tecnica

Clean Architecture **feature-first**: ogni feature ha i propri livelli
`domain` (Dart puro), `data`, `application` (Riverpod) e `presentation`.

```mermaid
flowchart TB
    subgraph UI["Presentation · Flutter (material_ui) + go_router"]
        Screens["Schermate per feature<br/>dashboard · transactions · calendar_forecast · goals_pac<br/>couple_sync · ocr_scanner · analytics · settings · onboarding · app_update"]
        DS["Design system<br/>AppIcons (Phosphor) · IconBadge · BouncyTap<br/>EmptyState illustrati · celebrazioni"]
    end

    subgraph State["Application · Riverpod 3 + riverpod_generator"]
        Session["SessionController<br/>SettingsController"]
        FD["financeData<br/>(fotografia filtrata per privacy)"]
        EngineProviders["budget · forecast · ledger<br/>reminders · analytics · netWorth"]
        Updates["UpdateController"]
    end

    subgraph Domain["Domain · Dart puro (testato)"]
        Entities["Entità + enum<br/>(importi in centesimi, chiavi icona)"]
        Engines["BudgetEngine · ForecastEngine · LedgerEngine<br/>AnalyticsEngine · NetWorthEngine · ReminderEngine<br/>ReceiptParser · WhatIfSimulator · AppVersion"]
    end

    subgraph Data["Data · offline-first"]
        Repo["FinanceRepository"]
        Drift[("Drift / SQLite<br/>fonte di verità della UI")]
        Outbox[("Outbox")]
        Sync["SyncEngine<br/>push · listener in tempo reale · riconciliazione"]
        Checker["UpdateCheckerService<br/>+ task workmanager"]
    end

    subgraph Device["Servizi del dispositivo"]
        MLKit["ML Kit OCR"]
        Notif["Notifiche locali"]
        Bio["local_auth"]
        Export["CSV · XLSX · PDF"]
    end

    subgraph Cloud["Servizi esterni"]
        Auth["Firebase Authentication<br/>Email/Password"]
        FS[("Cloud Firestore<br/>regole di sicurezza · persistenza offline")]
        Storage[("Cloud Storage<br/>foto scontrini")]
        GH["GitHub Releases API"]
    end

    Screens --> Session & FD & EngineProviders & Updates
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
    Updates --> Checker
    Checker -- "releases/latest" --> GH
    Checker --> Notif
    Screens --> MLKit & Bio & Export
    EngineProviders --> Notif
```

**Punti chiave**

- **Offline-first**: la UI legge solo dal database locale tramite stream Drift; in cloud ogni scrittura finisce anche nell'**outbox** e il `SyncEngine` la pubblica su Firestore senza bloccare l'app. La **persistenza offline nativa** di Firestore tiene in coda le scritture senza rete (anche dopo un riavvio).
- **Tempo reale a costo contenuto**: listener Firestore su ogni collezione; movimenti, profili ed entrate si leggono in modo **incrementale** con un cursore su `updated_at`. Le collezioni piccole usano query complete **riconciliate** con il database locale.
- **Conflitti**: last-write-wins con `updated_at` impostato **dal server**; cancellazioni *soft* con `deleted_at`. Le righe con modifiche locali non ancora inviate non vengono sovrascritte.
- **Integrità**: le regole verificano chi scrive (`updated_by`), cosa può modificare e la forma dei dati (importi interi, quote di coppia che sommano al totale, enum, date).
- **Generazione del codice**: `riverpod_generator` per i provider e `drift_dev` per il database (le entità di dominio sono *custom row class*: il dominio non dipende da Drift).
- **Material decoupled**: il progetto usa `package:material_ui`, introdotto con Flutter 3.47+, al posto di `flutter/material.dart`.

---

## Struttura del repository

```text
fincouple/
├── lib/
│   ├── main.dart                     # bootstrap: locale it_IT, Firebase opzionale, notifiche, task giornaliero
│   ├── app.dart                      # MaterialApp.router, temi animati, blocco biometrico, manutenzione
│   ├── core/
│   │   ├── data/                     # Drift (tabelle, database) + FinanceRepository
│   │   ├── domain/                   # entità, enum, macroaree, chiavi icona, FinanceData (privacy)
│   │   ├── providers/                # sessione, impostazioni, flussi di dati
│   │   ├── router/                   # go_router + transizioni animate
│   │   ├── services/                 # Firebase (Auth, pairing, Storage), biometria, notifiche
│   │   ├── sync/                     # SyncEngine Firestore, codec, visibilità "Mio, Tuo, Nostro"
│   │   ├── theme/                    # 5 palette × light/dark, AppIcons, glifi Phosphor
│   │   ├── utils/                    # euro, date, haptics
│   │   └── widgets/                  # card, IconBadge, BouncyTap, importi animati, grafici, celebrazioni…
│   └── features/
│       ├── onboarding/               # benvenuto, modalità, wizard, cloud, pairing, dati demo
│       ├── dashboard/                # Home, promemoria intelligenti
│       ├── transactions/             # inserimento rapido, elenco, dettaglio
│       ├── ocr_scanner/              # ML Kit, parser scontrini, archivio e garanzie
│       ├── calendar_forecast/        # calendario, spese "da definire", previsioni
│       ├── goals_pac/                # reverse budgeting, obiettivi, What-If, patrimonio
│       ├── couple_sync/              # ledger, salda il conto, wishlist, lista spesa, invito
│       ├── analytics/                # report ed export CSV/XLSX/PDF
│       ├── app_update/               # GitHub Releases: servizio, task workmanager, card, banner
│       └── settings/                 # conti, stipendi, ricorrenze, tema, sicurezza, cloud, dati
├── assets/fonts/phosphor/            # font Phosphor Icons (MIT) Regular · Fill · Bold · Duotone
├── android/app/google-services.json  # config Firebase Android (NON versionato)
├── ios/Runner/GoogleService-Info.plist  # config Firebase iOS (NON versionato)
├── firestore.rules · storage.rules   # regole di sicurezza ("Mio, Tuo, Nostro")
├── firebase.json                     # regole + emulatori per i test (Firebase CLI)
├── firebase/rules.test.mjs           # 25 test delle regole sugli emulatori
├── test/                             # motori, privacy, sync, parser, icone, aggiornamenti, E2E
└── README.md
```

---

## Avvio rapido (modalità Demo)

**Prerequisiti**

| Strumento | Versione | Note |
|---|---|---|
| Flutter | 3.50 stable o successiva | `flutter doctor` deve essere verde per le piattaforme che usi |
| Xcode | 16+ (sviluppato con Xcode 27) | solo per iOS, su macOS |
| CocoaPods | recente | `brew install cocoapods`: serve ai plugin che non supportano ancora Swift Package Manager |
| Android SDK | platform 37 | il progetto compila con `compileSdk 37` |
| JDK | 21 | richiesto dal lint di Android Gradle Plugin 9.3 |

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
git clone https://github.com/Perruzz/FinCouple.git
cd FinCouple
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Al primo avvio scegli **"Esplora la demo"**: trovi Giulia e Marco con un anno di
movimenti, tre conti con privacy diverse, un conto cointestato, sette obiettivi
(uno raggiunto, uno privato), scontrini con garanzia in scadenza e un viaggio
estivo "da definire".

> **La Demo non richiede Firebase.** I file di configurazione Firebase non sono
> nel repository: su **Android** l'app compila comunque (solo Demo/Locale); su
> **iOS** il progetto Xcode li referenzia, quindi serve un
> `ios/Runner/GoogleService-Info.plist` (quello del tuo progetto, vedi sotto).

---

## Configurazione di Firebase

FinCouple usa un progetto Firebase personale (sviluppato su `fincouple-bdb66`).
Il pacchetto delle app registrate deve essere **`com.fincouple.app`** sia per
Android (`applicationId`) sia per iOS (`PRODUCT_BUNDLE_IDENTIFIER`).

1. **App e file di configurazione**: in *Firebase Console → Impostazioni progetto → Le tue app* registra l'app Android e l'app iOS con `com.fincouple.app`, poi copia `google-services.json` in `android/app/` e `GoogleService-Info.plist` in `ios/Runner/`. Entrambi sono esclusi da Git: ognuno usa i propri. Il plugin Gradle `com.google.gms.google-services` viene applicato solo se il file Android è presente.
2. **Authentication**: *Build → Authentication → Sign-in method* → abilita **Email/Password**. Ogni partner si registra dall'app con la propria email.
3. **Cloud Firestore**: *Build → Firestore Database → Crea database* in **modalità produzione** (località europea, es. `eur3` o `europe-west8` Milano). Nella scheda **Regole** incolla l'intero [`firestore.rules`](firestore.rules) e premi **Pubblica**. Non servono indici personalizzati.
4. **Cloud Storage** *(opzionale, foto degli scontrini)*: *Build → Storage → Inizia*; nelle **Regole** incolla [`storage.rules`](storage.rules) e **Pubblica**, autorizzando Storage a leggere Firestore quando richiesto.
   > Per i progetti nuovi Google richiede il piano **Blaze** per attivare Storage (con una quota gratuita ampiamente sufficiente). Senza Storage l'app funziona lo stesso: i dati degli scontrini si sincronizzano e la foto resta sul telefono che l'ha scattata.
5. **Pairing**: sul primo telefono *Sincronizza con il partner → Registrati → Crea lo spazio* (compaiono codice e QR); sul secondo *Registrati → Unisciti → Scansiona QR*. Su un telefono nuovo basta accedere: lo spazio di coppia viene ritrovato e riscaricato.

In alternativa alla console, con la [Firebase CLI](https://firebase.google.com/docs/cli):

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

## Installazione sui due telefoni

### Android (APK release)

```bash
flutter build apk --release
```

L'APK si trova in `build/app/outputs/flutter-apk/app-release.apk`. Per installarlo:

- **via USB**: attiva *Opzioni sviluppatore → Debug USB* e lancia `flutter install` (oppure `adb install -r build/app/outputs/flutter-apk/app-release.apk`);
- **via file**: invia l'APK al telefono (Drive, cavo, e-mail) o scaricalo dalla [pagina delle release](https://github.com/Perruzz/FinCouple/releases), aprilo e consenti *Installa app sconosciute* per l'app che lo apre.

Per APK più leggeri, uno per architettura: `flutter build apk --release --split-per-abi` (sui telefoni recenti usa `app-arm64-v8a-release.apk`).

**Firma.** Il build release è firmato con la chiave di debug del computer che lo
compila. Un aggiornamento si installa **sopra** la versione esistente (dati
conservati) solo se è firmato con la **stessa chiave**: compila le release
sempre dallo stesso Mac, oppure crea una keystore dedicata con
`keytool -genkey -v -keystore ~/fincouple.jks -keyalg RSA -keysize 2048 -validity 10000 -alias fincouple`,
descrivila in `android/key.properties` (escluso da Git) e configura un
`signingConfig` dedicato in `android/app/build.gradle.kts`.

### iPhone (Xcode e rinnovo della firma)

Il Bundle ID è `com.fincouple.app`, lo stesso registrato in Firebase. Se Xcode
lo segnala come già in uso dal tuo Apple ID gratuito, scegline uno univoco (es.
`com.<tuonome>.fincouple`), **registra in Firebase una nuova app iOS** con quel
Bundle ID e sostituisci `ios/Runner/GoogleService-Info.plist`.

**Opzione A · Xcode + Apple ID gratuito** (consigliata per iniziare)
1. Collega l'iPhone al Mac e attiva *Impostazioni → Privacy e sicurezza → Modalità sviluppatore*.
2. `open ios/Runner.xcworkspace` → target **Runner** → *Signing & Capabilities* → seleziona il tuo *Team* (Personal Team).
3. Dalla cartella del progetto: `flutter run --release` (oppure *Product → Run* in Xcode dopo `flutter build ios --release`).
4. Sul telefono: *Impostazioni → Generali → VPN e gestione dispositivi* → autorizza il tuo profilo sviluppatore.
5. **Rinnovo della firma**: con un Apple ID gratuito il certificato scade dopo **7 giorni**. Basta ricollegare il telefono e ripetere il punto 3: i dati restano.

**Opzione B · AltStore / SideStore** (rinnovo automatico dei 7 giorni)

```bash
flutter build ios --release --no-codesign
mkdir -p Payload && cp -r build/ios/iphoneos/Runner.app Payload/
zip -r FinCouple.ipa Payload && rm -rf Payload
```

Apri `FinCouple.ipa` con AltStore o SideStore sul telefono: firma l'app con il
tuo Apple ID e la rinnova in background ogni settimana.

**Opzione C · TestFlight interno** (Apple Developer Program, 99 €/anno):
`flutter build ipa --release`, poi carica `build/ios/ipa/*.ipa` con *Transporter*
e aggiungi il partner come tester interno: niente scadenze settimanali.

---

## Rilascio nuove versioni e aggiornamenti

Le versioni di FinCouple sono le **GitHub Releases** di questo repository.
Entrambi i telefoni confrontano il proprio numero di versione con l'ultima
release pubblicata e avvisano quando ce n'è una più recente.

### Come funziona sul telefono

```mermaid
sequenceDiagram
    autonumber
    participant Dev as Sviluppatore
    participant GH as GitHub Releases
    participant App as FinCouple (Android / iOS)
    participant User as Utente
    Dev->>GH: git tag v1.1.0 + gh release create
    Note over App: ogni 24 ore: task workmanager (Android)<br/>oppure avvio / ritorno in primo piano
    App->>GH: GET /repos/Perruzz/FinCouple/releases/latest
    GH-->>App: tag_name v1.1.0, note (body), asset .apk
    App->>App: confronto semver v1.1.0 > 1.0.0 (package_info_plus)
    App-->>User: notifica locale (una volta per versione) + banner in Home
    User->>App: tocca la notifica o "Scarica aggiornamento su GitHub"
    App->>GH: apre l'APK (Android) o la pagina della release
```

- **Versione installata**: letta con `package_info_plus` dal campo `version` di `pubspec.yaml` (es. `1.0.0+1` → `v1.0.0`).
- **Confronto semantico** (`pub_semver`): `v1.1.0` > `1.0.0`, `v1.10.0` > `v1.9.0`; il numero di build dopo `+` è ignorato; bozze e pre-release non vengono proposte (l'endpoint `releases/latest` le esclude).
- **Silenzioso** se il telefono è offline, se GitHub limita le richieste (60/ora senza token) o se non esistono release.
- In locale (`SharedPreferences`) restano l'orario dell'**ultimo controllo**, l'**ultimo tag notificato** (`update.last_notified_tag`, così ogni versione si notifica una sola volta) e la release disponibile, mostrata anche offline.
- **Android**: task periodico giornaliero con `workmanager` (solo con rete, anche ad app chiusa; Android può posticiparlo per risparmiare batteria) più il controllo all'avvio. **iOS**: controllo all'avvio e al ritorno in primo piano, se sono passate almeno 24 ore.
- Il controllo automatico si disattiva in *Impostazioni → App → Aggiornamenti App*; il pulsante **Controlla aggiornamenti** interroga GitHub subito.

### Pubblicare una nuova versione

1. **Aggiorna la versione** in `pubspec.yaml`, incrementando anche il numero di build (Android rifiuta gli aggiornamenti con build inferiore):
   ```yaml
   version: 1.1.0+2
   ```
2. **Verifica** che tutto sia in ordine:
   ```bash
   flutter analyze
   flutter test
   ```
3. **Commit e tag** semantico con prefisso `v`, uguale alla versione del `pubspec.yaml`:
   ```bash
   git commit -am "FinCouple v1.1.0"
   git tag -a v1.1.0 -m "FinCouple v1.1.0"
   git push origin main --follow-tags
   ```
4. *(Opzionale, consigliato per Android)* **compila l'APK** da allegare: il primo asset che termina con `.apk` diventa il download diretto sui telefoni Android.
   ```bash
   flutter build apk --release
   cp build/app/outputs/flutter-apk/app-release.apk FinCouple-v1.1.0.apk
   ```
5. **Pubblica la release** con la [GitHub CLI](https://cli.github.com): il testo delle note (Markdown con titoli, elenchi e grassetto) è il changelog mostrato nell'app.
   ```bash
   gh release create v1.1.0 FinCouple-v1.1.0.apk \
     --verify-tag \
     --title "FinCouple v1.1.0" \
     --notes "## Novità
   - Nuova funzionalità…
   - Correzioni…"
   ```
   Senza APK basta omettere il file: la notifica porterà alla pagina della release.

Entro 24 ore (o subito, aprendo l'app o premendo **Controlla aggiornamenti**)
entrambi i telefoni ricevono la notifica *"Nuova versione di FinCouple
disponibile"*. Su **Android** si scarica l'APK e lo si installa sopra la
versione attuale (stessa firma, dati conservati); su **iPhone** si aggiorna da
Xcode/AltStore partendo dal tag: `git pull && git checkout v1.1.0 && flutter run --release`.

> **Nota sulla privacy della configurazione.** L'APK contiene i valori di
> `google-services.json` del tuo progetto Firebase. Non sono segreti (l'accesso
> ai dati è protetto da Authentication e dalle regole di sicurezza), ma se
> preferisci non renderli scaricabili da una release pubblica non allegare
> l'APK: installalo via USB o Drive.

---

## Qualità del codice e test

```bash
flutter analyze        # 0 problemi con flutter_lints + regole aggiuntive (strict-casts, strict-raw-types…)
flutter test           # 82 test: motori, privacy, sync Firestore, parser, icone, aggiornamenti, 3 flussi E2E
```

L'app è compilata ed eseguita su **emulatore Android 16 (API 36)** e
**simulatore iPhone 18 Pro (iOS 27.2)**.

| Suite | Cosa verifica |
|---|---|
| `test/core/money_and_dates_test.dart` | formattazione e parsing degli euro, date con fine mese e ora legale, ripartizioni, mapping enum ⇄ snake_case, round-trip JSON |
| `test/core/privacy_and_balances_test.dart` | matrice privacy, saldo pubblicato per i conti *Solo saldo*, idee regalo e obiettivi privati, saldi e salvadanai, stipendi versionati |
| `test/core/firestore_sync_test.dart` | visibilità "Mio, Tuo, Nostro" delle copie condivise, codec Firestore e **due telefoni** su un Firestore simulato (`fake_cloud_firestore`) |
| `test/core/icons_and_emoji_test.dart` | **nessuna emoji** in `lib/`, conversione delle emoji storiche in chiavi icona, glifi duotone completi |
| `firebase/rules.test.mjs` | **25 test delle regole** sugli emulatori: pairing, conti *Privato / Solo saldo / Trasparente*, movimenti, copie condivise, lapidi, vincoli sugli importi, scontrini, foto su Storage |
| `test/features/engines_test.dart` | reverse budgeting voce per voce, capacità PAC, ledger e pareggi, ricorrenze, liquidità reale, proiezioni, What-If |
| `test/features/app_update_test.dart` | **comparatore semantico delle versioni**, parsing delle release GitHub, servizio con API simulata (offline, 404, rate limit, 24 ore), notifica una sola volta per tag, card *Aggiornamenti App* |
| `test/features/receipt_parser_test.dart` | scontrini reali italiani: supermercato, ristorante, elettronica, carburante |
| `test/features/demo_seed_test.dart` | coerenza dei 12 mesi demo e privacy tra i due punti di vista |
| `test/integration/app_smoke_test.dart` | 3 flussi E2E: demo con **23 schermate** senza eccezioni né overflow e banner di aggiornamento, onboarding, inserimento rapido dal tastierino |

---

## Scelte progettuali e limiti noti

- **Centesimi interi ovunque**: nessun `double` per il denaro; le quote condivise assegnano il centesimo di resto in modo deterministico.
- **Storico immutabile**: stipendi versionati, conti archiviati, quote congelate e ricorrenze che modificano solo le scadenze future.
- **Salvadanai come buste virtuali**: un versamento su un obiettivo riduce la liquidità disponibile del conto e aumenta il salvadanaio, coerentemente con la formula del patrimonio netto.
- **Animazioni senza asset**: `flutter_animate`, animazioni implicite ed esplicite e `CustomPainter`, niente Lottie né immagini da scaricare.
- **Compatibilità dei dati**: il campo storico `emoji` di partner e obiettivi resta su database e Firestore ma contiene una chiave icona; le emoji delle versioni precedenti vengono convertite al volo.
- **Fuso orario** delle notifiche fissato su `Europe/Rome`, coerente con un'app pensata per una coppia in Italia.
- **Niente Cloud Functions**: tutto funziona con il piano gratuito di Firestore; il saldo dei conti *Solo saldo* è pubblicato dal telefono del proprietario, quindi il partner lo vede aggiornato quando quel telefono si sincronizza.
- **Aggiornamenti su iOS**: senza App Store l'installazione resta manuale (Xcode, AltStore o TestFlight); l'app avvisa e porta alla release.
- **Avvisi di build noti** (non bloccanti oggi): il plugin `printing` non supporta ancora Swift Package Manager e passa da CocoaPods; `flutter_image_compress_common` e `workmanager_android` applicano ancora il Kotlin Gradle Plugin, che le future versioni di Flutter rifiuteranno: conviene aggiornarli appena gli autori pubblicano versioni compatibili.
- **Limiti noti**: il passaggio da modalità Locale a Cloud crea un nuovo spazio (i dati locali non vengono migrati); in cloud ognuno può modificare solo i propri conti, entrate e obiettivi personali; per i conti *Solo saldo* del partner lo storico del patrimonio è stimato con il saldo attuale; il caricamento delle foto richiede Cloud Storage (piano Blaze).

---

## Crediti e licenza

- Codice dell'app: licenza **MIT**, vedi [`LICENSE`](LICENSE).
- Icone: [Phosphor Icons](https://phosphoricons.com) di Helena Zhang e Tobias Fried, licenza MIT ([`assets/fonts/phosphor/LICENSE`](assets/fonts/phosphor/LICENSE)).
- Costruita con Flutter, Riverpod, Drift, go_router, Firebase, Google ML Kit, fl_chart, table_calendar, flutter_animate, workmanager e gli altri pacchetti elencati in [`pubspec.yaml`](pubspec.yaml).

<div align="center">

**FinCouple** · i dati restano vostri: sul telefono, oppure nel vostro progetto Firebase.

</div>
