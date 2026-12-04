<div align="center">

# FinCouple

### Le finanze di coppia, senza fogli Excel: trasparenza dove serve, privacy dove conta.

App **Flutter** per **Android e iOS** che riunisce conti personali e di coppia
("Mio, Tuo, Nostro"), reverse budgeting, capacità PAC, Conto Titoli live,
importazione estratti conto CSV/Excel, widget nativi Home Screen, report PDF
mensile locale e sincronizzazione in tempo reale con **Firebase Spark** (100% gratuito).

[![Flutter](https://img.shields.io/badge/Flutter-3.50%2B-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Spark%20(Auth%20%C2%B7%20Firestore)-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com)
[![Piattaforme](https://img.shields.io/badge/piattaforme-Android%20%26%20iOS-6E7F80)](#installazione-sui-due-telefoni)
[![Lingue](https://img.shields.io/badge/lingue-Italiano%20%C2%B7%20English-B48EAD)](#lingua-italiano-e-inglese)
[![Licenza](https://img.shields.io/badge/licenza-MIT-3F8F5E)](LICENSE)
[![Release](https://img.shields.io/github/v/release/Perruzz/FinCouple?label=release&color=8FB8A8)](https://github.com/Perruzz/FinCouple/releases/latest)
[![Test](https://img.shields.io/badge/test-243%20Flutter%20%2B%2035%20regole-success)](#qualità-del-codice-e-test)

[Visione](#visione-e-problema-risolto) ·
[Screenshot](#screenshot) ·
[Privacy](#architettura-privacy-mio-tuo-nostro) ·
[Funzionalità](#panoramica-funzionale) ·
[Installazione](#installazione-sui-due-telefoni) ·
[Aggiornamenti](#rilascio-nuove-versioni-e-aggiornamenti)

</div>

---

## Indice

1. [Visione e problema risolto](#visione-e-problema-risolto)
2. [In breve](#in-breve)
3. [Screenshot](#screenshot)
4. [Architettura privacy "Mio, Tuo, Nostro"](#architettura-privacy-mio-tuo-nostro)
5. [Panoramica funzionale](#panoramica-funzionale)
6. [Design system: temi, icone e animazioni](#design-system-temi-icone-e-animazioni)
7. [I motori di calcolo](#i-motori-di-calcolo)
8. [Architettura tecnica](#architettura-tecnica)
9. [Struttura del repository](#struttura-del-repository)
10. [Avvio rapido (modalità Demo)](#avvio-rapido-modalità-demo)
11. [Configurazione di Firebase](#configurazione-di-firebase)
12. [Installazione sui due telefoni](#installazione-sui-due-telefoni)
13. [Rilascio nuove versioni e aggiornamenti](#rilascio-nuove-versioni-e-aggiornamenti)
14. [Qualità del codice e test](#qualità-del-codice-e-test)
15. [Scelte progettuali e limiti noti](#scelte-progettuali-e-limiti-noti)
16. [Crediti e licenza](#crediti-e-licenza)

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
messaggi, report e dati demo sono disponibili in **italiano** (lingua
predefinita) e in **inglese**; gli importi sono sempre in euro, con i formati
della lingua scelta: `€ 1.250,50` in italiano, `€1,250.50` in inglese.

---

## In breve

| | |
|---|---|
| **Tre modalità** | *Demo* (12 mesi di dati di esempio), *Locale* (un telefono, offline), *Cloud* (due telefoni sincronizzati) |
| **100% Firebase Spark** | Solo **Authentication + Cloud Firestore** sul piano gratuito: zero piano Blaze, zero Cloud Functions, zero Firebase Storage |
| **Privacy granulare** | Matrice "Mio, Tuo, Nostro" applicata da `firestore.rules` e dal dominio dell'app |
| **Importazione estratti conto** | Importazione guidata di file bancari **CSV ed Excel (`.xlsx`)** con auto-riconoscimento colonne/date/importi, categorie smart e **rilevamento duplicati** |
| **Widget nativi Home Screen** | **iOS WidgetKit** (compatibile Personal Team gratuito) e **Android AppWidget** con Budget libero, bilancio di coppia, tutela privacy e tap diretto su *Spesa veloce* |
| **Report PDF mensile** | Riepilogo mensile di coppia **100% locale** con KPI + delta MoM, macroaree, stato soglie, *Chi deve cosa*, Patrimonio Netto e Conto Titoli |
| **Reverse budgeting** | Budget libero del mese e del giorno, capacità PAC, simulatore What-If (applicabile in un tocco all'obiettivo) |
| **Soglie e Smart Insights** | Tetti mensili per macroarea (di coppia o personali, anche privati), avvisi all'80% e 100%, delta mese su mese e picchi di spesa |
| **Conto Titoli** | ETF, azioni, obbligazioni e crypto con quote frazionarie, PMC, allocazione per asset/valuta, toggle *Oggi / Totale* e **quotazioni live** (Yahoo Finance, BCE, CoinGecko) |
| **Giorno di stipendio** | Card e notifica per **confermare in un tocco** il netto reale accreditato (anche anticipato per weekend e festivi): budget e PAC si ricalcolano subito |
| **Offline-first** | Drift/SQLite (schema v4) è la fonte di verità della UI, outbox + `SyncEngine` verso Firestore |
| **Design premium** | 5 palette pastello, tema *Sistema / Chiaro / Scuro* con transizione animata, contrasto WCAG AA verificato su tutte le 10 varianti (badge e gradienti inclusi), icone vettoriali Phosphor, micro-interazioni aptiche |
| **Due lingue** | Italiano e inglese (oppure *Sistema*, con ripiego sull'italiano): schermate, notifiche, report PDF/CSV/XLSX e dati demo |
| **Sicurezza** | Blocco biometrico al ritorno dal background (ritardo configurabile), protezione nativa nell'app switcher (Android `FLAG_SECURE`, sfocatura iOS con badge lucchetto), Privacy Occhio e mascheramento dedicato nei widget |
| **Auto-updater** | Controllo giornaliero delle GitHub Releases, notifica locale e banner in Home |
| **Qualità** | 0 problemi con `flutter analyze`, 243 test Flutter (4 flussi E2E + test su import CSV/XLSX, PDF, widget bridge, lingua, tema e schermi a 320 pt) + 35 test delle regole sugli emulatori |

---

## Screenshot

Schermate reali dell'app in **modalità Demo** (Giulia e Marco, dati di esempio),
catturate sul simulatore iPhone (iOS 27.2) con palette e luminosità diverse.
Le immagini sono in [`docs/screenshots/`](docs/screenshots).

**Dashboard e movimenti**

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/01-dashboard.png" width="250" alt="Dashboard"><br>
      <sub><b>Dashboard</b><br>Conferma stipendio in un tocco, promemoria intelligenti e Budget libero · <i>Matcha Sage, chiaro</i></sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/02-dashboard-soft-dark.png" width="250" alt="Dashboard in Soft Dark"><br>
      <sub><b>Dashboard in Soft Dark</b><br>Stessi dati, variante scura riposante · <i>Lavender Mist, scuro</i></sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/03-movimenti.png" width="250" alt="Movimenti"><br>
      <sub><b>Movimenti</b><br>Ricerca istantanea, filtri combinabili, totali del periodo e giroconti</sub>
    </td>
  </tr>
</table>

**Conto Titoli, Importazione CSV/Excel e Report PDF Mensile**

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/21-conto-titoli.png" width="250" alt="Conto Titoli live"><br>
      <sub><b>Conto Titoli live</b><br>Quotazioni in tempo reale, plus/minus, allocazione per asset ed esposizione valutaria</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/22-import-estratto.png" width="250" alt="Importazione estratti conto"><br>
      <sub><b>Importazione CSV / Excel</b><br>Anteprima righe, categorie smart e rilevamento automatico dei duplicati (<i>Già presente</i>)</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/23-report-pdf.png" width="250" alt="Report PDF mensile di coppia"><br>
      <sub><b>Report PDF mensile</b><br>Riepilogo di coppia 100% locale con anteprima AirPrint/Android e condivisione in un tocco</sub>
    </td>
  </tr>
</table>

**Obiettivi e Reverse Budgeting**

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/04-reverse-budgeting.png" width="250" alt="Reverse Budgeting"><br>
      <sub><b>Reverse Budgeting</b><br>Prima gli obiettivi, poi quello che resta da spendere</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/05-obiettivi.png" width="250" alt="Obiettivi"><br>
      <sub><b>Obiettivi</b><br>Salvadanai di coppia e personali con stato <i>In linea / In ritardo</i></sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/06-what-if.png" width="250" alt="Simulatore What-If"><br>
      <sub><b>Simulatore What-If</b><br>Mesi di anticipo e PAC residuo al variare della quota · <i>Peach Blossom, chiaro</i></sub>
    </td>
  </tr>
</table>

**Calendario e spese future**

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/07-calendario.png" width="250" alt="Calendario"><br>
      <sub><b>Calendario</b><br>Stipendi, addebiti ricorrenti, spese programmate, scadenze e garanzie</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/08-prossime-spese.png" width="250" alt="Prossime spese"><br>
      <sub><b>Prossime spese</b><br>Anche a importo incerto: range Min–Max «Da definire»</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/09-previsione-liquidita.png" width="250" alt="Previsione a 60 giorni"><br>
      <sub><b>Previsione a 60 giorni</b><br>Stima prudenziale e scenario ottimistico · <i>Peach Blossom, scuro</i></sub>
    </td>
  </tr>
</table>

**Coppia e privacy**

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/10-chi-deve-cosa.png" width="250" alt="Chi deve cosa"><br>
      <sub><b>Chi deve cosa</b><br>Ledger dare/avere, «Salda il conto» e piano ricarica conto cointestato</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/11-coppia-soft-dark.png" width="250" alt="Coppia in Soft Dark"><br>
      <sub><b>Coppia in Soft Dark</b><br><i>Peach Blossom, scuro</i></sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/12-conti-privacy.png" width="250" alt="Conti e privacy"><br>
      <sub><b>Conti e privacy</b><br>Livelli <i>Privato / Solo saldo / Trasparente</i> e conti cointestati</sub>
    </td>
  </tr>
</table>

**Analisi, soglie mensili e sicurezza**

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/13-analisi.png" width="250" alt="Analisi e Smart Insights"><br>
      <sub><b>Analisi e Smart Insights</b><br>KPI con delta mese su mese, avvisi intelligenti e soglie mensili</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/14-analisi-categorie.png" width="250" alt="Soglie mensili e macroaree"><br>
      <sub><b>Soglie e macroaree</b><br>Barre di avanzamento per categoria, fisse/variabili e ciambella interattiva</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/24-sicurezza-widget.png" width="250" alt="Sicurezza, privacy e widget"><br>
      <sub><b>Sicurezza e widget</b><br>Biometria, Privacy Occhio, mascheramento widget Home Screen e protezione app switcher</sub>
    </td>
  </tr>
</table>

**Temi e lingua**

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/16-tema-chiaro.png" width="250" alt="Tema e colori"><br>
      <sub><b>Tema e colori</b><br>5 palette pastello e luminosità <i>Sistema / Chiaro / Scuro</i></sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/17-tema-scuro.png" width="250" alt="Anteprima dal vivo"><br>
      <sub><b>Anteprima dal vivo</b><br>Il cambio di tema è una transizione animata · <i>Lavender Mist, scuro</i></sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/18-lingua.png" width="250" alt="Lingua"><br>
      <sub><b>Lingua</b><br><i>Sistema / Italiano / English</i> con anteprima dei formati</sub>
    </td>
  </tr>
</table>

**La stessa app in inglese**

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/19-home-english.png" width="250" alt="Home in inglese"><br>
      <sub><b>Home in inglese</b><br>Testi, date e importi nel formato inglese (<code>€22.78</code>)</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/20-coppia-english.png" width="250" alt="Ledger in inglese"><br>
      <sub><b>Ledger in inglese</b><br>«Marco owes Giulia»: anche i dati demo sono tradotti</sub>
    </td>
  </tr>
</table>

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
| **Posizioni del Conto Titoli** (strumenti, quote, PMC) | No | No *(solo il totale, titoli inclusi)* | Sì | Sì |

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
│   ├── transactions/{txId}              movimenti del conto → leggibili solo se il conto è
│   │                                    proprio, cointestato o "Trasparente"
│   └── holdings/{holdingId}             posizioni del Conto Titoli → stessa privacy dei movimenti
├── shared_transactions/{txId}           copie dei movimenti visibili a entrambi
│                                        (spese di coppia, pareggi, giroconti, obiettivi)
├── incomes · income_confirmations       stipendi e stipendi confermati (importo reale del mese)
├── goals · category_budgets             obiettivi e soglie mensili per macroarea (anche private)
├── recurring_rules · scheduled_expenses spese fisse/ricorrenti e spese future (personali o di coppia)
└── receipts · wishlist_items            metadati OCR/garanzie sincronizzati (foto scontrini locali)
```

- Il **saldo attuale** dei conti viene pubblicato dal telefono del **proprietario** (`balance_cache_cents`, stessa formula di `FinanceData`): il partner vede il totale di un conto *Solo saldo* senza ricevere i movimenti. Per i **Conti Titoli** il totale comprende il controvalore delle posizioni alle ultime quotazioni (le piccole oscillazioni di prezzo si ripubblicano al massimo ogni 30 minuti).
- Le **posizioni** di un Conto Titoli vivono sotto il conto (`accounts/{id}/holdings`) e seguono la sua privacy; acquisti e vendite sono rettifiche della liquidità collegate alla posizione (`holding_id`, `quantity`), quindi non sono né entrate né uscite.
- Le spese visibili a entrambi (ledger "Chi deve cosa") sono copiate in `shared_transactions`; se un movimento smette di esserlo, la copia viene **revocata** e il telefono del partner la elimina.
- Se un movimento cambia conto, nel vecchio percorso resta una **lapide** senza dati: nessuna informazione resta leggibile dove non deve.
- Gli **obiettivi personali privati**, le **soglie mensili personali private** (`category_budgets`) e le **idee regalo** destinate al partner non gli arrivano proprio; i metadati degli scontrini (esercente, totale, garanzia) si sincronizzano su Firestore mentre le foto restano locali sul dispositivo che le ha scattate (100% compatibile con il piano **Firebase Spark gratuito**). Spostando una ricorrenza o spesa programmata tra conto personale e conto cointestato/condiviso, le regole consentono al titolare la transizione di `owner_id` tra personale e coppia impedendo modifiche su voci altrui.
- Gli **stipendi** sono condivisi, perché servono alla ripartizione proporzionale; lo stesso vale per gli **stipendi confermati** (`income_confirmations`), che solo il titolare può scrivere.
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
- **Simulatore What-If**: "se aumento il risparmio per l'auto di 150 €/mese, di quanti mesi anticipo l'acquisto e quanto mi resta per il PAC?", con pulsante diretto per **applicare la quota simulata all'obiettivo**.
- **Patrimonio netto** con storico a 12 mesi: liquidità + salvadanai + PAC/investimenti − debiti.

### Home per priorità d'azione
- La dashboard segue un ordine preciso: **1. Da fare** (stipendio da confermare, scadenze e promemoria) → **2. Budget libero e Liquidità reale** → **3. Conti e coppia** (carosello dei conti con saldo, variazione dei titoli e **badge privacy**; "Chiusura del mese") → **4. Ultimi movimenti**. Le scorciatoie stanno in una sola riga scorrevole.
- **Chiusura del mese**: entrate reali contro spese, risparmio e **tasso di risparmio effettivo**, dove sono andati i soldi e **riepilogo interattivo** con le categorie principali, l'export rapido e, se c'è un credito tra i partner, il pulsante **"Salda il conto"**. A metà mese, finché gli stipendi attesi non sono arrivati, mostra quanto è ancora in arrivo invece di segnalare un falso sforamento.
- **Pull-to-refresh** coerente su Home, Movimenti, dettaglio conto, Patrimonio e Coppia: forza la sincronizzazione Firebase e l'aggiornamento delle quotazioni.
- **Badge privacy sempre chiari** su ogni conto: *Visibile solo a te*, *Marco vede solo il saldo*, *Visibile anche a Marco*, *Conto di coppia* (e, dal lato del partner, *Vedi solo il saldo* / *Condiviso con te*).

### Conto Titoli con quotazioni in tempo reale
- Nel dettaglio di un conto *Investimenti* si aggiungono **ETF, azioni, obbligazioni (anche BTP con quantità nominale e prezzo in %), fondi e crypto/ETC**: ricerca per nome, ticker o ISIN con l'autocomplete di **Yahoo Finance** (es. `VWCE.DE`, `SWDA.MI`, `AAPL`, `BTC-EUR`) oppure inserimento manuale con prezzo a mano.
- **Quote frazionarie** (es. `12,4508`), **prezzo medio di carico** facoltativo, **plus/minusvalenza latente** per strumento e per portafoglio, **variazione di oggi** in euro e in percentuale, **peso percentuale** di ogni posizione e selettore rapido **Oggi / Totale**.
- **Allocazione e valute**: barra segmentata con la ripartizione per classe di strumento e liquidità non investita, più i badge di **esposizione valutaria** (es. EUR / USD).
- **Acquista / Vendi / Modifica**: un acquisto aggiorna quote e PMC (commissioni incluse) e può arrivare con un **giroconto** dal conto corrente; una vendita incassa il netto e mostra la plusvalenza realizzata; eliminare un'operazione dai movimenti (con *Annulla*) riporta la posizione com'era.
- **Quotazioni live** con `MarketPriceService`: prezzo, chiusura precedente, variazione e **stato della borsa** (*Mercato aperto* con indicatore pulsante, *Pre-mercato*, *After-hours*, *Mercato chiuso*) dall'API chart di Yahoo; **conversione automatica in euro** dei titoli in dollari, sterline (anche quotazioni in pence) e altre valute; fallback **BCE** per i cambi e **CoinGecko** per le crypto; cache locale per l'uso offline e pausa automatica se una fonte risponde "troppe richieste".
- Aggiornamento all'apertura dell'app e del conto, **polling leggero** (ogni minuto a mercato aperto) e pull-to-refresh. Il valore del conto è `Σ(quote × prezzo in €) + liquidità non investita` ed entra subito in **patrimonio netto** e totali della Home, nel rispetto di *Privato / Solo saldo / Trasparente*.

### Conferma dello stipendio reale
- Nel giorno di paga (es. il 27) l'app invia una **notifica locale** e mostra in cima alla Home la card **"Giorno di stipendio!"** del partner interessato; se il 27 cade nel weekend o in un festivo nazionale (Pasquetta compresa) l'accredito è **anticipato** al giorno lavorativo precedente.
- **Conferma in un tocco** del netto atteso, oppure **Modifica** per straordinari, bonus, rimborsi, 13ª/14ª o trattenute, con la scelta del conto di accredito; *Non è arrivato* e *Più tardi* gestiscono i casi particolari. La card resta finché lo stipendio non viene confermato (con un promemoria al giorno).
- Alla conferma l'accredito del mese riporta l'importo reale (senza doppioni con la registrazione automatica), il saldo del conto si aggiorna e **Budget libero** e **Capacità PAC** del mese usano subito la cifra vera; lo stipendio risulta *Confermato* in Home, calendario e *Impostazioni → Stipendi*. La ripartizione proporzionale resta sugli stipendi attesi: un bonus non sposta la divisione delle spese.

### Movimenti e scanner OCR degli scontrini
- **Inserimento rapido in meno di 5 secondi**: tastierino dedicato con feedback aptico, ultima macroarea e ultimo conto ricordati, macroarea suggerita dal nome dell'esercente, **esercenti recenti** in un tocco.
- **Spesa personale o di coppia chiara al primo sguardo**: due schede (*Solo tua* / *Divisa con il partner, entra nel "Chi deve cosa"*); scegliendo "di coppia" si seleziona da solo il **conto cointestato** (o l'ultimo usato per le spese condivise).
- **Giroconti** ("Trasferimento interno") tra conti, ad esempio la quota mensile verso il cointestato o il versamento sul Conto Titoli: non falsano le statistiche di entrate e uscite.
- **Ricerca istantanea** sempre visibile (esercente, note, conto, strumento, anche per importo) e **filtri combinabili** per persona, tipo (*Personale / Di coppia / Giroconti / Entrate / Titoli*), macroarea, conto e periodo.
- **Swipe actions e duplicazione rapida**: a destra *Modifica*, a sinistra *Elimina* con *Annulla* nello snackbar; dal dettaglio movimento si può **duplicare** una spesa in un tocco. In *Impostazioni → Spese fisse e ricorrenti* una card riepiloga il **totale mensile e annuale** suddiviso tra spese fisse, abbonamenti e PAC automatici.
- Spese **individuali o di coppia** con ripartizione **50/50, proporzionale agli stipendi (es. 46/54), percentuale, importi esatti o 100% a carico di uno**.
- **9 macroaree** con sottocategorie: Casa & Utenze, Alimentari & Supermercato, Ristoranti & Svago, Trasporti & Auto, Viaggi & Vacanze, Salute & Benessere, Abbonamenti & Servizi, Shopping & Personale, Risparmio & Investimenti (PAC).
- **Scanner OCR on-device** (Google ML Kit): foto o galleria → ritaglio → compressione → estrazione di **totale, data, esercente** e **macroarea suggerita** con regex robuste a confini di parola, *IVA inclusa*, date IT/EN (`15.11.26`, `2 dic 2026`, `Dec 4, 2026`) e filtri anti-barcode.
- **Promemoria di fine garanzia** (12/24/36 mesi) e **archivio scontrini** ricercabile per esercente, prodotto, macroarea o data.

### Calendario e spese a importo incerto
- Calendario mensile/settimanale con stipendi, addebiti ricorrenti, spese programmate, scadenze degli obiettivi e garanzie; **timeline a 90 giorni** e **proiezione di liquidità a 60 giorni** (scenario prudenziale e ottimistico).
- **Liquidità reale** in Home per me, il partner e il conto cointestato: `saldo attuale − spese programmate imminenti`, con barra cromatica (*Tranquillo / Attenzione / Allerta*) e orizzonte configurabile (7–90 giorni).
- **Spese a importo incerto**: "Viaggio estivo ad agosto, non ancora prenotato" con **range Min–Max** (es. 1.200–1.600 €). Il motore accantona la **stima prudenziale** e, all'avvicinarsi della data, un promemoria invita a **convertire la stima nella spesa reale**.

### Ledger di coppia
- **"Chi deve cosa"**: ogni spesa di coppia pagata da un conto personale crea un credito pari alla quota dell'altro, con storico e ripartizione del mese per chi ha pagato.
- **"Salda il conto"** registra il bonifico di pareggio (anche parziale) e, al pareggio completo, parte la **celebrazione animata**.
- **Alimentazione mensile del conto cointestato**: stima automatica del fabbisogno del mese (ricorrenze sul cointestato + quota mensile delle programmate + media a 3 mesi delle variabili, inclusi i mesi a zero spese), confrontata con i bonifici già versati da ciascun partner, con pulsante **Versa la tua quota** che apre il giroconto precompilato.
- **Wishlist e idee regalo** (nascoste al destinatario) convertibili in **obiettivo** o in **spesa**; **lista della spesa condivisa** in tempo reale con *Annulla* su rimozione e svuotamento.

### Importazione guidata estratti conto (CSV / Excel `.xlsx`)
- Accessibile dalla barra azioni rapide in Home, dal dettaglio di ogni conto (*Importa CSV/Excel*) o da *Impostazioni → Dati*: permette di importare direttamente gli estratti scaricati dall'home banking dentro un conto specifico rispettandone il badge privacy.
- **Riconoscimento automatico**: rileva separatori (`;`, `,`, `\t`), codifiche UTF-8/BOM/Latin-1, righe preliminari delle banche italiane (Intesa, UniCredit, Fineco, Poste…), colonne singole con segno oppure doppia colonna *Dare/Avere*, date IT/ISO/US/testo/Excel, importi con virgola o punto (incluso formato contabile `(120,50)`) e filtra gli stati `PENDING`/`REVERTED` (es. Revolut/N26). In caso di file atipici è sempre disponibile il pannello **Regola colonne** e l'incolla rapido CSV.
- **Categorizzazione smart e rilevamento duplicati**: impara dallo storico del conto, riusa `ReceiptParser` e un dizionario bancario IT/EU per suggerire la macroarea, e confronta data/importo/titolo contro i movimenti già salvati segnalando i duplicati (*Già presente*, *Possibile duplicato*, *Duplicato nel file*) che vengono deselezionati di default. Ogni riga si può confermare, escludere o modificare (titolo, macroarea, spesa di coppia) prima del salvataggio atomico in Drift.

### Widget nativi per la Home Screen (iOS WidgetKit + Android AppWidget)
- **A colpo d'occhio senza aprire l'app**: mostrano **Budget libero del mese e di oggi** (*Safe-to-Spend*), barra di avanzamento e stato del **bilancio di coppia** (*Chi deve cosa* / *In pari*), adattandosi alla palette pastello attiva (Chiaro e Soft Dark) e alla lingua dell'app.
- **Azione rapida `fincouple://quick-add`**: toccando il pulsante **+ Spesa** del widget si apre subito l'inserimento rapido della spesa (differito dopo lo sblocco biometrico se il blocco app è attivo).
- **Privacy garantita**: se è attivo *Privacy Occhio* oppure l'interruttore dedicato **Impostazioni → Sicurezza e privacy → Nascondi importi nei widget**, il widget sostituisce tutte le cifre con `••••`.
- **Zero costi Apple**: su iOS l'estensione `FinCoupleWidget` (`.systemSmall` e `.systemMedium`) condivide lo snapshot cifrato con l'app principale tramite **Keychain Access Group** (`WidgetSharedStore.swift`), funzionando anche con un **Personal Team Apple gratuito** senza App Groups a pagamento.

### Report PDF mensile di coppia ed export CSV / XLSX
- **Report PDF mensile di coppia (100% locale)**: accessibile in un tocco dal foglio di export in *Analisi* e da *Chiusura del mese* in Home, genera sul telefono (zero server esterni) un report impaginato in stile editoriale con **KPI e delta MoM**, suddivisione per macroarea, **stato delle soglie mensili** (*In linea / Vicina / Superata*), **pareggio tra partner** (*Chi deve cosa*) con piano di ricarica del conto cointestato, fotografia di **Patrimonio Netto e Conto Titoli**, obiettivi e movimenti, pronto per anteprima AirPrint/Android o condivisione nativa.
- **KPI del mese con delta mese su mese**, **Smart Insights** automatici (soglie vicine o superate, picchi o risparmi rispetto alla media a 3 mesi, variazioni del tasso di risparmio) e **soglie mensili per macroarea** (di coppia o personali, anche private).
- **Ciambella interattiva** delle macroaree (tocco per evidenziare la fetta, accesso diretto ai movimenti filtrati del mese), spese in % delle uscite **e del reddito**, fisse/variabili, esercenti principali e andamento a 6 mesi.
- Export anche in **CSV** (in italiano separatore `;` e virgola decimale, compatibile con Excel italiano; in inglese `,` e punto decimale) ed **Excel .xlsx** (fogli Movimenti, Mensile, Macroaree, Obiettivi, Conti). Intestazioni, macroaree, date e importi seguono la lingua dell'app; i file si condividono con il foglio di sistema senza permessi di archiviazione.

### Aggiornamenti automatici da GitHub
- Card **Impostazioni → App → Aggiornamenti app** con versione installata, data e ora dell'ultimo controllo, pulsante **"Controlla aggiornamenti"** e interruttore del controllo automatico.
- Bottom sheet con numero di versione, **note di rilascio** (il Markdown della release GitHub) e pulsante **"Scarica aggiornamento su GitHub"**: APK diretto su Android se allegato, altrimenti pagina della release.
- **Controllo automatico ogni 24 ore**: task periodico `workmanager` su Android (anche ad app chiusa) e controllo all'avvio/ritorno in primo piano su entrambe le piattaforme; **notifica locale una sola volta per versione** e **banner discreto in Home**. Dettagli in [Rilascio nuove versioni e aggiornamenti](#rilascio-nuove-versioni-e-aggiornamenti).

### Sicurezza, privacy e dati
- **Sblocco biometrico** (Face ID / Touch ID / impronta, con ripiego sul codice del dispositivo) all'avvio a freddo e **a ogni ritorno dal background** (`AppLifecycleState.resumed`), con **blocco automatico** configurabile: *Subito* (predefinito), *Dopo 30 s*, *Dopo 1 minuto*, *Dopo 5 minuti*. Il prompt biometrico, la fotocamera dello scanner e la condivisione degli export non fanno scattare blocchi a catena.
- **Protezione nativa nell'app switcher**: quando il blocco biometrico è attivo, `PrivacyShieldService` attiva `FLAG_SECURE` su Android (bloccando anteprime e screenshot nel selettore app) e applica una schermata sfocata nativa su iOS (`SceneDelegate.sceneWillResignActive`), in aggiunta alla copertura Flutter in background.
- **Privacy Occhio**: un tocco sull'occhio in Home (o l'interruttore in *Sicurezza e privacy*) nasconde **tutti gli importi in ogni schermata**, compresi i testi dei promemoria e delle notifiche.
- **Promemoria intelligenti** in Home e come notifiche locali: soglie mensili vicine (≥80%) o superate, stime da convertire, spese in arrivo, garanzie in scadenza, conti da saldare, obiettivi in ritardo, liquidità in tensione, stipendio in arrivo e stipendio da confermare.
- **Modifiche sempre complete**: movimenti, conti, obiettivi, spese programmate e ricorrenze si modificano o eliminano, e un movimento eliminato si ripristina con *Annulla*; un conto creato per errore e mai usato si elimina, uno con storico si archivia. Modificare una spesa condivisa mantiene le quote di allora; Saldi, Budget libero, Capacità PAC e "Chi deve cosa" si ricalcolano subito.
- **Uscita sicura**: *Impostazioni → Dati* svuota questo telefono (disconnessione, arresto della sincronizzazione, database locale, foto degli scontrini, notifiche programmate e cursori di sync) e avvisa se ci sono modifiche non ancora sincronizzate; i dati su Firebase restano intatti.

### Lingua: italiano e inglese
- **Impostazioni → Lingua** offre tre scelte: **Sistema** (segue la lingua del telefono: inglese se il telefono è in inglese, italiano in tutti gli altri casi), **Italiano** e **English**. Il cambio è immediato, senza riavvio e senza perdere la schermata aperta.
- Tradotti schermate, stati vuoti, avvisi, notifiche, macroaree e sottocategorie, report **PDF/CSV/XLSX** e i testi dei **dati demo**: in modalità Demo l'app propone di rigenerare gli esempi nella nuova lingua.
- **Formati coerenti**: la valuta resta sempre l'euro; cambiano separatori e date (`€ 1.250,50` e `3 dic 2026` in italiano, `€1,250.50` e `Dec 3, 2026` in inglese). Il tastierino accetta il separatore decimale della lingua scelta, mentre lo scanner OCR legge gli scontrini sempre con le regole italiane.
- Implementazione con `flutter_localizations` e **ARB** (`lib/l10n/app_it.arb` è il modello, `app_en.arb` la traduzione): `AppLocalizations` generato da `flutter gen-l10n`, `context.l10n` nei widget e `L10n.current` per motori, notifiche ed export.

---

## Design system: temi, icone e animazioni

### 5 temi pastello e luminosità
*Matcha Sage, Lavender Mist, Peach Blossom, Sky Serene, Buttercream Sand*, ognuno
in variante **Light** e **Soft Dark**. In *Impostazioni → Tema e colori* la
**luminosità** si sceglie tra **Sistema** (segue il tema del telefono, anche
quando cambia con l'app aperta), **Chiaro** e **Scuro**; la scelta è salvata sul
dispositivo. Il cambio di palette o di luminosità è una **transizione cromatica
continua**: `MaterialApp` anima il tema con `AnimatedTheme` (550 ms,
`easeInOutCubic`) e i colori semantici dell'app (`FinColors`, una
`ThemeExtension`) vengono interpolati con `lerp`.

**Contrasto verificato**: in tutte e 10 le combinazioni (5 palette × chiaro e
scuro) testo principale e secondario, colori semantici (entrate, uscite,
avvisi), badge pastello (`BadgeTint`), pulsanti e testo sui gradienti hero
rispettano il rapporto **WCAG AA di 4,5:1**; lo controlla
`test/core/theme_contrast_test.dart` (50 verifiche automatiche).

### Icona dell'app
Due **anelli intrecciati**, crema e oro, su fondo salvia *Matcha Sage*: *Mio* e
*Tuo* passano uno sopra e uno sotto l'altro, come la gestione condivisa del
*Nostro*. Niente testo, quindi resta leggibile anche a 29 px.

- [`tool/generate_app_icon.py`](tool/generate_app_icon.py) (Python + Pillow, disegno a 4096 px ridotto con Lanczos) crea le PNG 1024×1024 in `assets/icon/`: l'icona **opaca** per iOS (senza canale alfa), sfondo e primo piano delle **Adaptive Icons** Android (simbolo dentro la safe zone di 66 dp su 108 dp) e la versione **monocromatica** per le icone a tema **Material You**.
- [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons), configurato in `pubspec.yaml`, genera le `mipmap-*` e `mipmap-anydpi-v26/ic_launcher.xml` su Android e l'`AppIcon` di iOS: del logo Flutter non resta traccia.

```bash
python3 tool/generate_app_icon.py   # ridisegna le PNG in assets/icon/
dart run flutter_launcher_icons     # aggiorna le icone Android e iOS
```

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
  Entrate mensili                       (13ª/14ª opzionalmente spalmate su 12 mesi;
                                         netto reale se lo stipendio del mese è confermato)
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
- **Registrazione automatica idempotente**: stipendi e ricorrenze maturati vengono registrati con **UUID v5 deterministici** (`id = uuid5(regola + data)`): se entrambi i telefoni registrano lo stesso addebito offline, Firestore converge su un unico documento. Gli stipendi usano il giorno lavorativo (`core/utils/working_days.dart`) e saltano i mesi già confermati.
- **Portafoglio** (`core/domain/portfolio.dart`): controvalore in euro (`quote × prezzo × cambio`, obbligazioni in % del nominale), PMC con media ponderata delle commissioni, plusvalenze latenti e realizzate, quote possedute a una data passata per lo storico del patrimonio.
- **Stipendi confermati** (`features/salary/domain/salary_engine.dart`): finestra della card (dall'accredito anticipato a 12 giorni dopo il giorno di paga), netto atteso con 13ª/14ª e importo del mese per il budget: `atteso (anche spalmato) + (confermato − atteso nell'accredito)`.

---

## Architettura tecnica

Clean Architecture **feature-first**: ogni feature ha i propri livelli
`domain` (Dart puro), `data`, `application` (Riverpod) e `presentation`.

```mermaid
flowchart TB
    subgraph UI["Presentation · Flutter (material_ui) + go_router"]
        Screens["Schermate per feature<br/>dashboard · transactions · statement_import · calendar_forecast<br/>goals_pac · couple_sync · ocr_scanner · analytics · settings · onboarding"]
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
        Engines["BudgetEngine · ForecastEngine · LedgerEngine<br/>AnalyticsEngine · NetWorthEngine · ReminderEngine<br/>StatementParser · ReceiptParser · WhatIfSimulator"]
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
        Widgets["WidgetKit iOS · AppWidget Android"]
        Export["CSV · XLSX · Report PDF"]
    end

    subgraph Cloud["Servizi esterni (100% gratuiti)"]
        Auth["Firebase Authentication<br/>Email/Password (Spark)"]
        FS[("Cloud Firestore<br/>regole di sicurezza · persistenza offline")]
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
    Sync --> Auth
    Updates --> Checker
    Checker -- "releases/latest" --> GH
    Checker --> Notif
    Screens --> MLKit & Bio & Export
    EngineProviders --> Notif & Widgets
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
│   ├── main.dart                     # bootstrap: lingua, Firebase opzionale, notifiche, task giornaliero
│   ├── app.dart                      # MaterialApp.router, lingua e temi animati, blocco biometrico, manutenzione
│   ├── l10n/                         # app_it.arb (modello) · app_en.arb + AppLocalizations generato
│   ├── core/
│   │   ├── data/                     # Drift (tabelle, database) + FinanceRepository
│   │   ├── domain/                   # entità, enum, macroaree, chiavi icona, FinanceData (privacy)
│   │   ├── l10n/                     # AppLanguage (Sistema/IT/EN), L10n, provider della lingua
│   │   ├── providers/                # sessione, impostazioni, flussi di dati
│   │   ├── router/                   # go_router + transizioni animate
│   │   ├── services/                 # Firebase (Auth, pairing), biometria, privacy shield, home widget bridge, notifiche, reset
│   │   ├── sync/                     # SyncEngine Firestore, codec, visibilità "Mio, Tuo, Nostro"
│   │   ├── theme/                    # 5 palette × light/dark, AppIcons, glifi Phosphor
│   │   ├── utils/                    # euro e date nella lingua attiva, haptics
│   │   └── widgets/                  # card, IconBadge, BouncyTap, importi animati, grafici, celebrazioni…
│   └── features/
│       ├── onboarding/               # benvenuto, modalità, wizard, cloud, pairing, dati demo
│       ├── dashboard/                # Home per priorità, chiusura del mese, promemoria intelligenti
│       ├── accounts/                 # dettaglio conto: saldo, badge privacy, movimenti, portafoglio
│       ├── portfolio/                # Conto Titoli: MarketPriceService, quotazioni, compravendite
│       ├── salary/                   # giorno di stipendio: motore, conferma, card e notifiche
│       ├── transactions/             # inserimento rapido, elenco con ricerca/filtri/swipe, dettaglio
│       ├── statement_import/         # importazione guidata CSV/Excel, parser, picker nativo, deduplica
│       ├── ocr_scanner/              # ML Kit, parser scontrini, archivio e garanzie
│       ├── calendar_forecast/        # calendario, spese "da definire", previsioni
│       ├── goals_pac/                # reverse budgeting, obiettivi, What-If, patrimonio
│       ├── couple_sync/              # ledger, salda il conto, wishlist, lista spesa, invito
│       ├── analytics/                # report, soglie, Smart Insights ed export CSV/XLSX/PDF mensile
│       ├── app_update/               # GitHub Releases: servizio, task workmanager, card, banner
│       └── settings/                 # conti, stipendi, ricorrenze, tema, lingua, sicurezza, cloud, dati
├── android/app/src/main/kotlin/…/    # MainActivity (privacy, widget, SAF file picker) + FinCoupleWidgetProvider
├── ios/FinCoupleWidget/              # estensione SwiftUI WidgetKit (Small/Medium) + Keychain WidgetSharedStore
├── assets/fonts/phosphor/            # font Phosphor Icons (MIT) Regular · Fill · Bold · Duotone
├── assets/icon/                      # icona dell'app: iOS, Adaptive Icon Android, monocromatica
├── tool/
│   ├── generate_app_icon.py          # disegna l'icona (Pillow)
│   └── renew_iphone_wifi.sh          # rinnovo automatico via Wi-Fi della firma iOS (LaunchAgent)
├── android/app/google-services.json  # config Firebase Android (NON versionato)
├── ios/Runner/GoogleService-Info.plist  # config Firebase iOS (NON versionato)
├── firestore.rules · storage.rules   # regole di sicurezza ("Mio, Tuo, Nostro")
├── firebase.json                     # regole + emulatori per i test (Firebase CLI)
├── firebase/rules.test.mjs           # 35 test delle regole sugli emulatori
├── docs/screenshots/                 # screenshot del README
├── l10n.yaml                         # configurazione di flutter gen-l10n
├── test/                             # motori, privacy, sync, lingua, contrasto, blocco, parser, E2E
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
flutter pub get          # genera anche le traduzioni (AppLocalizations)
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Dopo aver modificato i file ARB in `lib/l10n/` basta `flutter gen-l10n` (o un
nuovo `flutter run`) per rigenerare `AppLocalizations`.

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

FinCouple funziona al **100% sul piano gratuito Firebase Spark** (nessuna carta
di credito, nessun piano Blaze, zero Cloud Functions e zero Firebase Storage).
Il progetto di riferimento è `fincouple-bdb66`, con app registrate **`com.fincouple.app`**
su Android (`applicationId`) e **`com.perruzz.fincouple`** su iOS (`PRODUCT_BUNDLE_IDENTIFIER`,
perché `com.fincouple.app` non è disponibile sul portale Apple).

1. **App e file di configurazione**: in *Firebase Console → Impostazioni progetto → Le tue app* registra l'app Android con `com.fincouple.app` e l'app iOS con `com.perruzz.fincouple`, poi copia `google-services.json` in `android/app/` e `GoogleService-Info.plist` in `ios/Runner/`. Entrambi sono esclusi da Git: ognuno usa i propri. Il plugin Gradle `com.google.gms.google-services` viene applicato solo se il file Android è presente.
2. **Authentication**: *Build → Authentication → Sign-in method* → abilita **Email/Password**. Ogni partner si registra dall'app con la propria email.
3. **Cloud Firestore**: *Build → Firestore Database → Crea database* in **modalità produzione** (località europea, es. `eur3` o `europe-west8` Milano). Nella scheda **Regole** incolla l'intero [`firestore.rules`](firestore.rules) e premi **Pubblica**. Non servono indici personalizzati.
   > **Aggiornando da v1.2 o precedenti** va ripubblicato `firestore.rules` (raccolta `category_budgets` per le soglie mensili e aggiornamento `owner_id` personale ↔ coppia su `recurring_rules` e `scheduled_expenses`). Dalla **v1.4.0** non ci sono nuove collezioni Firestore e **Cloud Storage è stato rimosso**: i metadati OCR/garanzie si sincronizzano via Firestore Spark, mentre le foto degli scontrini restano locali sul telefono che le ha scattate.
4. **Pairing**: sul primo telefono *Sincronizza con il partner → Registrati → Crea lo spazio* (compaiono codice e QR); sul secondo *Registrati → Unisciti → Scansiona QR*. Su un telefono nuovo basta accedere: lo spazio di coppia viene ritrovato e riscaricato.

In alternativa alla console, con la [Firebase CLI](https://firebase.google.com/docs/cli):

```bash
firebase deploy --only firestore:rules --project <id-progetto>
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

Il Bundle ID iOS è `com.perruzz.fincouple`, lo stesso registrato in Firebase
(`com.fincouple.app` non è disponibile sul portale Apple). Se compili con un
altro Apple ID e Xcode lo segnala come già in uso, scegline uno univoco (es.
`com.<tuonome>.fincouple`), **registra in Firebase una nuova app iOS** con quel
Bundle ID e sostituisci `ios/Runner/GoogleService-Info.plist`.

**Opzione A · Xcode + Apple ID gratuito** (consigliata per iniziare)
1. Collega l'iPhone al Mac e attiva *Impostazioni → Privacy e sicurezza → Modalità sviluppatore*.
2. `open ios/Runner.xcworkspace` → target **Runner** → *Signing & Capabilities* → seleziona il tuo *Team* (Personal Team).
3. Dalla cartella del progetto: `flutter run --release` (oppure *Product → Run* in Xcode dopo `flutter build ios --release`).
4. Sul telefono: *Impostazioni → Generali → VPN e gestione dispositivi* → autorizza il tuo profilo sviluppatore.
5. **Rinnovo della firma**: con un Apple ID gratuito il certificato scade dopo **7 giorni**. Per aggiornare preservando database e impostazioni usa `flutter build ios --release` seguito da `xcrun devicectl device install app --device <UDID> build/ios/iphoneos/Runner.app` (evita `flutter install` su iOS, perché disinstalla l'app prima di reinstallarla cancellando i dati locali).

**Opzione A2 · Rinnovo automatico via Wi-Fi da Mac (`tool/renew_iphone_wifi.sh`)**

Se usi un Apple ID gratuito e il Mac è spesso nella stessa rete Wi-Fi dell'iPhone, [`tool/renew_iphone_wifi.sh`](tool/renew_iphone_wifi.sh) automatizza il rinnovo dei 7 giorni con un `LaunchAgent` macOS (`com.perruzz.fincouple.renew`), senza cavi e senza perdere i dati:

```bash
tool/renew_iphone_wifi.sh --install    # installa lo script fuori da ~/Desktop (macOS TCC) e carica il LaunchAgent
tool/renew_iphone_wifi.sh --dry-run    # verifica strumenti, iPhone, portachiavi e notifiche senza compilare
tool/renew_iphone_wifi.sh --force      # forza subito compilazione e installazione via Wi-Fi
tool/renew_iphone_wifi.sh --uninstall  # rimuove il LaunchAgent
```

- Viene eseguito ogni 2 ore e a ogni cambio di rete; rinnova automaticamente trascorsi 4 giorni dall'ultima firma (o nelle ultime 48 ore di validità).
- Compila sempre l'ultimo tag `vX.Y.Z` pubblicato su GitHub in un clone isolato (`~/Library/Application Support/FinCouple/renew/src`), non tocca la cartella di lavoro e impedisce downgrade accidentali.
- Installa sul posto via `xcrun devicectl device install app` (dati intatti) e invia una notifica nativa macOS a fine rinnovo o in caso di portachiavi/iPhone bloccati. Log in `~/Library/Logs/fincouple_renew.log`.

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
- Il controllo automatico si disattiva in *Impostazioni → App → Aggiornamenti app*; il pulsante **Controlla aggiornamenti** interroga GitHub subito.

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
flutter test           # 243 test: motori, privacy, sync, import CSV/XLSX, PDF, widget bridge, portafoglio, stipendi, soglie, lingua, contrasto, E2E
```

L'app è compilata ed eseguita su **Google Pixel 8a** (Android) e **iPhone 13 mini** (iOS, inclusa estensione WidgetKit firmata con Personal Team); gli screenshot della versione 1.4 vengono dal simulatore **iPhone 18 Pro (iOS 27.2)**.

| Suite | Cosa verifica |
|---|---|
| `test/core/money_and_dates_test.dart` | formattazione e parsing degli euro, date con fine mese e ora legale, ripartizioni, mapping enum ⇄ snake_case, round-trip JSON |
| `test/core/l10n_test.dart` | italiano e inglese completi, **ordine dei parametri** in entrambe le lingue, scelta *Sistema* con ripiego sull'italiano, euro e date nei due formati, etichette di enum e macroaree |
| `test/core/theme_contrast_test.dart` | **contrasto WCAG AA** (4,5:1) di testi, colori semantici, pulsanti, badge pastello (`BadgeTint`) e gradienti hero in tutte e 10 le varianti chiare e scure (50 test) |
| `test/core/settings_and_lock_test.dart` | tema *Sistema / Chiaro / Scuro* e lingua salvati in locale, **blocco al ritorno dal background** con e senza ritardo, `PrivacyShieldService` (canale nativo e retry su errore), copertura nel selettore app, nessun blocco con fotocamera e condivisione, cursori di sync azzerati dal reset |
| `test/core/privacy_and_balances_test.dart` | matrice privacy, saldo pubblicato per i conti *Solo saldo*, idee regalo e obiettivi privati, saldi e salvadanai, stipendi versionati |
| `test/core/firestore_sync_test.dart` | visibilità "Mio, Tuo, Nostro" delle copie condivise (inclusa ricondivisione dopo revoca), codec Firestore e **due telefoni** su un Firestore simulato (`fake_cloud_firestore`), posizioni del Conto Titoli, stipendi confermati e **soglie mensili (`category_budgets`)** |
| `test/core/database_migration_test.dart` | migrazione del database locale **v2 → v4** e **v3 → v4** (anche idempotente con indici già esistenti) senza perdita di dati |
| `test/core/icons_and_emoji_test.dart` | **nessuna emoji** in `lib/`, conversione delle emoji storiche in chiavi icona, glifi duotone completi |
| `firebase/rules.test.mjs` | **35 test delle regole** sugli emulatori: pairing, conti *Privato / Solo saldo / Trasparente*, movimenti, copie condivise, lapidi, vincoli sugli importi, posizioni con privacy del conto, compravendite, stipendi confermati, **soglie mensili (`category_budgets`)**, **cambio `owner_id` personale ↔ coppia su ricorrenze e programmate**, scontrini e foto su Storage |
| `test/features/engines_test.dart` | reverse budgeting voce per voce, capacità PAC, ledger e pareggi, ricorrenze, liquidità reale, proiezioni, What-If |
| `test/features/v130_audit_upgrades_test.dart` | **soglie mensili** con privacy e promemoria, **confronto MoM e Smart Insights**, riepilogo ricorrenze/abbonamenti, **piano alimentazione cointestato** (senza doppio conteggio e con mesi a zero), allocazione/valute/revert del portafoglio, spese fisse manuali, giroconti PAC in previsione, Venerdì Santo e parser OCR IT/EN |
| `test/features/v140_statement_pdf_widget_test.dart` | **importazione estratti conto CSV ed Excel `.xlsx`** (banche italiane, Revolut/N26, doppia colonna Dare/Avere, formato contabile, categorizzazione smart, deduplica conto/altri conti/stesso file, salvataggio atomico Drift + test UI E2E), **Report PDF mensile di coppia** IT/EN e **HomeWidgetService** (mascheramento privacy, deduplica, retry, deep link `quick_add`) |
| `test/features/app_update_test.dart` | **comparatore semantico delle versioni**, parsing delle release GitHub, servizio con API simulata (offline, 404, rate limit, 24 ore), notifica una sola volta per tag, card *Aggiornamenti App* |
| `test/features/receipt_parser_test.dart` | scontrini reali italiani: supermercato, ristorante, elettronica, carburante |
| `test/features/market_data_test.dart` | parser su **risposte reali** di Yahoo Finance (ETF, azioni USD, crypto, pence), stato della borsa, ricerca, cambi BCE, CoinGecko, fallback, HTTP 429 e offline |
| `test/features/portfolio_test.dart` | controvalore in euro, BTP in % del nominale, PMC e plusvalenze, compravendite annullabili, privacy del saldo (*Solo saldo*, *Privato*, cloud), storico, `PortfolioService` sul database |
| `test/features/salary_confirmation_test.dart` | giorni lavorativi e festività (Pasquetta), finestra della card, 13ª, conferma che aggiorna accredito, Budget libero e Capacità PAC, *Annulla*, stipendio non arrivato, notifiche |
| `test/features/transaction_filter_test.dart` | ricerca e filtri combinati, giroconti e compravendite neutri nelle statistiche |
| `test/features/audit_edge_cases_test.dart` | casi limite: stipendi a zero senza divisioni per zero, scadenze a fine mese (28/30/31), quote congelate quando si modifica una spesa condivisa, eliminazioni coerenti (la spesa programmata convertita torna in previsione, l'obiettivo completato si riapre, un conto con movimenti si archivia) |
| `test/features/demo_seed_test.dart` | coerenza dei 12 mesi demo e privacy tra i due punti di vista |
| `test/integration/app_smoke_test.dart` | 4 flussi E2E: demo con **25 schermate** senza eccezioni né overflow e banner di aggiornamento, onboarding, inserimento rapido dal tastierino, **stipendio confermato in un tocco** e portafoglio titoli |
| `test/integration/l10n_theme_privacy_test.dart` | lingua e tema cambiati **dal vivo**, Privacy Occhio senza importi in chiaro, cambio di scheda, tutte le schermate a **320 pt** in italiano e inglese senza overflow né etichette tagliate |

---

## Scelte progettuali e limiti noti

- **Centesimi interi ovunque**: nessun `double` per il denaro; le quote condivise assegnano il centesimo di resto in modo deterministico.
- **Storico immutabile**: stipendi versionati, conti archiviati, quote congelate e ricorrenze che modificano solo le scadenze future.
- **Salvadanai come buste virtuali**: un versamento su un obiettivo riduce la liquidità disponibile del conto e aumenta il salvadanaio, coerentemente con la formula del patrimonio netto.
- **Animazioni senza asset**: `flutter_animate`, animazioni implicite ed esplicite e `CustomPainter`, niente Lottie né immagini da scaricare.
- **Compatibilità dei dati**: il campo storico `emoji` di partner e obiettivi resta su database e Firestore ma contiene una chiave icona; le emoji delle versioni precedenti vengono convertite al volo.
- **Fuso orario** delle notifiche fissato su `Europe/Rome`, coerente con un'app pensata per una coppia in Italia.
- **100% Firebase Spark (piano gratuito)**: niente Cloud Functions, niente Firebase Storage e nessun piano Blaze richiesto; il saldo dei conti *Solo saldo* è pubblicato dal telefono del proprietario, quindi il partner lo vede aggiornato quando quel telefono si sincronizza, e le foto degli scontrini restano locali sul telefono che le ha scattate.
- **Aggiornamenti su iOS**: senza App Store l'installazione resta manuale (Xcode, AltStore, TestFlight oppure rinnovo Wi-Fi automatico tramite `tool/renew_iphone_wifi.sh`); l'app avvisa e porta alla release.
- **Avvisi di build noti** (non bloccanti oggi): il plugin `printing` non supporta ancora Swift Package Manager e passa da CocoaPods; `flutter_image_compress_common` e `workmanager_android` applicano ancora il Kotlin Gradle Plugin, che le future versioni di Flutter rifiuteranno: conviene aggiornarli appena gli autori pubblicano versioni compatibili.
- **Quotazioni da fonti pubbliche gratuite**: Yahoo Finance non è un'API ufficiale e può limitare le richieste; l'app usa uno User-Agent dedicato, rispetta i "troppe richieste" con una pausa e mostra l'ultimo prezzo salvato. Lo storico del patrimonio valorizza i titoli con le quote possedute a quella data al **prezzo attuale** (non c'è uno storico dei prezzi).
- **Limiti noti**: il passaggio da modalità Locale a Cloud crea un nuovo spazio (i dati locali non vengono migrati); in cloud ognuno può modificare solo i propri conti, entrate e obiettivi personali; per i conti *Solo saldo* del partner lo storico del patrimonio è stimato con il saldo attuale; le foto degli scontrini non vengono caricate su cloud (solo metadati OCR e scadenze garanzia) per mantenere l'app al 100% gratuita su Firebase Spark.

---

## Crediti e licenza

- Codice dell'app: licenza **MIT**, vedi [`LICENSE`](LICENSE).
- Icone: [Phosphor Icons](https://phosphoricons.com) di Helena Zhang e Tobias Fried, licenza MIT ([`assets/fonts/phosphor/LICENSE`](assets/fonts/phosphor/LICENSE)).
- Costruita con Flutter, Riverpod, Drift, go_router, Firebase, Google ML Kit, fl_chart, table_calendar, flutter_animate, workmanager e gli altri pacchetti elencati in [`pubspec.yaml`](pubspec.yaml).

<div align="center">

**FinCouple** · i dati restano vostri: sul telefono, oppure nel vostro progetto Firebase.

</div>
