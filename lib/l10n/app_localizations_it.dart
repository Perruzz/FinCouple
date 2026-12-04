// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'FinCouple';

  @override
  String get commonCancel => 'Annulla';

  @override
  String get dateToday => 'Oggi';

  @override
  String get dateYesterday => 'Ieri';

  @override
  String get dateTomorrow => 'Domani';

  @override
  String dateInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Tra $days giorni',
      one: 'Tra 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String dateAtTime(Object day, Object time) {
    return '$day alle $time';
  }

  @override
  String get countdownExpired => 'scaduto';

  @override
  String get countdownToday => 'oggi';

  @override
  String get countdownTomorrow => 'domani';

  @override
  String countdownDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'tra $days giorni',
      one: 'tra 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String countdownMonths(num months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'tra $months mesi',
      one: 'tra 1 mese',
    );
    return '$_temp0';
  }

  @override
  String countdownYears(Object years) {
    return 'tra $years anni';
  }

  @override
  String get lockTitle => 'FinCouple è protetta';

  @override
  String get lockFailed => 'Autenticazione non riuscita, riprova.';

  @override
  String get lockPrompt => 'Sblocca con la biometria o il codice del telefono.';

  @override
  String get lockVerifying => 'Verifica in corso…';

  @override
  String get lockUnlock => 'Sblocca';

  @override
  String get biometricFace => 'Riconoscimento del volto';

  @override
  String get biometricFingerprint => 'Impronta digitale';

  @override
  String get biometricGeneric => 'Biometria';

  @override
  String get biometricDeviceCode => 'Codice del dispositivo';

  @override
  String get biometricUnlockReason =>
      'Sblocca FinCouple per vedere le tue finanze';

  @override
  String get securityTitle => 'Sicurezza e privacy';

  @override
  String securityConfirmEnable(Object method) {
    return 'Conferma per attivare lo sblocco con $method';
  }

  @override
  String securityEnabledSnack(Object method) {
    return 'Sblocco con $method attivo';
  }

  @override
  String securityUnlockWith(Object method) {
    return 'Sblocca con $method';
  }

  @override
  String get securityUnlockHint =>
      'Richiesto all\'apertura e al ritorno dal background';

  @override
  String get securityUnavailable => 'Non disponibile su questo dispositivo';

  @override
  String get securityAutoLock => 'Blocco automatico';

  @override
  String get securityLockImmediately => 'Subito';

  @override
  String securityLockAfterSeconds(Object seconds) {
    return 'Dopo $seconds s';
  }

  @override
  String securityLockAfterMinutes(num minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Dopo $minutes minuti',
      one: 'Dopo 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get securityPrivacyEye => 'Privacy Occhio';

  @override
  String get securityPrivacyEyeHint =>
      'Offusca tutti i saldi (attivabile anche dall\'occhio in Home)';

  @override
  String get securityNotificationsSection => 'Notifiche e feedback';

  @override
  String get securityReminders => 'Promemoria intelligenti';

  @override
  String get securityRemindersHint =>
      'Spese da definire, garanzie, addebiti, obiettivi';

  @override
  String get securityHaptics => 'Feedback aptico';

  @override
  String get securityStorageNote =>
      'I dati sono salvati nel database locale del telefono. In modalità cloud le regole di sicurezza di Firestore impediscono al partner di leggere i conti privati e i movimenti dei conti \"Solo saldo\" anche lato server. Con il blocco attivo, l\'anteprima nel selettore delle app è sfocata.';

  @override
  String get privacyShow => 'Mostra importi';

  @override
  String get privacyHide => 'Nascondi importi';

  @override
  String get commonConfirm => 'Conferma';

  @override
  String get commonRetry => 'Riprova';

  @override
  String get commonErrorTitle => 'Qualcosa è andato storto';

  @override
  String get commonOurs => 'Nostro';

  @override
  String get commonClose => 'Chiudi';

  @override
  String get scopeMe => 'Io';

  @override
  String get scopeCouple => 'Coppia';

  @override
  String dayOfMonthValue(Object day) {
    return 'il $day';
  }

  @override
  String get chartIncome => 'Entrate';

  @override
  String get chartExpenses => 'Uscite';

  @override
  String get keypadConfirm => 'Conferma importo';

  @override
  String get keypadDelete => 'Cancella';

  @override
  String get celebrationHooray => 'Evviva!';

  @override
  String get dataModeDemo => 'Demo';

  @override
  String get dataModeDemoDesc => 'Dati di esempio, tutto in locale';

  @override
  String get dataModeLocal => 'Locale';

  @override
  String get dataModeLocalDesc => 'Dati reali solo su questo telefono';

  @override
  String get dataModeCloud => 'Cloud';

  @override
  String get dataModeCloudDesc =>
      'Sincronizzazione in tempo reale con Firebase';

  @override
  String get accountTypeChecking => 'Conto corrente';

  @override
  String get accountTypePrepaid => 'Carta prepagata';

  @override
  String get accountTypeCash => 'Contanti';

  @override
  String get accountTypeSavings => 'Conto deposito';

  @override
  String get accountTypeInvestment => 'Conto titoli / PAC';

  @override
  String get accountTypeCreditCard => 'Carta di credito';

  @override
  String get accountTypeLoan => 'Prestito / Mutuo';

  @override
  String get visibilityPrivate => 'Privato';

  @override
  String get visibilityPrivateDesc => 'Invisibile al partner';

  @override
  String get visibilityBalanceOnly => 'Solo saldo';

  @override
  String get visibilityBalanceOnlyDesc => 'Il partner vede solo il totale';

  @override
  String get visibilityTransparent => 'Trasparente';

  @override
  String get visibilityTransparentDesc => 'Visibilità completa dei movimenti';

  @override
  String get txKindExpense => 'Spesa';

  @override
  String get txKindIncome => 'Entrata';

  @override
  String get txKindTransfer => 'Trasferimento';

  @override
  String get txKindSettlement => 'Pareggio';

  @override
  String get txKindAdjustment => 'Rettifica';

  @override
  String get txKindGoalDeposit => 'Versamento obiettivo';

  @override
  String get txKindGoalWithdrawal => 'Prelievo obiettivo';

  @override
  String get splitEqual => '50 / 50';

  @override
  String get splitEqualDesc => 'Metà ciascuno';

  @override
  String get splitProportional => 'Proporzionale';

  @override
  String get splitProportionalDesc => 'In base agli stipendi';

  @override
  String get splitCustom => 'Personalizzata';

  @override
  String get splitCustomDesc => 'Percentuale scelta da voi';

  @override
  String get splitExact => 'Importi esatti';

  @override
  String get splitExactDesc => 'Quote in euro';

  @override
  String get splitFullA => 'Tutto a carico di A';

  @override
  String get splitFullADesc => '100% al partner A';

  @override
  String get splitFullB => 'Tutto a carico di B';

  @override
  String get splitFullBDesc => '100% al partner B';

  @override
  String get incomeKindSalary => 'Stipendio';

  @override
  String get incomeKindVariable => 'Entrata variabile';

  @override
  String get incomeKindOther => 'Altra entrata';

  @override
  String get frequencyWeekly => 'Settimanale';

  @override
  String get frequencyMonthly => 'Mensile';

  @override
  String get frequencyBimonthly => 'Bimestrale';

  @override
  String get frequencyQuarterly => 'Trimestrale';

  @override
  String get frequencySemiannual => 'Semestrale';

  @override
  String get frequencyYearly => 'Annuale';

  @override
  String get scheduledStatusPlanned => 'Pianificata';

  @override
  String get scheduledStatusConverted => 'Registrata';

  @override
  String get scheduledStatusCancelled => 'Annullata';

  @override
  String get goalKindEmergency => 'Fondo emergenza';

  @override
  String get goalKindCar => 'Auto';

  @override
  String get goalKindHouse => 'Casa';

  @override
  String get goalKindTravel => 'Viaggio';

  @override
  String get goalKindTech => 'Tecnologia';

  @override
  String get goalKindEducation => 'Formazione';

  @override
  String get goalKindWedding => 'Matrimonio';

  @override
  String get goalKindOther => 'Altro';

  @override
  String get wishlistTypeWishlist => 'Wishlist';

  @override
  String get wishlistTypeShopping => 'Lista spesa';

  @override
  String get wishlistTypeGift => 'Idea regalo';

  @override
  String get macroCasa => 'Casa & Utenze';

  @override
  String get macroAlimentari => 'Alimentari & Supermercato';

  @override
  String get macroRistoranti => 'Ristoranti & Svago';

  @override
  String get macroTrasporti => 'Trasporti & Auto';

  @override
  String get macroViaggi => 'Viaggi & Vacanze';

  @override
  String get macroSalute => 'Salute & Benessere';

  @override
  String get macroAbbonamenti => 'Abbonamenti & Servizi';

  @override
  String get macroShopping => 'Shopping & Personale';

  @override
  String get macroRisparmio => 'Risparmio & Investimenti (PAC)';

  @override
  String get subRentMortgage => 'Affitto / Mutuo';

  @override
  String get subElectricity => 'Luce';

  @override
  String get subGas => 'Gas';

  @override
  String get subWater => 'Acqua';

  @override
  String get subInternet => 'Internet';

  @override
  String get subCondoFees => 'Condominio';

  @override
  String get subMaintenance => 'Manutenzione';

  @override
  String get subFurniture => 'Arredamento';

  @override
  String get subPropertyTaxes => 'Tasse casa';

  @override
  String get subSupermarket => 'Supermercato';

  @override
  String get subMarket => 'Mercato';

  @override
  String get subBakery => 'Panetteria';

  @override
  String get subButcher => 'Macelleria';

  @override
  String get subDiscount => 'Discount';

  @override
  String get subOnlineGroceries => 'Spesa online';

  @override
  String get subRestaurant => 'Ristorante';

  @override
  String get subPizzeria => 'Pizzeria';

  @override
  String get subBarCafe => 'Bar & Caffè';

  @override
  String get subDelivery => 'Delivery';

  @override
  String get subCinemaEvents => 'Cinema & Eventi';

  @override
  String get subHobbies => 'Hobby';

  @override
  String get subNightsOut => 'Uscite';

  @override
  String get subFuel => 'Carburante';

  @override
  String get subInsurance => 'Assicurazione';

  @override
  String get subCarTax => 'Bollo';

  @override
  String get subCarMaintenance => 'Manutenzione auto';

  @override
  String get subParking => 'Parcheggi';

  @override
  String get subTolls => 'Pedaggi';

  @override
  String get subPublicTransport => 'Mezzi pubblici';

  @override
  String get subTrains => 'Treni';

  @override
  String get subTaxiSharing => 'Taxi & Sharing';

  @override
  String get subFlights => 'Voli';

  @override
  String get subHotels => 'Hotel & Alloggi';

  @override
  String get subExperiences => 'Esperienze';

  @override
  String get subTravelMeals => 'Pasti in viaggio';

  @override
  String get subSouvenirs => 'Souvenir';

  @override
  String get subPharmacy => 'Farmacia';

  @override
  String get subDoctor => 'Visite mediche';

  @override
  String get subDentist => 'Dentista';

  @override
  String get subGym => 'Palestra';

  @override
  String get subPersonalCare => 'Cura personale';

  @override
  String get subHealthInsurance => 'Assicurazione sanitaria';

  @override
  String get subStreaming => 'Streaming';

  @override
  String get subMusic => 'Musica';

  @override
  String get subPhone => 'Telefonia';

  @override
  String get subCloudSoftware => 'Cloud & Software';

  @override
  String get subMagazines => 'Riviste';

  @override
  String get subBankFees => 'Servizi bancari';

  @override
  String get subClothing => 'Abbigliamento';

  @override
  String get subElectronics => 'Elettronica';

  @override
  String get subAppliances => 'Elettrodomestici';

  @override
  String get subGifts => 'Regali';

  @override
  String get subBooks => 'Libri';

  @override
  String get subPets => 'Animali';

  @override
  String get subMisc => 'Varie';

  @override
  String get subEtf => 'PAC / ETF';

  @override
  String get subPensionFund => 'Fondo pensione';

  @override
  String get subSavingsAccount => 'Conto deposito';

  @override
  String get subGoals => 'Obiettivi';

  @override
  String get commonPartner => 'Partner';

  @override
  String get accountUnavailable => 'Conto non disponibile';

  @override
  String accountPrivateOf(Object name) {
    return 'Conto privato di $name';
  }

  @override
  String splitAllOn(Object name) {
    return 'Tutto a $name';
  }

  @override
  String splitProportionalRatio(Object ratio) {
    return 'Proporzionale $ratio';
  }

  @override
  String splitCustomRatio(Object ratio) {
    return 'Personalizzata $ratio';
  }

  @override
  String get paletteMatchaSageDesc => 'Verde salvia pastello & crema';

  @override
  String get paletteLavenderMistDesc => 'Lilla lavanda & glicine tenue';

  @override
  String get palettePeachBlossomDesc => 'Pesca caldo & albicocca';

  @override
  String get paletteSkySereneDesc => 'Azzurro carta da zucchero & nebbia';

  @override
  String get paletteButtercreamSandDesc => 'Giallo burro & sabbia calda';

  @override
  String get themeTitle => 'Tema e colori';

  @override
  String get themeBrightness => 'Luminosità';

  @override
  String get themeModeSystem => 'Sistema';

  @override
  String get themeModeLight => 'Chiaro';

  @override
  String get themeModeDark => 'Scuro';

  @override
  String get themeModeSystemHint =>
      'Segue il tema chiaro o scuro del telefono.';

  @override
  String get themeModeLightHint => 'Sempre in variante Light Pastel.';

  @override
  String get themeModeDarkHint =>
      'Sempre in variante Soft Dark, più riposante di sera.';

  @override
  String get themePalette => 'Palette pastello';

  @override
  String get themeLivePreview => 'Anteprima dal vivo';

  @override
  String get themePreviewAction => 'Azione';

  @override
  String get commonMine => 'Mio';

  @override
  String get commonYours => 'Tuo';

  @override
  String get languageTitle => 'Lingua';

  @override
  String get languageSystem => 'Sistema';

  @override
  String languageSystemHint(Object language) {
    return 'Segue la lingua del telefono · ora $language';
  }

  @override
  String get languageItalianHint =>
      'Interfaccia, report e dati demo in italiano';

  @override
  String get languageEnglishHint =>
      'Interfaccia, report e dati demo in inglese';

  @override
  String get languageFormats => 'Formati';

  @override
  String get languageFormatAmount => 'Importi';

  @override
  String get languageFormatDate => 'Date';

  @override
  String get languageNote =>
      'Se il telefono usa una lingua diversa da italiano o inglese, con \"Sistema\" l\'app resta in italiano. La valuta è sempre l\'euro.';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String settingsProfileSubtitle(Object couple, Object mode) {
    return '$couple · modalità $mode';
  }

  @override
  String get settingsFinances => 'Finanze';

  @override
  String get settingsAccounts => 'Conti e privacy';

  @override
  String get settingsAccountsHint =>
      'Mio, Tuo, Nostro · visibilità per il partner';

  @override
  String get settingsIncomes => 'Stipendi ed entrate';

  @override
  String get settingsIncomesHint =>
      'Netto, giorno di accredito, 13ª/14ª, aumenti';

  @override
  String get settingsRecurring => 'Spese fisse e ricorrenti';

  @override
  String get settingsRecurringHint =>
      'Affitto, bollette, abbonamenti, PAC automatici';

  @override
  String get settingsSplit => 'Ripartizione spese di coppia';

  @override
  String get settingsAppearance => 'Aspetto e sicurezza';

  @override
  String get settingsBiometricOn => 'Sblocco biometrico attivo';

  @override
  String get settingsBiometricOff => 'Sblocco biometrico disattivato';

  @override
  String get settingsData => 'Dati';

  @override
  String get settingsCloudSync => 'Sincronizzazione cloud';

  @override
  String settingsSyncError(Object message) {
    return 'Errore: $message';
  }

  @override
  String settingsSyncOffline(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Offline · $count modifiche in coda',
      one: 'Offline · 1 modifica in coda',
    );
    return '$_temp0';
  }

  @override
  String get settingsSyncRealtime => 'Firebase · tempo reale attivo';

  @override
  String get settingsSyncConnected => 'Firebase collegato';

  @override
  String settingsSyncInactive(Object mode) {
    return 'Non attiva ($mode)';
  }

  @override
  String get settingsExport => 'Esporta e gestisci i dati';

  @override
  String get settingsExportHint => 'CSV, Excel, PDF · reset dei dati';

  @override
  String get settingsCoupleCode => 'Codice di coppia';

  @override
  String get settingsApp => 'App';

  @override
  String get settingsFooter =>
      'Finanze personali e di coppia · progetto open source';

  @override
  String get dataExportTitle => 'Esporta CSV, Excel o PDF';

  @override
  String dataVisibleTransactions(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movimenti visibili',
      one: '1 movimento visibile',
    );
    return '$_temp0';
  }

  @override
  String get dataManage => 'Gestione';

  @override
  String get dataRegenerateDemo => 'Rigenera i dati demo';

  @override
  String get dataRegenerateDemoHint =>
      'Ricrea 12 mesi di dati di esempio aggiornati a oggi, nella lingua attuale';

  @override
  String get dataRegenerateDemoConfirm => 'Rigenerare la demo?';

  @override
  String get dataRegenerateDemoMessage =>
      'I dati demo attuali verranno sostituiti.';

  @override
  String get dataDemoRegenerated => 'Demo rigenerata';

  @override
  String get dataExitDemo => 'Esci dalla demo';

  @override
  String get dataWipeLocal => 'Cancella tutti i dati locali';

  @override
  String get dataWipeCloudHint =>
      'Svuota questo telefono (i dati su Firebase restano)';

  @override
  String get dataWipeLocalHint => 'Torna alla configurazione iniziale';

  @override
  String get dataWipeLocalMessage =>
      'Tutti i dati di questo telefono, comprese le foto degli scontrini, verranno eliminati definitivamente. Esporta prima un backup se ti serve.';

  @override
  String get dataWipeCloudMessage =>
      'Questo telefono verrà svuotato e tornerai alla schermata iniziale. I dati su Firebase restano al sicuro.';

  @override
  String dataWipeCloudPendingMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ci sono ancora $count modifiche non sincronizzate che andranno perse. Torna online e sincronizza prima di continuare, se puoi.',
      one: 'C\'è ancora 1 modifica non sincronizzata che andrà persa. Torna online e sincronizza prima di continuare, se puoi.',
    );
    return '$_temp0';
  }

  @override
  String get dataExitDemoMessage => 'Tornerai alla schermata iniziale.';

  @override
  String get dataExitDemoConfirm => 'Uscire dalla demo?';

  @override
  String get dataWipeConfirm => 'Cancellare i dati?';

  @override
  String dataModeFooter(Object mode, Object description) {
    return 'Modalità $mode: $description.';
  }

  @override
  String get cloudSynced => 'Tutto sincronizzato';

  @override
  String get cloudSyncing => 'Sincronizzazione in corso';

  @override
  String get cloudOffline => 'Offline';

  @override
  String get cloudSyncError => 'Errore di sincronizzazione';

  @override
  String get cloudNotSignedIn => 'Non autenticato';

  @override
  String get cloudRealtime => 'Tempo reale';

  @override
  String get cloudConnected => 'Connesso';

  @override
  String get cloudDisconnected => 'Non connesso';

  @override
  String get cloudQueued => 'Modifiche in coda';

  @override
  String get cloudLastSync => 'Ultima sincronizzazione';

  @override
  String get cloudSyncNow => 'Sincronizza ora';

  @override
  String get cloudFirebaseProject => 'Progetto Firebase';

  @override
  String get cloudInvitePartner => 'Invita il partner';

  @override
  String get cloudSignOut => 'Esci dall\'account';

  @override
  String get cloudSignOutHint =>
      'I dati restano su Firebase; questo telefono viene svuotato';

  @override
  String get cloudSignOutConfirm => 'Uscire dall\'account?';

  @override
  String get cloudSignOutMessage =>
      'Questo telefono verrà svuotato. I dati sul cloud restano al sicuro e torneranno al prossimo accesso.';

  @override
  String get cloudSignOutAction => 'Esci';

  @override
  String cloudCurrentMode(Object mode) {
    return 'Modalità attuale: $mode';
  }

  @override
  String get cloudSetupExplainDemo =>
      'Per sincronizzare due telefoni (Android + iPhone) in tempo reale serve il progetto Firebase configurato nell\'app, con accesso Email/Password, Firestore e le regole di sicurezza del repository. Il passaggio al cloud crea un nuovo spazio di coppia: i dati demo di questo telefono verranno sostituiti.';

  @override
  String get cloudSetupExplainLocal =>
      'Per sincronizzare due telefoni (Android + iPhone) in tempo reale serve il progetto Firebase configurato nell\'app, con accesso Email/Password, Firestore e le regole di sicurezza del repository. Il passaggio al cloud crea un nuovo spazio di coppia: i dati locali di questo telefono verranno sostituiti.';

  @override
  String get cloudSwitchConfirm => 'Passare al cloud?';

  @override
  String get cloudSwitchMessage =>
      'Tornerai alla configurazione iniziale per accedere a Firebase e collegare il partner.';

  @override
  String get cloudSwitchMessageLocal =>
      'Tornerai alla configurazione iniziale per accedere a Firebase e collegare il partner. I dati locali di questo telefono verranno eliminati: esporta prima un backup se ti serve.';

  @override
  String get commonContinue => 'Continua';

  @override
  String cloudConfigured(Object project) {
    return 'Firebase è configurato in questa build (progetto $project).';
  }

  @override
  String get cloudNotConfigured =>
      'Firebase non è configurato in questa build: servono android/app/google-services.json e ios/Runner/GoogleService-Info.plist del tuo progetto (vedi README).';

  @override
  String get cloudSetup => 'Configura la sincronizzazione';

  @override
  String get profileTitle => 'Profilo e coppia';

  @override
  String profileOtherReadOnly(Object name) {
    return 'Il profilo di $name può essere modificato solo dal suo telefono.';
  }

  @override
  String get profileCoupleSpace => 'Spazio di coppia';

  @override
  String get commonName => 'Nome';

  @override
  String get profileNameUpdated => 'Nome aggiornato';

  @override
  String get commonSave => 'Salva';

  @override
  String get profilePartnerA => 'Partner A';

  @override
  String get profilePartnerB => 'Partner B';

  @override
  String get profileUpdated => 'Profilo aggiornato';

  @override
  String get splitTitle => 'Ripartizione';

  @override
  String get splitSaved => 'Regole aggiornate: varranno per le prossime spese';

  @override
  String get splitFrozenNote =>
      'Le quote di ogni spesa vengono \"congelate\" al momento della registrazione: cambiare la regola non modifica lo storico.';

  @override
  String get splitZeroIncomesBoth =>
      'Nessuno stipendio inserito: finché mancano le entrate la ripartizione proporzionale resta al 50/50.';

  @override
  String splitZeroIncomeOne(Object name) {
    return 'Lo stipendio di $name è a zero: con la ripartizione proporzionale le spese comuni sono tutte a carico dell\'altro partner.';
  }

  @override
  String splitSampleTitle(Object amount) {
    return 'Su una spesa di $amount';
  }

  @override
  String get splitBufferTitle => 'Cuscinetto di sicurezza PAC';

  @override
  String splitBufferHint(Object percent) {
    return 'Trattieni il $percent% del surplus prima di proporlo come investibile';
  }

  @override
  String get accountsNew => 'Nuovo conto';

  @override
  String accountsMine(Object name) {
    return 'Miei · $name';
  }

  @override
  String accountsOf(Object name) {
    return 'Di $name';
  }

  @override
  String get accountsJoint => 'Nostri · cointestati';

  @override
  String get accountsPrivacyNote =>
      'Privato: invisibile al partner · Solo saldo: il partner vede solo il totale · Trasparente: visibilità completa. I conti cointestati sono sempre trasparenti.';

  @override
  String get accountsNone => 'Nessun conto';

  @override
  String accountsClosedName(Object name) {
    return '$name (chiuso)';
  }

  @override
  String get accountsJointLabel => 'Cointestato';

  @override
  String get accountsBalanceOnlyYou => 'vedi solo il saldo';

  @override
  String get accountsNameRequired => 'Dai un nome al conto';

  @override
  String get accountsDeleteInUse =>
      'Il conto ha movimenti o pianificazioni collegati: chiudilo invece di eliminarlo.';

  @override
  String get accountsDeleteConfirm => 'Eliminare il conto?';

  @override
  String accountsDeleteMessage(Object name) {
    return '\"$name\" non ha movimenti né pianificazioni collegati e verrà eliminato.';
  }

  @override
  String get commonDelete => 'Elimina';

  @override
  String get accountsEdit => 'Modifica conto';

  @override
  String get accountsPersonal => 'Personale';

  @override
  String get accountsNameLabel => 'Nome del conto';

  @override
  String get accountsDebtLabel => 'Debito residuo (negativo)';

  @override
  String get accountsCurrentBalance => 'Saldo attuale';

  @override
  String get accountsMarketValue => 'Aggiorna valore di mercato';

  @override
  String get accountsAdjustBalance => 'Rettifica saldo (opzionale)';

  @override
  String get accountsAdjustHint =>
      'Crea un movimento di rettifica: lo storico resta coerente.';

  @override
  String get accountsVisibility => 'Visibilità per il partner';

  @override
  String get accountsCloseConfirm => 'Chiudere il conto?';

  @override
  String get accountsCloseMessage =>
      'Il conto viene archiviato: i movimenti restano nello storico e nei report.';

  @override
  String get accountsClose => 'Chiudi conto';

  @override
  String get accountsReopen => 'Riapri conto';

  @override
  String get accountsDelete => 'Elimina conto';

  @override
  String get commonAdd => 'Aggiungi';

  @override
  String get incomesNone => 'Nessuna entrata configurata';

  @override
  String incomesEndedOn(Object date) {
    return 'Terminata il $date';
  }

  @override
  String incomesPayDay(Object day) {
    return 'Accredito il $day';
  }

  @override
  String get incomesThirteenthShort => '13ª';

  @override
  String get incomesFourteenthShort => '14ª';

  @override
  String get incomesAutoPost => 'registrazione automatica';

  @override
  String get incomesManualPost => 'registrazione manuale';

  @override
  String get incomesHistory => 'Storico';

  @override
  String incomesValidRange(Object from, Object to) {
    return 'dal $from al $to';
  }

  @override
  String incomesValidFrom(Object from) {
    return 'dal $from';
  }

  @override
  String get incomesAmountRequired => 'Inserisci l\'importo netto';

  @override
  String get incomesEdit => 'Modifica entrata';

  @override
  String get incomesNew => 'Nuova entrata';

  @override
  String get commonDescription => 'Descrizione';

  @override
  String get incomesVariableAverage => 'Media mensile stimata';

  @override
  String get incomesNetMonthly => 'Netto mensile';

  @override
  String get incomesPayDayLabel => 'Giorno di accredito';

  @override
  String get incomesThirteenth => '13ª mensilità';

  @override
  String get incomesFourteenth => '14ª mensilità';

  @override
  String get incomesAmortize => 'Spalma le mensilità extra nel budget';

  @override
  String get incomesAmortizeHint =>
      'Il budget mensile include 1/12 di 13ª e 14ª';

  @override
  String get incomesAutoPostToggle => 'Registra automaticamente l\'accredito';

  @override
  String get incomesAccount => 'Conto di accredito';

  @override
  String get incomesEffectiveTitle => 'Da quando vale la modifica?';

  @override
  String get incomesEffectiveHint =>
      'I mesi precedenti restano calcolati con il vecchio importo.';

  @override
  String get incomesStopConfirm => 'Interrompere questa entrata?';

  @override
  String get incomesStopMessage =>
      'L\'entrata smette di valere da oggi; lo storico resta invariato.';

  @override
  String get incomesStopAction => 'Interrompi';

  @override
  String get incomesStop => 'Interrompi entrata (cambio lavoro)';

  @override
  String get recurringTitle => 'Spese ricorrenti';

  @override
  String get recurringFab => 'Ricorrenza';

  @override
  String get recurringMonthlyEquivalent =>
      'Equivalente mensile delle spese ricorrenti';

  @override
  String get recurringExpenses => 'Spese';

  @override
  String get recurringEmptyTitle => 'Nessuna spesa ricorrente';

  @override
  String get recurringEmptyMessage =>
      'Affitto, bollette e abbonamenti si registrano da soli.';

  @override
  String get recurringAdd => 'Aggiungi ricorrenza';

  @override
  String get recurringTransfers => 'Trasferimenti automatici';

  @override
  String get recurringTransfersHint =>
      'Quote verso il conto cointestato, PAC, rate dei finanziamenti…';

  @override
  String get recurringShared => 'di coppia';

  @override
  String get recurringPaused => 'in pausa';

  @override
  String recurringNext(Object when) {
    return 'prossima: $when';
  }

  @override
  String recurringPerMonth(Object amount) {
    return '$amount/mese';
  }

  @override
  String get recurringResume => 'Riattiva';

  @override
  String get recurringPause => 'Metti in pausa';

  @override
  String get recurringRequired => 'Titolo, importo e conto sono obbligatori';

  @override
  String get recurringDifferentTarget =>
      'Scegli un conto di destinazione diverso';

  @override
  String get recurringEdit => 'Modifica ricorrenza';

  @override
  String get recurringNew => 'Nuova ricorrenza';

  @override
  String get recurringEditHint =>
      'Le modifiche valgono per le prossime scadenze: i movimenti già registrati non cambiano.';

  @override
  String get commonTitle => 'Titolo';

  @override
  String get recurringTitleHint => 'es. Affitto, Netflix, PAC ETF';

  @override
  String get recurringAmount => 'Importo per scadenza';

  @override
  String get recurringDay => 'Giorno di addebito';

  @override
  String recurringFromMonth(Object month) {
    return 'Dal $month';
  }

  @override
  String get recurringFirstMonth => 'Mese della prima scadenza';

  @override
  String get recurringFromAccount => 'Da conto';

  @override
  String get recurringChargedAccount => 'Conto addebitato';

  @override
  String get recurringToAccount => 'Verso conto';

  @override
  String get commonMacroarea => 'Macroarea';

  @override
  String get recurringCoupleExpense => 'Spesa di coppia';

  @override
  String recurringSplitAs(Object mode) {
    return 'Ripartita $mode';
  }

  @override
  String get recurringFixed => 'Spesa fissa';

  @override
  String get recurringFixedHint =>
      'Esclusa dal budget variabile (affitto, bollette…)';

  @override
  String get recurringAutoPost => 'Registra automaticamente alla scadenza';

  @override
  String recurringReminder(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Promemoria $days giorni prima',
      one: 'Promemoria 1 giorno prima',
      zero: 'Promemoria il giorno stesso',
    );
    return '$_temp0';
  }

  @override
  String get recurringDeleteConfirm => 'Eliminare la ricorrenza?';

  @override
  String get recurringDeleteMessage =>
      'I movimenti già registrati restano nello storico.';

  @override
  String get recurringDelete => 'Elimina ricorrenza';

  @override
  String get notifUpdateTitle => 'Nuova versione di FinCouple disponibile';

  @override
  String notifUpdateBody(Object version) {
    return 'FinCouple $version · Tocca per aggiornare su GitHub';
  }

  @override
  String get notifUpdatesChannel => 'Aggiornamenti app';

  @override
  String get notifUpdatesChannelDesc => 'Avviso quando esce una nuova versione';

  @override
  String get notifRemindersChannel => 'Promemoria FinCouple';

  @override
  String get notifRemindersChannelDesc =>
      'Scadenze, stime da convertire e garanzie';

  @override
  String updateUpToDate(Object version) {
    return 'Hai già l\'ultima versione ($version)';
  }

  @override
  String get updateNoReleases => 'Nessuna release pubblicata su GitHub';

  @override
  String get updateCheckFailed => 'Controllo non riuscito';

  @override
  String get updateTitle => 'Aggiornamenti app';

  @override
  String updateInstalled(Object version) {
    return 'Versione installata $version';
  }

  @override
  String get updateLastCheckNever => 'Ultimo controllo: mai';

  @override
  String updateLastCheck(Object when) {
    return 'Ultimo controllo: $when';
  }

  @override
  String updateAvailableShort(Object version) {
    return 'Disponibile FinCouple $version';
  }

  @override
  String get updateWhatsNew => 'Novità';

  @override
  String get updateAutoCheck => 'Controllo automatico giornaliero';

  @override
  String get updateAutoCheckAndroid =>
      'Ogni 24 ore, anche ad app chiusa: notifica le nuove versioni';

  @override
  String get updateAutoCheckIos =>
      'All\'apertura dell\'app, ogni 24 ore: notifica le nuove versioni';

  @override
  String get updateChecking => 'Controllo in corso…';

  @override
  String get updateCheckNow => 'Controlla aggiornamenti';

  @override
  String updateBrowserFailed(Object url) {
    return 'Impossibile aprire il browser: visita $url';
  }

  @override
  String get updateNewVersion => 'Nuova versione disponibile';

  @override
  String updatePublishedOn(Object date, Object name) {
    return 'Pubblicata il $date · $name';
  }

  @override
  String get updateDownload => 'Scarica aggiornamento su GitHub';

  @override
  String get updateApkHint =>
      'Scarica l\'APK e aprilo per installare sopra la versione attuale: i dati restano sul telefono.';

  @override
  String get updateReleasePageHint =>
      'Si apre la pagina della release su GitHub con le istruzioni di installazione.';

  @override
  String get updateLater => 'Più tardi';

  @override
  String get updateNoNotes => 'Nessuna nota di rilascio per questa versione.';

  @override
  String updateBannerTitle(Object version) {
    return 'FinCouple $version è disponibile';
  }

  @override
  String get updateBannerHint => 'Tocca per le novità e il download';

  @override
  String get commonHide => 'Nascondi';

  @override
  String get updateErrorRateLimit =>
      'GitHub ha limitato le richieste: riprova più tardi.';

  @override
  String updateErrorStatus(Object status) {
    return 'GitHub non è disponibile ($status).';
  }

  @override
  String get updateErrorTimeout => 'Il controllo ha impiegato troppo tempo.';

  @override
  String get updateErrorInvalid => 'Risposta di GitHub non valida.';

  @override
  String get updateErrorOffline => 'Sei offline: controlla la connessione.';

  @override
  String get welcomeSlide1Title => 'Mio, Tuo, Nostro';

  @override
  String get welcomeSlide1Body =>
      'Conti personali e cointestati con una matrice privacy su misura: privato, solo saldo o trasparente.';

  @override
  String get welcomeSlide2Title => 'Obiettivi e reverse budgeting';

  @override
  String get welcomeSlide2Body =>
      'Scopri quanto potete spendere oggi senza intaccare l\'auto, la casa o il fondo emergenza — e quanto investire nel PAC.';

  @override
  String get welcomeSlide3Title => 'Scontrini, calendario, previsioni';

  @override
  String get welcomeSlide3Body =>
      'Scansiona gli scontrini sul telefono, pianifica le spese \"da definire\" e guarda la liquidità reale dei prossimi giorni.';

  @override
  String get welcomeSkip => 'Salta';

  @override
  String get welcomeStart => 'Iniziamo';

  @override
  String get commonNext => 'Avanti';

  @override
  String modeDemoFailed(Object error) {
    return 'Impossibile avviare la demo: $error';
  }

  @override
  String get modeDemoLoading => 'Preparo 12 mesi di dati di esempio…';

  @override
  String get modeTitle => 'Come volete iniziare?';

  @override
  String get modeSubtitle =>
      'Potrete cambiare modalità in qualsiasi momento dalle Impostazioni.';

  @override
  String get modeDemoTitle => 'Esplora la demo';

  @override
  String get modeDemoBody =>
      'Una coppia di esempio con un anno di movimenti, obiettivi, scontrini e spese da definire. Nessuna configurazione.';

  @override
  String get modeDemoBadge => 'Consigliato per provare';

  @override
  String get modeLocalTitle => 'Solo su questo telefono';

  @override
  String get modeLocalBody =>
      'Configurate stipendi, conti e privacy di entrambi su un unico dispositivo. Tutto resta offline.';

  @override
  String get modeCloudTitle => 'Sincronizza con il partner';

  @override
  String get modeCloudBody =>
      'Ognuno usa il proprio telefono (Android o iPhone): Firebase sincronizza tutto in tempo reale, anche offline, e le regole di sicurezza proteggono i conti privati.';

  @override
  String get wizardNameRequired => 'Inserisci il tuo nome';

  @override
  String get wizardPartnerNameRequired => 'Inserisci il nome del partner';

  @override
  String get wizardAccountRequired => 'Aggiungi almeno un conto';

  @override
  String get wizardPartnerAccountRequired =>
      'Aggiungi almeno un conto del partner';

  @override
  String get wizardDoneTitle => 'Tutto pronto!';

  @override
  String get wizardDoneMessage =>
      'Il vostro spazio di coppia è configurato. Potete modificare tutto dalle Impostazioni.';

  @override
  String wizardSaveError(Object error) {
    return 'Errore durante il salvataggio: $error';
  }

  @override
  String get wizardCreating => 'Creo il vostro spazio di coppia…';

  @override
  String wizardStep(Object step, Object total) {
    return 'Passo $step di $total';
  }

  @override
  String get wizardFinish => 'Completa configurazione';

  @override
  String get wizardThePartner => 'il partner';

  @override
  String get wizardYourSalary => 'Il tuo stipendio';

  @override
  String wizardPartnerSalary(Object name) {
    return 'Lo stipendio di $name';
  }

  @override
  String get wizardYourAccounts => 'I tuoi conti';

  @override
  String get wizardYourAccountsHint =>
      'Conto principale, carte, contanti, conto titoli… e chi può vederli.';

  @override
  String wizardPartnerAccounts(Object name) {
    return 'I conti di $name';
  }

  @override
  String get wizardPartnerAccountsHint =>
      'In modalità locale potete configurarli entrambi da qui.';

  @override
  String get wizardWhoTitle => 'Chi siete?';

  @override
  String get wizardWhoHint =>
      'Nome e avatar vi identificano in tutta l\'app (\"Mio\", \"Tuo\", \"Nostro\").';

  @override
  String get wizardYourName => 'Il tuo nome';

  @override
  String get wizardPartnerName => 'Nome del partner';

  @override
  String get wizardCoupleName => 'Nome dello spazio di coppia (opzionale)';

  @override
  String get wizardSalaryHint =>
      'Netto mensile, giorno di accredito e mensilità aggiuntive. Un aumento futuro non modificherà lo storico.';

  @override
  String get wizardNetSalary => 'Stipendio netto mensile';

  @override
  String get wizardThirteenth => '13ª mensilità (dicembre)';

  @override
  String get wizardFourteenth => '14ª mensilità (luglio)';

  @override
  String get wizardVariable => 'Entrate variabili (media mensile, opzionale)';

  @override
  String get wizardVariableHint => 'Freelance, straordinari, affitti…';

  @override
  String wizardYearly(Object yearly, Object monthly) {
    return 'Netto annuo $yearly · equivalente mensile $monthly';
  }

  @override
  String get commonRemove => 'Rimuovi';

  @override
  String get wizardDebtLabel => 'Debito residuo (in negativo, es. -4800)';

  @override
  String get wizardOtherAccount => 'Altro conto';

  @override
  String get wizardJointTitle => 'Il conto \"Nostro\"';

  @override
  String get wizardJointHint =>
      'Un conto cointestato per affitto, bollette e spesa: sempre trasparente per entrambi.';

  @override
  String get wizardHasJoint => 'Abbiamo un conto cointestato';

  @override
  String get wizardSplitTitle => 'Come dividete le spese comuni?';

  @override
  String get wizardSplitHint =>
      'È la regola predefinita: potrete sceglierne un\'altra per ogni singola spesa.';

  @override
  String wizardSplitWithSalaries(Object ratio) {
    return 'Con i vostri stipendi: $ratio';
  }

  @override
  String wizardSplitShares(Object mine, Object partner) {
    return 'Quota tua: $mine% · partner: $partner%';
  }

  @override
  String get wizardThemeTitle => 'Scegliete il vostro stile';

  @override
  String get wizardThemeHint =>
      'Cinque palette pastello, ognuna con variante chiara e scura. L\'anteprima è dal vivo.';

  @override
  String get draftMainAccount => 'Conto principale';

  @override
  String get draftHouseAccount => 'Conto casa';

  @override
  String get onboardingVariableIncome => 'Entrate variabili';

  @override
  String get cloudConnectInvalid =>
      'Email valida e password di almeno 6 caratteri.';

  @override
  String get cloudConnectDownloadFailed =>
      'Impossibile scaricare i dati: controlla la connessione e riprova.';

  @override
  String get cloudConnectIntro =>
      'Ogni partner accede con il proprio account. Firebase tiene i dati in sincronia in tempo reale (anche offline) e le regole di sicurezza di Firestore garantiscono la privacy di ciascun conto.';

  @override
  String get cloudConnectStep1 => '1 · Progetto Firebase';

  @override
  String get cloudConnectLinked => 'Collegato';

  @override
  String cloudConnectProject(Object project) {
    return 'Progetto $project: autenticazione e database Firestore (piano gratuito Spark) sono configurati dai file google-services.json (Android) e GoogleService-Info.plist (iOS).';
  }

  @override
  String get cloudConnectNotConfigured =>
      'Firebase non è configurato in questa build: aggiungi android/app/google-services.json e ios/Runner/GoogleService-Info.plist del tuo progetto e ricompila (vedi README). Nel frattempo puoi usare la demo o la modalità locale.';

  @override
  String get cloudConnectStep2 => '2 · Il tuo account';

  @override
  String cloudConnectSignedInAs(Object email) {
    return 'Accesso effettuato come $email';
  }

  @override
  String get cloudConnectSignIn => 'Accedi';

  @override
  String get cloudConnectSignUp => 'Registrati';

  @override
  String get cloudConnectEmail => 'Email';

  @override
  String get cloudConnectPassword => 'Password';

  @override
  String get cloudConnectCreateAccount => 'Crea account';

  @override
  String get cloudConnectDemoFirst =>
      'Puoi sempre iniziare con la demo e passare al cloud in seguito.';

  @override
  String get cloudConnectNotYet => 'Firebase non ancora configurato?';

  @override
  String get pairCodeLength => 'Il codice invito ha 6 caratteri';

  @override
  String get pairCreate => 'Crea lo spazio';

  @override
  String get pairJoin => 'Unisciti';

  @override
  String get pairWho => 'Chi sei?';

  @override
  String get pairSpaceName => 'Nome dello spazio (es. Casa Rossi)';

  @override
  String get pairCreateInvite => 'Crea e genera invito';

  @override
  String get pairInviteCode => 'Codice invito';

  @override
  String get pairScanQr => 'Scansiona QR';

  @override
  String get pairInviteTitle => 'Invita il tuo partner';

  @override
  String get pairInviteHint =>
      'Sul suo telefono: Sincronizza con il partner → Unisciti → scansiona il QR o digita il codice.';

  @override
  String pairJoined(Object name) {
    return '$name si è unito!';
  }

  @override
  String get pairWaiting => 'In attesa del partner… puoi continuare intanto.';

  @override
  String get pairContinueSetup => 'Continua con la configurazione';

  @override
  String get pairScanTitle => 'Scansiona il QR del partner';

  @override
  String pairCameraUnavailable(Object code) {
    return 'Fotocamera non disponibile ($code). Digita il codice a mano.';
  }

  @override
  String get cloudErrSignIn => 'Accesso non riuscito.';

  @override
  String get cloudErrSignUp => 'Registrazione non riuscita.';

  @override
  String get cloudErrNotConfigured =>
      'Firebase non è configurato in questa build (vedi README).';

  @override
  String get cloudErrSignInFirst => 'Accedi prima con il tuo account.';

  @override
  String get cloudErrAlreadyPaired =>
      'Questo account appartiene già a uno spazio di coppia.';

  @override
  String get cloudErrInviteCode =>
      'Impossibile generare il codice invito: riprova.';

  @override
  String get cloudDefaultCoupleName => 'La nostra coppia';

  @override
  String get cloudErrInvalidCode => 'Codice invito non valido.';

  @override
  String get cloudErrJoinDenied =>
      'Impossibile unirsi: lo spazio di coppia è già completo oppure le regole di Firestore non sono pubblicate.';

  @override
  String get cloudErrPhoto => 'Foto non disponibile.';

  @override
  String get cloudErrCredentials => 'Email o password non corretti.';

  @override
  String get cloudErrEmailInUse => 'Questa email è già registrata: accedi.';

  @override
  String get cloudErrInvalidEmail => 'Indirizzo email non valido.';

  @override
  String get cloudErrWeakPassword =>
      'Password troppo debole: usa almeno 6 caratteri.';

  @override
  String get cloudErrDisabled => 'Questo account è stato disattivato.';

  @override
  String get cloudErrTooMany => 'Troppi tentativi: riprova tra qualche minuto.';

  @override
  String get cloudErrOffline =>
      'Connessione assente: riprova quando sei online.';

  @override
  String get cloudErrEmailDisabled =>
      'Accesso con email e password non attivo: abilitalo in Firebase Console → Authentication.';

  @override
  String cloudErrAuth(Object code) {
    return 'Errore di autenticazione ($code).';
  }

  @override
  String get cloudErrPermission =>
      'Operazione non consentita dalle regole di sicurezza di Firebase.';

  @override
  String get cloudErrSessionExpired => 'Sessione scaduta: accedi di nuovo.';

  @override
  String get cloudErrNotFound =>
      'Dati non trovati: verifica di aver creato il database Firestore.';

  @override
  String get cloudErrNotReady => 'Database Firestore non pronto (vedi README).';

  @override
  String cloudErrFirebase(Object code) {
    return 'Errore Firebase ($code).';
  }

  @override
  String get syncOfflinePending =>
      'Offline: le modifiche verranno inviate appena possibile';

  @override
  String get syncOfflineIdle =>
      'Offline: i dati restano disponibili su questo telefono';

  @override
  String get syncConnecting => 'Connessione a Firebase…';

  @override
  String get syncInProgress => 'Sincronizzazione in corso…';

  @override
  String get syncSending => 'Invio modifiche…';

  @override
  String get syncRulesDenied =>
      'Accesso negato da Firestore: verifica di aver pubblicato firestore.rules e di far parte della coppia (vedi README).';

  @override
  String get syncRejected =>
      'Alcune modifiche sono state rifiutate dalle regole di sicurezza di Firestore.';

  @override
  String get homeFabTooltip => 'Tieni premuto per scansionare uno scontrino';

  @override
  String get homeFab => 'Spesa veloce';

  @override
  String get homeGoodMorning => 'Buongiorno';

  @override
  String get homeGoodAfternoon => 'Buon pomeriggio';

  @override
  String get homeGoodEvening => 'Buonasera';

  @override
  String get navGoals => 'Obiettivi';

  @override
  String get commonSeeAll => 'Vedi tutti';

  @override
  String get homeRecent => 'Ultimi movimenti';

  @override
  String get navHome => 'Home';

  @override
  String get navTransactions => 'Movimenti';

  @override
  String get navTransactionsTab => 'Movimenti';

  @override
  String get navCalendar => 'Calendario';

  @override
  String get navCouple => 'Coppia';

  @override
  String get homeFreeBudget => 'Budget libero';

  @override
  String get homeCanSpendToday => 'Puoi spendere oggi';

  @override
  String homeOverBudget(Object amount) {
    return 'Hai superato il budget del mese di $amount';
  }

  @override
  String homeRemaining(num days, Object left, Object total) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Restano $left su $total · $days giorni',
      one: 'Restano $left su $total · 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get homePacSurplus => 'Surplus PAC';

  @override
  String get commonPerMonthSuffix => '/mese';

  @override
  String get homeFixedCosts => 'Spese fisse';

  @override
  String get homePartialData =>
      'Dati parziali: alcuni conti del partner sono privati.';

  @override
  String get liquidityTitle => 'Liquidità reale';

  @override
  String get liquiditySubtitle => 'Saldo attuale − spese programmate imminenti';

  @override
  String get liquidityEmpty => 'Aggiungi un conto per vedere la previsione.';

  @override
  String get liquidityHorizon => 'Orizzonte di previsione';

  @override
  String liquidityNextDays(Object days) {
    return 'Prossimi $days giorni';
  }

  @override
  String liquidityDays(Object days) {
    return '$days giorni';
  }

  @override
  String get liquidityOk => 'Tranquillo';

  @override
  String get liquidityWarning => 'Attenzione';

  @override
  String get liquidityDanger => 'Allerta';

  @override
  String liquidityFormula(Object balance, Object upcoming) {
    return '$balance − $upcoming programmate';
  }

  @override
  String get liquidityNoAccounts => 'Nessun conto liquido visibile';

  @override
  String get liquidityPartial => 'Include solo i conti visibili.';

  @override
  String liquidityUpcomingTitle(Object name) {
    return 'Spese imminenti · $name';
  }

  @override
  String liquidityUpcomingSubtitle(Object days, Object inflows) {
    return 'Prossimi $days giorni · entrate previste $inflows';
  }

  @override
  String get liquidityPrudentTotal => 'Totale prudenziale';

  @override
  String reminderEstimateOverdue(Object title) {
    return '$title: stima da aggiornare';
  }

  @override
  String reminderEstimateMessage(Object min, Object max) {
    return 'Avete stimato $min – $max. Convertite la stima nella spesa reale appena avete il preventivo.';
  }

  @override
  String reminderScheduledMessage(Object amount, Object account) {
    return 'Spesa programmata di $amount su $account.';
  }

  @override
  String reminderOverdueTitle(Object title) {
    return '$title: è stata pagata?';
  }

  @override
  String get reminderOverdueMessage =>
      'La data prevista è passata: registrate la spesa o annullatela.';

  @override
  String reminderRecurringMessage(Object amount, Object account) {
    return '$amount da $account.';
  }

  @override
  String reminderWarrantyTitle(Object item, Object when) {
    return 'Garanzia $item $when';
  }

  @override
  String reminderWarrantyMessage(Object date) {
    return 'Controllate che funzioni tutto prima del $date.';
  }

  @override
  String reminderSettlementTitle(
    Object debtor,
    Object amount,
    Object creditor,
  ) {
    return '$debtor deve $amount a $creditor';
  }

  @override
  String get reminderSettlementMessage =>
      'Registrate un bonifico di pareggio con \"Salda il conto\".';

  @override
  String reminderGoalBehindTitle(Object name) {
    return '$name è in ritardo';
  }

  @override
  String reminderGoalBehindMessage(Object amount, Object month) {
    return 'Servono $amount/mese per arrivare a $month.';
  }

  @override
  String reminderLiquidityTitle(Object name) {
    return 'Liquidità in tensione · $name';
  }

  @override
  String reminderLiquidityMessage(Object upcoming, Object balance) {
    return 'Spese programmate per $upcoming contro un saldo di $balance.';
  }

  @override
  String reminderSalaryTitle(Object name, Object when) {
    return 'Stipendio di $name $when';
  }

  @override
  String reminderSalaryMessage(Object amount, Object account) {
    return '$amount in arrivo su $account.';
  }

  @override
  String notifEstimateTitle(Object title) {
    return '$title: è ora di definire la cifra';
  }

  @override
  String notifScheduledTitle(Object title) {
    return '$title in arrivo';
  }

  @override
  String notifEstimateBody(Object min, Object max) {
    return 'Stima $min – $max: convertila nella spesa reale.';
  }

  @override
  String notifScheduledBody(Object amount, Object date) {
    return '$amount previsti il $date.';
  }

  @override
  String get notifWarrantyTitle => 'Garanzia in scadenza';

  @override
  String notifWarrantyBody(Object item, Object date) {
    return '$item: la garanzia scade il $date.';
  }

  @override
  String notifRecurringTitle(Object title, Object date) {
    return '$title il $date';
  }

  @override
  String notifRecurringBody(Object amount, Object account) {
    return 'Addebito di $amount su $account.';
  }

  @override
  String notifGoalTitle(Object name) {
    return '$name: manca un mese';
  }

  @override
  String notifGoalBody(Object amount) {
    return 'Mancano $amount al traguardo.';
  }

  @override
  String homeDemoBanner(Object name) {
    return 'Modalità Demo · vista di $name';
  }

  @override
  String homeLocalBanner(Object name) {
    return 'Modalità locale · vista di $name';
  }

  @override
  String homeViewerSwitched(Object name) {
    return 'Ora vedi l\'app come $name: i conti privati spariscono.';
  }

  @override
  String get homeOffline => 'Sei offline';

  @override
  String get homeReminders => 'Promemoria';

  @override
  String get quickScan => 'Scansiona';

  @override
  String get quickSettle => 'Salda conto';

  @override
  String get quickReport => 'Report';

  @override
  String get quickNetWorth => 'Patrimonio';

  @override
  String get quickReceipts => 'Scontrini';

  @override
  String get quickWhatIf => 'What-If';

  @override
  String homeMonthExpenses(Object month) {
    return 'Spese di $month';
  }

  @override
  String homeVsLastMonth(Object percent) {
    return '$percent rispetto al mese scorso';
  }

  @override
  String get ledgerWhoOwes => 'Chi deve cosa';

  @override
  String get ledgerSettled => 'Siete in pari';

  @override
  String ledgerOwes(Object debtor, Object creditor) {
    return '$debtor deve a $creditor';
  }

  @override
  String get txEmptyTitle => 'Nessun movimento';

  @override
  String get txEmptyMessage => 'Registra la prima spesa in pochi secondi.';

  @override
  String get goalsEmptyTitle => 'Nessun obiettivo';

  @override
  String get goalsEmptyMessage =>
      'Crea un salvadanaio per auto, casa o viaggi.';

  @override
  String get goalsCreate => 'Crea obiettivo';

  @override
  String get txErrorAmount => 'Inserisci un importo';

  @override
  String get txErrorAccount => 'Scegli il conto';

  @override
  String get txErrorCategory => 'Scegli la macroarea';

  @override
  String get txSettlementMerchant => 'Pareggio conti';

  @override
  String txGoalWithdrawalMerchant(Object goal) {
    return 'Prelievo da $goal';
  }

  @override
  String txGoalDepositMerchant(Object goal) {
    return 'Versamento su $goal';
  }

  @override
  String get txMarketValueMerchant => 'Aggiornamento valore di mercato';

  @override
  String get txAdjustmentMerchant => 'Rettifica saldo';

  @override
  String get txUpdated => 'Movimento aggiornato';

  @override
  String txSaved(Object kind, Object amount) {
    return 'Movimento salvato · $kind $amount';
  }

  @override
  String get commonUndo => 'Annulla';

  @override
  String txSaveFailed(Object error) {
    return 'Impossibile salvare: $error';
  }

  @override
  String txConvertTitle(Object title) {
    return 'Converti \"$title\"';
  }

  @override
  String get txEditTitle => 'Modifica movimento';

  @override
  String get txNewTitle => 'Nuovo movimento';

  @override
  String txConvertEstimate(Object min, Object max) {
    return 'Stima: $min – $max';
  }

  @override
  String get txScanReceipt => 'Scansiona scontrino';

  @override
  String get txTransferShort => 'Giroconto';

  @override
  String get txCategoryOptional => 'Categoria (opzionale)';

  @override
  String get txIntoAccount => 'Su conto';

  @override
  String get txChargedAccount => 'Conto impattato';

  @override
  String get commonDate => 'Data';

  @override
  String get txType => 'Tipologia';

  @override
  String get txIndividual => 'Individuale';

  @override
  String get txShared => 'Di coppia';

  @override
  String get txMerchant => 'Esercente o descrizione';

  @override
  String get txNote => 'Nota (opzionale)';

  @override
  String get txFixedHint =>
      'Bollette, affitto, rate: esclusa dalla spesa variabile';

  @override
  String get commonSaving => 'Salvataggio…';

  @override
  String get txSplitRule => 'Regola di ripartizione';

  @override
  String txShareOf(Object name) {
    return 'Quota di $name (€)';
  }

  @override
  String get txNoAccounts =>
      'Nessun conto disponibile: aggiungine uno dalle Impostazioni.';

  @override
  String get txOtherDate => 'Altra data';

  @override
  String get txFab => 'Movimento';

  @override
  String get txSearch => 'Cerca';

  @override
  String get receiptsArchiveTitle => 'Archivio scontrini';

  @override
  String get analyticsTitle => 'Analisi';

  @override
  String get txSearchHint => 'Cerca esercente, nota, categoria…';

  @override
  String get txNoResults => 'Nessun risultato';

  @override
  String get txNoneYet => 'Ancora nessun movimento';

  @override
  String get txNoResultsHint => 'Prova a cambiare i filtri di ricerca.';

  @override
  String get txNoneYetHint => 'Registra la prima spesa in meno di 5 secondi.';

  @override
  String get txAddExpense => 'Aggiungi spesa';

  @override
  String get txDeleted => 'Movimento eliminato';

  @override
  String get txFilterAll => 'Tutti';

  @override
  String get txFilterMine => 'Miei';

  @override
  String get txFilterReset => 'Azzera';

  @override
  String get txFilterAllCategories => 'Tutte le macroaree';

  @override
  String get txFilterAccount => 'Conto';

  @override
  String get txFilterAllAccounts => 'Tutti i conti';

  @override
  String txJointAccountName(Object name) {
    return '$name (cointestato)';
  }

  @override
  String get txFilterPeriod => 'Periodo';

  @override
  String get txFilterAllTime => 'Tutto il periodo';

  @override
  String get txDetailTitle => 'Dettaglio movimento';

  @override
  String get txUnavailable => 'Movimento non disponibile';

  @override
  String get txUnavailableHint =>
      'Potrebbe essere stato eliminato o non è visibile.';

  @override
  String get txTo => 'Verso';

  @override
  String get txPartnerAccount => 'Conto del partner';

  @override
  String get txReceivedBy => 'Ricevuto da';

  @override
  String get txPaidBy => 'Pagato da';

  @override
  String get txVariableExpense => 'Spesa variabile';

  @override
  String get txNoteLabel => 'Nota';

  @override
  String txCoupleExpenseWith(Object rule) {
    return 'Spesa di coppia · $rule';
  }

  @override
  String get txSharesFrozen =>
      'Le quote sono congelate al momento della spesa.';

  @override
  String get txReceiptAttached => 'Scontrino allegato';

  @override
  String txWarrantyUntil(Object date) {
    return 'Garanzia fino al $date';
  }

  @override
  String get txFromRecurring => 'Generato da una spesa ricorrente';

  @override
  String get txLinkedGoal => 'Obiettivo collegato';

  @override
  String get txFromScheduled => 'Convertita da una spesa programmata';

  @override
  String get commonEdit => 'Modifica';

  @override
  String get txDeleteConfirm => 'Eliminare il movimento?';

  @override
  String get txDeleteMessage =>
      'Il saldo dei conti e il bilancio di coppia verranno ricalcolati.';

  @override
  String get txDeleteScheduledMessage =>
      'Il saldo dei conti e il bilancio di coppia verranno ricalcolati e la spesa programmata tornerà da registrare nel calendario.';

  @override
  String get budgetIncludesBothExtras => 'Include 13ª e 14ª spalmate';

  @override
  String get budgetIncludesExtra => 'Include la mensilità extra spalmata';

  @override
  String budgetGoalBy(Object month) {
    return 'Entro $month';
  }

  @override
  String get budgetDueThisMonth => 'In scadenza questo mese';

  @override
  String budgetProvisionMonths(Object months) {
    return 'Accantonamento su $months mesi';
  }

  @override
  String get budgetRecordedThisMonth => 'Registrata questo mese';

  @override
  String get goalsFab => 'Obiettivo';

  @override
  String get goalsTitle => 'Obiettivi & PAC';

  @override
  String get netWorthTitle => 'Patrimonio netto';

  @override
  String get whatIfTitle => 'Simulatore What-If';

  @override
  String whatIfTeaser(Object amount) {
    return '\"Se risparmio $amount in più al mese, quando compro l\'auto?\"';
  }

  @override
  String get goalsInPots => 'Nei salvadanai';

  @override
  String get goalsEmptyLong =>
      'Auto, anticipo casa, fondo emergenza, viaggi: date un nome e una data ai vostri sogni.';

  @override
  String get goalsCouple => 'Di coppia';

  @override
  String goalsPersonalOf(Object name) {
    return 'Personali di $name';
  }

  @override
  String get goalsAchieved => 'Traguardi raggiunti';

  @override
  String get goalHealthCompleted => 'Raggiunto';

  @override
  String get goalHealthOnTrack => 'In linea';

  @override
  String get goalHealthBehind => 'In ritardo';

  @override
  String get goalHealthOverdue => 'Scaduto';

  @override
  String get goalCompleted => 'Completato';

  @override
  String goalByWhen(Object month, Object countdown) {
    return 'Entro $month · $countdown';
  }

  @override
  String goalOf(Object amount) {
    return 'di $amount';
  }

  @override
  String goalMonthlyPlanned(Object amount) {
    return '$amount/mese pianificati';
  }

  @override
  String get goalUnavailable => 'Obiettivo non disponibile';

  @override
  String get goalUnavailableHint =>
      'Potrebbe essere stato eliminato o essere privato.';

  @override
  String get goalDeleteConfirm => 'Eliminare l\'obiettivo?';

  @override
  String get goalDeleteMessage =>
      'I versamenti restano nello storico dei conti.';

  @override
  String goalOfMissing(Object target, Object missing) {
    return 'di $target · mancano $missing';
  }

  @override
  String get goalDeposit => 'Versa';

  @override
  String get goalWithdraw => 'Preleva';

  @override
  String goalPersonalOf(Object name) {
    return 'Personale di $name';
  }

  @override
  String get goalDeadline => 'Scadenza';

  @override
  String get goalPlannedMonthly => 'Quota mensile';

  @override
  String get goalRequiredMonthly => 'Quota necessaria';

  @override
  String get goalProjected => 'Arrivo stimato';

  @override
  String goalContributions(Object count) {
    return 'Versamenti ($count)';
  }

  @override
  String get goalNoContributions => 'Nessun versamento';

  @override
  String goalInitialIncluded(Object amount) {
    return 'Include $amount già accantonati alla creazione.';
  }

  @override
  String goalWithdrawFrom(Object name) {
    return 'Preleva da $name';
  }

  @override
  String goalDepositTo(Object name) {
    return 'Versa su $name';
  }

  @override
  String goalWithdrawHint(Object saved) {
    return 'Il denaro torna disponibile sul conto scelto (accantonati: $saved).';
  }

  @override
  String get goalDepositHint =>
      'Il denaro viene accantonato nel salvadanaio e sottratto alla liquidità del conto.';

  @override
  String get commonAmount => 'Importo';

  @override
  String goalWithdrawTooMuch(Object saved) {
    return 'Puoi prelevare al massimo $saved.';
  }

  @override
  String get goalReachedTitle => 'Obiettivo raggiunto!';

  @override
  String goalReachedMessage(Object name, Object amount) {
    return '\"$name\" è completo: $amount messi da parte. Che soddisfazione!';
  }

  @override
  String get goalWithdrawDone => 'Prelievo registrato';

  @override
  String get goalDepositDone => 'Versamento registrato';

  @override
  String get goalFormRequired => 'Inserisci nome e importo obiettivo';

  @override
  String get goalFormEdit => 'Modifica obiettivo';

  @override
  String get goalFormNew => 'Nuovo obiettivo';

  @override
  String get goalFormName => 'Nome obiettivo';

  @override
  String get goalFormNameHint => 'es. Auto usata senza finanziamento';

  @override
  String get goalFormTarget => 'Obiettivo';

  @override
  String get goalFormInitialEdit => 'Già messo da parte (iniziale)';

  @override
  String get goalFormInitial => 'Già messo da parte';

  @override
  String get goalFormDate => 'Data obiettivo';

  @override
  String get goalFormPrivateHint =>
      'Il partner non lo vede (perfetto per un regalo a sorpresa)';

  @override
  String goalFormRequiredMonthly(Object amount) {
    return 'Per arrivarci servono $amount al mese';
  }

  @override
  String get goalFormEngineHint =>
      'Il motore di reverse budgeting li accantona prima di calcolare il budget libero.';

  @override
  String get goalFormCustomPlan => 'Imposta una quota mensile diversa';

  @override
  String get goalFormMonthly => 'Quota mensile';

  @override
  String get goalFormIcon => 'Icona';

  @override
  String get goalFormColor => 'Colore';

  @override
  String get goalFormPriority => 'Priorità';

  @override
  String get goalPriorityHigh => 'Alta';

  @override
  String get goalPriorityMedium => 'Media';

  @override
  String get goalPriorityLow => 'Bassa';

  @override
  String get goalFormSave => 'Salva modifiche';

  @override
  String budgetTitle(Object scope) {
    return 'Reverse budgeting · $scope';
  }

  @override
  String get budgetSubtitle =>
      'Prima gli obiettivi, poi quello che resta da spendere.';

  @override
  String get budgetIncome => 'Entrate mensili';

  @override
  String get budgetFixed => 'Spese fisse e ricorrenti';

  @override
  String get budgetAutoInvest => 'Investimenti automatici';

  @override
  String get budgetGoals => 'Accantonamento obiettivi';

  @override
  String get budgetScheduled => 'Spese programmate';

  @override
  String get budgetFree => 'Budget libero spendibile';

  @override
  String get budgetSpent => 'Già speso (variabili) questo mese';

  @override
  String get budgetExpected => 'Spesa variabile attesa';

  @override
  String get budgetPacTitle => 'Surplus investibile (Capacità PAC)';

  @override
  String budgetPacHint(Object percent, Object amount) {
    return 'Al netto della spesa attesa e di un cuscinetto del $percent ($amount)';
  }

  @override
  String get budgetPrivateExcluded =>
      'I conti privati del partner non sono inclusi.';

  @override
  String budgetOfIncome(Object percent) {
    return '$percent delle entrate';
  }

  @override
  String get budgetNoItems => 'Nessuna voce';

  @override
  String netWorthOf(Object scope) {
    return 'Patrimonio netto · $scope';
  }

  @override
  String netWorthVsLastMonth(Object amount) {
    return '$amount vs mese scorso';
  }

  @override
  String netWorthIn12Months(Object amount) {
    return '$amount in 12 mesi';
  }

  @override
  String get netWorthPartialNote =>
      'I conti privati del partner non sono inclusi; per i conti \"Solo saldo\" lo storico è stimato.';

  @override
  String get netWorthLiquidity => 'Liquidità conti';

  @override
  String get netWorthGoals => 'Salvadanai obiettivi';

  @override
  String get netWorthInvestments => 'PAC e investimenti';

  @override
  String get netWorthDebts => 'Debiti';

  @override
  String get whatIfEmpty => 'Nessun obiettivo da simulare';

  @override
  String get whatIfEmptyHint => 'Crea prima un obiettivo di risparmio.';

  @override
  String whatIfQuestion(Object name) {
    return 'Se cambio il risparmio mensile per \"$name\" di…';
  }

  @override
  String whatIfDelta(Object amount) {
    return '$amount / mese';
  }

  @override
  String get whatIfMonthsAhead => 'Mesi di anticipo';

  @override
  String get whatIfMonthsLate => 'Mesi di ritardo';

  @override
  String get whatIfTooLow => 'Quota troppo bassa';

  @override
  String whatIfFinish(Object month) {
    return 'Traguardo: $month';
  }

  @override
  String get whatIfPacLeft => 'Resta per il PAC';

  @override
  String whatIfBefore(Object amount) {
    return 'Prima: $amount/mese';
  }

  @override
  String get whatIfCurrent => 'Quota attuale';

  @override
  String get whatIfNew => 'Nuova quota';

  @override
  String get whatIfMonthsNeeded => 'Mesi necessari';

  @override
  String get whatIfDeadline => 'Scadenza obiettivo';

  @override
  String get whatIfMeets =>
      'Con questa quota raggiungete l\'obiettivo entro la data prevista.';

  @override
  String get whatIfMisses =>
      'Con questa quota sforate la data prevista: valutate di spostarla o aumentare la quota.';

  @override
  String get whatIfPacWarning =>
      'Attenzione: la quota supera il surplus investibile in sicurezza.';

  @override
  String get eventSalary => 'Stipendio';

  @override
  String get eventExtraSalary => 'Mensilità extra';

  @override
  String get eventRecurring => 'Addebito ricorrente';

  @override
  String get eventTransfer => 'Trasferimento programmato';

  @override
  String get eventScheduled => 'Spesa programmata';

  @override
  String get eventUncertain => 'Spesa da definire';

  @override
  String get eventGoalDeadline => 'Scadenza obiettivo';

  @override
  String get eventWarranty => 'Fine garanzia';

  @override
  String eventWarrantyTitle(Object item) {
    return 'Garanzia · $item';
  }

  @override
  String get eventJointAccount => 'Conto cointestato';

  @override
  String get calendarPlan => 'Pianifica';

  @override
  String get calendarWeekView => 'Vista settimanale';

  @override
  String get calendarMonthView => 'Vista mensile';

  @override
  String get calendarDay => 'Giorno';

  @override
  String get calendarUpcoming => 'Prossimi';

  @override
  String get calendarForecast => 'Previsione';

  @override
  String get calendarFormatMonth => 'Mese';

  @override
  String get calendarFormatTwoWeeks => '2 settimane';

  @override
  String get calendarFormatWeek => 'Settimana';

  @override
  String get calendarQuietDay => 'Giornata tranquilla';

  @override
  String get calendarQuietDayHint => 'Nessuna scadenza né movimento.';

  @override
  String get calendarRecorded => 'Movimenti registrati';

  @override
  String get calendarNoEvents => 'Nessun evento nei prossimi 90 giorni';

  @override
  String calendarMonthOutflows(Object amount) {
    return 'Uscite $amount';
  }

  @override
  String get calendarProjectedTitle => 'Liquidità prevista · 60 giorni';

  @override
  String get calendarProjectedHint =>
      'Linea piena: stima prudenziale (massimo delle spese da definire). Tratteggio: scenario ottimistico.';

  @override
  String get calendarNoLiquid => 'Nessun conto liquido in questo ambito';

  @override
  String calendarLowestPoint(Object amount, Object date) {
    return 'Punto più basso: $amount il $date';
  }

  @override
  String eventBy(Object date) {
    return 'entro $date';
  }

  @override
  String get eventRecorded => 'Registrato';

  @override
  String get eventToDefine => 'Da definire';

  @override
  String get scheduledUnavailable => 'Spesa non disponibile';

  @override
  String scheduledInMonth(Object month) {
    return 'Nel mese di $month';
  }

  @override
  String get scheduledPastDate => 'Data passata';

  @override
  String get scheduledUncertainAmount => 'Importo da definire';

  @override
  String get scheduledFixedAmount => 'Importo certo';

  @override
  String get scheduledPrudent => 'Stima prudenziale';

  @override
  String get scheduledToDecide => 'Da decidere';

  @override
  String get scheduledPaidBy => 'A carico di';

  @override
  String scheduledDaysBefore(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni prima',
      one: '1 giorno prima',
      zero: 'Il giorno stesso',
    );
    return '$_temp0';
  }

  @override
  String get scheduledRecordedTitle => 'Spesa registrata';

  @override
  String scheduledUnderEstimate(Object amount) {
    return 'Hai speso $amount in meno della stima prudenziale.';
  }

  @override
  String scheduledOverEstimate(Object amount) {
    return 'Hai superato la stima di $amount: il budget è già aggiornato.';
  }

  @override
  String get scheduledConvert => 'Converti la stima nella spesa reale';

  @override
  String get scheduledMarkPaid => 'Registra come pagata';

  @override
  String get scheduledCancelConfirm => 'Annullare la spesa?';

  @override
  String get scheduledCancelMessage =>
      'Non verrà più considerata nelle previsioni (potrai ripristinarla).';

  @override
  String get scheduledCancel => 'Annulla spesa';

  @override
  String get scheduledRestore => 'Ripristina nelle previsioni';

  @override
  String scheduledRecordedOn(Object date, Object amount) {
    return 'Registrata il $date per $amount';
  }

  @override
  String get scheduledDeleteConfirm => 'Eliminare definitivamente?';

  @override
  String get scheduledDeleteMessage => 'La spesa programmata verrà rimossa.';

  @override
  String get scheduledFormRequired => 'Inserisci titolo e importo';

  @override
  String get scheduledFormEdit => 'Modifica spesa programmata';

  @override
  String get scheduledFormNew => 'Pianifica una spesa';

  @override
  String get scheduledFormHint =>
      'Verrà accantonata nella previsione di liquidità e nel budget.';

  @override
  String get scheduledFormWhat => 'Cosa?';

  @override
  String get scheduledFormWhatHint => 'es. Viaggio estivo, revisione auto…';

  @override
  String scheduledFormRange(Object min, Object max) {
    return 'Range stimato: $min – $max';
  }

  @override
  String scheduledFormScale(Object max) {
    return 'Scala fino a $max';
  }

  @override
  String get scheduledFormIncreaseScale => 'Aumenta scala';

  @override
  String scheduledFormEngineHint(Object max) {
    return 'Il motore previsionale accantona la stima prudenziale ($max) e ti ricorderà di convertirla nella spesa reale.';
  }

  @override
  String get scheduledFormWholeMonth => 'Data non precisa (tutto il mese)';

  @override
  String get scheduledFormWholeMonthHint =>
      'Es. \"ad agosto\", senza un giorno preciso';

  @override
  String get scheduledFormAccount => 'Conto da cui uscirà (opzionale)';

  @override
  String get scheduledFormDontKnow => 'Non so ancora';

  @override
  String scheduledFormSplitRule(Object rule) {
    return 'Ripartita con la regola $rule';
  }

  @override
  String get scheduledFormNotes => 'Note (opzionale)';

  @override
  String get coupleInviteTooltip => 'Invita / codice coppia';

  @override
  String get coupleTabLedger => 'Bilancio';

  @override
  String inviteLinked(Object a, Object b) {
    return '$a e $b sono collegati';
  }

  @override
  String get inviteWaiting => 'In attesa che il partner si unisca';

  @override
  String get inviteCopied => 'Codice copiato';

  @override
  String get inviteCopy => 'Copia';

  @override
  String get inviteRegenerated => 'Nuovo codice generato';

  @override
  String get inviteRegenerate => 'Rigenera';

  @override
  String get inviteCloudHint =>
      'Il partner deve installare FinCouple, scegliere \"Sincronizza con il partner\" e unirsi con questo codice.';

  @override
  String inviteLocalHint(Object mode) {
    return 'Sei in modalità $mode: il pairing tra telefoni richiede la modalità Cloud (Impostazioni → Sincronizzazione).';
  }

  @override
  String get ledgerNotPaired => 'Il partner non si è ancora unito';

  @override
  String get ledgerNotPairedHint =>
      'Condividi il codice invito per iniziare a dividere le spese.';

  @override
  String get ledgerShowCode => 'Mostra codice';

  @override
  String get ledgerSettleUp => 'Salda il conto';

  @override
  String ledgerLastSettlement(Object when, Object amount) {
    return 'Ultimo pareggio: $when · $amount';
  }

  @override
  String ledgerMonthShared(Object month) {
    return 'Spese di coppia di $month';
  }

  @override
  String ledgerPaidBy(Object name) {
    return 'Pagato da $name';
  }

  @override
  String get ledgerFromJoint => 'Dal conto cointestato';

  @override
  String get ledgerEmpty => 'Nessuna spesa condivisa da un conto personale';

  @override
  String ledgerItemSettled(Object name, Object when) {
    return '$name ha saldato · $when';
  }

  @override
  String ledgerItemShared(Object payer, Object other, Object amount) {
    return 'Pagata da $payer · quota di $other $amount';
  }

  @override
  String get ledgerChooseAccount => 'Scegli il conto da cui parte il bonifico';

  @override
  String get ledgerEvenTitle => 'Conti in pari!';

  @override
  String get ledgerEvenMessage => 'Il bonifico di pareggio è stato registrato.';

  @override
  String get ledgerPartialDone => 'Pareggio parziale registrato';

  @override
  String ledgerSendsTransfer(Object debtor, Object creditor) {
    return '$debtor invia un bonifico a $creditor.';
  }

  @override
  String ledgerFromAccountOf(Object name) {
    return 'Dal conto di $name';
  }

  @override
  String ledgerToAccountOf(Object name) {
    return 'Al conto di $name';
  }

  @override
  String ledgerCreditorPrivate(Object name) {
    return 'I conti di $name sono privati: l\'accredito verrà registrato senza conto.';
  }

  @override
  String ledgerOnlyDebtor(Object name) {
    return 'Solo $name può registrare il bonifico dal proprio conto.';
  }

  @override
  String get ledgerRecording => 'Registrazione…';

  @override
  String ledgerRecordTransfer(Object amount) {
    return 'Registra bonifico di $amount';
  }

  @override
  String get shoppingAddHint => 'Aggiungi alla lista…';

  @override
  String get shoppingEmpty => 'Lista vuota';

  @override
  String get shoppingEmptyHint =>
      'Ciò che aggiungete compare subito sul telefono del partner.';

  @override
  String shoppingAddedBy(Object name) {
    return 'di $name';
  }

  @override
  String get shoppingClearDone => 'Svuota presi';

  @override
  String get shoppingRecord => 'Registra spesa';

  @override
  String get wishlistEmpty => 'La vostra wishlist è vuota';

  @override
  String get wishlistEmptyHint =>
      'Annotate acquisti per la casa o idee regalo: si trasformano in un obiettivo o in una spesa con un tocco.';

  @override
  String wishlistCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count desideri in lista',
      one: '1 desiderio in lista',
    );
    return '$_temp0';
  }

  @override
  String get wishlistDone => 'Realizzati';

  @override
  String get wishlistFab => 'Desiderio';

  @override
  String wishlistSurpriseFor(Object name) {
    return 'Regalo a sorpresa per $name';
  }

  @override
  String wishlistAddedBy(Object name) {
    return 'Aggiunto da $name';
  }

  @override
  String get wishlistBecameGoal => 'Diventato obiettivo';

  @override
  String get wishlistBought => 'Acquistato';

  @override
  String get wishlistToGoal => 'Trasforma in obiettivo';

  @override
  String get wishlistRecordPurchase => 'Registra acquisto';

  @override
  String get wishlistNameRequired => 'Dai un nome al desiderio';

  @override
  String get wishlistNew => 'Nuovo desiderio';

  @override
  String get wishlistEdit => 'Modifica desiderio';

  @override
  String get wishlistForUs => 'Per noi';

  @override
  String wishlistGiftFor(Object name) {
    return 'Regalo per $name';
  }

  @override
  String wishlistHiddenFrom(Object name) {
    return '$name non vedrà questo elemento.';
  }

  @override
  String get wishlistWhat => 'Cosa desiderate?';

  @override
  String get wishlistEstimate => 'Costo stimato';

  @override
  String get wishlistNotes => 'Note o link (opzionale)';

  @override
  String wishlistEstimateValue(Object amount) {
    return 'Stima: $amount';
  }

  @override
  String scanFailed(Object error) {
    return 'Scansione non riuscita: $error';
  }

  @override
  String get scanArchive => 'Archivio';

  @override
  String get scanHeadline => 'Totale, data, esercente e macroarea in un attimo';

  @override
  String get scanPrivacy =>
      'Il riconoscimento del testo avviene interamente sul telefono con Google ML Kit: gratuito e privato. Potrai sempre correggere i dati prima di salvare.';

  @override
  String get scanTakePhoto => 'Scatta una foto';

  @override
  String get scanTakePhotoHint =>
      'Appoggia lo scontrino su una superficie scura e ben illuminata';

  @override
  String get scanGallery => 'Scegli dalla galleria';

  @override
  String get scanGalleryHint => 'Anche screenshot di fatture e ricevute online';

  @override
  String get scanReading => 'Leggo lo scontrino…';

  @override
  String get scanReadingHint => 'Estraggo totale, data ed esercente';

  @override
  String get scanCropTitle => 'Ritaglia lo scontrino';

  @override
  String get scanCropDone => 'Fatto';

  @override
  String get receiptDefaultTitle => 'Scontrino';

  @override
  String get reviewNothing => 'Nessuna scansione da revisionare';

  @override
  String get reviewTitle => 'Conferma scontrino';

  @override
  String get reviewCheckFields => 'Controlla importo e conto';

  @override
  String get reviewSavedTitle => 'Scontrino archiviato';

  @override
  String reviewSavedWarranty(Object date) {
    return 'Ti ricorderemo la fine della garanzia il $date.';
  }

  @override
  String reviewSavedAmount(Object amount, Object account) {
    return '$amount registrati su $account.';
  }

  @override
  String get reviewSaving => 'Archivio lo scontrino…';

  @override
  String get reviewNotRecognized => 'Testo non riconosciuto';

  @override
  String get reviewRecognized => 'Dati riconosciuti';

  @override
  String get reviewManual =>
      'Inserisci i dati a mano: la foto resta comunque in archivio.';

  @override
  String reviewConfidence(Object percent) {
    return 'Affidabilità $percent · controlla prima di salvare.';
  }

  @override
  String reviewSuggestedCategory(Object category) {
    return 'Macroarea (suggerita: $category)';
  }

  @override
  String get reviewWarranty => 'Promemoria garanzia';

  @override
  String get reviewWarrantySuggested =>
      'Sembra un prodotto con garanzia legale';

  @override
  String get reviewWarrantyHint => 'Elettronica, elettrodomestici…';

  @override
  String reviewMonths(Object months) {
    return '$months mesi';
  }

  @override
  String reviewWarrantyExpiry(Object date) {
    return 'Scadenza: $date';
  }

  @override
  String get reviewSave => 'Salva spesa e scontrino';

  @override
  String get reviewRawText => 'Testo riconosciuto';

  @override
  String get reviewCloudNote =>
      'La foto compressa resta in locale su questo telefono; importo, esercente, testo OCR e garanzia si sincronizzano con il partner su Firestore.';

  @override
  String get receiptTotal => 'Totale';

  @override
  String get receiptMerchant => 'Esercente';

  @override
  String get reviewDateMissing => 'Data non trovata: impostata a oggi';

  @override
  String get reviewDateRead => 'Data letta dallo scontrino';

  @override
  String get reviewWhichAccount => 'Quale liquidità diminuire?';

  @override
  String get receiptUnavailable => 'Scontrino non disponibile';

  @override
  String get receiptPhotoUnavailable =>
      'Foto non disponibile su questo telefono';

  @override
  String get receiptLoadingPhoto => 'Carico la foto…';

  @override
  String get receiptArchivedBy => 'Archiviato da';

  @override
  String receiptWarrantyMonths(Object months) {
    return 'Garanzia $months mesi';
  }

  @override
  String get receiptExpired => 'Scaduta';

  @override
  String receiptExpiresOn(Object date) {
    return 'Scade il $date';
  }

  @override
  String receiptLinkedTx(Object title, Object account) {
    return 'Movimento collegato: $title · $account';
  }

  @override
  String get receiptOcrText => 'Testo OCR';

  @override
  String get receiptDeleteConfirm => 'Eliminare lo scontrino?';

  @override
  String get receiptDeleteMessage =>
      'Il movimento collegato resterà nello storico.';

  @override
  String get receiptDelete => 'Elimina scontrino';

  @override
  String get receiptsSearchHint => 'Cerca esercente, prodotto, data…';

  @override
  String receiptsWarrantiesExpiring(Object count) {
    return 'Garanzie ($count in scadenza)';
  }

  @override
  String get receiptsWithWarranty => 'Con garanzia';

  @override
  String get receiptsEmpty => 'Archivio vuoto';

  @override
  String get receiptsEmptyHint =>
      'Scansiona il primo scontrino: verrà salvato qui con la sua garanzia.';

  @override
  String receiptsWarrantyExpiring(Object when) {
    return 'Garanzia in scadenza $when';
  }

  @override
  String get receiptsWarrantyExpired => 'Garanzia scaduta';

  @override
  String get exportPeriodMonth => 'Mese corrente';

  @override
  String get exportPeriodThreeMonths => 'Ultimi 3 mesi';

  @override
  String get exportPeriodYear => 'Anno in corso';

  @override
  String get exportPeriodAll => 'Tutto lo storico';

  @override
  String get exportColDate => 'Data';

  @override
  String get exportColType => 'Tipo';

  @override
  String get exportColSubcategory => 'Sottocategoria';

  @override
  String get exportColSplit => 'Ripartizione';

  @override
  String exportColShare(Object name) {
    return 'Quota $name';
  }

  @override
  String get exportColFixed => 'Fissa';

  @override
  String get commonYes => 'Sì';

  @override
  String get commonNo => 'No';

  @override
  String get exportSheetTransactions => 'Movimenti';

  @override
  String get exportSheetMonthly => 'Mensile';

  @override
  String get exportSheetCategories => 'Macroaree';

  @override
  String get exportSheetAccounts => 'Conti';

  @override
  String get exportColMonth => 'Mese';

  @override
  String get exportColFixedPlural => 'Fisse';

  @override
  String get exportColVariable => 'Variabili';

  @override
  String get exportColSavings => 'Risparmio';

  @override
  String get exportColSavingsRate => 'Tasso di risparmio';

  @override
  String get exportColRate => 'Tasso';

  @override
  String get exportColShareOfExpenses => '% delle uscite';

  @override
  String get exportColShareOfIncome => '% delle entrate';

  @override
  String get exportColGoal => 'Obiettivo';

  @override
  String get exportColSaved => 'Accantonato';

  @override
  String get exportColProgress => 'Avanzamento';

  @override
  String get exportColOwner => 'Titolare';

  @override
  String get exportColVisibility => 'Visibilità';

  @override
  String get exportColBalance => 'Saldo';

  @override
  String get exportPdfTitle => 'Report FinCouple';

  @override
  String get exportPdfHeader => 'FinCouple - Report finanziario';

  @override
  String exportPdfFooter(Object date, Object page, Object pages) {
    return 'Generato il $date - pagina $page/$pages';
  }

  @override
  String exportPdfPeriod(Object from, Object to) {
    return 'Periodo: $from - $to';
  }

  @override
  String get exportVariableCosts => 'Spese variabili';

  @override
  String get exportFixedShare => 'Fisse / totale';

  @override
  String get exportPdfByCategory => 'Spese per macroarea';

  @override
  String get exportPdfMonthly => 'Andamento mensile';

  @override
  String exportPdfTruncated(Object count) {
    return 'Ultimi $count movimenti: l\'elenco completo è nell\'export CSV o Excel.';
  }

  @override
  String exportShareSubject(Object period) {
    return 'Report FinCouple · $period';
  }

  @override
  String exportShareTitle(Object format) {
    return 'Esporta $format';
  }

  @override
  String get analyticsScreenTitle => 'Analisi & Report';

  @override
  String exportPrintFailed(Object error) {
    return 'Stampa non disponibile: $error';
  }

  @override
  String exportFailed(Object error) {
    return 'Esportazione non riuscita: $error';
  }

  @override
  String get exportTitle => 'Esporta i dati';

  @override
  String exportScope(Object scope) {
    return 'Ambito: $scope · solo i dati che puoi vedere';
  }

  @override
  String get exportPrint => 'Anteprima e stampa PDF';

  @override
  String get exportPrintHint => 'Dialogo di stampa nativo (AirPrint / Android)';

  @override
  String get exportCsvHint => 'Testo separato, si apre con Excel e Numbers';

  @override
  String get exportXlsxHint =>
      'Fogli: Movimenti, Mensile, Macroaree, Obiettivi, Conti';

  @override
  String get exportPdfHint =>
      'Report impaginato con KPI, macroaree e movimenti';

  @override
  String get analyticsFixedVsVariable => 'Spese fisse vs variabili';

  @override
  String analyticsFixedAmount(Object amount, Object percent) {
    return 'Fisse $amount ($percent)';
  }

  @override
  String analyticsVariableAmount(Object amount) {
    return 'Variabili $amount';
  }

  @override
  String analyticsInvested(Object amount) {
    return 'Investiti e accantonati: $amount';
  }

  @override
  String get analyticsWhereMoneyGoes => 'Dove finiscono i soldi';

  @override
  String get analyticsWhereMoneyGoesHint =>
      'Quota di ogni macroarea sulle uscite e sul reddito del mese';

  @override
  String get analyticsNoExpenses => 'Nessuna spesa in questo mese';

  @override
  String get analyticsLastSixMonths => 'Ultimi 6 mesi';

  @override
  String get analyticsVsPrevious => 'Confronto con il mese precedente';

  @override
  String get analyticsTopMerchants => 'Esercenti principali';

  @override
  String analyticsShares(Object expenses, Object income) {
    return '$expenses uscite · $income reddito';
  }

  @override
  String get analyticsNew => 'nuova';

  @override
  String get demoAccBrokerage => 'Conto titoli PAC';

  @override
  String get demoAccCarLoan => 'Finanziamento auto';

  @override
  String get demoIncomeLessons => 'Lezioni private';

  @override
  String get demoRent => 'Affitto';

  @override
  String get demoUtilities => 'Luce e gas';

  @override
  String get demoFiber => 'Internet fibra';

  @override
  String get demoPhone => 'Telefono';

  @override
  String get demoCarInsurance => 'Assicurazione auto';

  @override
  String get demoHouseShare => 'Quota conto casa';

  @override
  String get demoEtfPlan => 'PAC ETF mondo';

  @override
  String get demoCarLoanPayment => 'Rata finanziamento auto';

  @override
  String get demoSavingsTransfer => 'Accantonamento deposito';

  @override
  String get demoGoalCar => 'Auto usata senza finanziamento';

  @override
  String get demoGoalEmergency => 'Fondo emergenza di coppia';

  @override
  String get demoGoalHouse => 'Anticipo casa';

  @override
  String get demoGoalPhoto => 'Corso di fotografia';

  @override
  String get demoGoalBike => 'Bici da corsa';

  @override
  String get demoGoalAnniversary => 'Regalo anniversario';

  @override
  String get demoGoalGreece => 'Vacanza in Grecia';

  @override
  String get demoLocalMarket => 'Mercato rionale';

  @override
  String get demoSushiDelivery => 'Delivery sushi';

  @override
  String get demoPharmacy => 'Farmacia comunale';

  @override
  String get demoAtm => 'Prelievo bancomat';

  @override
  String get demoCardTopUp => 'Ricarica carta';

  @override
  String get demoPacRevaluation => 'Rivalutazione PAC';

  @override
  String get demoMarketValueNote => 'Valore di mercato aggiornato';

  @override
  String get demoMonthEndSettle => 'Pareggio di fine mese';

  @override
  String get demoWasher => 'Lavatrice 9 kg classe A';

  @override
  String get demoHeadphones => 'Cuffie Bluetooth';

  @override
  String get demoSummerTrip => 'Viaggio estivo in Puglia';

  @override
  String get demoSummerTripNote => 'Non ancora prenotato: volo + masseria';

  @override
  String get demoMomGift => 'Regalo compleanno mamma';

  @override
  String get demoAnniversaryDinner => 'Cena anniversario';

  @override
  String get demoCarService => 'Revisione auto';

  @override
  String get demoDentist => 'Dentista (pulizia + otturazione)';

  @override
  String get demoCarTax => 'Bollo auto';

  @override
  String get demoBoiler => 'Manutenzione caldaia';

  @override
  String get demoRobotVacuum => 'Robot aspirapolvere';

  @override
  String get demoRobotVacuumNote => 'Con mappatura laser';

  @override
  String get demoEspresso => 'Macchina da caffè espresso';

  @override
  String get demoSofa => 'Divano nuovo per il soggiorno';

  @override
  String get demoForMarcoBirthday => 'Per il compleanno di Marco';

  @override
  String get demoSpaWeekend => 'Weekend alle terme';

  @override
  String get demoSurpriseGiulia => 'Sorpresa per Giulia';

  @override
  String get demoDetergent => 'Detersivo lavatrice';

  @override
  String get demoBakingPaper => 'Carta forno';

  @override
  String get demoCoffeeBeans => 'Caffè in grani';

  @override
  String get demoOliveOil => 'Olio extravergine';

  @override
  String get demoBread => 'Pane integrale';

  @override
  String get languageDemoTitle => 'Tradurre anche i dati demo?';

  @override
  String get languageDemoMessage =>
      'I dati di esempio sono stati creati in un\'altra lingua: possono essere rigenerati nella lingua appena scelta.';

  @override
  String get instrumentEtf => 'ETF';

  @override
  String get instrumentStock => 'Azione';

  @override
  String get instrumentBond => 'Obbligazione';

  @override
  String get instrumentCrypto => 'Crypto / ETC';

  @override
  String get instrumentFund => 'Fondo';

  @override
  String get instrumentOther => 'Altro';

  @override
  String get marketOpen => 'Mercato aperto';

  @override
  String get marketPre => 'Pre-mercato';

  @override
  String get marketAfterHours => 'After-hours';

  @override
  String get marketClosed => 'Mercato chiuso';

  @override
  String get marketUnknown => 'Quotazione non disponibile';

  @override
  String get portfolioTitle => 'Portafoglio titoli';

  @override
  String get portfolioHoldingsValue => 'Controvalore titoli';

  @override
  String get portfolioCash => 'Liquidità non investita';

  @override
  String get portfolioCashAdjust => 'Aggiorna liquidità';

  @override
  String get portfolioCashAdjustHint =>
      'Inserisci la liquidità disponibile sul conto: la differenza viene registrata come rettifica.';

  @override
  String get portfolioCashUpdated => 'Liquidità aggiornata';

  @override
  String get portfolioTotal => 'Valore totale del conto';

  @override
  String get portfolioToday => 'Oggi';

  @override
  String get portfolioGain => 'Plus/minus latente';

  @override
  String get portfolioCostBasis => 'Costo di carico';

  @override
  String get portfolioEmptyTitle => 'Nessuno strumento';

  @override
  String get portfolioEmptyMessage =>
      'Aggiungi ETF, azioni, obbligazioni o crypto: il valore del conto seguirà le quotazioni di mercato.';

  @override
  String get portfolioAdd => 'Aggiungi strumento';

  @override
  String portfolioUpdatedAt(Object time) {
    return 'Prezzi aggiornati · $time';
  }

  @override
  String get portfolioRefreshing => 'Aggiornamento quotazioni…';

  @override
  String get portfolioStale =>
      'Quotazioni non aggiornate: uso l\'ultimo prezzo salvato.';

  @override
  String get portfolioRateLimited =>
      'Troppe richieste alle fonti di mercato: riprovo tra qualche minuto.';

  @override
  String portfolioBalanceOnlyNote(Object name) {
    return 'Conto \"Solo saldo\" di $name: vedi il valore totale, non gli strumenti.';
  }

  @override
  String portfolioPositions(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count strumenti',
      one: '1 strumento',
    );
    return '$_temp0';
  }

  @override
  String get portfolioSourceManual => 'Prezzo manuale';

  @override
  String get portfolioSourceCost => 'Al prezzo di carico';

  @override
  String get portfolioSourceNone => 'Senza prezzo';

  @override
  String get portfolioFxMissing => 'Cambio non disponibile';

  @override
  String get portfolioLiveData => 'Quotazioni: Yahoo Finance, BCE, CoinGecko';

  @override
  String get portfolioQuantity => 'Quantità';

  @override
  String get portfolioQuantityBondHint =>
      'Obbligazioni: valore nominale (es. 10.000)';

  @override
  String get portfolioAvgCost => 'Prezzo medio di carico (PMC)';

  @override
  String get portfolioAvgCostShort => 'PMC';

  @override
  String get portfolioAvgCostHint =>
      'Facoltativo, in euro per quota (commissioni incluse): serve per la plusvalenza.';

  @override
  String get portfolioBondPriceHint =>
      'Obbligazioni: prezzo in % del nominale (es. 98,45)';

  @override
  String get portfolioPrice => 'Prezzo';

  @override
  String portfolioPriceInEur(Object price) {
    return '≈ $price in euro';
  }

  @override
  String get portfolioMarketValue => 'Controvalore';

  @override
  String portfolioQuantityValue(Object quantity) {
    return '$quantity quote';
  }

  @override
  String get holdingSearchHint => 'Cerca per nome, ticker o ISIN';

  @override
  String get holdingSearchEmpty =>
      'Nessun risultato: puoi inserire lo strumento a mano.';

  @override
  String get holdingSearchError =>
      'Ricerca non disponibile: controlla la connessione o inserisci il ticker a mano.';

  @override
  String get holdingSearchSearching => 'Ricerca in corso…';

  @override
  String get holdingManualEntry => 'Inserisci a mano';

  @override
  String get holdingSymbol => 'Ticker / Simbolo';

  @override
  String get holdingSymbolHint =>
      'Es. VWCE.DE, SWDA.MI, AAPL, BTC-EUR (vuoto se non quotato online)';

  @override
  String get holdingName => 'Nome dello strumento';

  @override
  String get holdingType => 'Tipologia';

  @override
  String get holdingCurrency => 'Valuta di quotazione';

  @override
  String get holdingManualPrice => 'Prezzo attuale (manuale)';

  @override
  String get holdingManualPriceHint =>
      'Usato se lo strumento non ha una quotazione online';

  @override
  String get holdingDeductCash => 'Scala il costo dalla liquidità del conto';

  @override
  String get holdingDeductCashHint =>
      'La liquidità scende del costo (quantità × PMC) e il totale del conto non cambia. Disattiva se la posizione non era compresa nel saldo.';

  @override
  String get holdingNew => 'Nuovo strumento';

  @override
  String get holdingEdit => 'Modifica strumento';

  @override
  String holdingSaved(Object name) {
    return '$name aggiunto al portafoglio';
  }

  @override
  String get holdingUpdated => 'Strumento aggiornato';

  @override
  String holdingDeleteConfirm(Object name) {
    return 'Eliminare $name?';
  }

  @override
  String get holdingDeleteMessage =>
      'La posizione esce dal portafoglio. Le compravendite registrate restano tra i movimenti del conto.';

  @override
  String get holdingDeleted => 'Strumento eliminato';

  @override
  String get holdingErrorName =>
      'Inserisci il nome o il ticker dello strumento';

  @override
  String get holdingErrorQuantity => 'Inserisci una quantità maggiore di zero';

  @override
  String get holdingErrorCurrency => 'Valuta non valida (es. EUR, USD)';

  @override
  String holdingErrorDuplicate(Object symbol) {
    return '$symbol è già nel portafoglio: usa \"Acquista\" per aumentare la posizione.';
  }

  @override
  String get holdingBuy => 'Acquista';

  @override
  String get holdingSell => 'Vendi';

  @override
  String get holdingPosition => 'La tua posizione';

  @override
  String get holdingTrades => 'Operazioni';

  @override
  String get holdingNoTrades => 'Nessuna compravendita registrata';

  @override
  String get holdingLastPrice => 'Ultimo prezzo';

  @override
  String tradeBuyTitle(Object name) {
    return 'Acquisto · $name';
  }

  @override
  String tradeSellTitle(Object name) {
    return 'Vendita · $name';
  }

  @override
  String get tradeQuantity => 'Quote';

  @override
  String tradeAvailable(Object quantity) {
    return 'Disponibili: $quantity';
  }

  @override
  String get tradeSellAll => 'Vendi tutto';

  @override
  String get tradePrice => 'Prezzo per quota (€)';

  @override
  String get tradeFees => 'Commissioni (€)';

  @override
  String get tradeTotalBuy => 'Totale da pagare';

  @override
  String get tradeTotalSell => 'Incasso netto';

  @override
  String get tradeFunding => 'Fondi da';

  @override
  String get tradeFundingCash => 'Liquidità del conto';

  @override
  String tradeFundingTransferHint(Object account) {
    return 'Viene registrato anche il giroconto da $account';
  }

  @override
  String get tradeErrorQuantity => 'Quantità non valida';

  @override
  String tradeErrorTooMany(Object quantity) {
    return 'Puoi vendere al massimo $quantity quote';
  }

  @override
  String get tradeErrorPrice => 'Inserisci il prezzo per quota';

  @override
  String tradeSavedBuy(Object quantity, Object name) {
    return 'Acquisto registrato: $quantity quote di $name';
  }

  @override
  String tradeSavedSell(Object quantity, Object name) {
    return 'Vendita registrata: $quantity quote di $name';
  }

  @override
  String tradeRealizedGain(Object amount) {
    return 'Plusvalenza realizzata: $amount';
  }

  @override
  String tradeMarketPrice(Object price) {
    return 'Prezzo di mercato: $price';
  }

  @override
  String tradeBuyMerchant(Object name) {
    return 'Acquisto $name';
  }

  @override
  String tradeSellMerchant(Object name) {
    return 'Vendita $name';
  }

  @override
  String tradeNote(Object quantity, Object price) {
    return '$quantity quote × $price';
  }

  @override
  String tradeTransferMerchant(Object name) {
    return 'Giroconto per acquisto $name';
  }

  @override
  String get txKindBuy => 'Acquisto quote';

  @override
  String get txKindSell => 'Vendita quote';

  @override
  String get accountBalanceNow => 'Saldo attuale';

  @override
  String get accountRecent => 'Ultimi movimenti del conto';

  @override
  String get accountNoActivity => 'Nessun movimento su questo conto';

  @override
  String get accountNotFound => 'Conto non disponibile';

  @override
  String get accountsOverviewTitle => 'I vostri conti';

  @override
  String get accountsOverviewMine => 'I miei conti';

  @override
  String get privacyOnlyYou => 'Visibile solo a te';

  @override
  String privacyPartnerSeesTotal(Object name) {
    return '$name vede solo il saldo';
  }

  @override
  String privacyPartnerSeesAll(Object name) {
    return 'Visibile anche a $name';
  }

  @override
  String get privacyJoint => 'Conto di coppia';

  @override
  String get privacyYouSeeTotal => 'Vedi solo il saldo';

  @override
  String get privacySharedWithYou => 'Condiviso con te';

  @override
  String get salaryDayTitle => 'Giorno di stipendio!';

  @override
  String salaryDayTitleOf(Object name) {
    return 'Giorno di stipendio di $name!';
  }

  @override
  String salaryConfirmPrompt(Object account) {
    return 'Conferma l\'importo netto accreditato su $account.';
  }

  @override
  String get salaryExpected => 'Netto atteso';

  @override
  String salaryConfirmAmount(Object amount) {
    return 'Conferma $amount';
  }

  @override
  String get salaryLater => 'Più tardi';

  @override
  String salaryAnticipated(Object day) {
    return 'Accredito anticipato a $day: il giorno di paga cade nel weekend o in un festivo.';
  }

  @override
  String salaryWaiting(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Da confermare da $days giorni',
      one: 'Da confermare da 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String salarySheetTitle(Object month) {
    return 'Stipendio di $month';
  }

  @override
  String get salaryAmountLabel => 'Netto accreditato';

  @override
  String get salaryAccountLabel => 'Accreditato su';

  @override
  String salaryCreditDate(Object day) {
    return 'Accredito del $day';
  }

  @override
  String salaryExtrasIncluded(Object extras) {
    return 'Comprende $extras';
  }

  @override
  String salaryDelta(Object delta) {
    return '$delta rispetto all\'atteso';
  }

  @override
  String get salaryDeltaHint =>
      'Straordinari, bonus, rimborsi o trattenute? Modifica pure l\'importo.';

  @override
  String get salaryNotReceived => 'Non è arrivato';

  @override
  String get salaryNotReceivedConfirm =>
      'Segnare lo stipendio come non arrivato?';

  @override
  String get salaryNotReceivedMessage =>
      'Questo mese lo stipendio conterà zero e l\'eventuale accredito registrato in automatico viene eliminato.';

  @override
  String get salaryConfirmed =>
      'Stipendio confermato: Budget libero e Capacità PAC aggiornati';

  @override
  String get salaryMarkedMissing => 'Stipendio segnato come non arrivato';

  @override
  String get salaryConfirmedBadge => 'Confermato';

  @override
  String get salaryMissingBadge => 'Non arrivato';

  @override
  String get salaryPendingBadge => 'Da confermare';

  @override
  String salaryBudgetDetail(Object day) {
    return 'Confermato · accreditato il $day';
  }

  @override
  String get salaryBudgetMissing => 'Non arrivato questo mese';

  @override
  String salaryMerchantWithExtras(Object label, Object extras) {
    return '$label + $extras';
  }

  @override
  String get salaryErrorAccount => 'Scegli il conto di accredito';

  @override
  String salaryMonthStatus(Object month, Object status) {
    return '$month: $status';
  }

  @override
  String notifSalaryBody(Object amount) {
    return 'Conferma l\'importo netto accreditato (atteso $amount).';
  }

  @override
  String get notifSalaryReminderTitle => 'Stipendio da confermare';

  @override
  String notifSalaryReminderBody(Object label, Object month) {
    return '$label di $month: tocca per confermare l\'importo reale.';
  }

  @override
  String get homeSectionActions => 'Da fare';

  @override
  String get homeSectionAccounts => 'Conti e coppia';

  @override
  String get homeShortcuts => 'Scorciatoie';

  @override
  String get homeRefreshed => 'Dati aggiornati';

  @override
  String get homeQuotesFailed => 'Dati aggiornati, quotazioni non disponibili';

  @override
  String monthCloseTitle(Object month) {
    return 'Chiusura di $month';
  }

  @override
  String monthCloseInProgress(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Mancano $days giorni',
      one: 'Manca 1 giorno',
      zero: 'Ultimo giorno del mese',
    );
    return '$_temp0';
  }

  @override
  String get monthCloseIncome => 'Entrate reali';

  @override
  String get monthCloseExpenses => 'Spese';

  @override
  String get monthCloseSaved => 'Risparmiato';

  @override
  String monthCloseSavingsRate(Object rate) {
    return 'Tasso di risparmio $rate';
  }

  @override
  String monthCloseOverspent(Object amount) {
    return 'Spese oltre le entrate di $amount';
  }

  @override
  String get monthCloseTopCategories => 'Dove sono andati i soldi';

  @override
  String get monthCloseNoData => 'Ancora nessun movimento questo mese';

  @override
  String get txFilterPerson => 'Persona';

  @override
  String get txFilterType => 'Tipo';

  @override
  String get txTypePersonal => 'Personale';

  @override
  String get txTypeCouple => 'Di coppia';

  @override
  String get txTypeTransfer => 'Giroconti';

  @override
  String get txTypeIncome => 'Entrate';

  @override
  String get txTypeInvest => 'Titoli';

  @override
  String txFiltersActive(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filtri attivi',
      one: '1 filtro attivo',
    );
    return '$_temp0';
  }

  @override
  String txResults(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movimenti',
      one: '1 movimento',
      zero: 'Nessun risultato',
    );
    return '$_temp0';
  }

  @override
  String get txEditFromDetail =>
      'Questo movimento si gestisce dalla sua scheda';

  @override
  String get txPersonalTitle => 'Spesa personale';

  @override
  String get txPersonalDesc => 'Solo tua: non entra nel \"Chi deve cosa\"';

  @override
  String get txCoupleTitle => 'Spesa di coppia';

  @override
  String txCoupleDesc(Object name) {
    return 'Divisa con $name: entra nel \"Chi deve cosa\"';
  }

  @override
  String get txTransferHint =>
      'Sposta denaro tra due conti: non conta né come entrata né come spesa.';

  @override
  String get scheduledDeleted => 'Spesa programmata eliminata';

  @override
  String get tradeRealizedLabel => 'Plusvalenza realizzata';

  @override
  String get accountTransferFrom => 'Giroconto';

  @override
  String accountSplitCash(Object cash, Object holdings) {
    return 'Liquidità $cash · Titoli $holdings';
  }

  @override
  String get accountSeeActivity => 'Tutti i movimenti del conto';

  @override
  String monthCloseExpected(Object amount) {
    return '+$amount attesi';
  }

  @override
  String monthCloseAwaiting(Object amount) {
    return 'Entrate previste ancora in arrivo: $amount';
  }

  @override
  String get errorAccountNotFound => 'Conto non trovato';

  @override
  String marketErrorNoPrice(Object symbol) {
    return 'Nessun prezzo per $symbol';
  }

  @override
  String get marketErrorInvalidResponse => 'Risposta di mercato non valida';

  @override
  String get marketErrorUnreachable => 'Fonte dati non raggiungibile';

  @override
  String get marketErrorRateLimit =>
      'Troppe richieste, riprova tra qualche minuto';

  @override
  String get marketErrorTimeout => 'Richiesta scaduta';

  @override
  String get marketErrorOffline => 'Rete non disponibile';

  @override
  String reminderBudgetExceededTitle(Object category) {
    return 'Soglia $category superata';
  }

  @override
  String reminderBudgetNearTitle(Object category) {
    return 'Soglia $category vicina';
  }

  @override
  String reminderBudgetMessage(Object spent, Object limit) {
    return 'Spesi $spent su $limit questo mese';
  }

  @override
  String get budgetsSectionTitle => 'Soglie mensili';

  @override
  String get budgetsAdd => 'Aggiungi soglia';

  @override
  String get budgetsEdit => 'Modifica soglia';

  @override
  String get budgetsEmptyTitle => 'Nessuna soglia impostata';

  @override
  String get budgetsEmptyMessage =>
      'Imposta un tetto mensile per le spese che vuoi tenere d\'occhio, come Alimentari o Ristoranti.';

  @override
  String get budgetsMonthlyLimit => 'Soglia mensile';

  @override
  String get budgetsScopeCouple => 'Soglia di coppia';

  @override
  String get budgetsScopePersonal => 'Soglia personale';

  @override
  String get budgetsPrivateTitle => 'Visibile solo a te';

  @override
  String get budgetsPrivateSubtitle =>
      'Il partner non vedrà questa soglia personale';

  @override
  String budgetsRemaining(Object amount) {
    return 'Restano $amount';
  }

  @override
  String budgetsOver(Object amount) {
    return 'Oltre di $amount';
  }

  @override
  String budgetsOfLimit(Object spent, Object limit) {
    return '$spent su $limit';
  }

  @override
  String get budgetsSaved => 'Soglia salvata';

  @override
  String get budgetsDeleted => 'Soglia rimossa';

  @override
  String get budgetsAllUsed =>
      'Hai già impostato una soglia per tutte le categorie.';

  @override
  String budgetsSummaryOver(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count soglie superate',
      one: '1 soglia superata',
    );
    return '$_temp0';
  }

  @override
  String get budgetsSummaryOnTrack => 'Tutte le soglie in linea';

  @override
  String get insightsSectionTitle => 'In evidenza';

  @override
  String insightVsPrevMonth(Object delta) {
    return '$delta vs mese prec.';
  }

  @override
  String insightCategorySpikeTitle(Object category) {
    return '$category sopra la media';
  }

  @override
  String insightCategorySpikeBody(Object delta, Object avg) {
    return '+$delta rispetto alla media 3 mesi ($avg)';
  }

  @override
  String insightCategorySavedTitle(Object category) {
    return 'Risparmio su $category';
  }

  @override
  String insightCategorySavedBody(Object delta, Object avg) {
    return '−$delta rispetto alla media 3 mesi ($avg)';
  }

  @override
  String get insightSavingsUpTitle => 'Tasso di risparmio in crescita';

  @override
  String insightSavingsUpBody(Object points) {
    return '+$points punti percentuali rispetto al mese scorso';
  }

  @override
  String get insightSavingsDownTitle => 'Risparmio in calo';

  @override
  String insightSavingsDownBody(Object points) {
    return '−$points punti percentuali rispetto al mese scorso';
  }

  @override
  String get analyticsTapCategoryHint =>
      'Tocca una categoria per vedere i movimenti';

  @override
  String get analyticsTotalSpent => 'Totale spese';

  @override
  String get jointFundingTitle => 'Ricarica conto cointestato';

  @override
  String jointFundingSubtitle(Object account) {
    return 'Spese fisse mensili su $account';
  }

  @override
  String get jointFundingMonthlyNeed => 'Fabbisogno mensile';

  @override
  String jointFundingOfTarget(Object paid, Object target) {
    return '$paid / $target';
  }

  @override
  String get jointFundingDone => 'Quota coperta';

  @override
  String jointFundingRemaining(Object amount) {
    return 'Mancano $amount';
  }

  @override
  String jointFundingTransferCta(Object amount) {
    return 'Versa $amount';
  }

  @override
  String get jointFundingAllCovered =>
      'Conto cointestato coperto per questo mese';

  @override
  String get portfolioAllocationTitle => 'Allocazione portafoglio';

  @override
  String get portfolioCashSlice => 'Liquidità';

  @override
  String get portfolioCurrencyExposure => 'Esposizione valutaria';

  @override
  String get portfolioMetricToday => 'Oggi';

  @override
  String get portfolioMetricTotal => 'Totale';

  @override
  String portfolioWeight(Object percent) {
    return '$percent del portafoglio';
  }

  @override
  String monthCloseRecapTitle(Object month) {
    return 'Riepilogo di $month';
  }

  @override
  String get monthCloseChecklistTitle => 'Controlli di fine mese';

  @override
  String get monthCloseCheckSalariesOk => 'Stipendi del mese confermati';

  @override
  String monthCloseCheckSalariesPending(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stipendi da confermare',
      one: '1 stipendio da confermare',
    );
    return '$_temp0';
  }

  @override
  String get monthCloseCheckLedgerEven => 'Conti tra partner in pari';

  @override
  String monthCloseCheckLedgerOpen(Object amount) {
    return 'Pareggio aperto di $amount';
  }

  @override
  String get monthCloseOpenAnalytics => 'Apri analisi completa';

  @override
  String get monthCloseExportPdf => 'Condividi report PDF';

  @override
  String get recurringSummaryTitle => 'Impegni mensili attivi';

  @override
  String recurringAnnualTotal(Object amount) {
    return '$amount / anno';
  }

  @override
  String get recurringFixedBills => 'Spese fisse';

  @override
  String get recurringSubscriptions => 'Abbonamenti';

  @override
  String get recurringAutoPac => 'Risparmio e PAC';

  @override
  String recurringIncomeShare(Object percent) {
    return '$percent delle entrate mensili';
  }

  @override
  String txYourShare(Object amount) {
    return 'Tua quota $amount';
  }

  @override
  String txPartnerShare(Object name, Object amount) {
    return 'Quota $name $amount';
  }

  @override
  String get txDuplicate => 'Duplica';

  @override
  String get txSwapAccounts => 'Inverti conti';

  @override
  String get txResetFilters => 'Azzera filtri';

  @override
  String get txPickAnyMonth => 'Scegli un mese…';

  @override
  String get whatIfApplyToGoal => 'Applica all\'obiettivo';

  @override
  String whatIfApplied(Object amount) {
    return 'Quota mensile aggiornata a $amount';
  }

  @override
  String get goalWithdrawAll => 'Preleva tutto';

  @override
  String get goalRemaining => 'Restante';

  @override
  String get shoppingItemRemoved => 'Voce rimossa';

  @override
  String shoppingCleared(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voci completate rimosse',
      one: '1 voce completata rimossa',
    );
    return '$_temp0';
  }

  @override
  String get themePreviewMerchant => 'Supermercato';

  @override
  String get settingsTooltip => 'Impostazioni';

  @override
  String get calendarPrevMonth => 'Mese precedente';

  @override
  String get calendarNextMonth => 'Mese successivo';

  @override
  String get calendarPrudentialSeries => 'Prudenziale';

  @override
  String get calendarOptimisticSeries => 'Ottimistico';

  @override
  String get holdingMoreActions => 'Azioni strumento';

  @override
  String get cloudShowPassword => 'Mostra password';

  @override
  String get cloudHidePassword => 'Nascondi password';

  @override
  String get securityNotifDenied =>
      'Consenti le notifiche nelle impostazioni del dispositivo';

  @override
  String get importTitle => 'Importa estratto conto';

  @override
  String get importSubtitle =>
      'Carica un file CSV o Excel (.xlsx) dal tuo home banking';

  @override
  String get importStepAccount => 'Conto di destinazione';

  @override
  String get importSelectFile => 'Scegli file CSV o Excel';

  @override
  String get importSelectFileHint =>
      'Separatori, date e importi italiani o internazionali riconosciuti in automatico';

  @override
  String get importPasteCsv => 'Incolla testo CSV';

  @override
  String get importPasteCsvHint =>
      'Utile se hai copiato i movimenti dalla banca';

  @override
  String get importUseSample => 'Prova con estratto di esempio';

  @override
  String get importAnalyze => 'Analizza movimenti';

  @override
  String importParseError(Object error) {
    return 'Impossibile leggere il file: $error';
  }

  @override
  String get importEmptyResult =>
      'Nessun movimento valido trovato nel file. Verifica le colonne o il formato.';

  @override
  String importSummary(num selected, num duplicates) {
    return '$selected selezionati · $duplicates duplicati saltati';
  }

  @override
  String importFilterAll(num count) {
    return 'Tutti ($count)';
  }

  @override
  String importFilterSelected(num count) {
    return 'Selezionati ($count)';
  }

  @override
  String importFilterDuplicates(num count) {
    return 'Duplicati ($count)';
  }

  @override
  String get importDuplicatesBadge => 'Già presente';

  @override
  String get importPossibleDuplicateBadge => 'Possibile duplicato';

  @override
  String get importInFileDuplicateBadge => 'Duplicato nel file';

  @override
  String importDuplicateMatchHint(Object title, Object date) {
    return 'Simile a «$title» del $date';
  }

  @override
  String get importShareExpensesToggle =>
      'Segna le uscite come spese di coppia';

  @override
  String get importShareExpensesHint =>
      'Entrano nel conteggio «Chi deve cosa» con la regola di ripartizione attiva';

  @override
  String importColumnsToggle(Object format) {
    return 'Regola colonne ($format)';
  }

  @override
  String get importColDate => 'Colonna data';

  @override
  String get importColDescription => 'Colonna descrizione';

  @override
  String get importColAmount => 'Colonna importo';

  @override
  String importCta(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importa $count movimenti',
      one: 'Importa 1 movimento',
    );
    return '$_temp0';
  }

  @override
  String importSuccess(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movimenti importati',
      one: '1 movimento importato',
    );
    return '$_temp0';
  }

  @override
  String get importQuickAction => 'Importa estratto';

  @override
  String get importSelectAll => 'Seleziona nuovi';

  @override
  String get importDeselectAll => 'Deseleziona tutti';

  @override
  String get importEditRowTitle => 'Modifica riga importata';

  @override
  String get importKindExpense => 'Uscita';

  @override
  String get importKindIncome => 'Entrata';

  @override
  String get importAccountAction => 'Importa CSV/Excel';

  @override
  String get importDataCardTitle => 'Importa estratto conto';

  @override
  String get importDataCardHint =>
      'CSV o Excel (.xlsx) bancari con rilevamento duplicati e categorie';

  @override
  String get importChangeFile => 'Cambia file';

  @override
  String get widgetSafeToday => 'Puoi spendere oggi';

  @override
  String get widgetLeftMonth => 'Nel mese';

  @override
  String get widgetCoupleEven => 'Coppia in pari';

  @override
  String widgetCoupleOwes(Object from, Object to) {
    return '$from deve a $to';
  }

  @override
  String get widgetQuickExpense => 'Spesa';

  @override
  String get widgetHideAmountsTitle => 'Nascondi importi nei widget';

  @override
  String get widgetHideAmountsHint =>
      'Mostra importi mascherati nei widget della schermata Home anche senza Privacy Occhio';

  @override
  String get pdfMonthlyTitle => 'Report mensile di coppia';

  @override
  String pdfMonthlySubtitle(Object month) {
    return 'Entrate, categorie, budget, pareggio e patrimonio di $month';
  }

  @override
  String get pdfMonthlyShare => 'Condividi PDF';

  @override
  String get pdfMonthlyPreview => 'Anteprima';

  @override
  String get pdfSectionBudgets => 'Stato delle soglie mensili';

  @override
  String get pdfSectionLedger => 'Pareggio tra partner (Chi deve cosa)';

  @override
  String get pdfSectionNetWorth => 'Fotografia del patrimonio netto';

  @override
  String get pdfSectionPortfolio => 'Riepilogo Conto Titoli';

  @override
  String get pdfBudgetStatusOk => 'In linea';

  @override
  String get pdfBudgetStatusWarn => 'Attenzione';

  @override
  String get pdfBudgetStatusOver => 'Superata';

  @override
  String get pdfLedgerPaidThisMonth => 'Spese di coppia pagate nel periodo';

  @override
  String get pdfLedgerBalance => 'Saldo dare/avere';

  @override
  String pdfJointFundingLine(Object account, Object paid, Object target) {
    return 'Conto cointestato $account: versati $paid su $target stimati';
  }

  @override
  String get pdfNetWorthLiquidity => 'Liquidità';

  @override
  String get pdfNetWorthGoals => 'Salvadanai';

  @override
  String get pdfNetWorthInvestments => 'Investimenti';

  @override
  String get pdfNetWorthDebts => 'Debiti';

  @override
  String get pdfNetWorthTotal => 'Patrimonio netto';

  @override
  String pdfPortfolioSummary(Object value, Object cost, Object gain) {
    return 'Controvalore $value · Costo $cost · P/L $gain';
  }

  @override
  String get pdfColCategory => 'Macroarea';

  @override
  String get pdfColSpent => 'Speso';

  @override
  String get pdfColLimit => 'Soglia';

  @override
  String get pdfColStatus => 'Stato';

  @override
  String get pdfColDelta => 'Residuo';

  @override
  String exportPeriodSelectedMonth(Object month) {
    return 'Mese selezionato ($month)';
  }
}
