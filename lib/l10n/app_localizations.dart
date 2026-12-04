import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('it'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In it, this message translates to:
  /// **'FinCouple'**
  String get appTitle;

  /// No description provided for @commonCancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get commonCancel;

  /// No description provided for @dateToday.
  ///
  /// In it, this message translates to:
  /// **'Oggi'**
  String get dateToday;

  /// No description provided for @dateYesterday.
  ///
  /// In it, this message translates to:
  /// **'Ieri'**
  String get dateYesterday;

  /// No description provided for @dateTomorrow.
  ///
  /// In it, this message translates to:
  /// **'Domani'**
  String get dateTomorrow;

  /// No description provided for @dateInDays.
  ///
  /// In it, this message translates to:
  /// **'{days, plural, =1{Tra 1 giorno} other{Tra {days} giorni}}'**
  String dateInDays(num days);

  /// No description provided for @dateAtTime.
  ///
  /// In it, this message translates to:
  /// **'{day} alle {time}'**
  String dateAtTime(Object day, Object time);

  /// No description provided for @countdownExpired.
  ///
  /// In it, this message translates to:
  /// **'scaduto'**
  String get countdownExpired;

  /// No description provided for @countdownToday.
  ///
  /// In it, this message translates to:
  /// **'oggi'**
  String get countdownToday;

  /// No description provided for @countdownTomorrow.
  ///
  /// In it, this message translates to:
  /// **'domani'**
  String get countdownTomorrow;

  /// No description provided for @countdownDays.
  ///
  /// In it, this message translates to:
  /// **'{days, plural, =1{tra 1 giorno} other{tra {days} giorni}}'**
  String countdownDays(num days);

  /// No description provided for @countdownMonths.
  ///
  /// In it, this message translates to:
  /// **'{months, plural, =1{tra 1 mese} other{tra {months} mesi}}'**
  String countdownMonths(num months);

  /// No description provided for @countdownYears.
  ///
  /// In it, this message translates to:
  /// **'tra {years} anni'**
  String countdownYears(Object years);

  /// No description provided for @lockTitle.
  ///
  /// In it, this message translates to:
  /// **'FinCouple è protetta'**
  String get lockTitle;

  /// No description provided for @lockFailed.
  ///
  /// In it, this message translates to:
  /// **'Autenticazione non riuscita, riprova.'**
  String get lockFailed;

  /// No description provided for @lockPrompt.
  ///
  /// In it, this message translates to:
  /// **'Sblocca con la biometria o il codice del telefono.'**
  String get lockPrompt;

  /// No description provided for @lockVerifying.
  ///
  /// In it, this message translates to:
  /// **'Verifica in corso…'**
  String get lockVerifying;

  /// No description provided for @lockUnlock.
  ///
  /// In it, this message translates to:
  /// **'Sblocca'**
  String get lockUnlock;

  /// No description provided for @biometricFace.
  ///
  /// In it, this message translates to:
  /// **'Riconoscimento del volto'**
  String get biometricFace;

  /// No description provided for @biometricFingerprint.
  ///
  /// In it, this message translates to:
  /// **'Impronta digitale'**
  String get biometricFingerprint;

  /// No description provided for @biometricGeneric.
  ///
  /// In it, this message translates to:
  /// **'Biometria'**
  String get biometricGeneric;

  /// No description provided for @biometricDeviceCode.
  ///
  /// In it, this message translates to:
  /// **'Codice del dispositivo'**
  String get biometricDeviceCode;

  /// No description provided for @biometricUnlockReason.
  ///
  /// In it, this message translates to:
  /// **'Sblocca FinCouple per vedere le tue finanze'**
  String get biometricUnlockReason;

  /// No description provided for @securityTitle.
  ///
  /// In it, this message translates to:
  /// **'Sicurezza e privacy'**
  String get securityTitle;

  /// No description provided for @securityConfirmEnable.
  ///
  /// In it, this message translates to:
  /// **'Conferma per attivare lo sblocco con {method}'**
  String securityConfirmEnable(Object method);

  /// No description provided for @securityEnabledSnack.
  ///
  /// In it, this message translates to:
  /// **'Sblocco con {method} attivo'**
  String securityEnabledSnack(Object method);

  /// No description provided for @securityUnlockWith.
  ///
  /// In it, this message translates to:
  /// **'Sblocca con {method}'**
  String securityUnlockWith(Object method);

  /// No description provided for @securityUnlockHint.
  ///
  /// In it, this message translates to:
  /// **'Richiesto all\'apertura e al ritorno dal background'**
  String get securityUnlockHint;

  /// No description provided for @securityUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Non disponibile su questo dispositivo'**
  String get securityUnavailable;

  /// No description provided for @securityAutoLock.
  ///
  /// In it, this message translates to:
  /// **'Blocco automatico'**
  String get securityAutoLock;

  /// No description provided for @securityLockImmediately.
  ///
  /// In it, this message translates to:
  /// **'Subito'**
  String get securityLockImmediately;

  /// No description provided for @securityLockAfterSeconds.
  ///
  /// In it, this message translates to:
  /// **'Dopo {seconds} s'**
  String securityLockAfterSeconds(Object seconds);

  /// No description provided for @securityLockAfterMinutes.
  ///
  /// In it, this message translates to:
  /// **'{minutes, plural, =1{Dopo 1 minuto} other{Dopo {minutes} minuti}}'**
  String securityLockAfterMinutes(num minutes);

  /// No description provided for @securityPrivacyEye.
  ///
  /// In it, this message translates to:
  /// **'Privacy Occhio'**
  String get securityPrivacyEye;

  /// No description provided for @securityPrivacyEyeHint.
  ///
  /// In it, this message translates to:
  /// **'Offusca tutti i saldi (attivabile anche dall\'occhio in Home)'**
  String get securityPrivacyEyeHint;

  /// No description provided for @securityNotificationsSection.
  ///
  /// In it, this message translates to:
  /// **'Notifiche e feedback'**
  String get securityNotificationsSection;

  /// No description provided for @securityReminders.
  ///
  /// In it, this message translates to:
  /// **'Promemoria intelligenti'**
  String get securityReminders;

  /// No description provided for @securityRemindersHint.
  ///
  /// In it, this message translates to:
  /// **'Spese da definire, garanzie, addebiti, obiettivi'**
  String get securityRemindersHint;

  /// No description provided for @securityHaptics.
  ///
  /// In it, this message translates to:
  /// **'Feedback aptico'**
  String get securityHaptics;

  /// No description provided for @securityStorageNote.
  ///
  /// In it, this message translates to:
  /// **'I dati sono salvati nel database locale del telefono. In modalità cloud le regole di sicurezza di Firestore impediscono al partner di leggere i conti privati e i movimenti dei conti \"Solo saldo\" anche lato server. Con il blocco attivo, l\'anteprima nel selettore delle app è sfocata.'**
  String get securityStorageNote;

  /// No description provided for @privacyShow.
  ///
  /// In it, this message translates to:
  /// **'Mostra importi'**
  String get privacyShow;

  /// No description provided for @privacyHide.
  ///
  /// In it, this message translates to:
  /// **'Nascondi importi'**
  String get privacyHide;

  /// No description provided for @commonConfirm.
  ///
  /// In it, this message translates to:
  /// **'Conferma'**
  String get commonConfirm;

  /// No description provided for @commonRetry.
  ///
  /// In it, this message translates to:
  /// **'Riprova'**
  String get commonRetry;

  /// No description provided for @commonErrorTitle.
  ///
  /// In it, this message translates to:
  /// **'Qualcosa è andato storto'**
  String get commonErrorTitle;

  /// No description provided for @commonOurs.
  ///
  /// In it, this message translates to:
  /// **'Nostro'**
  String get commonOurs;

  /// No description provided for @commonClose.
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get commonClose;

  /// No description provided for @scopeMe.
  ///
  /// In it, this message translates to:
  /// **'Io'**
  String get scopeMe;

  /// No description provided for @scopeCouple.
  ///
  /// In it, this message translates to:
  /// **'Coppia'**
  String get scopeCouple;

  /// No description provided for @dayOfMonthValue.
  ///
  /// In it, this message translates to:
  /// **'il {day}'**
  String dayOfMonthValue(Object day);

  /// No description provided for @chartIncome.
  ///
  /// In it, this message translates to:
  /// **'Entrate'**
  String get chartIncome;

  /// No description provided for @chartExpenses.
  ///
  /// In it, this message translates to:
  /// **'Uscite'**
  String get chartExpenses;

  /// No description provided for @keypadConfirm.
  ///
  /// In it, this message translates to:
  /// **'Conferma importo'**
  String get keypadConfirm;

  /// No description provided for @keypadDelete.
  ///
  /// In it, this message translates to:
  /// **'Cancella'**
  String get keypadDelete;

  /// No description provided for @celebrationHooray.
  ///
  /// In it, this message translates to:
  /// **'Evviva!'**
  String get celebrationHooray;

  /// No description provided for @dataModeDemo.
  ///
  /// In it, this message translates to:
  /// **'Demo'**
  String get dataModeDemo;

  /// No description provided for @dataModeDemoDesc.
  ///
  /// In it, this message translates to:
  /// **'Dati di esempio, tutto in locale'**
  String get dataModeDemoDesc;

  /// No description provided for @dataModeLocal.
  ///
  /// In it, this message translates to:
  /// **'Locale'**
  String get dataModeLocal;

  /// No description provided for @dataModeLocalDesc.
  ///
  /// In it, this message translates to:
  /// **'Dati reali solo su questo telefono'**
  String get dataModeLocalDesc;

  /// No description provided for @dataModeCloud.
  ///
  /// In it, this message translates to:
  /// **'Cloud'**
  String get dataModeCloud;

  /// No description provided for @dataModeCloudDesc.
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione in tempo reale con Firebase'**
  String get dataModeCloudDesc;

  /// No description provided for @accountTypeChecking.
  ///
  /// In it, this message translates to:
  /// **'Conto corrente'**
  String get accountTypeChecking;

  /// No description provided for @accountTypePrepaid.
  ///
  /// In it, this message translates to:
  /// **'Carta prepagata'**
  String get accountTypePrepaid;

  /// No description provided for @accountTypeCash.
  ///
  /// In it, this message translates to:
  /// **'Contanti'**
  String get accountTypeCash;

  /// No description provided for @accountTypeSavings.
  ///
  /// In it, this message translates to:
  /// **'Conto deposito'**
  String get accountTypeSavings;

  /// No description provided for @accountTypeInvestment.
  ///
  /// In it, this message translates to:
  /// **'Conto titoli / PAC'**
  String get accountTypeInvestment;

  /// No description provided for @accountTypeCreditCard.
  ///
  /// In it, this message translates to:
  /// **'Carta di credito'**
  String get accountTypeCreditCard;

  /// No description provided for @accountTypeLoan.
  ///
  /// In it, this message translates to:
  /// **'Prestito / Mutuo'**
  String get accountTypeLoan;

  /// No description provided for @visibilityPrivate.
  ///
  /// In it, this message translates to:
  /// **'Privato'**
  String get visibilityPrivate;

  /// No description provided for @visibilityPrivateDesc.
  ///
  /// In it, this message translates to:
  /// **'Invisibile al partner'**
  String get visibilityPrivateDesc;

  /// No description provided for @visibilityBalanceOnly.
  ///
  /// In it, this message translates to:
  /// **'Solo saldo'**
  String get visibilityBalanceOnly;

  /// No description provided for @visibilityBalanceOnlyDesc.
  ///
  /// In it, this message translates to:
  /// **'Il partner vede solo il totale'**
  String get visibilityBalanceOnlyDesc;

  /// No description provided for @visibilityTransparent.
  ///
  /// In it, this message translates to:
  /// **'Trasparente'**
  String get visibilityTransparent;

  /// No description provided for @visibilityTransparentDesc.
  ///
  /// In it, this message translates to:
  /// **'Visibilità completa dei movimenti'**
  String get visibilityTransparentDesc;

  /// No description provided for @txKindExpense.
  ///
  /// In it, this message translates to:
  /// **'Spesa'**
  String get txKindExpense;

  /// No description provided for @txKindIncome.
  ///
  /// In it, this message translates to:
  /// **'Entrata'**
  String get txKindIncome;

  /// No description provided for @txKindTransfer.
  ///
  /// In it, this message translates to:
  /// **'Trasferimento'**
  String get txKindTransfer;

  /// No description provided for @txKindSettlement.
  ///
  /// In it, this message translates to:
  /// **'Pareggio'**
  String get txKindSettlement;

  /// No description provided for @txKindAdjustment.
  ///
  /// In it, this message translates to:
  /// **'Rettifica'**
  String get txKindAdjustment;

  /// No description provided for @txKindGoalDeposit.
  ///
  /// In it, this message translates to:
  /// **'Versamento obiettivo'**
  String get txKindGoalDeposit;

  /// No description provided for @txKindGoalWithdrawal.
  ///
  /// In it, this message translates to:
  /// **'Prelievo obiettivo'**
  String get txKindGoalWithdrawal;

  /// No description provided for @splitEqual.
  ///
  /// In it, this message translates to:
  /// **'50 / 50'**
  String get splitEqual;

  /// No description provided for @splitEqualDesc.
  ///
  /// In it, this message translates to:
  /// **'Metà ciascuno'**
  String get splitEqualDesc;

  /// No description provided for @splitProportional.
  ///
  /// In it, this message translates to:
  /// **'Proporzionale'**
  String get splitProportional;

  /// No description provided for @splitProportionalDesc.
  ///
  /// In it, this message translates to:
  /// **'In base agli stipendi'**
  String get splitProportionalDesc;

  /// No description provided for @splitCustom.
  ///
  /// In it, this message translates to:
  /// **'Personalizzata'**
  String get splitCustom;

  /// No description provided for @splitCustomDesc.
  ///
  /// In it, this message translates to:
  /// **'Percentuale scelta da voi'**
  String get splitCustomDesc;

  /// No description provided for @splitExact.
  ///
  /// In it, this message translates to:
  /// **'Importi esatti'**
  String get splitExact;

  /// No description provided for @splitExactDesc.
  ///
  /// In it, this message translates to:
  /// **'Quote in euro'**
  String get splitExactDesc;

  /// No description provided for @splitFullA.
  ///
  /// In it, this message translates to:
  /// **'Tutto a carico di A'**
  String get splitFullA;

  /// No description provided for @splitFullADesc.
  ///
  /// In it, this message translates to:
  /// **'100% al partner A'**
  String get splitFullADesc;

  /// No description provided for @splitFullB.
  ///
  /// In it, this message translates to:
  /// **'Tutto a carico di B'**
  String get splitFullB;

  /// No description provided for @splitFullBDesc.
  ///
  /// In it, this message translates to:
  /// **'100% al partner B'**
  String get splitFullBDesc;

  /// No description provided for @incomeKindSalary.
  ///
  /// In it, this message translates to:
  /// **'Stipendio'**
  String get incomeKindSalary;

  /// No description provided for @incomeKindVariable.
  ///
  /// In it, this message translates to:
  /// **'Entrata variabile'**
  String get incomeKindVariable;

  /// No description provided for @incomeKindOther.
  ///
  /// In it, this message translates to:
  /// **'Altra entrata'**
  String get incomeKindOther;

  /// No description provided for @frequencyWeekly.
  ///
  /// In it, this message translates to:
  /// **'Settimanale'**
  String get frequencyWeekly;

  /// No description provided for @frequencyMonthly.
  ///
  /// In it, this message translates to:
  /// **'Mensile'**
  String get frequencyMonthly;

  /// No description provided for @frequencyBimonthly.
  ///
  /// In it, this message translates to:
  /// **'Bimestrale'**
  String get frequencyBimonthly;

  /// No description provided for @frequencyQuarterly.
  ///
  /// In it, this message translates to:
  /// **'Trimestrale'**
  String get frequencyQuarterly;

  /// No description provided for @frequencySemiannual.
  ///
  /// In it, this message translates to:
  /// **'Semestrale'**
  String get frequencySemiannual;

  /// No description provided for @frequencyYearly.
  ///
  /// In it, this message translates to:
  /// **'Annuale'**
  String get frequencyYearly;

  /// No description provided for @scheduledStatusPlanned.
  ///
  /// In it, this message translates to:
  /// **'Pianificata'**
  String get scheduledStatusPlanned;

  /// No description provided for @scheduledStatusConverted.
  ///
  /// In it, this message translates to:
  /// **'Registrata'**
  String get scheduledStatusConverted;

  /// No description provided for @scheduledStatusCancelled.
  ///
  /// In it, this message translates to:
  /// **'Annullata'**
  String get scheduledStatusCancelled;

  /// No description provided for @goalKindEmergency.
  ///
  /// In it, this message translates to:
  /// **'Fondo emergenza'**
  String get goalKindEmergency;

  /// No description provided for @goalKindCar.
  ///
  /// In it, this message translates to:
  /// **'Auto'**
  String get goalKindCar;

  /// No description provided for @goalKindHouse.
  ///
  /// In it, this message translates to:
  /// **'Casa'**
  String get goalKindHouse;

  /// No description provided for @goalKindTravel.
  ///
  /// In it, this message translates to:
  /// **'Viaggio'**
  String get goalKindTravel;

  /// No description provided for @goalKindTech.
  ///
  /// In it, this message translates to:
  /// **'Tecnologia'**
  String get goalKindTech;

  /// No description provided for @goalKindEducation.
  ///
  /// In it, this message translates to:
  /// **'Formazione'**
  String get goalKindEducation;

  /// No description provided for @goalKindWedding.
  ///
  /// In it, this message translates to:
  /// **'Matrimonio'**
  String get goalKindWedding;

  /// No description provided for @goalKindOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get goalKindOther;

  /// No description provided for @wishlistTypeWishlist.
  ///
  /// In it, this message translates to:
  /// **'Wishlist'**
  String get wishlistTypeWishlist;

  /// No description provided for @wishlistTypeShopping.
  ///
  /// In it, this message translates to:
  /// **'Lista spesa'**
  String get wishlistTypeShopping;

  /// No description provided for @wishlistTypeGift.
  ///
  /// In it, this message translates to:
  /// **'Idea regalo'**
  String get wishlistTypeGift;

  /// No description provided for @macroCasa.
  ///
  /// In it, this message translates to:
  /// **'Casa & Utenze'**
  String get macroCasa;

  /// No description provided for @macroAlimentari.
  ///
  /// In it, this message translates to:
  /// **'Alimentari & Supermercato'**
  String get macroAlimentari;

  /// No description provided for @macroRistoranti.
  ///
  /// In it, this message translates to:
  /// **'Ristoranti & Svago'**
  String get macroRistoranti;

  /// No description provided for @macroTrasporti.
  ///
  /// In it, this message translates to:
  /// **'Trasporti & Auto'**
  String get macroTrasporti;

  /// No description provided for @macroViaggi.
  ///
  /// In it, this message translates to:
  /// **'Viaggi & Vacanze'**
  String get macroViaggi;

  /// No description provided for @macroSalute.
  ///
  /// In it, this message translates to:
  /// **'Salute & Benessere'**
  String get macroSalute;

  /// No description provided for @macroAbbonamenti.
  ///
  /// In it, this message translates to:
  /// **'Abbonamenti & Servizi'**
  String get macroAbbonamenti;

  /// No description provided for @macroShopping.
  ///
  /// In it, this message translates to:
  /// **'Shopping & Personale'**
  String get macroShopping;

  /// No description provided for @macroRisparmio.
  ///
  /// In it, this message translates to:
  /// **'Risparmio & Investimenti (PAC)'**
  String get macroRisparmio;

  /// No description provided for @subRentMortgage.
  ///
  /// In it, this message translates to:
  /// **'Affitto / Mutuo'**
  String get subRentMortgage;

  /// No description provided for @subElectricity.
  ///
  /// In it, this message translates to:
  /// **'Luce'**
  String get subElectricity;

  /// No description provided for @subGas.
  ///
  /// In it, this message translates to:
  /// **'Gas'**
  String get subGas;

  /// No description provided for @subWater.
  ///
  /// In it, this message translates to:
  /// **'Acqua'**
  String get subWater;

  /// No description provided for @subInternet.
  ///
  /// In it, this message translates to:
  /// **'Internet'**
  String get subInternet;

  /// No description provided for @subCondoFees.
  ///
  /// In it, this message translates to:
  /// **'Condominio'**
  String get subCondoFees;

  /// No description provided for @subMaintenance.
  ///
  /// In it, this message translates to:
  /// **'Manutenzione'**
  String get subMaintenance;

  /// No description provided for @subFurniture.
  ///
  /// In it, this message translates to:
  /// **'Arredamento'**
  String get subFurniture;

  /// No description provided for @subPropertyTaxes.
  ///
  /// In it, this message translates to:
  /// **'Tasse casa'**
  String get subPropertyTaxes;

  /// No description provided for @subSupermarket.
  ///
  /// In it, this message translates to:
  /// **'Supermercato'**
  String get subSupermarket;

  /// No description provided for @subMarket.
  ///
  /// In it, this message translates to:
  /// **'Mercato'**
  String get subMarket;

  /// No description provided for @subBakery.
  ///
  /// In it, this message translates to:
  /// **'Panetteria'**
  String get subBakery;

  /// No description provided for @subButcher.
  ///
  /// In it, this message translates to:
  /// **'Macelleria'**
  String get subButcher;

  /// No description provided for @subDiscount.
  ///
  /// In it, this message translates to:
  /// **'Discount'**
  String get subDiscount;

  /// No description provided for @subOnlineGroceries.
  ///
  /// In it, this message translates to:
  /// **'Spesa online'**
  String get subOnlineGroceries;

  /// No description provided for @subRestaurant.
  ///
  /// In it, this message translates to:
  /// **'Ristorante'**
  String get subRestaurant;

  /// No description provided for @subPizzeria.
  ///
  /// In it, this message translates to:
  /// **'Pizzeria'**
  String get subPizzeria;

  /// No description provided for @subBarCafe.
  ///
  /// In it, this message translates to:
  /// **'Bar & Caffè'**
  String get subBarCafe;

  /// No description provided for @subDelivery.
  ///
  /// In it, this message translates to:
  /// **'Delivery'**
  String get subDelivery;

  /// No description provided for @subCinemaEvents.
  ///
  /// In it, this message translates to:
  /// **'Cinema & Eventi'**
  String get subCinemaEvents;

  /// No description provided for @subHobbies.
  ///
  /// In it, this message translates to:
  /// **'Hobby'**
  String get subHobbies;

  /// No description provided for @subNightsOut.
  ///
  /// In it, this message translates to:
  /// **'Uscite'**
  String get subNightsOut;

  /// No description provided for @subFuel.
  ///
  /// In it, this message translates to:
  /// **'Carburante'**
  String get subFuel;

  /// No description provided for @subInsurance.
  ///
  /// In it, this message translates to:
  /// **'Assicurazione'**
  String get subInsurance;

  /// No description provided for @subCarTax.
  ///
  /// In it, this message translates to:
  /// **'Bollo'**
  String get subCarTax;

  /// No description provided for @subCarMaintenance.
  ///
  /// In it, this message translates to:
  /// **'Manutenzione auto'**
  String get subCarMaintenance;

  /// No description provided for @subParking.
  ///
  /// In it, this message translates to:
  /// **'Parcheggi'**
  String get subParking;

  /// No description provided for @subTolls.
  ///
  /// In it, this message translates to:
  /// **'Pedaggi'**
  String get subTolls;

  /// No description provided for @subPublicTransport.
  ///
  /// In it, this message translates to:
  /// **'Mezzi pubblici'**
  String get subPublicTransport;

  /// No description provided for @subTrains.
  ///
  /// In it, this message translates to:
  /// **'Treni'**
  String get subTrains;

  /// No description provided for @subTaxiSharing.
  ///
  /// In it, this message translates to:
  /// **'Taxi & Sharing'**
  String get subTaxiSharing;

  /// No description provided for @subFlights.
  ///
  /// In it, this message translates to:
  /// **'Voli'**
  String get subFlights;

  /// No description provided for @subHotels.
  ///
  /// In it, this message translates to:
  /// **'Hotel & Alloggi'**
  String get subHotels;

  /// No description provided for @subExperiences.
  ///
  /// In it, this message translates to:
  /// **'Esperienze'**
  String get subExperiences;

  /// No description provided for @subTravelMeals.
  ///
  /// In it, this message translates to:
  /// **'Pasti in viaggio'**
  String get subTravelMeals;

  /// No description provided for @subSouvenirs.
  ///
  /// In it, this message translates to:
  /// **'Souvenir'**
  String get subSouvenirs;

  /// No description provided for @subPharmacy.
  ///
  /// In it, this message translates to:
  /// **'Farmacia'**
  String get subPharmacy;

  /// No description provided for @subDoctor.
  ///
  /// In it, this message translates to:
  /// **'Visite mediche'**
  String get subDoctor;

  /// No description provided for @subDentist.
  ///
  /// In it, this message translates to:
  /// **'Dentista'**
  String get subDentist;

  /// No description provided for @subGym.
  ///
  /// In it, this message translates to:
  /// **'Palestra'**
  String get subGym;

  /// No description provided for @subPersonalCare.
  ///
  /// In it, this message translates to:
  /// **'Cura personale'**
  String get subPersonalCare;

  /// No description provided for @subHealthInsurance.
  ///
  /// In it, this message translates to:
  /// **'Assicurazione sanitaria'**
  String get subHealthInsurance;

  /// No description provided for @subStreaming.
  ///
  /// In it, this message translates to:
  /// **'Streaming'**
  String get subStreaming;

  /// No description provided for @subMusic.
  ///
  /// In it, this message translates to:
  /// **'Musica'**
  String get subMusic;

  /// No description provided for @subPhone.
  ///
  /// In it, this message translates to:
  /// **'Telefonia'**
  String get subPhone;

  /// No description provided for @subCloudSoftware.
  ///
  /// In it, this message translates to:
  /// **'Cloud & Software'**
  String get subCloudSoftware;

  /// No description provided for @subMagazines.
  ///
  /// In it, this message translates to:
  /// **'Riviste'**
  String get subMagazines;

  /// No description provided for @subBankFees.
  ///
  /// In it, this message translates to:
  /// **'Servizi bancari'**
  String get subBankFees;

  /// No description provided for @subClothing.
  ///
  /// In it, this message translates to:
  /// **'Abbigliamento'**
  String get subClothing;

  /// No description provided for @subElectronics.
  ///
  /// In it, this message translates to:
  /// **'Elettronica'**
  String get subElectronics;

  /// No description provided for @subAppliances.
  ///
  /// In it, this message translates to:
  /// **'Elettrodomestici'**
  String get subAppliances;

  /// No description provided for @subGifts.
  ///
  /// In it, this message translates to:
  /// **'Regali'**
  String get subGifts;

  /// No description provided for @subBooks.
  ///
  /// In it, this message translates to:
  /// **'Libri'**
  String get subBooks;

  /// No description provided for @subPets.
  ///
  /// In it, this message translates to:
  /// **'Animali'**
  String get subPets;

  /// No description provided for @subMisc.
  ///
  /// In it, this message translates to:
  /// **'Varie'**
  String get subMisc;

  /// No description provided for @subEtf.
  ///
  /// In it, this message translates to:
  /// **'PAC / ETF'**
  String get subEtf;

  /// No description provided for @subPensionFund.
  ///
  /// In it, this message translates to:
  /// **'Fondo pensione'**
  String get subPensionFund;

  /// No description provided for @subSavingsAccount.
  ///
  /// In it, this message translates to:
  /// **'Conto deposito'**
  String get subSavingsAccount;

  /// No description provided for @subGoals.
  ///
  /// In it, this message translates to:
  /// **'Obiettivi'**
  String get subGoals;

  /// No description provided for @commonPartner.
  ///
  /// In it, this message translates to:
  /// **'Partner'**
  String get commonPartner;

  /// No description provided for @accountUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Conto non disponibile'**
  String get accountUnavailable;

  /// No description provided for @accountPrivateOf.
  ///
  /// In it, this message translates to:
  /// **'Conto privato di {name}'**
  String accountPrivateOf(Object name);

  /// No description provided for @splitAllOn.
  ///
  /// In it, this message translates to:
  /// **'Tutto a {name}'**
  String splitAllOn(Object name);

  /// No description provided for @splitProportionalRatio.
  ///
  /// In it, this message translates to:
  /// **'Proporzionale {ratio}'**
  String splitProportionalRatio(Object ratio);

  /// No description provided for @splitCustomRatio.
  ///
  /// In it, this message translates to:
  /// **'Personalizzata {ratio}'**
  String splitCustomRatio(Object ratio);

  /// No description provided for @paletteMatchaSageDesc.
  ///
  /// In it, this message translates to:
  /// **'Verde salvia pastello & crema'**
  String get paletteMatchaSageDesc;

  /// No description provided for @paletteLavenderMistDesc.
  ///
  /// In it, this message translates to:
  /// **'Lilla lavanda & glicine tenue'**
  String get paletteLavenderMistDesc;

  /// No description provided for @palettePeachBlossomDesc.
  ///
  /// In it, this message translates to:
  /// **'Pesca caldo & albicocca'**
  String get palettePeachBlossomDesc;

  /// No description provided for @paletteSkySereneDesc.
  ///
  /// In it, this message translates to:
  /// **'Azzurro carta da zucchero & nebbia'**
  String get paletteSkySereneDesc;

  /// No description provided for @paletteButtercreamSandDesc.
  ///
  /// In it, this message translates to:
  /// **'Giallo burro & sabbia calda'**
  String get paletteButtercreamSandDesc;

  /// No description provided for @themeTitle.
  ///
  /// In it, this message translates to:
  /// **'Tema e colori'**
  String get themeTitle;

  /// No description provided for @themeBrightness.
  ///
  /// In it, this message translates to:
  /// **'Luminosità'**
  String get themeBrightness;

  /// No description provided for @themeModeSystem.
  ///
  /// In it, this message translates to:
  /// **'Sistema'**
  String get themeModeSystem;

  /// No description provided for @themeModeLight.
  ///
  /// In it, this message translates to:
  /// **'Chiaro'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In it, this message translates to:
  /// **'Scuro'**
  String get themeModeDark;

  /// No description provided for @themeModeSystemHint.
  ///
  /// In it, this message translates to:
  /// **'Segue il tema chiaro o scuro del telefono.'**
  String get themeModeSystemHint;

  /// No description provided for @themeModeLightHint.
  ///
  /// In it, this message translates to:
  /// **'Sempre in variante Light Pastel.'**
  String get themeModeLightHint;

  /// No description provided for @themeModeDarkHint.
  ///
  /// In it, this message translates to:
  /// **'Sempre in variante Soft Dark, più riposante di sera.'**
  String get themeModeDarkHint;

  /// No description provided for @themePalette.
  ///
  /// In it, this message translates to:
  /// **'Palette pastello'**
  String get themePalette;

  /// No description provided for @themeLivePreview.
  ///
  /// In it, this message translates to:
  /// **'Anteprima dal vivo'**
  String get themeLivePreview;

  /// No description provided for @themePreviewAction.
  ///
  /// In it, this message translates to:
  /// **'Azione'**
  String get themePreviewAction;

  /// No description provided for @commonMine.
  ///
  /// In it, this message translates to:
  /// **'Mio'**
  String get commonMine;

  /// No description provided for @commonYours.
  ///
  /// In it, this message translates to:
  /// **'Tuo'**
  String get commonYours;

  /// No description provided for @languageTitle.
  ///
  /// In it, this message translates to:
  /// **'Lingua'**
  String get languageTitle;

  /// No description provided for @languageSystem.
  ///
  /// In it, this message translates to:
  /// **'Sistema'**
  String get languageSystem;

  /// No description provided for @languageSystemHint.
  ///
  /// In it, this message translates to:
  /// **'Segue la lingua del telefono · ora {language}'**
  String languageSystemHint(Object language);

  /// No description provided for @languageItalianHint.
  ///
  /// In it, this message translates to:
  /// **'Interfaccia, report e dati demo in italiano'**
  String get languageItalianHint;

  /// No description provided for @languageEnglishHint.
  ///
  /// In it, this message translates to:
  /// **'Interfaccia, report e dati demo in inglese'**
  String get languageEnglishHint;

  /// No description provided for @languageFormats.
  ///
  /// In it, this message translates to:
  /// **'Formati'**
  String get languageFormats;

  /// No description provided for @languageFormatAmount.
  ///
  /// In it, this message translates to:
  /// **'Importi'**
  String get languageFormatAmount;

  /// No description provided for @languageFormatDate.
  ///
  /// In it, this message translates to:
  /// **'Date'**
  String get languageFormatDate;

  /// No description provided for @languageNote.
  ///
  /// In it, this message translates to:
  /// **'Se il telefono usa una lingua diversa da italiano o inglese, con \"Sistema\" l\'app resta in italiano. La valuta è sempre l\'euro.'**
  String get languageNote;

  /// No description provided for @settingsTitle.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get settingsTitle;

  /// No description provided for @settingsProfileSubtitle.
  ///
  /// In it, this message translates to:
  /// **'{couple} · modalità {mode}'**
  String settingsProfileSubtitle(Object couple, Object mode);

  /// No description provided for @settingsFinances.
  ///
  /// In it, this message translates to:
  /// **'Finanze'**
  String get settingsFinances;

  /// No description provided for @settingsAccounts.
  ///
  /// In it, this message translates to:
  /// **'Conti e privacy'**
  String get settingsAccounts;

  /// No description provided for @settingsAccountsHint.
  ///
  /// In it, this message translates to:
  /// **'Mio, Tuo, Nostro · visibilità per il partner'**
  String get settingsAccountsHint;

  /// No description provided for @settingsIncomes.
  ///
  /// In it, this message translates to:
  /// **'Stipendi ed entrate'**
  String get settingsIncomes;

  /// No description provided for @settingsIncomesHint.
  ///
  /// In it, this message translates to:
  /// **'Netto, giorno di accredito, 13ª/14ª, aumenti'**
  String get settingsIncomesHint;

  /// No description provided for @settingsRecurring.
  ///
  /// In it, this message translates to:
  /// **'Spese fisse e ricorrenti'**
  String get settingsRecurring;

  /// No description provided for @settingsRecurringHint.
  ///
  /// In it, this message translates to:
  /// **'Affitto, bollette, abbonamenti, PAC automatici'**
  String get settingsRecurringHint;

  /// No description provided for @settingsSplit.
  ///
  /// In it, this message translates to:
  /// **'Ripartizione spese di coppia'**
  String get settingsSplit;

  /// No description provided for @settingsAppearance.
  ///
  /// In it, this message translates to:
  /// **'Aspetto e sicurezza'**
  String get settingsAppearance;

  /// No description provided for @settingsBiometricOn.
  ///
  /// In it, this message translates to:
  /// **'Sblocco biometrico attivo'**
  String get settingsBiometricOn;

  /// No description provided for @settingsBiometricOff.
  ///
  /// In it, this message translates to:
  /// **'Sblocco biometrico disattivato'**
  String get settingsBiometricOff;

  /// No description provided for @settingsData.
  ///
  /// In it, this message translates to:
  /// **'Dati'**
  String get settingsData;

  /// No description provided for @settingsCloudSync.
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione cloud'**
  String get settingsCloudSync;

  /// No description provided for @settingsSyncError.
  ///
  /// In it, this message translates to:
  /// **'Errore: {message}'**
  String settingsSyncError(Object message);

  /// No description provided for @settingsSyncOffline.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Offline · 1 modifica in coda} other{Offline · {count} modifiche in coda}}'**
  String settingsSyncOffline(num count);

  /// No description provided for @settingsSyncRealtime.
  ///
  /// In it, this message translates to:
  /// **'Firebase · tempo reale attivo'**
  String get settingsSyncRealtime;

  /// No description provided for @settingsSyncConnected.
  ///
  /// In it, this message translates to:
  /// **'Firebase collegato'**
  String get settingsSyncConnected;

  /// No description provided for @settingsSyncInactive.
  ///
  /// In it, this message translates to:
  /// **'Non attiva ({mode})'**
  String settingsSyncInactive(Object mode);

  /// No description provided for @settingsExport.
  ///
  /// In it, this message translates to:
  /// **'Esporta e gestisci i dati'**
  String get settingsExport;

  /// No description provided for @settingsExportHint.
  ///
  /// In it, this message translates to:
  /// **'CSV, Excel, PDF · reset dei dati'**
  String get settingsExportHint;

  /// No description provided for @settingsCoupleCode.
  ///
  /// In it, this message translates to:
  /// **'Codice di coppia'**
  String get settingsCoupleCode;

  /// No description provided for @settingsApp.
  ///
  /// In it, this message translates to:
  /// **'App'**
  String get settingsApp;

  /// No description provided for @settingsFooter.
  ///
  /// In it, this message translates to:
  /// **'Finanze personali e di coppia · progetto open source'**
  String get settingsFooter;

  /// No description provided for @dataExportTitle.
  ///
  /// In it, this message translates to:
  /// **'Esporta CSV, Excel o PDF'**
  String get dataExportTitle;

  /// No description provided for @dataVisibleTransactions.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 movimento visibile} other{{count} movimenti visibili}}'**
  String dataVisibleTransactions(num count);

  /// No description provided for @dataManage.
  ///
  /// In it, this message translates to:
  /// **'Gestione'**
  String get dataManage;

  /// No description provided for @dataRegenerateDemo.
  ///
  /// In it, this message translates to:
  /// **'Rigenera i dati demo'**
  String get dataRegenerateDemo;

  /// No description provided for @dataRegenerateDemoHint.
  ///
  /// In it, this message translates to:
  /// **'Ricrea 12 mesi di dati di esempio aggiornati a oggi, nella lingua attuale'**
  String get dataRegenerateDemoHint;

  /// No description provided for @dataRegenerateDemoConfirm.
  ///
  /// In it, this message translates to:
  /// **'Rigenerare la demo?'**
  String get dataRegenerateDemoConfirm;

  /// No description provided for @dataRegenerateDemoMessage.
  ///
  /// In it, this message translates to:
  /// **'I dati demo attuali verranno sostituiti.'**
  String get dataRegenerateDemoMessage;

  /// No description provided for @dataDemoRegenerated.
  ///
  /// In it, this message translates to:
  /// **'Demo rigenerata'**
  String get dataDemoRegenerated;

  /// No description provided for @dataExitDemo.
  ///
  /// In it, this message translates to:
  /// **'Esci dalla demo'**
  String get dataExitDemo;

  /// No description provided for @dataWipeLocal.
  ///
  /// In it, this message translates to:
  /// **'Cancella tutti i dati locali'**
  String get dataWipeLocal;

  /// No description provided for @dataWipeCloudHint.
  ///
  /// In it, this message translates to:
  /// **'Svuota questo telefono (i dati su Firebase restano)'**
  String get dataWipeCloudHint;

  /// No description provided for @dataWipeLocalHint.
  ///
  /// In it, this message translates to:
  /// **'Torna alla configurazione iniziale'**
  String get dataWipeLocalHint;

  /// No description provided for @dataWipeLocalMessage.
  ///
  /// In it, this message translates to:
  /// **'Tutti i dati di questo telefono, comprese le foto degli scontrini, verranno eliminati definitivamente. Esporta prima un backup se ti serve.'**
  String get dataWipeLocalMessage;

  /// No description provided for @dataWipeCloudMessage.
  ///
  /// In it, this message translates to:
  /// **'Questo telefono verrà svuotato e tornerai alla schermata iniziale. I dati su Firebase restano al sicuro.'**
  String get dataWipeCloudMessage;

  /// No description provided for @dataWipeCloudPendingMessage.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{C\'è ancora 1 modifica non sincronizzata che andrà persa. Torna online e sincronizza prima di continuare, se puoi.} other{Ci sono ancora {count} modifiche non sincronizzate che andranno perse. Torna online e sincronizza prima di continuare, se puoi.}}'**
  String dataWipeCloudPendingMessage(num count);

  /// No description provided for @dataExitDemoMessage.
  ///
  /// In it, this message translates to:
  /// **'Tornerai alla schermata iniziale.'**
  String get dataExitDemoMessage;

  /// No description provided for @dataExitDemoConfirm.
  ///
  /// In it, this message translates to:
  /// **'Uscire dalla demo?'**
  String get dataExitDemoConfirm;

  /// No description provided for @dataWipeConfirm.
  ///
  /// In it, this message translates to:
  /// **'Cancellare i dati?'**
  String get dataWipeConfirm;

  /// No description provided for @dataModeFooter.
  ///
  /// In it, this message translates to:
  /// **'Modalità {mode}: {description}.'**
  String dataModeFooter(Object mode, Object description);

  /// No description provided for @cloudSynced.
  ///
  /// In it, this message translates to:
  /// **'Tutto sincronizzato'**
  String get cloudSynced;

  /// No description provided for @cloudSyncing.
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione in corso'**
  String get cloudSyncing;

  /// No description provided for @cloudOffline.
  ///
  /// In it, this message translates to:
  /// **'Offline'**
  String get cloudOffline;

  /// No description provided for @cloudSyncError.
  ///
  /// In it, this message translates to:
  /// **'Errore di sincronizzazione'**
  String get cloudSyncError;

  /// No description provided for @cloudNotSignedIn.
  ///
  /// In it, this message translates to:
  /// **'Non autenticato'**
  String get cloudNotSignedIn;

  /// No description provided for @cloudRealtime.
  ///
  /// In it, this message translates to:
  /// **'Tempo reale'**
  String get cloudRealtime;

  /// No description provided for @cloudConnected.
  ///
  /// In it, this message translates to:
  /// **'Connesso'**
  String get cloudConnected;

  /// No description provided for @cloudDisconnected.
  ///
  /// In it, this message translates to:
  /// **'Non connesso'**
  String get cloudDisconnected;

  /// No description provided for @cloudQueued.
  ///
  /// In it, this message translates to:
  /// **'Modifiche in coda'**
  String get cloudQueued;

  /// No description provided for @cloudLastSync.
  ///
  /// In it, this message translates to:
  /// **'Ultima sincronizzazione'**
  String get cloudLastSync;

  /// No description provided for @cloudSyncNow.
  ///
  /// In it, this message translates to:
  /// **'Sincronizza ora'**
  String get cloudSyncNow;

  /// No description provided for @cloudFirebaseProject.
  ///
  /// In it, this message translates to:
  /// **'Progetto Firebase'**
  String get cloudFirebaseProject;

  /// No description provided for @cloudInvitePartner.
  ///
  /// In it, this message translates to:
  /// **'Invita il partner'**
  String get cloudInvitePartner;

  /// No description provided for @cloudSignOut.
  ///
  /// In it, this message translates to:
  /// **'Esci dall\'account'**
  String get cloudSignOut;

  /// No description provided for @cloudSignOutHint.
  ///
  /// In it, this message translates to:
  /// **'I dati restano su Firebase; questo telefono viene svuotato'**
  String get cloudSignOutHint;

  /// No description provided for @cloudSignOutConfirm.
  ///
  /// In it, this message translates to:
  /// **'Uscire dall\'account?'**
  String get cloudSignOutConfirm;

  /// No description provided for @cloudSignOutMessage.
  ///
  /// In it, this message translates to:
  /// **'Questo telefono verrà svuotato. I dati sul cloud restano al sicuro e torneranno al prossimo accesso.'**
  String get cloudSignOutMessage;

  /// No description provided for @cloudSignOutAction.
  ///
  /// In it, this message translates to:
  /// **'Esci'**
  String get cloudSignOutAction;

  /// No description provided for @cloudCurrentMode.
  ///
  /// In it, this message translates to:
  /// **'Modalità attuale: {mode}'**
  String cloudCurrentMode(Object mode);

  /// No description provided for @cloudSetupExplainDemo.
  ///
  /// In it, this message translates to:
  /// **'Per sincronizzare due telefoni (Android + iPhone) in tempo reale serve il progetto Firebase configurato nell\'app, con accesso Email/Password, Firestore e le regole di sicurezza del repository. Il passaggio al cloud crea un nuovo spazio di coppia: i dati demo di questo telefono verranno sostituiti.'**
  String get cloudSetupExplainDemo;

  /// No description provided for @cloudSetupExplainLocal.
  ///
  /// In it, this message translates to:
  /// **'Per sincronizzare due telefoni (Android + iPhone) in tempo reale serve il progetto Firebase configurato nell\'app, con accesso Email/Password, Firestore e le regole di sicurezza del repository. Il passaggio al cloud crea un nuovo spazio di coppia: i dati locali di questo telefono verranno sostituiti.'**
  String get cloudSetupExplainLocal;

  /// No description provided for @cloudSwitchConfirm.
  ///
  /// In it, this message translates to:
  /// **'Passare al cloud?'**
  String get cloudSwitchConfirm;

  /// No description provided for @cloudSwitchMessage.
  ///
  /// In it, this message translates to:
  /// **'Tornerai alla configurazione iniziale per accedere a Firebase e collegare il partner.'**
  String get cloudSwitchMessage;

  /// No description provided for @cloudSwitchMessageLocal.
  ///
  /// In it, this message translates to:
  /// **'Tornerai alla configurazione iniziale per accedere a Firebase e collegare il partner. I dati locali di questo telefono verranno eliminati: esporta prima un backup se ti serve.'**
  String get cloudSwitchMessageLocal;

  /// No description provided for @commonContinue.
  ///
  /// In it, this message translates to:
  /// **'Continua'**
  String get commonContinue;

  /// No description provided for @cloudConfigured.
  ///
  /// In it, this message translates to:
  /// **'Firebase è configurato in questa build (progetto {project}).'**
  String cloudConfigured(Object project);

  /// No description provided for @cloudNotConfigured.
  ///
  /// In it, this message translates to:
  /// **'Firebase non è configurato in questa build: servono android/app/google-services.json e ios/Runner/GoogleService-Info.plist del tuo progetto (vedi README).'**
  String get cloudNotConfigured;

  /// No description provided for @cloudSetup.
  ///
  /// In it, this message translates to:
  /// **'Configura la sincronizzazione'**
  String get cloudSetup;

  /// No description provided for @profileTitle.
  ///
  /// In it, this message translates to:
  /// **'Profilo e coppia'**
  String get profileTitle;

  /// No description provided for @profileOtherReadOnly.
  ///
  /// In it, this message translates to:
  /// **'Il profilo di {name} può essere modificato solo dal suo telefono.'**
  String profileOtherReadOnly(Object name);

  /// No description provided for @profileCoupleSpace.
  ///
  /// In it, this message translates to:
  /// **'Spazio di coppia'**
  String get profileCoupleSpace;

  /// No description provided for @commonName.
  ///
  /// In it, this message translates to:
  /// **'Nome'**
  String get commonName;

  /// No description provided for @profileNameUpdated.
  ///
  /// In it, this message translates to:
  /// **'Nome aggiornato'**
  String get profileNameUpdated;

  /// No description provided for @commonSave.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get commonSave;

  /// No description provided for @profilePartnerA.
  ///
  /// In it, this message translates to:
  /// **'Partner A'**
  String get profilePartnerA;

  /// No description provided for @profilePartnerB.
  ///
  /// In it, this message translates to:
  /// **'Partner B'**
  String get profilePartnerB;

  /// No description provided for @profileUpdated.
  ///
  /// In it, this message translates to:
  /// **'Profilo aggiornato'**
  String get profileUpdated;

  /// No description provided for @splitTitle.
  ///
  /// In it, this message translates to:
  /// **'Ripartizione'**
  String get splitTitle;

  /// No description provided for @splitSaved.
  ///
  /// In it, this message translates to:
  /// **'Regole aggiornate: varranno per le prossime spese'**
  String get splitSaved;

  /// No description provided for @splitFrozenNote.
  ///
  /// In it, this message translates to:
  /// **'Le quote di ogni spesa vengono \"congelate\" al momento della registrazione: cambiare la regola non modifica lo storico.'**
  String get splitFrozenNote;

  /// No description provided for @splitZeroIncomesBoth.
  ///
  /// In it, this message translates to:
  /// **'Nessuno stipendio inserito: finché mancano le entrate la ripartizione proporzionale resta al 50/50.'**
  String get splitZeroIncomesBoth;

  /// No description provided for @splitZeroIncomeOne.
  ///
  /// In it, this message translates to:
  /// **'Lo stipendio di {name} è a zero: con la ripartizione proporzionale le spese comuni sono tutte a carico dell\'altro partner.'**
  String splitZeroIncomeOne(Object name);

  /// No description provided for @splitSampleTitle.
  ///
  /// In it, this message translates to:
  /// **'Su una spesa di {amount}'**
  String splitSampleTitle(Object amount);

  /// No description provided for @splitBufferTitle.
  ///
  /// In it, this message translates to:
  /// **'Cuscinetto di sicurezza PAC'**
  String get splitBufferTitle;

  /// No description provided for @splitBufferHint.
  ///
  /// In it, this message translates to:
  /// **'Trattieni il {percent}% del surplus prima di proporlo come investibile'**
  String splitBufferHint(Object percent);

  /// No description provided for @accountsNew.
  ///
  /// In it, this message translates to:
  /// **'Nuovo conto'**
  String get accountsNew;

  /// No description provided for @accountsMine.
  ///
  /// In it, this message translates to:
  /// **'Miei · {name}'**
  String accountsMine(Object name);

  /// No description provided for @accountsOf.
  ///
  /// In it, this message translates to:
  /// **'Di {name}'**
  String accountsOf(Object name);

  /// No description provided for @accountsJoint.
  ///
  /// In it, this message translates to:
  /// **'Nostri · cointestati'**
  String get accountsJoint;

  /// No description provided for @accountsPrivacyNote.
  ///
  /// In it, this message translates to:
  /// **'Privato: invisibile al partner · Solo saldo: il partner vede solo il totale · Trasparente: visibilità completa. I conti cointestati sono sempre trasparenti.'**
  String get accountsPrivacyNote;

  /// No description provided for @accountsNone.
  ///
  /// In it, this message translates to:
  /// **'Nessun conto'**
  String get accountsNone;

  /// No description provided for @accountsClosedName.
  ///
  /// In it, this message translates to:
  /// **'{name} (chiuso)'**
  String accountsClosedName(Object name);

  /// No description provided for @accountsJointLabel.
  ///
  /// In it, this message translates to:
  /// **'Cointestato'**
  String get accountsJointLabel;

  /// No description provided for @accountsBalanceOnlyYou.
  ///
  /// In it, this message translates to:
  /// **'vedi solo il saldo'**
  String get accountsBalanceOnlyYou;

  /// No description provided for @accountsNameRequired.
  ///
  /// In it, this message translates to:
  /// **'Dai un nome al conto'**
  String get accountsNameRequired;

  /// No description provided for @accountsDeleteInUse.
  ///
  /// In it, this message translates to:
  /// **'Il conto ha movimenti o pianificazioni collegati: chiudilo invece di eliminarlo.'**
  String get accountsDeleteInUse;

  /// No description provided for @accountsDeleteConfirm.
  ///
  /// In it, this message translates to:
  /// **'Eliminare il conto?'**
  String get accountsDeleteConfirm;

  /// No description provided for @accountsDeleteMessage.
  ///
  /// In it, this message translates to:
  /// **'\"{name}\" non ha movimenti né pianificazioni collegati e verrà eliminato.'**
  String accountsDeleteMessage(Object name);

  /// No description provided for @commonDelete.
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get commonDelete;

  /// No description provided for @accountsEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica conto'**
  String get accountsEdit;

  /// No description provided for @accountsPersonal.
  ///
  /// In it, this message translates to:
  /// **'Personale'**
  String get accountsPersonal;

  /// No description provided for @accountsNameLabel.
  ///
  /// In it, this message translates to:
  /// **'Nome del conto'**
  String get accountsNameLabel;

  /// No description provided for @accountsDebtLabel.
  ///
  /// In it, this message translates to:
  /// **'Debito residuo (negativo)'**
  String get accountsDebtLabel;

  /// No description provided for @accountsCurrentBalance.
  ///
  /// In it, this message translates to:
  /// **'Saldo attuale'**
  String get accountsCurrentBalance;

  /// No description provided for @accountsMarketValue.
  ///
  /// In it, this message translates to:
  /// **'Aggiorna valore di mercato'**
  String get accountsMarketValue;

  /// No description provided for @accountsAdjustBalance.
  ///
  /// In it, this message translates to:
  /// **'Rettifica saldo (opzionale)'**
  String get accountsAdjustBalance;

  /// No description provided for @accountsAdjustHint.
  ///
  /// In it, this message translates to:
  /// **'Crea un movimento di rettifica: lo storico resta coerente.'**
  String get accountsAdjustHint;

  /// No description provided for @accountsVisibility.
  ///
  /// In it, this message translates to:
  /// **'Visibilità per il partner'**
  String get accountsVisibility;

  /// No description provided for @accountsCloseConfirm.
  ///
  /// In it, this message translates to:
  /// **'Chiudere il conto?'**
  String get accountsCloseConfirm;

  /// No description provided for @accountsCloseMessage.
  ///
  /// In it, this message translates to:
  /// **'Il conto viene archiviato: i movimenti restano nello storico e nei report.'**
  String get accountsCloseMessage;

  /// No description provided for @accountsClose.
  ///
  /// In it, this message translates to:
  /// **'Chiudi conto'**
  String get accountsClose;

  /// No description provided for @accountsReopen.
  ///
  /// In it, this message translates to:
  /// **'Riapri conto'**
  String get accountsReopen;

  /// No description provided for @accountsDelete.
  ///
  /// In it, this message translates to:
  /// **'Elimina conto'**
  String get accountsDelete;

  /// No description provided for @commonAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi'**
  String get commonAdd;

  /// No description provided for @incomesNone.
  ///
  /// In it, this message translates to:
  /// **'Nessuna entrata configurata'**
  String get incomesNone;

  /// No description provided for @incomesEndedOn.
  ///
  /// In it, this message translates to:
  /// **'Terminata il {date}'**
  String incomesEndedOn(Object date);

  /// No description provided for @incomesPayDay.
  ///
  /// In it, this message translates to:
  /// **'Accredito il {day}'**
  String incomesPayDay(Object day);

  /// No description provided for @incomesThirteenthShort.
  ///
  /// In it, this message translates to:
  /// **'13ª'**
  String get incomesThirteenthShort;

  /// No description provided for @incomesFourteenthShort.
  ///
  /// In it, this message translates to:
  /// **'14ª'**
  String get incomesFourteenthShort;

  /// No description provided for @incomesAutoPost.
  ///
  /// In it, this message translates to:
  /// **'registrazione automatica'**
  String get incomesAutoPost;

  /// No description provided for @incomesManualPost.
  ///
  /// In it, this message translates to:
  /// **'registrazione manuale'**
  String get incomesManualPost;

  /// No description provided for @incomesHistory.
  ///
  /// In it, this message translates to:
  /// **'Storico'**
  String get incomesHistory;

  /// No description provided for @incomesValidRange.
  ///
  /// In it, this message translates to:
  /// **'dal {from} al {to}'**
  String incomesValidRange(Object from, Object to);

  /// No description provided for @incomesValidFrom.
  ///
  /// In it, this message translates to:
  /// **'dal {from}'**
  String incomesValidFrom(Object from);

  /// No description provided for @incomesAmountRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci l\'importo netto'**
  String get incomesAmountRequired;

  /// No description provided for @incomesEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica entrata'**
  String get incomesEdit;

  /// No description provided for @incomesNew.
  ///
  /// In it, this message translates to:
  /// **'Nuova entrata'**
  String get incomesNew;

  /// No description provided for @commonDescription.
  ///
  /// In it, this message translates to:
  /// **'Descrizione'**
  String get commonDescription;

  /// No description provided for @incomesVariableAverage.
  ///
  /// In it, this message translates to:
  /// **'Media mensile stimata'**
  String get incomesVariableAverage;

  /// No description provided for @incomesNetMonthly.
  ///
  /// In it, this message translates to:
  /// **'Netto mensile'**
  String get incomesNetMonthly;

  /// No description provided for @incomesPayDayLabel.
  ///
  /// In it, this message translates to:
  /// **'Giorno di accredito'**
  String get incomesPayDayLabel;

  /// No description provided for @incomesThirteenth.
  ///
  /// In it, this message translates to:
  /// **'13ª mensilità'**
  String get incomesThirteenth;

  /// No description provided for @incomesFourteenth.
  ///
  /// In it, this message translates to:
  /// **'14ª mensilità'**
  String get incomesFourteenth;

  /// No description provided for @incomesAmortize.
  ///
  /// In it, this message translates to:
  /// **'Spalma le mensilità extra nel budget'**
  String get incomesAmortize;

  /// No description provided for @incomesAmortizeHint.
  ///
  /// In it, this message translates to:
  /// **'Il budget mensile include 1/12 di 13ª e 14ª'**
  String get incomesAmortizeHint;

  /// No description provided for @incomesAutoPostToggle.
  ///
  /// In it, this message translates to:
  /// **'Registra automaticamente l\'accredito'**
  String get incomesAutoPostToggle;

  /// No description provided for @incomesAccount.
  ///
  /// In it, this message translates to:
  /// **'Conto di accredito'**
  String get incomesAccount;

  /// No description provided for @incomesEffectiveTitle.
  ///
  /// In it, this message translates to:
  /// **'Da quando vale la modifica?'**
  String get incomesEffectiveTitle;

  /// No description provided for @incomesEffectiveHint.
  ///
  /// In it, this message translates to:
  /// **'I mesi precedenti restano calcolati con il vecchio importo.'**
  String get incomesEffectiveHint;

  /// No description provided for @incomesStopConfirm.
  ///
  /// In it, this message translates to:
  /// **'Interrompere questa entrata?'**
  String get incomesStopConfirm;

  /// No description provided for @incomesStopMessage.
  ///
  /// In it, this message translates to:
  /// **'L\'entrata smette di valere da oggi; lo storico resta invariato.'**
  String get incomesStopMessage;

  /// No description provided for @incomesStopAction.
  ///
  /// In it, this message translates to:
  /// **'Interrompi'**
  String get incomesStopAction;

  /// No description provided for @incomesStop.
  ///
  /// In it, this message translates to:
  /// **'Interrompi entrata (cambio lavoro)'**
  String get incomesStop;

  /// No description provided for @recurringTitle.
  ///
  /// In it, this message translates to:
  /// **'Spese ricorrenti'**
  String get recurringTitle;

  /// No description provided for @recurringFab.
  ///
  /// In it, this message translates to:
  /// **'Ricorrenza'**
  String get recurringFab;

  /// No description provided for @recurringMonthlyEquivalent.
  ///
  /// In it, this message translates to:
  /// **'Equivalente mensile delle spese ricorrenti'**
  String get recurringMonthlyEquivalent;

  /// No description provided for @recurringExpenses.
  ///
  /// In it, this message translates to:
  /// **'Spese'**
  String get recurringExpenses;

  /// No description provided for @recurringEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa ricorrente'**
  String get recurringEmptyTitle;

  /// No description provided for @recurringEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Affitto, bollette e abbonamenti si registrano da soli.'**
  String get recurringEmptyMessage;

  /// No description provided for @recurringAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi ricorrenza'**
  String get recurringAdd;

  /// No description provided for @recurringTransfers.
  ///
  /// In it, this message translates to:
  /// **'Trasferimenti automatici'**
  String get recurringTransfers;

  /// No description provided for @recurringTransfersHint.
  ///
  /// In it, this message translates to:
  /// **'Quote verso il conto cointestato, PAC, rate dei finanziamenti…'**
  String get recurringTransfersHint;

  /// No description provided for @recurringShared.
  ///
  /// In it, this message translates to:
  /// **'di coppia'**
  String get recurringShared;

  /// No description provided for @recurringPaused.
  ///
  /// In it, this message translates to:
  /// **'in pausa'**
  String get recurringPaused;

  /// No description provided for @recurringNext.
  ///
  /// In it, this message translates to:
  /// **'prossima: {when}'**
  String recurringNext(Object when);

  /// No description provided for @recurringPerMonth.
  ///
  /// In it, this message translates to:
  /// **'{amount}/mese'**
  String recurringPerMonth(Object amount);

  /// No description provided for @recurringResume.
  ///
  /// In it, this message translates to:
  /// **'Riattiva'**
  String get recurringResume;

  /// No description provided for @recurringPause.
  ///
  /// In it, this message translates to:
  /// **'Metti in pausa'**
  String get recurringPause;

  /// No description provided for @recurringRequired.
  ///
  /// In it, this message translates to:
  /// **'Titolo, importo e conto sono obbligatori'**
  String get recurringRequired;

  /// No description provided for @recurringDifferentTarget.
  ///
  /// In it, this message translates to:
  /// **'Scegli un conto di destinazione diverso'**
  String get recurringDifferentTarget;

  /// No description provided for @recurringEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica ricorrenza'**
  String get recurringEdit;

  /// No description provided for @recurringNew.
  ///
  /// In it, this message translates to:
  /// **'Nuova ricorrenza'**
  String get recurringNew;

  /// No description provided for @recurringEditHint.
  ///
  /// In it, this message translates to:
  /// **'Le modifiche valgono per le prossime scadenze: i movimenti già registrati non cambiano.'**
  String get recurringEditHint;

  /// No description provided for @commonTitle.
  ///
  /// In it, this message translates to:
  /// **'Titolo'**
  String get commonTitle;

  /// No description provided for @recurringTitleHint.
  ///
  /// In it, this message translates to:
  /// **'es. Affitto, Netflix, PAC ETF'**
  String get recurringTitleHint;

  /// No description provided for @recurringAmount.
  ///
  /// In it, this message translates to:
  /// **'Importo per scadenza'**
  String get recurringAmount;

  /// No description provided for @recurringDay.
  ///
  /// In it, this message translates to:
  /// **'Giorno di addebito'**
  String get recurringDay;

  /// No description provided for @recurringFromMonth.
  ///
  /// In it, this message translates to:
  /// **'Dal {month}'**
  String recurringFromMonth(Object month);

  /// No description provided for @recurringFirstMonth.
  ///
  /// In it, this message translates to:
  /// **'Mese della prima scadenza'**
  String get recurringFirstMonth;

  /// No description provided for @recurringFromAccount.
  ///
  /// In it, this message translates to:
  /// **'Da conto'**
  String get recurringFromAccount;

  /// No description provided for @recurringChargedAccount.
  ///
  /// In it, this message translates to:
  /// **'Conto addebitato'**
  String get recurringChargedAccount;

  /// No description provided for @recurringToAccount.
  ///
  /// In it, this message translates to:
  /// **'Verso conto'**
  String get recurringToAccount;

  /// No description provided for @commonMacroarea.
  ///
  /// In it, this message translates to:
  /// **'Macroarea'**
  String get commonMacroarea;

  /// No description provided for @recurringCoupleExpense.
  ///
  /// In it, this message translates to:
  /// **'Spesa di coppia'**
  String get recurringCoupleExpense;

  /// No description provided for @recurringSplitAs.
  ///
  /// In it, this message translates to:
  /// **'Ripartita {mode}'**
  String recurringSplitAs(Object mode);

  /// No description provided for @recurringFixed.
  ///
  /// In it, this message translates to:
  /// **'Spesa fissa'**
  String get recurringFixed;

  /// No description provided for @recurringFixedHint.
  ///
  /// In it, this message translates to:
  /// **'Esclusa dal budget variabile (affitto, bollette…)'**
  String get recurringFixedHint;

  /// No description provided for @recurringAutoPost.
  ///
  /// In it, this message translates to:
  /// **'Registra automaticamente alla scadenza'**
  String get recurringAutoPost;

  /// No description provided for @recurringReminder.
  ///
  /// In it, this message translates to:
  /// **'{days, plural, =0{Promemoria il giorno stesso} =1{Promemoria 1 giorno prima} other{Promemoria {days} giorni prima}}'**
  String recurringReminder(num days);

  /// No description provided for @recurringDeleteConfirm.
  ///
  /// In it, this message translates to:
  /// **'Eliminare la ricorrenza?'**
  String get recurringDeleteConfirm;

  /// No description provided for @recurringDeleteMessage.
  ///
  /// In it, this message translates to:
  /// **'I movimenti già registrati restano nello storico.'**
  String get recurringDeleteMessage;

  /// No description provided for @recurringDelete.
  ///
  /// In it, this message translates to:
  /// **'Elimina ricorrenza'**
  String get recurringDelete;

  /// No description provided for @notifUpdateTitle.
  ///
  /// In it, this message translates to:
  /// **'Nuova versione di FinCouple disponibile'**
  String get notifUpdateTitle;

  /// No description provided for @notifUpdateBody.
  ///
  /// In it, this message translates to:
  /// **'FinCouple {version} · Tocca per aggiornare su GitHub'**
  String notifUpdateBody(Object version);

  /// No description provided for @notifUpdatesChannel.
  ///
  /// In it, this message translates to:
  /// **'Aggiornamenti app'**
  String get notifUpdatesChannel;

  /// No description provided for @notifUpdatesChannelDesc.
  ///
  /// In it, this message translates to:
  /// **'Avviso quando esce una nuova versione'**
  String get notifUpdatesChannelDesc;

  /// No description provided for @notifRemindersChannel.
  ///
  /// In it, this message translates to:
  /// **'Promemoria FinCouple'**
  String get notifRemindersChannel;

  /// No description provided for @notifRemindersChannelDesc.
  ///
  /// In it, this message translates to:
  /// **'Scadenze, stime da convertire e garanzie'**
  String get notifRemindersChannelDesc;

  /// No description provided for @updateUpToDate.
  ///
  /// In it, this message translates to:
  /// **'Hai già l\'ultima versione ({version})'**
  String updateUpToDate(Object version);

  /// No description provided for @updateNoReleases.
  ///
  /// In it, this message translates to:
  /// **'Nessuna release pubblicata su GitHub'**
  String get updateNoReleases;

  /// No description provided for @updateCheckFailed.
  ///
  /// In it, this message translates to:
  /// **'Controllo non riuscito'**
  String get updateCheckFailed;

  /// No description provided for @updateTitle.
  ///
  /// In it, this message translates to:
  /// **'Aggiornamenti app'**
  String get updateTitle;

  /// No description provided for @updateInstalled.
  ///
  /// In it, this message translates to:
  /// **'Versione installata {version}'**
  String updateInstalled(Object version);

  /// No description provided for @updateLastCheckNever.
  ///
  /// In it, this message translates to:
  /// **'Ultimo controllo: mai'**
  String get updateLastCheckNever;

  /// No description provided for @updateLastCheck.
  ///
  /// In it, this message translates to:
  /// **'Ultimo controllo: {when}'**
  String updateLastCheck(Object when);

  /// No description provided for @updateAvailableShort.
  ///
  /// In it, this message translates to:
  /// **'Disponibile FinCouple {version}'**
  String updateAvailableShort(Object version);

  /// No description provided for @updateWhatsNew.
  ///
  /// In it, this message translates to:
  /// **'Novità'**
  String get updateWhatsNew;

  /// No description provided for @updateAutoCheck.
  ///
  /// In it, this message translates to:
  /// **'Controllo automatico giornaliero'**
  String get updateAutoCheck;

  /// No description provided for @updateAutoCheckAndroid.
  ///
  /// In it, this message translates to:
  /// **'Ogni 24 ore, anche ad app chiusa: notifica le nuove versioni'**
  String get updateAutoCheckAndroid;

  /// No description provided for @updateAutoCheckIos.
  ///
  /// In it, this message translates to:
  /// **'All\'apertura dell\'app, ogni 24 ore: notifica le nuove versioni'**
  String get updateAutoCheckIos;

  /// No description provided for @updateChecking.
  ///
  /// In it, this message translates to:
  /// **'Controllo in corso…'**
  String get updateChecking;

  /// No description provided for @updateCheckNow.
  ///
  /// In it, this message translates to:
  /// **'Controlla aggiornamenti'**
  String get updateCheckNow;

  /// No description provided for @updateBrowserFailed.
  ///
  /// In it, this message translates to:
  /// **'Impossibile aprire il browser: visita {url}'**
  String updateBrowserFailed(Object url);

  /// No description provided for @updateNewVersion.
  ///
  /// In it, this message translates to:
  /// **'Nuova versione disponibile'**
  String get updateNewVersion;

  /// No description provided for @updatePublishedOn.
  ///
  /// In it, this message translates to:
  /// **'Pubblicata il {date} · {name}'**
  String updatePublishedOn(Object date, Object name);

  /// No description provided for @updateDownload.
  ///
  /// In it, this message translates to:
  /// **'Scarica aggiornamento su GitHub'**
  String get updateDownload;

  /// No description provided for @updateApkHint.
  ///
  /// In it, this message translates to:
  /// **'Scarica l\'APK e aprilo per installare sopra la versione attuale: i dati restano sul telefono.'**
  String get updateApkHint;

  /// No description provided for @updateReleasePageHint.
  ///
  /// In it, this message translates to:
  /// **'Si apre la pagina della release su GitHub con le istruzioni di installazione.'**
  String get updateReleasePageHint;

  /// No description provided for @updateLater.
  ///
  /// In it, this message translates to:
  /// **'Più tardi'**
  String get updateLater;

  /// No description provided for @updateNoNotes.
  ///
  /// In it, this message translates to:
  /// **'Nessuna nota di rilascio per questa versione.'**
  String get updateNoNotes;

  /// No description provided for @updateBannerTitle.
  ///
  /// In it, this message translates to:
  /// **'FinCouple {version} è disponibile'**
  String updateBannerTitle(Object version);

  /// No description provided for @updateBannerHint.
  ///
  /// In it, this message translates to:
  /// **'Tocca per le novità e il download'**
  String get updateBannerHint;

  /// No description provided for @commonHide.
  ///
  /// In it, this message translates to:
  /// **'Nascondi'**
  String get commonHide;

  /// No description provided for @updateErrorRateLimit.
  ///
  /// In it, this message translates to:
  /// **'GitHub ha limitato le richieste: riprova più tardi.'**
  String get updateErrorRateLimit;

  /// No description provided for @updateErrorStatus.
  ///
  /// In it, this message translates to:
  /// **'GitHub non è disponibile ({status}).'**
  String updateErrorStatus(Object status);

  /// No description provided for @updateErrorTimeout.
  ///
  /// In it, this message translates to:
  /// **'Il controllo ha impiegato troppo tempo.'**
  String get updateErrorTimeout;

  /// No description provided for @updateErrorInvalid.
  ///
  /// In it, this message translates to:
  /// **'Risposta di GitHub non valida.'**
  String get updateErrorInvalid;

  /// No description provided for @updateErrorOffline.
  ///
  /// In it, this message translates to:
  /// **'Sei offline: controlla la connessione.'**
  String get updateErrorOffline;

  /// No description provided for @welcomeSlide1Title.
  ///
  /// In it, this message translates to:
  /// **'Mio, Tuo, Nostro'**
  String get welcomeSlide1Title;

  /// No description provided for @welcomeSlide1Body.
  ///
  /// In it, this message translates to:
  /// **'Conti personali e cointestati con una matrice privacy su misura: privato, solo saldo o trasparente.'**
  String get welcomeSlide1Body;

  /// No description provided for @welcomeSlide2Title.
  ///
  /// In it, this message translates to:
  /// **'Obiettivi e reverse budgeting'**
  String get welcomeSlide2Title;

  /// No description provided for @welcomeSlide2Body.
  ///
  /// In it, this message translates to:
  /// **'Scopri quanto potete spendere oggi senza intaccare l\'auto, la casa o il fondo emergenza — e quanto investire nel PAC.'**
  String get welcomeSlide2Body;

  /// No description provided for @welcomeSlide3Title.
  ///
  /// In it, this message translates to:
  /// **'Scontrini, calendario, previsioni'**
  String get welcomeSlide3Title;

  /// No description provided for @welcomeSlide3Body.
  ///
  /// In it, this message translates to:
  /// **'Scansiona gli scontrini sul telefono, pianifica le spese \"da definire\" e guarda la liquidità reale dei prossimi giorni.'**
  String get welcomeSlide3Body;

  /// No description provided for @welcomeSkip.
  ///
  /// In it, this message translates to:
  /// **'Salta'**
  String get welcomeSkip;

  /// No description provided for @welcomeStart.
  ///
  /// In it, this message translates to:
  /// **'Iniziamo'**
  String get welcomeStart;

  /// No description provided for @commonNext.
  ///
  /// In it, this message translates to:
  /// **'Avanti'**
  String get commonNext;

  /// No description provided for @modeDemoFailed.
  ///
  /// In it, this message translates to:
  /// **'Impossibile avviare la demo: {error}'**
  String modeDemoFailed(Object error);

  /// No description provided for @modeDemoLoading.
  ///
  /// In it, this message translates to:
  /// **'Preparo 12 mesi di dati di esempio…'**
  String get modeDemoLoading;

  /// No description provided for @modeTitle.
  ///
  /// In it, this message translates to:
  /// **'Come volete iniziare?'**
  String get modeTitle;

  /// No description provided for @modeSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Potrete cambiare modalità in qualsiasi momento dalle Impostazioni.'**
  String get modeSubtitle;

  /// No description provided for @modeDemoTitle.
  ///
  /// In it, this message translates to:
  /// **'Esplora la demo'**
  String get modeDemoTitle;

  /// No description provided for @modeDemoBody.
  ///
  /// In it, this message translates to:
  /// **'Una coppia di esempio con un anno di movimenti, obiettivi, scontrini e spese da definire. Nessuna configurazione.'**
  String get modeDemoBody;

  /// No description provided for @modeDemoBadge.
  ///
  /// In it, this message translates to:
  /// **'Consigliato per provare'**
  String get modeDemoBadge;

  /// No description provided for @modeLocalTitle.
  ///
  /// In it, this message translates to:
  /// **'Solo su questo telefono'**
  String get modeLocalTitle;

  /// No description provided for @modeLocalBody.
  ///
  /// In it, this message translates to:
  /// **'Configurate stipendi, conti e privacy di entrambi su un unico dispositivo. Tutto resta offline.'**
  String get modeLocalBody;

  /// No description provided for @modeCloudTitle.
  ///
  /// In it, this message translates to:
  /// **'Sincronizza con il partner'**
  String get modeCloudTitle;

  /// No description provided for @modeCloudBody.
  ///
  /// In it, this message translates to:
  /// **'Ognuno usa il proprio telefono (Android o iPhone): Firebase sincronizza tutto in tempo reale, anche offline, e le regole di sicurezza proteggono i conti privati.'**
  String get modeCloudBody;

  /// No description provided for @wizardNameRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci il tuo nome'**
  String get wizardNameRequired;

  /// No description provided for @wizardPartnerNameRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci il nome del partner'**
  String get wizardPartnerNameRequired;

  /// No description provided for @wizardAccountRequired.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi almeno un conto'**
  String get wizardAccountRequired;

  /// No description provided for @wizardPartnerAccountRequired.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi almeno un conto del partner'**
  String get wizardPartnerAccountRequired;

  /// No description provided for @wizardDoneTitle.
  ///
  /// In it, this message translates to:
  /// **'Tutto pronto!'**
  String get wizardDoneTitle;

  /// No description provided for @wizardDoneMessage.
  ///
  /// In it, this message translates to:
  /// **'Il vostro spazio di coppia è configurato. Potete modificare tutto dalle Impostazioni.'**
  String get wizardDoneMessage;

  /// No description provided for @wizardSaveError.
  ///
  /// In it, this message translates to:
  /// **'Errore durante il salvataggio: {error}'**
  String wizardSaveError(Object error);

  /// No description provided for @wizardCreating.
  ///
  /// In it, this message translates to:
  /// **'Creo il vostro spazio di coppia…'**
  String get wizardCreating;

  /// No description provided for @wizardStep.
  ///
  /// In it, this message translates to:
  /// **'Passo {step} di {total}'**
  String wizardStep(Object step, Object total);

  /// No description provided for @wizardFinish.
  ///
  /// In it, this message translates to:
  /// **'Completa configurazione'**
  String get wizardFinish;

  /// No description provided for @wizardThePartner.
  ///
  /// In it, this message translates to:
  /// **'il partner'**
  String get wizardThePartner;

  /// No description provided for @wizardYourSalary.
  ///
  /// In it, this message translates to:
  /// **'Il tuo stipendio'**
  String get wizardYourSalary;

  /// No description provided for @wizardPartnerSalary.
  ///
  /// In it, this message translates to:
  /// **'Lo stipendio di {name}'**
  String wizardPartnerSalary(Object name);

  /// No description provided for @wizardYourAccounts.
  ///
  /// In it, this message translates to:
  /// **'I tuoi conti'**
  String get wizardYourAccounts;

  /// No description provided for @wizardYourAccountsHint.
  ///
  /// In it, this message translates to:
  /// **'Conto principale, carte, contanti, conto titoli… e chi può vederli.'**
  String get wizardYourAccountsHint;

  /// No description provided for @wizardPartnerAccounts.
  ///
  /// In it, this message translates to:
  /// **'I conti di {name}'**
  String wizardPartnerAccounts(Object name);

  /// No description provided for @wizardPartnerAccountsHint.
  ///
  /// In it, this message translates to:
  /// **'In modalità locale potete configurarli entrambi da qui.'**
  String get wizardPartnerAccountsHint;

  /// No description provided for @wizardWhoTitle.
  ///
  /// In it, this message translates to:
  /// **'Chi siete?'**
  String get wizardWhoTitle;

  /// No description provided for @wizardWhoHint.
  ///
  /// In it, this message translates to:
  /// **'Nome e avatar vi identificano in tutta l\'app (\"Mio\", \"Tuo\", \"Nostro\").'**
  String get wizardWhoHint;

  /// No description provided for @wizardYourName.
  ///
  /// In it, this message translates to:
  /// **'Il tuo nome'**
  String get wizardYourName;

  /// No description provided for @wizardPartnerName.
  ///
  /// In it, this message translates to:
  /// **'Nome del partner'**
  String get wizardPartnerName;

  /// No description provided for @wizardCoupleName.
  ///
  /// In it, this message translates to:
  /// **'Nome dello spazio di coppia (opzionale)'**
  String get wizardCoupleName;

  /// No description provided for @wizardSalaryHint.
  ///
  /// In it, this message translates to:
  /// **'Netto mensile, giorno di accredito e mensilità aggiuntive. Un aumento futuro non modificherà lo storico.'**
  String get wizardSalaryHint;

  /// No description provided for @wizardNetSalary.
  ///
  /// In it, this message translates to:
  /// **'Stipendio netto mensile'**
  String get wizardNetSalary;

  /// No description provided for @wizardThirteenth.
  ///
  /// In it, this message translates to:
  /// **'13ª mensilità (dicembre)'**
  String get wizardThirteenth;

  /// No description provided for @wizardFourteenth.
  ///
  /// In it, this message translates to:
  /// **'14ª mensilità (luglio)'**
  String get wizardFourteenth;

  /// No description provided for @wizardVariable.
  ///
  /// In it, this message translates to:
  /// **'Entrate variabili (media mensile, opzionale)'**
  String get wizardVariable;

  /// No description provided for @wizardVariableHint.
  ///
  /// In it, this message translates to:
  /// **'Freelance, straordinari, affitti…'**
  String get wizardVariableHint;

  /// No description provided for @wizardYearly.
  ///
  /// In it, this message translates to:
  /// **'Netto annuo {yearly} · equivalente mensile {monthly}'**
  String wizardYearly(Object yearly, Object monthly);

  /// No description provided for @commonRemove.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi'**
  String get commonRemove;

  /// No description provided for @wizardDebtLabel.
  ///
  /// In it, this message translates to:
  /// **'Debito residuo (in negativo, es. -4800)'**
  String get wizardDebtLabel;

  /// No description provided for @wizardOtherAccount.
  ///
  /// In it, this message translates to:
  /// **'Altro conto'**
  String get wizardOtherAccount;

  /// No description provided for @wizardJointTitle.
  ///
  /// In it, this message translates to:
  /// **'Il conto \"Nostro\"'**
  String get wizardJointTitle;

  /// No description provided for @wizardJointHint.
  ///
  /// In it, this message translates to:
  /// **'Un conto cointestato per affitto, bollette e spesa: sempre trasparente per entrambi.'**
  String get wizardJointHint;

  /// No description provided for @wizardHasJoint.
  ///
  /// In it, this message translates to:
  /// **'Abbiamo un conto cointestato'**
  String get wizardHasJoint;

  /// No description provided for @wizardSplitTitle.
  ///
  /// In it, this message translates to:
  /// **'Come dividete le spese comuni?'**
  String get wizardSplitTitle;

  /// No description provided for @wizardSplitHint.
  ///
  /// In it, this message translates to:
  /// **'È la regola predefinita: potrete sceglierne un\'altra per ogni singola spesa.'**
  String get wizardSplitHint;

  /// No description provided for @wizardSplitWithSalaries.
  ///
  /// In it, this message translates to:
  /// **'Con i vostri stipendi: {ratio}'**
  String wizardSplitWithSalaries(Object ratio);

  /// No description provided for @wizardSplitShares.
  ///
  /// In it, this message translates to:
  /// **'Quota tua: {mine}% · partner: {partner}%'**
  String wizardSplitShares(Object mine, Object partner);

  /// No description provided for @wizardThemeTitle.
  ///
  /// In it, this message translates to:
  /// **'Scegliete il vostro stile'**
  String get wizardThemeTitle;

  /// No description provided for @wizardThemeHint.
  ///
  /// In it, this message translates to:
  /// **'Cinque palette pastello, ognuna con variante chiara e scura. L\'anteprima è dal vivo.'**
  String get wizardThemeHint;

  /// No description provided for @draftMainAccount.
  ///
  /// In it, this message translates to:
  /// **'Conto principale'**
  String get draftMainAccount;

  /// No description provided for @draftHouseAccount.
  ///
  /// In it, this message translates to:
  /// **'Conto casa'**
  String get draftHouseAccount;

  /// No description provided for @onboardingVariableIncome.
  ///
  /// In it, this message translates to:
  /// **'Entrate variabili'**
  String get onboardingVariableIncome;

  /// No description provided for @cloudConnectInvalid.
  ///
  /// In it, this message translates to:
  /// **'Email valida e password di almeno 6 caratteri.'**
  String get cloudConnectInvalid;

  /// No description provided for @cloudConnectDownloadFailed.
  ///
  /// In it, this message translates to:
  /// **'Impossibile scaricare i dati: controlla la connessione e riprova.'**
  String get cloudConnectDownloadFailed;

  /// No description provided for @cloudConnectIntro.
  ///
  /// In it, this message translates to:
  /// **'Ogni partner accede con il proprio account. Firebase tiene i dati in sincronia in tempo reale (anche offline) e le regole di sicurezza di Firestore garantiscono la privacy di ciascun conto.'**
  String get cloudConnectIntro;

  /// No description provided for @cloudConnectStep1.
  ///
  /// In it, this message translates to:
  /// **'1 · Progetto Firebase'**
  String get cloudConnectStep1;

  /// No description provided for @cloudConnectLinked.
  ///
  /// In it, this message translates to:
  /// **'Collegato'**
  String get cloudConnectLinked;

  /// No description provided for @cloudConnectProject.
  ///
  /// In it, this message translates to:
  /// **'Progetto {project}: autenticazione e database Firestore (piano gratuito Spark) sono configurati dai file google-services.json (Android) e GoogleService-Info.plist (iOS).'**
  String cloudConnectProject(Object project);

  /// No description provided for @cloudConnectNotConfigured.
  ///
  /// In it, this message translates to:
  /// **'Firebase non è configurato in questa build: aggiungi android/app/google-services.json e ios/Runner/GoogleService-Info.plist del tuo progetto e ricompila (vedi README). Nel frattempo puoi usare la demo o la modalità locale.'**
  String get cloudConnectNotConfigured;

  /// No description provided for @cloudConnectStep2.
  ///
  /// In it, this message translates to:
  /// **'2 · Il tuo account'**
  String get cloudConnectStep2;

  /// No description provided for @cloudConnectSignedInAs.
  ///
  /// In it, this message translates to:
  /// **'Accesso effettuato come {email}'**
  String cloudConnectSignedInAs(Object email);

  /// No description provided for @cloudConnectSignIn.
  ///
  /// In it, this message translates to:
  /// **'Accedi'**
  String get cloudConnectSignIn;

  /// No description provided for @cloudConnectSignUp.
  ///
  /// In it, this message translates to:
  /// **'Registrati'**
  String get cloudConnectSignUp;

  /// No description provided for @cloudConnectEmail.
  ///
  /// In it, this message translates to:
  /// **'Email'**
  String get cloudConnectEmail;

  /// No description provided for @cloudConnectPassword.
  ///
  /// In it, this message translates to:
  /// **'Password'**
  String get cloudConnectPassword;

  /// No description provided for @cloudConnectCreateAccount.
  ///
  /// In it, this message translates to:
  /// **'Crea account'**
  String get cloudConnectCreateAccount;

  /// No description provided for @cloudConnectDemoFirst.
  ///
  /// In it, this message translates to:
  /// **'Puoi sempre iniziare con la demo e passare al cloud in seguito.'**
  String get cloudConnectDemoFirst;

  /// No description provided for @cloudConnectNotYet.
  ///
  /// In it, this message translates to:
  /// **'Firebase non ancora configurato?'**
  String get cloudConnectNotYet;

  /// No description provided for @pairCodeLength.
  ///
  /// In it, this message translates to:
  /// **'Il codice invito ha 6 caratteri'**
  String get pairCodeLength;

  /// No description provided for @pairCreate.
  ///
  /// In it, this message translates to:
  /// **'Crea lo spazio'**
  String get pairCreate;

  /// No description provided for @pairJoin.
  ///
  /// In it, this message translates to:
  /// **'Unisciti'**
  String get pairJoin;

  /// No description provided for @pairWho.
  ///
  /// In it, this message translates to:
  /// **'Chi sei?'**
  String get pairWho;

  /// No description provided for @pairSpaceName.
  ///
  /// In it, this message translates to:
  /// **'Nome dello spazio (es. Casa Rossi)'**
  String get pairSpaceName;

  /// No description provided for @pairCreateInvite.
  ///
  /// In it, this message translates to:
  /// **'Crea e genera invito'**
  String get pairCreateInvite;

  /// No description provided for @pairInviteCode.
  ///
  /// In it, this message translates to:
  /// **'Codice invito'**
  String get pairInviteCode;

  /// No description provided for @pairScanQr.
  ///
  /// In it, this message translates to:
  /// **'Scansiona QR'**
  String get pairScanQr;

  /// No description provided for @pairInviteTitle.
  ///
  /// In it, this message translates to:
  /// **'Invita il tuo partner'**
  String get pairInviteTitle;

  /// No description provided for @pairInviteHint.
  ///
  /// In it, this message translates to:
  /// **'Sul suo telefono: Sincronizza con il partner → Unisciti → scansiona il QR o digita il codice.'**
  String get pairInviteHint;

  /// No description provided for @pairJoined.
  ///
  /// In it, this message translates to:
  /// **'{name} si è unito!'**
  String pairJoined(Object name);

  /// No description provided for @pairWaiting.
  ///
  /// In it, this message translates to:
  /// **'In attesa del partner… puoi continuare intanto.'**
  String get pairWaiting;

  /// No description provided for @pairContinueSetup.
  ///
  /// In it, this message translates to:
  /// **'Continua con la configurazione'**
  String get pairContinueSetup;

  /// No description provided for @pairScanTitle.
  ///
  /// In it, this message translates to:
  /// **'Scansiona il QR del partner'**
  String get pairScanTitle;

  /// No description provided for @pairCameraUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Fotocamera non disponibile ({code}). Digita il codice a mano.'**
  String pairCameraUnavailable(Object code);

  /// No description provided for @cloudErrSignIn.
  ///
  /// In it, this message translates to:
  /// **'Accesso non riuscito.'**
  String get cloudErrSignIn;

  /// No description provided for @cloudErrSignUp.
  ///
  /// In it, this message translates to:
  /// **'Registrazione non riuscita.'**
  String get cloudErrSignUp;

  /// No description provided for @cloudErrNotConfigured.
  ///
  /// In it, this message translates to:
  /// **'Firebase non è configurato in questa build (vedi README).'**
  String get cloudErrNotConfigured;

  /// No description provided for @cloudErrSignInFirst.
  ///
  /// In it, this message translates to:
  /// **'Accedi prima con il tuo account.'**
  String get cloudErrSignInFirst;

  /// No description provided for @cloudErrAlreadyPaired.
  ///
  /// In it, this message translates to:
  /// **'Questo account appartiene già a uno spazio di coppia.'**
  String get cloudErrAlreadyPaired;

  /// No description provided for @cloudErrInviteCode.
  ///
  /// In it, this message translates to:
  /// **'Impossibile generare il codice invito: riprova.'**
  String get cloudErrInviteCode;

  /// No description provided for @cloudDefaultCoupleName.
  ///
  /// In it, this message translates to:
  /// **'La nostra coppia'**
  String get cloudDefaultCoupleName;

  /// No description provided for @cloudErrInvalidCode.
  ///
  /// In it, this message translates to:
  /// **'Codice invito non valido.'**
  String get cloudErrInvalidCode;

  /// No description provided for @cloudErrJoinDenied.
  ///
  /// In it, this message translates to:
  /// **'Impossibile unirsi: lo spazio di coppia è già completo oppure le regole di Firestore non sono pubblicate.'**
  String get cloudErrJoinDenied;

  /// No description provided for @cloudErrPhoto.
  ///
  /// In it, this message translates to:
  /// **'Foto non disponibile.'**
  String get cloudErrPhoto;

  /// No description provided for @cloudErrCredentials.
  ///
  /// In it, this message translates to:
  /// **'Email o password non corretti.'**
  String get cloudErrCredentials;

  /// No description provided for @cloudErrEmailInUse.
  ///
  /// In it, this message translates to:
  /// **'Questa email è già registrata: accedi.'**
  String get cloudErrEmailInUse;

  /// No description provided for @cloudErrInvalidEmail.
  ///
  /// In it, this message translates to:
  /// **'Indirizzo email non valido.'**
  String get cloudErrInvalidEmail;

  /// No description provided for @cloudErrWeakPassword.
  ///
  /// In it, this message translates to:
  /// **'Password troppo debole: usa almeno 6 caratteri.'**
  String get cloudErrWeakPassword;

  /// No description provided for @cloudErrDisabled.
  ///
  /// In it, this message translates to:
  /// **'Questo account è stato disattivato.'**
  String get cloudErrDisabled;

  /// No description provided for @cloudErrTooMany.
  ///
  /// In it, this message translates to:
  /// **'Troppi tentativi: riprova tra qualche minuto.'**
  String get cloudErrTooMany;

  /// No description provided for @cloudErrOffline.
  ///
  /// In it, this message translates to:
  /// **'Connessione assente: riprova quando sei online.'**
  String get cloudErrOffline;

  /// No description provided for @cloudErrEmailDisabled.
  ///
  /// In it, this message translates to:
  /// **'Accesso con email e password non attivo: abilitalo in Firebase Console → Authentication.'**
  String get cloudErrEmailDisabled;

  /// No description provided for @cloudErrAuth.
  ///
  /// In it, this message translates to:
  /// **'Errore di autenticazione ({code}).'**
  String cloudErrAuth(Object code);

  /// No description provided for @cloudErrPermission.
  ///
  /// In it, this message translates to:
  /// **'Operazione non consentita dalle regole di sicurezza di Firebase.'**
  String get cloudErrPermission;

  /// No description provided for @cloudErrSessionExpired.
  ///
  /// In it, this message translates to:
  /// **'Sessione scaduta: accedi di nuovo.'**
  String get cloudErrSessionExpired;

  /// No description provided for @cloudErrNotFound.
  ///
  /// In it, this message translates to:
  /// **'Dati non trovati: verifica di aver creato il database Firestore.'**
  String get cloudErrNotFound;

  /// No description provided for @cloudErrNotReady.
  ///
  /// In it, this message translates to:
  /// **'Database Firestore non pronto (vedi README).'**
  String get cloudErrNotReady;

  /// No description provided for @cloudErrFirebase.
  ///
  /// In it, this message translates to:
  /// **'Errore Firebase ({code}).'**
  String cloudErrFirebase(Object code);

  /// No description provided for @syncOfflinePending.
  ///
  /// In it, this message translates to:
  /// **'Offline: le modifiche verranno inviate appena possibile'**
  String get syncOfflinePending;

  /// No description provided for @syncOfflineIdle.
  ///
  /// In it, this message translates to:
  /// **'Offline: i dati restano disponibili su questo telefono'**
  String get syncOfflineIdle;

  /// No description provided for @syncConnecting.
  ///
  /// In it, this message translates to:
  /// **'Connessione a Firebase…'**
  String get syncConnecting;

  /// No description provided for @syncInProgress.
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione in corso…'**
  String get syncInProgress;

  /// No description provided for @syncSending.
  ///
  /// In it, this message translates to:
  /// **'Invio modifiche…'**
  String get syncSending;

  /// No description provided for @syncRulesDenied.
  ///
  /// In it, this message translates to:
  /// **'Accesso negato da Firestore: verifica di aver pubblicato firestore.rules e di far parte della coppia (vedi README).'**
  String get syncRulesDenied;

  /// No description provided for @syncRejected.
  ///
  /// In it, this message translates to:
  /// **'Alcune modifiche sono state rifiutate dalle regole di sicurezza di Firestore.'**
  String get syncRejected;

  /// No description provided for @homeFabTooltip.
  ///
  /// In it, this message translates to:
  /// **'Tieni premuto per scansionare uno scontrino'**
  String get homeFabTooltip;

  /// No description provided for @homeFab.
  ///
  /// In it, this message translates to:
  /// **'Spesa veloce'**
  String get homeFab;

  /// No description provided for @homeGoodMorning.
  ///
  /// In it, this message translates to:
  /// **'Buongiorno'**
  String get homeGoodMorning;

  /// No description provided for @homeGoodAfternoon.
  ///
  /// In it, this message translates to:
  /// **'Buon pomeriggio'**
  String get homeGoodAfternoon;

  /// No description provided for @homeGoodEvening.
  ///
  /// In it, this message translates to:
  /// **'Buonasera'**
  String get homeGoodEvening;

  /// No description provided for @navGoals.
  ///
  /// In it, this message translates to:
  /// **'Obiettivi'**
  String get navGoals;

  /// No description provided for @commonSeeAll.
  ///
  /// In it, this message translates to:
  /// **'Vedi tutti'**
  String get commonSeeAll;

  /// No description provided for @homeRecent.
  ///
  /// In it, this message translates to:
  /// **'Ultimi movimenti'**
  String get homeRecent;

  /// No description provided for @navHome.
  ///
  /// In it, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navTransactions.
  ///
  /// In it, this message translates to:
  /// **'Movimenti'**
  String get navTransactions;

  /// No description provided for @navTransactionsTab.
  ///
  /// In it, this message translates to:
  /// **'Movimenti'**
  String get navTransactionsTab;

  /// No description provided for @navCalendar.
  ///
  /// In it, this message translates to:
  /// **'Calendario'**
  String get navCalendar;

  /// No description provided for @navCouple.
  ///
  /// In it, this message translates to:
  /// **'Coppia'**
  String get navCouple;

  /// No description provided for @homeFreeBudget.
  ///
  /// In it, this message translates to:
  /// **'Budget libero'**
  String get homeFreeBudget;

  /// No description provided for @homeCanSpendToday.
  ///
  /// In it, this message translates to:
  /// **'Puoi spendere oggi'**
  String get homeCanSpendToday;

  /// No description provided for @homeOverBudget.
  ///
  /// In it, this message translates to:
  /// **'Hai superato il budget del mese di {amount}'**
  String homeOverBudget(Object amount);

  /// No description provided for @homeRemaining.
  ///
  /// In it, this message translates to:
  /// **'{days, plural, =1{Restano {left} su {total} · 1 giorno} other{Restano {left} su {total} · {days} giorni}}'**
  String homeRemaining(num days, Object left, Object total);

  /// No description provided for @homePacSurplus.
  ///
  /// In it, this message translates to:
  /// **'Surplus PAC'**
  String get homePacSurplus;

  /// No description provided for @commonPerMonthSuffix.
  ///
  /// In it, this message translates to:
  /// **'/mese'**
  String get commonPerMonthSuffix;

  /// No description provided for @homeFixedCosts.
  ///
  /// In it, this message translates to:
  /// **'Spese fisse'**
  String get homeFixedCosts;

  /// No description provided for @homePartialData.
  ///
  /// In it, this message translates to:
  /// **'Dati parziali: alcuni conti del partner sono privati.'**
  String get homePartialData;

  /// No description provided for @liquidityTitle.
  ///
  /// In it, this message translates to:
  /// **'Liquidità reale'**
  String get liquidityTitle;

  /// No description provided for @liquiditySubtitle.
  ///
  /// In it, this message translates to:
  /// **'Saldo attuale − spese programmate imminenti'**
  String get liquiditySubtitle;

  /// No description provided for @liquidityEmpty.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un conto per vedere la previsione.'**
  String get liquidityEmpty;

  /// No description provided for @liquidityHorizon.
  ///
  /// In it, this message translates to:
  /// **'Orizzonte di previsione'**
  String get liquidityHorizon;

  /// No description provided for @liquidityNextDays.
  ///
  /// In it, this message translates to:
  /// **'Prossimi {days} giorni'**
  String liquidityNextDays(Object days);

  /// No description provided for @liquidityDays.
  ///
  /// In it, this message translates to:
  /// **'{days} giorni'**
  String liquidityDays(Object days);

  /// No description provided for @liquidityOk.
  ///
  /// In it, this message translates to:
  /// **'Tranquillo'**
  String get liquidityOk;

  /// No description provided for @liquidityWarning.
  ///
  /// In it, this message translates to:
  /// **'Attenzione'**
  String get liquidityWarning;

  /// No description provided for @liquidityDanger.
  ///
  /// In it, this message translates to:
  /// **'Allerta'**
  String get liquidityDanger;

  /// No description provided for @liquidityFormula.
  ///
  /// In it, this message translates to:
  /// **'{balance} − {upcoming} programmate'**
  String liquidityFormula(Object balance, Object upcoming);

  /// No description provided for @liquidityNoAccounts.
  ///
  /// In it, this message translates to:
  /// **'Nessun conto liquido visibile'**
  String get liquidityNoAccounts;

  /// No description provided for @liquidityPartial.
  ///
  /// In it, this message translates to:
  /// **'Include solo i conti visibili.'**
  String get liquidityPartial;

  /// No description provided for @liquidityUpcomingTitle.
  ///
  /// In it, this message translates to:
  /// **'Spese imminenti · {name}'**
  String liquidityUpcomingTitle(Object name);

  /// No description provided for @liquidityUpcomingSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Prossimi {days} giorni · entrate previste {inflows}'**
  String liquidityUpcomingSubtitle(Object days, Object inflows);

  /// No description provided for @liquidityPrudentTotal.
  ///
  /// In it, this message translates to:
  /// **'Totale prudenziale'**
  String get liquidityPrudentTotal;

  /// No description provided for @reminderEstimateOverdue.
  ///
  /// In it, this message translates to:
  /// **'{title}: stima da aggiornare'**
  String reminderEstimateOverdue(Object title);

  /// No description provided for @reminderEstimateMessage.
  ///
  /// In it, this message translates to:
  /// **'Avete stimato {min} – {max}. Convertite la stima nella spesa reale appena avete il preventivo.'**
  String reminderEstimateMessage(Object min, Object max);

  /// No description provided for @reminderScheduledMessage.
  ///
  /// In it, this message translates to:
  /// **'Spesa programmata di {amount} su {account}.'**
  String reminderScheduledMessage(Object amount, Object account);

  /// No description provided for @reminderOverdueTitle.
  ///
  /// In it, this message translates to:
  /// **'{title}: è stata pagata?'**
  String reminderOverdueTitle(Object title);

  /// No description provided for @reminderOverdueMessage.
  ///
  /// In it, this message translates to:
  /// **'La data prevista è passata: registrate la spesa o annullatela.'**
  String get reminderOverdueMessage;

  /// No description provided for @reminderRecurringMessage.
  ///
  /// In it, this message translates to:
  /// **'{amount} da {account}.'**
  String reminderRecurringMessage(Object amount, Object account);

  /// No description provided for @reminderWarrantyTitle.
  ///
  /// In it, this message translates to:
  /// **'Garanzia {item} {when}'**
  String reminderWarrantyTitle(Object item, Object when);

  /// No description provided for @reminderWarrantyMessage.
  ///
  /// In it, this message translates to:
  /// **'Controllate che funzioni tutto prima del {date}.'**
  String reminderWarrantyMessage(Object date);

  /// No description provided for @reminderSettlementTitle.
  ///
  /// In it, this message translates to:
  /// **'{debtor} deve {amount} a {creditor}'**
  String reminderSettlementTitle(Object debtor, Object amount, Object creditor);

  /// No description provided for @reminderSettlementMessage.
  ///
  /// In it, this message translates to:
  /// **'Registrate un bonifico di pareggio con \"Salda il conto\".'**
  String get reminderSettlementMessage;

  /// No description provided for @reminderGoalBehindTitle.
  ///
  /// In it, this message translates to:
  /// **'{name} è in ritardo'**
  String reminderGoalBehindTitle(Object name);

  /// No description provided for @reminderGoalBehindMessage.
  ///
  /// In it, this message translates to:
  /// **'Servono {amount}/mese per arrivare a {month}.'**
  String reminderGoalBehindMessage(Object amount, Object month);

  /// No description provided for @reminderLiquidityTitle.
  ///
  /// In it, this message translates to:
  /// **'Liquidità in tensione · {name}'**
  String reminderLiquidityTitle(Object name);

  /// No description provided for @reminderLiquidityMessage.
  ///
  /// In it, this message translates to:
  /// **'Spese programmate per {upcoming} contro un saldo di {balance}.'**
  String reminderLiquidityMessage(Object upcoming, Object balance);

  /// No description provided for @reminderSalaryTitle.
  ///
  /// In it, this message translates to:
  /// **'Stipendio di {name} {when}'**
  String reminderSalaryTitle(Object name, Object when);

  /// No description provided for @reminderSalaryMessage.
  ///
  /// In it, this message translates to:
  /// **'{amount} in arrivo su {account}.'**
  String reminderSalaryMessage(Object amount, Object account);

  /// No description provided for @notifEstimateTitle.
  ///
  /// In it, this message translates to:
  /// **'{title}: è ora di definire la cifra'**
  String notifEstimateTitle(Object title);

  /// No description provided for @notifScheduledTitle.
  ///
  /// In it, this message translates to:
  /// **'{title} in arrivo'**
  String notifScheduledTitle(Object title);

  /// No description provided for @notifEstimateBody.
  ///
  /// In it, this message translates to:
  /// **'Stima {min} – {max}: convertila nella spesa reale.'**
  String notifEstimateBody(Object min, Object max);

  /// No description provided for @notifScheduledBody.
  ///
  /// In it, this message translates to:
  /// **'{amount} previsti il {date}.'**
  String notifScheduledBody(Object amount, Object date);

  /// No description provided for @notifWarrantyTitle.
  ///
  /// In it, this message translates to:
  /// **'Garanzia in scadenza'**
  String get notifWarrantyTitle;

  /// No description provided for @notifWarrantyBody.
  ///
  /// In it, this message translates to:
  /// **'{item}: la garanzia scade il {date}.'**
  String notifWarrantyBody(Object item, Object date);

  /// No description provided for @notifRecurringTitle.
  ///
  /// In it, this message translates to:
  /// **'{title} il {date}'**
  String notifRecurringTitle(Object title, Object date);

  /// No description provided for @notifRecurringBody.
  ///
  /// In it, this message translates to:
  /// **'Addebito di {amount} su {account}.'**
  String notifRecurringBody(Object amount, Object account);

  /// No description provided for @notifGoalTitle.
  ///
  /// In it, this message translates to:
  /// **'{name}: manca un mese'**
  String notifGoalTitle(Object name);

  /// No description provided for @notifGoalBody.
  ///
  /// In it, this message translates to:
  /// **'Mancano {amount} al traguardo.'**
  String notifGoalBody(Object amount);

  /// No description provided for @homeDemoBanner.
  ///
  /// In it, this message translates to:
  /// **'Modalità Demo · vista di {name}'**
  String homeDemoBanner(Object name);

  /// No description provided for @homeLocalBanner.
  ///
  /// In it, this message translates to:
  /// **'Modalità locale · vista di {name}'**
  String homeLocalBanner(Object name);

  /// No description provided for @homeViewerSwitched.
  ///
  /// In it, this message translates to:
  /// **'Ora vedi l\'app come {name}: i conti privati spariscono.'**
  String homeViewerSwitched(Object name);

  /// No description provided for @homeOffline.
  ///
  /// In it, this message translates to:
  /// **'Sei offline'**
  String get homeOffline;

  /// No description provided for @homeReminders.
  ///
  /// In it, this message translates to:
  /// **'Promemoria'**
  String get homeReminders;

  /// No description provided for @quickScan.
  ///
  /// In it, this message translates to:
  /// **'Scansiona'**
  String get quickScan;

  /// No description provided for @quickSettle.
  ///
  /// In it, this message translates to:
  /// **'Salda conto'**
  String get quickSettle;

  /// No description provided for @quickReport.
  ///
  /// In it, this message translates to:
  /// **'Report'**
  String get quickReport;

  /// No description provided for @quickNetWorth.
  ///
  /// In it, this message translates to:
  /// **'Patrimonio'**
  String get quickNetWorth;

  /// No description provided for @quickReceipts.
  ///
  /// In it, this message translates to:
  /// **'Scontrini'**
  String get quickReceipts;

  /// No description provided for @quickWhatIf.
  ///
  /// In it, this message translates to:
  /// **'What-If'**
  String get quickWhatIf;

  /// No description provided for @homeMonthExpenses.
  ///
  /// In it, this message translates to:
  /// **'Spese di {month}'**
  String homeMonthExpenses(Object month);

  /// No description provided for @homeVsLastMonth.
  ///
  /// In it, this message translates to:
  /// **'{percent} rispetto al mese scorso'**
  String homeVsLastMonth(Object percent);

  /// No description provided for @ledgerWhoOwes.
  ///
  /// In it, this message translates to:
  /// **'Chi deve cosa'**
  String get ledgerWhoOwes;

  /// No description provided for @ledgerSettled.
  ///
  /// In it, this message translates to:
  /// **'Siete in pari'**
  String get ledgerSettled;

  /// No description provided for @ledgerOwes.
  ///
  /// In it, this message translates to:
  /// **'{debtor} deve a {creditor}'**
  String ledgerOwes(Object debtor, Object creditor);

  /// No description provided for @txEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessun movimento'**
  String get txEmptyTitle;

  /// No description provided for @txEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Registra la prima spesa in pochi secondi.'**
  String get txEmptyMessage;

  /// No description provided for @goalsEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessun obiettivo'**
  String get goalsEmptyTitle;

  /// No description provided for @goalsEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Crea un salvadanaio per auto, casa o viaggi.'**
  String get goalsEmptyMessage;

  /// No description provided for @goalsCreate.
  ///
  /// In it, this message translates to:
  /// **'Crea obiettivo'**
  String get goalsCreate;

  /// No description provided for @txErrorAmount.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un importo'**
  String get txErrorAmount;

  /// No description provided for @txErrorAccount.
  ///
  /// In it, this message translates to:
  /// **'Scegli il conto'**
  String get txErrorAccount;

  /// No description provided for @txErrorCategory.
  ///
  /// In it, this message translates to:
  /// **'Scegli la macroarea'**
  String get txErrorCategory;

  /// No description provided for @txSettlementMerchant.
  ///
  /// In it, this message translates to:
  /// **'Pareggio conti'**
  String get txSettlementMerchant;

  /// No description provided for @txGoalWithdrawalMerchant.
  ///
  /// In it, this message translates to:
  /// **'Prelievo da {goal}'**
  String txGoalWithdrawalMerchant(Object goal);

  /// No description provided for @txGoalDepositMerchant.
  ///
  /// In it, this message translates to:
  /// **'Versamento su {goal}'**
  String txGoalDepositMerchant(Object goal);

  /// No description provided for @txMarketValueMerchant.
  ///
  /// In it, this message translates to:
  /// **'Aggiornamento valore di mercato'**
  String get txMarketValueMerchant;

  /// No description provided for @txAdjustmentMerchant.
  ///
  /// In it, this message translates to:
  /// **'Rettifica saldo'**
  String get txAdjustmentMerchant;

  /// No description provided for @txUpdated.
  ///
  /// In it, this message translates to:
  /// **'Movimento aggiornato'**
  String get txUpdated;

  /// No description provided for @txSaved.
  ///
  /// In it, this message translates to:
  /// **'Movimento salvato · {kind} {amount}'**
  String txSaved(Object kind, Object amount);

  /// No description provided for @commonUndo.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get commonUndo;

  /// No description provided for @txSaveFailed.
  ///
  /// In it, this message translates to:
  /// **'Impossibile salvare: {error}'**
  String txSaveFailed(Object error);

  /// No description provided for @txConvertTitle.
  ///
  /// In it, this message translates to:
  /// **'Converti \"{title}\"'**
  String txConvertTitle(Object title);

  /// No description provided for @txEditTitle.
  ///
  /// In it, this message translates to:
  /// **'Modifica movimento'**
  String get txEditTitle;

  /// No description provided for @txNewTitle.
  ///
  /// In it, this message translates to:
  /// **'Nuovo movimento'**
  String get txNewTitle;

  /// No description provided for @txConvertEstimate.
  ///
  /// In it, this message translates to:
  /// **'Stima: {min} – {max}'**
  String txConvertEstimate(Object min, Object max);

  /// No description provided for @txScanReceipt.
  ///
  /// In it, this message translates to:
  /// **'Scansiona scontrino'**
  String get txScanReceipt;

  /// No description provided for @txTransferShort.
  ///
  /// In it, this message translates to:
  /// **'Giroconto'**
  String get txTransferShort;

  /// No description provided for @txCategoryOptional.
  ///
  /// In it, this message translates to:
  /// **'Categoria (opzionale)'**
  String get txCategoryOptional;

  /// No description provided for @txIntoAccount.
  ///
  /// In it, this message translates to:
  /// **'Su conto'**
  String get txIntoAccount;

  /// No description provided for @txChargedAccount.
  ///
  /// In it, this message translates to:
  /// **'Conto impattato'**
  String get txChargedAccount;

  /// No description provided for @commonDate.
  ///
  /// In it, this message translates to:
  /// **'Data'**
  String get commonDate;

  /// No description provided for @txType.
  ///
  /// In it, this message translates to:
  /// **'Tipologia'**
  String get txType;

  /// No description provided for @txIndividual.
  ///
  /// In it, this message translates to:
  /// **'Individuale'**
  String get txIndividual;

  /// No description provided for @txShared.
  ///
  /// In it, this message translates to:
  /// **'Di coppia'**
  String get txShared;

  /// No description provided for @txMerchant.
  ///
  /// In it, this message translates to:
  /// **'Esercente o descrizione'**
  String get txMerchant;

  /// No description provided for @txNote.
  ///
  /// In it, this message translates to:
  /// **'Nota (opzionale)'**
  String get txNote;

  /// No description provided for @txFixedHint.
  ///
  /// In it, this message translates to:
  /// **'Bollette, affitto, rate: esclusa dalla spesa variabile'**
  String get txFixedHint;

  /// No description provided for @commonSaving.
  ///
  /// In it, this message translates to:
  /// **'Salvataggio…'**
  String get commonSaving;

  /// No description provided for @txSplitRule.
  ///
  /// In it, this message translates to:
  /// **'Regola di ripartizione'**
  String get txSplitRule;

  /// No description provided for @txShareOf.
  ///
  /// In it, this message translates to:
  /// **'Quota di {name} (€)'**
  String txShareOf(Object name);

  /// No description provided for @txNoAccounts.
  ///
  /// In it, this message translates to:
  /// **'Nessun conto disponibile: aggiungine uno dalle Impostazioni.'**
  String get txNoAccounts;

  /// No description provided for @txOtherDate.
  ///
  /// In it, this message translates to:
  /// **'Altra data'**
  String get txOtherDate;

  /// No description provided for @txFab.
  ///
  /// In it, this message translates to:
  /// **'Movimento'**
  String get txFab;

  /// No description provided for @txSearch.
  ///
  /// In it, this message translates to:
  /// **'Cerca'**
  String get txSearch;

  /// No description provided for @receiptsArchiveTitle.
  ///
  /// In it, this message translates to:
  /// **'Archivio scontrini'**
  String get receiptsArchiveTitle;

  /// No description provided for @analyticsTitle.
  ///
  /// In it, this message translates to:
  /// **'Analisi'**
  String get analyticsTitle;

  /// No description provided for @txSearchHint.
  ///
  /// In it, this message translates to:
  /// **'Cerca esercente, nota, categoria…'**
  String get txSearchHint;

  /// No description provided for @txNoResults.
  ///
  /// In it, this message translates to:
  /// **'Nessun risultato'**
  String get txNoResults;

  /// No description provided for @txNoneYet.
  ///
  /// In it, this message translates to:
  /// **'Ancora nessun movimento'**
  String get txNoneYet;

  /// No description provided for @txNoResultsHint.
  ///
  /// In it, this message translates to:
  /// **'Prova a cambiare i filtri di ricerca.'**
  String get txNoResultsHint;

  /// No description provided for @txNoneYetHint.
  ///
  /// In it, this message translates to:
  /// **'Registra la prima spesa in meno di 5 secondi.'**
  String get txNoneYetHint;

  /// No description provided for @txAddExpense.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi spesa'**
  String get txAddExpense;

  /// No description provided for @txDeleted.
  ///
  /// In it, this message translates to:
  /// **'Movimento eliminato'**
  String get txDeleted;

  /// No description provided for @txFilterAll.
  ///
  /// In it, this message translates to:
  /// **'Tutti'**
  String get txFilterAll;

  /// No description provided for @txFilterMine.
  ///
  /// In it, this message translates to:
  /// **'Miei'**
  String get txFilterMine;

  /// No description provided for @txFilterReset.
  ///
  /// In it, this message translates to:
  /// **'Azzera'**
  String get txFilterReset;

  /// No description provided for @txFilterAllCategories.
  ///
  /// In it, this message translates to:
  /// **'Tutte le macroaree'**
  String get txFilterAllCategories;

  /// No description provided for @txFilterAccount.
  ///
  /// In it, this message translates to:
  /// **'Conto'**
  String get txFilterAccount;

  /// No description provided for @txFilterAllAccounts.
  ///
  /// In it, this message translates to:
  /// **'Tutti i conti'**
  String get txFilterAllAccounts;

  /// No description provided for @txJointAccountName.
  ///
  /// In it, this message translates to:
  /// **'{name} (cointestato)'**
  String txJointAccountName(Object name);

  /// No description provided for @txFilterPeriod.
  ///
  /// In it, this message translates to:
  /// **'Periodo'**
  String get txFilterPeriod;

  /// No description provided for @txFilterAllTime.
  ///
  /// In it, this message translates to:
  /// **'Tutto il periodo'**
  String get txFilterAllTime;

  /// No description provided for @txDetailTitle.
  ///
  /// In it, this message translates to:
  /// **'Dettaglio movimento'**
  String get txDetailTitle;

  /// No description provided for @txUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Movimento non disponibile'**
  String get txUnavailable;

  /// No description provided for @txUnavailableHint.
  ///
  /// In it, this message translates to:
  /// **'Potrebbe essere stato eliminato o non è visibile.'**
  String get txUnavailableHint;

  /// No description provided for @txTo.
  ///
  /// In it, this message translates to:
  /// **'Verso'**
  String get txTo;

  /// No description provided for @txPartnerAccount.
  ///
  /// In it, this message translates to:
  /// **'Conto del partner'**
  String get txPartnerAccount;

  /// No description provided for @txReceivedBy.
  ///
  /// In it, this message translates to:
  /// **'Ricevuto da'**
  String get txReceivedBy;

  /// No description provided for @txPaidBy.
  ///
  /// In it, this message translates to:
  /// **'Pagato da'**
  String get txPaidBy;

  /// No description provided for @txVariableExpense.
  ///
  /// In it, this message translates to:
  /// **'Spesa variabile'**
  String get txVariableExpense;

  /// No description provided for @txNoteLabel.
  ///
  /// In it, this message translates to:
  /// **'Nota'**
  String get txNoteLabel;

  /// No description provided for @txCoupleExpenseWith.
  ///
  /// In it, this message translates to:
  /// **'Spesa di coppia · {rule}'**
  String txCoupleExpenseWith(Object rule);

  /// No description provided for @txSharesFrozen.
  ///
  /// In it, this message translates to:
  /// **'Le quote sono congelate al momento della spesa.'**
  String get txSharesFrozen;

  /// No description provided for @txReceiptAttached.
  ///
  /// In it, this message translates to:
  /// **'Scontrino allegato'**
  String get txReceiptAttached;

  /// No description provided for @txWarrantyUntil.
  ///
  /// In it, this message translates to:
  /// **'Garanzia fino al {date}'**
  String txWarrantyUntil(Object date);

  /// No description provided for @txFromRecurring.
  ///
  /// In it, this message translates to:
  /// **'Generato da una spesa ricorrente'**
  String get txFromRecurring;

  /// No description provided for @txLinkedGoal.
  ///
  /// In it, this message translates to:
  /// **'Obiettivo collegato'**
  String get txLinkedGoal;

  /// No description provided for @txFromScheduled.
  ///
  /// In it, this message translates to:
  /// **'Convertita da una spesa programmata'**
  String get txFromScheduled;

  /// No description provided for @commonEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica'**
  String get commonEdit;

  /// No description provided for @txDeleteConfirm.
  ///
  /// In it, this message translates to:
  /// **'Eliminare il movimento?'**
  String get txDeleteConfirm;

  /// No description provided for @txDeleteMessage.
  ///
  /// In it, this message translates to:
  /// **'Il saldo dei conti e il bilancio di coppia verranno ricalcolati.'**
  String get txDeleteMessage;

  /// No description provided for @txDeleteScheduledMessage.
  ///
  /// In it, this message translates to:
  /// **'Il saldo dei conti e il bilancio di coppia verranno ricalcolati e la spesa programmata tornerà da registrare nel calendario.'**
  String get txDeleteScheduledMessage;

  /// No description provided for @budgetIncludesBothExtras.
  ///
  /// In it, this message translates to:
  /// **'Include 13ª e 14ª spalmate'**
  String get budgetIncludesBothExtras;

  /// No description provided for @budgetIncludesExtra.
  ///
  /// In it, this message translates to:
  /// **'Include la mensilità extra spalmata'**
  String get budgetIncludesExtra;

  /// No description provided for @budgetGoalBy.
  ///
  /// In it, this message translates to:
  /// **'Entro {month}'**
  String budgetGoalBy(Object month);

  /// No description provided for @budgetDueThisMonth.
  ///
  /// In it, this message translates to:
  /// **'In scadenza questo mese'**
  String get budgetDueThisMonth;

  /// No description provided for @budgetProvisionMonths.
  ///
  /// In it, this message translates to:
  /// **'Accantonamento su {months} mesi'**
  String budgetProvisionMonths(Object months);

  /// No description provided for @budgetRecordedThisMonth.
  ///
  /// In it, this message translates to:
  /// **'Registrata questo mese'**
  String get budgetRecordedThisMonth;

  /// No description provided for @goalsFab.
  ///
  /// In it, this message translates to:
  /// **'Obiettivo'**
  String get goalsFab;

  /// No description provided for @goalsTitle.
  ///
  /// In it, this message translates to:
  /// **'Obiettivi & PAC'**
  String get goalsTitle;

  /// No description provided for @netWorthTitle.
  ///
  /// In it, this message translates to:
  /// **'Patrimonio netto'**
  String get netWorthTitle;

  /// No description provided for @whatIfTitle.
  ///
  /// In it, this message translates to:
  /// **'Simulatore What-If'**
  String get whatIfTitle;

  /// No description provided for @whatIfTeaser.
  ///
  /// In it, this message translates to:
  /// **'\"Se risparmio {amount} in più al mese, quando compro l\'auto?\"'**
  String whatIfTeaser(Object amount);

  /// No description provided for @goalsInPots.
  ///
  /// In it, this message translates to:
  /// **'Nei salvadanai'**
  String get goalsInPots;

  /// No description provided for @goalsEmptyLong.
  ///
  /// In it, this message translates to:
  /// **'Auto, anticipo casa, fondo emergenza, viaggi: date un nome e una data ai vostri sogni.'**
  String get goalsEmptyLong;

  /// No description provided for @goalsCouple.
  ///
  /// In it, this message translates to:
  /// **'Di coppia'**
  String get goalsCouple;

  /// No description provided for @goalsPersonalOf.
  ///
  /// In it, this message translates to:
  /// **'Personali di {name}'**
  String goalsPersonalOf(Object name);

  /// No description provided for @goalsAchieved.
  ///
  /// In it, this message translates to:
  /// **'Traguardi raggiunti'**
  String get goalsAchieved;

  /// No description provided for @goalHealthCompleted.
  ///
  /// In it, this message translates to:
  /// **'Raggiunto'**
  String get goalHealthCompleted;

  /// No description provided for @goalHealthOnTrack.
  ///
  /// In it, this message translates to:
  /// **'In linea'**
  String get goalHealthOnTrack;

  /// No description provided for @goalHealthBehind.
  ///
  /// In it, this message translates to:
  /// **'In ritardo'**
  String get goalHealthBehind;

  /// No description provided for @goalHealthOverdue.
  ///
  /// In it, this message translates to:
  /// **'Scaduto'**
  String get goalHealthOverdue;

  /// No description provided for @goalCompleted.
  ///
  /// In it, this message translates to:
  /// **'Completato'**
  String get goalCompleted;

  /// No description provided for @goalByWhen.
  ///
  /// In it, this message translates to:
  /// **'Entro {month} · {countdown}'**
  String goalByWhen(Object month, Object countdown);

  /// No description provided for @goalOf.
  ///
  /// In it, this message translates to:
  /// **'di {amount}'**
  String goalOf(Object amount);

  /// No description provided for @goalMonthlyPlanned.
  ///
  /// In it, this message translates to:
  /// **'{amount}/mese pianificati'**
  String goalMonthlyPlanned(Object amount);

  /// No description provided for @goalUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Obiettivo non disponibile'**
  String get goalUnavailable;

  /// No description provided for @goalUnavailableHint.
  ///
  /// In it, this message translates to:
  /// **'Potrebbe essere stato eliminato o essere privato.'**
  String get goalUnavailableHint;

  /// No description provided for @goalDeleteConfirm.
  ///
  /// In it, this message translates to:
  /// **'Eliminare l\'obiettivo?'**
  String get goalDeleteConfirm;

  /// No description provided for @goalDeleteMessage.
  ///
  /// In it, this message translates to:
  /// **'I versamenti restano nello storico dei conti.'**
  String get goalDeleteMessage;

  /// No description provided for @goalOfMissing.
  ///
  /// In it, this message translates to:
  /// **'di {target} · mancano {missing}'**
  String goalOfMissing(Object target, Object missing);

  /// No description provided for @goalDeposit.
  ///
  /// In it, this message translates to:
  /// **'Versa'**
  String get goalDeposit;

  /// No description provided for @goalWithdraw.
  ///
  /// In it, this message translates to:
  /// **'Preleva'**
  String get goalWithdraw;

  /// No description provided for @goalPersonalOf.
  ///
  /// In it, this message translates to:
  /// **'Personale di {name}'**
  String goalPersonalOf(Object name);

  /// No description provided for @goalDeadline.
  ///
  /// In it, this message translates to:
  /// **'Scadenza'**
  String get goalDeadline;

  /// No description provided for @goalPlannedMonthly.
  ///
  /// In it, this message translates to:
  /// **'Quota mensile'**
  String get goalPlannedMonthly;

  /// No description provided for @goalRequiredMonthly.
  ///
  /// In it, this message translates to:
  /// **'Quota necessaria'**
  String get goalRequiredMonthly;

  /// No description provided for @goalProjected.
  ///
  /// In it, this message translates to:
  /// **'Arrivo stimato'**
  String get goalProjected;

  /// No description provided for @goalContributions.
  ///
  /// In it, this message translates to:
  /// **'Versamenti ({count})'**
  String goalContributions(Object count);

  /// No description provided for @goalNoContributions.
  ///
  /// In it, this message translates to:
  /// **'Nessun versamento'**
  String get goalNoContributions;

  /// No description provided for @goalInitialIncluded.
  ///
  /// In it, this message translates to:
  /// **'Include {amount} già accantonati alla creazione.'**
  String goalInitialIncluded(Object amount);

  /// No description provided for @goalWithdrawFrom.
  ///
  /// In it, this message translates to:
  /// **'Preleva da {name}'**
  String goalWithdrawFrom(Object name);

  /// No description provided for @goalDepositTo.
  ///
  /// In it, this message translates to:
  /// **'Versa su {name}'**
  String goalDepositTo(Object name);

  /// No description provided for @goalWithdrawHint.
  ///
  /// In it, this message translates to:
  /// **'Il denaro torna disponibile sul conto scelto (accantonati: {saved}).'**
  String goalWithdrawHint(Object saved);

  /// No description provided for @goalDepositHint.
  ///
  /// In it, this message translates to:
  /// **'Il denaro viene accantonato nel salvadanaio e sottratto alla liquidità del conto.'**
  String get goalDepositHint;

  /// No description provided for @commonAmount.
  ///
  /// In it, this message translates to:
  /// **'Importo'**
  String get commonAmount;

  /// No description provided for @goalWithdrawTooMuch.
  ///
  /// In it, this message translates to:
  /// **'Puoi prelevare al massimo {saved}.'**
  String goalWithdrawTooMuch(Object saved);

  /// No description provided for @goalReachedTitle.
  ///
  /// In it, this message translates to:
  /// **'Obiettivo raggiunto!'**
  String get goalReachedTitle;

  /// No description provided for @goalReachedMessage.
  ///
  /// In it, this message translates to:
  /// **'\"{name}\" è completo: {amount} messi da parte. Che soddisfazione!'**
  String goalReachedMessage(Object name, Object amount);

  /// No description provided for @goalWithdrawDone.
  ///
  /// In it, this message translates to:
  /// **'Prelievo registrato'**
  String get goalWithdrawDone;

  /// No description provided for @goalDepositDone.
  ///
  /// In it, this message translates to:
  /// **'Versamento registrato'**
  String get goalDepositDone;

  /// No description provided for @goalFormRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci nome e importo obiettivo'**
  String get goalFormRequired;

  /// No description provided for @goalFormEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica obiettivo'**
  String get goalFormEdit;

  /// No description provided for @goalFormNew.
  ///
  /// In it, this message translates to:
  /// **'Nuovo obiettivo'**
  String get goalFormNew;

  /// No description provided for @goalFormName.
  ///
  /// In it, this message translates to:
  /// **'Nome obiettivo'**
  String get goalFormName;

  /// No description provided for @goalFormNameHint.
  ///
  /// In it, this message translates to:
  /// **'es. Auto usata senza finanziamento'**
  String get goalFormNameHint;

  /// No description provided for @goalFormTarget.
  ///
  /// In it, this message translates to:
  /// **'Obiettivo'**
  String get goalFormTarget;

  /// No description provided for @goalFormInitialEdit.
  ///
  /// In it, this message translates to:
  /// **'Già messo da parte (iniziale)'**
  String get goalFormInitialEdit;

  /// No description provided for @goalFormInitial.
  ///
  /// In it, this message translates to:
  /// **'Già messo da parte'**
  String get goalFormInitial;

  /// No description provided for @goalFormDate.
  ///
  /// In it, this message translates to:
  /// **'Data obiettivo'**
  String get goalFormDate;

  /// No description provided for @goalFormPrivateHint.
  ///
  /// In it, this message translates to:
  /// **'Il partner non lo vede (perfetto per un regalo a sorpresa)'**
  String get goalFormPrivateHint;

  /// No description provided for @goalFormRequiredMonthly.
  ///
  /// In it, this message translates to:
  /// **'Per arrivarci servono {amount} al mese'**
  String goalFormRequiredMonthly(Object amount);

  /// No description provided for @goalFormEngineHint.
  ///
  /// In it, this message translates to:
  /// **'Il motore di reverse budgeting li accantona prima di calcolare il budget libero.'**
  String get goalFormEngineHint;

  /// No description provided for @goalFormCustomPlan.
  ///
  /// In it, this message translates to:
  /// **'Imposta una quota mensile diversa'**
  String get goalFormCustomPlan;

  /// No description provided for @goalFormMonthly.
  ///
  /// In it, this message translates to:
  /// **'Quota mensile'**
  String get goalFormMonthly;

  /// No description provided for @goalFormIcon.
  ///
  /// In it, this message translates to:
  /// **'Icona'**
  String get goalFormIcon;

  /// No description provided for @goalFormColor.
  ///
  /// In it, this message translates to:
  /// **'Colore'**
  String get goalFormColor;

  /// No description provided for @goalFormPriority.
  ///
  /// In it, this message translates to:
  /// **'Priorità'**
  String get goalFormPriority;

  /// No description provided for @goalPriorityHigh.
  ///
  /// In it, this message translates to:
  /// **'Alta'**
  String get goalPriorityHigh;

  /// No description provided for @goalPriorityMedium.
  ///
  /// In it, this message translates to:
  /// **'Media'**
  String get goalPriorityMedium;

  /// No description provided for @goalPriorityLow.
  ///
  /// In it, this message translates to:
  /// **'Bassa'**
  String get goalPriorityLow;

  /// No description provided for @goalFormSave.
  ///
  /// In it, this message translates to:
  /// **'Salva modifiche'**
  String get goalFormSave;

  /// No description provided for @budgetTitle.
  ///
  /// In it, this message translates to:
  /// **'Reverse budgeting · {scope}'**
  String budgetTitle(Object scope);

  /// No description provided for @budgetSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Prima gli obiettivi, poi quello che resta da spendere.'**
  String get budgetSubtitle;

  /// No description provided for @budgetIncome.
  ///
  /// In it, this message translates to:
  /// **'Entrate mensili'**
  String get budgetIncome;

  /// No description provided for @budgetFixed.
  ///
  /// In it, this message translates to:
  /// **'Spese fisse e ricorrenti'**
  String get budgetFixed;

  /// No description provided for @budgetAutoInvest.
  ///
  /// In it, this message translates to:
  /// **'Investimenti automatici'**
  String get budgetAutoInvest;

  /// No description provided for @budgetGoals.
  ///
  /// In it, this message translates to:
  /// **'Accantonamento obiettivi'**
  String get budgetGoals;

  /// No description provided for @budgetScheduled.
  ///
  /// In it, this message translates to:
  /// **'Spese programmate'**
  String get budgetScheduled;

  /// No description provided for @budgetFree.
  ///
  /// In it, this message translates to:
  /// **'Budget libero spendibile'**
  String get budgetFree;

  /// No description provided for @budgetSpent.
  ///
  /// In it, this message translates to:
  /// **'Già speso (variabili) questo mese'**
  String get budgetSpent;

  /// No description provided for @budgetExpected.
  ///
  /// In it, this message translates to:
  /// **'Spesa variabile attesa'**
  String get budgetExpected;

  /// No description provided for @budgetPacTitle.
  ///
  /// In it, this message translates to:
  /// **'Surplus investibile (Capacità PAC)'**
  String get budgetPacTitle;

  /// No description provided for @budgetPacHint.
  ///
  /// In it, this message translates to:
  /// **'Al netto della spesa attesa e di un cuscinetto del {percent} ({amount})'**
  String budgetPacHint(Object percent, Object amount);

  /// No description provided for @budgetPrivateExcluded.
  ///
  /// In it, this message translates to:
  /// **'I conti privati del partner non sono inclusi.'**
  String get budgetPrivateExcluded;

  /// No description provided for @budgetOfIncome.
  ///
  /// In it, this message translates to:
  /// **'{percent} delle entrate'**
  String budgetOfIncome(Object percent);

  /// No description provided for @budgetNoItems.
  ///
  /// In it, this message translates to:
  /// **'Nessuna voce'**
  String get budgetNoItems;

  /// No description provided for @netWorthOf.
  ///
  /// In it, this message translates to:
  /// **'Patrimonio netto · {scope}'**
  String netWorthOf(Object scope);

  /// No description provided for @netWorthVsLastMonth.
  ///
  /// In it, this message translates to:
  /// **'{amount} vs mese scorso'**
  String netWorthVsLastMonth(Object amount);

  /// No description provided for @netWorthIn12Months.
  ///
  /// In it, this message translates to:
  /// **'{amount} in 12 mesi'**
  String netWorthIn12Months(Object amount);

  /// No description provided for @netWorthPartialNote.
  ///
  /// In it, this message translates to:
  /// **'I conti privati del partner non sono inclusi; per i conti \"Solo saldo\" lo storico è stimato.'**
  String get netWorthPartialNote;

  /// No description provided for @netWorthLiquidity.
  ///
  /// In it, this message translates to:
  /// **'Liquidità conti'**
  String get netWorthLiquidity;

  /// No description provided for @netWorthGoals.
  ///
  /// In it, this message translates to:
  /// **'Salvadanai obiettivi'**
  String get netWorthGoals;

  /// No description provided for @netWorthInvestments.
  ///
  /// In it, this message translates to:
  /// **'PAC e investimenti'**
  String get netWorthInvestments;

  /// No description provided for @netWorthDebts.
  ///
  /// In it, this message translates to:
  /// **'Debiti'**
  String get netWorthDebts;

  /// No description provided for @whatIfEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun obiettivo da simulare'**
  String get whatIfEmpty;

  /// No description provided for @whatIfEmptyHint.
  ///
  /// In it, this message translates to:
  /// **'Crea prima un obiettivo di risparmio.'**
  String get whatIfEmptyHint;

  /// No description provided for @whatIfQuestion.
  ///
  /// In it, this message translates to:
  /// **'Se cambio il risparmio mensile per \"{name}\" di…'**
  String whatIfQuestion(Object name);

  /// No description provided for @whatIfDelta.
  ///
  /// In it, this message translates to:
  /// **'{amount} / mese'**
  String whatIfDelta(Object amount);

  /// No description provided for @whatIfMonthsAhead.
  ///
  /// In it, this message translates to:
  /// **'Mesi di anticipo'**
  String get whatIfMonthsAhead;

  /// No description provided for @whatIfMonthsLate.
  ///
  /// In it, this message translates to:
  /// **'Mesi di ritardo'**
  String get whatIfMonthsLate;

  /// No description provided for @whatIfTooLow.
  ///
  /// In it, this message translates to:
  /// **'Quota troppo bassa'**
  String get whatIfTooLow;

  /// No description provided for @whatIfFinish.
  ///
  /// In it, this message translates to:
  /// **'Traguardo: {month}'**
  String whatIfFinish(Object month);

  /// No description provided for @whatIfPacLeft.
  ///
  /// In it, this message translates to:
  /// **'Resta per il PAC'**
  String get whatIfPacLeft;

  /// No description provided for @whatIfBefore.
  ///
  /// In it, this message translates to:
  /// **'Prima: {amount}/mese'**
  String whatIfBefore(Object amount);

  /// No description provided for @whatIfCurrent.
  ///
  /// In it, this message translates to:
  /// **'Quota attuale'**
  String get whatIfCurrent;

  /// No description provided for @whatIfNew.
  ///
  /// In it, this message translates to:
  /// **'Nuova quota'**
  String get whatIfNew;

  /// No description provided for @whatIfMonthsNeeded.
  ///
  /// In it, this message translates to:
  /// **'Mesi necessari'**
  String get whatIfMonthsNeeded;

  /// No description provided for @whatIfDeadline.
  ///
  /// In it, this message translates to:
  /// **'Scadenza obiettivo'**
  String get whatIfDeadline;

  /// No description provided for @whatIfMeets.
  ///
  /// In it, this message translates to:
  /// **'Con questa quota raggiungete l\'obiettivo entro la data prevista.'**
  String get whatIfMeets;

  /// No description provided for @whatIfMisses.
  ///
  /// In it, this message translates to:
  /// **'Con questa quota sforate la data prevista: valutate di spostarla o aumentare la quota.'**
  String get whatIfMisses;

  /// No description provided for @whatIfPacWarning.
  ///
  /// In it, this message translates to:
  /// **'Attenzione: la quota supera il surplus investibile in sicurezza.'**
  String get whatIfPacWarning;

  /// No description provided for @eventSalary.
  ///
  /// In it, this message translates to:
  /// **'Stipendio'**
  String get eventSalary;

  /// No description provided for @eventExtraSalary.
  ///
  /// In it, this message translates to:
  /// **'Mensilità extra'**
  String get eventExtraSalary;

  /// No description provided for @eventRecurring.
  ///
  /// In it, this message translates to:
  /// **'Addebito ricorrente'**
  String get eventRecurring;

  /// No description provided for @eventTransfer.
  ///
  /// In it, this message translates to:
  /// **'Trasferimento programmato'**
  String get eventTransfer;

  /// No description provided for @eventScheduled.
  ///
  /// In it, this message translates to:
  /// **'Spesa programmata'**
  String get eventScheduled;

  /// No description provided for @eventUncertain.
  ///
  /// In it, this message translates to:
  /// **'Spesa da definire'**
  String get eventUncertain;

  /// No description provided for @eventGoalDeadline.
  ///
  /// In it, this message translates to:
  /// **'Scadenza obiettivo'**
  String get eventGoalDeadline;

  /// No description provided for @eventWarranty.
  ///
  /// In it, this message translates to:
  /// **'Fine garanzia'**
  String get eventWarranty;

  /// No description provided for @eventWarrantyTitle.
  ///
  /// In it, this message translates to:
  /// **'Garanzia · {item}'**
  String eventWarrantyTitle(Object item);

  /// No description provided for @eventJointAccount.
  ///
  /// In it, this message translates to:
  /// **'Conto cointestato'**
  String get eventJointAccount;

  /// No description provided for @calendarPlan.
  ///
  /// In it, this message translates to:
  /// **'Pianifica'**
  String get calendarPlan;

  /// No description provided for @calendarWeekView.
  ///
  /// In it, this message translates to:
  /// **'Vista settimanale'**
  String get calendarWeekView;

  /// No description provided for @calendarMonthView.
  ///
  /// In it, this message translates to:
  /// **'Vista mensile'**
  String get calendarMonthView;

  /// No description provided for @calendarDay.
  ///
  /// In it, this message translates to:
  /// **'Giorno'**
  String get calendarDay;

  /// No description provided for @calendarUpcoming.
  ///
  /// In it, this message translates to:
  /// **'Prossimi'**
  String get calendarUpcoming;

  /// No description provided for @calendarForecast.
  ///
  /// In it, this message translates to:
  /// **'Previsione'**
  String get calendarForecast;

  /// No description provided for @calendarFormatMonth.
  ///
  /// In it, this message translates to:
  /// **'Mese'**
  String get calendarFormatMonth;

  /// No description provided for @calendarFormatTwoWeeks.
  ///
  /// In it, this message translates to:
  /// **'2 settimane'**
  String get calendarFormatTwoWeeks;

  /// No description provided for @calendarFormatWeek.
  ///
  /// In it, this message translates to:
  /// **'Settimana'**
  String get calendarFormatWeek;

  /// No description provided for @calendarQuietDay.
  ///
  /// In it, this message translates to:
  /// **'Giornata tranquilla'**
  String get calendarQuietDay;

  /// No description provided for @calendarQuietDayHint.
  ///
  /// In it, this message translates to:
  /// **'Nessuna scadenza né movimento.'**
  String get calendarQuietDayHint;

  /// No description provided for @calendarRecorded.
  ///
  /// In it, this message translates to:
  /// **'Movimenti registrati'**
  String get calendarRecorded;

  /// No description provided for @calendarNoEvents.
  ///
  /// In it, this message translates to:
  /// **'Nessun evento nei prossimi 90 giorni'**
  String get calendarNoEvents;

  /// No description provided for @calendarMonthOutflows.
  ///
  /// In it, this message translates to:
  /// **'Uscite {amount}'**
  String calendarMonthOutflows(Object amount);

  /// No description provided for @calendarProjectedTitle.
  ///
  /// In it, this message translates to:
  /// **'Liquidità prevista · 60 giorni'**
  String get calendarProjectedTitle;

  /// No description provided for @calendarProjectedHint.
  ///
  /// In it, this message translates to:
  /// **'Linea piena: stima prudenziale (massimo delle spese da definire). Tratteggio: scenario ottimistico.'**
  String get calendarProjectedHint;

  /// No description provided for @calendarNoLiquid.
  ///
  /// In it, this message translates to:
  /// **'Nessun conto liquido in questo ambito'**
  String get calendarNoLiquid;

  /// No description provided for @calendarLowestPoint.
  ///
  /// In it, this message translates to:
  /// **'Punto più basso: {amount} il {date}'**
  String calendarLowestPoint(Object amount, Object date);

  /// No description provided for @eventBy.
  ///
  /// In it, this message translates to:
  /// **'entro {date}'**
  String eventBy(Object date);

  /// No description provided for @eventRecorded.
  ///
  /// In it, this message translates to:
  /// **'Registrato'**
  String get eventRecorded;

  /// No description provided for @eventToDefine.
  ///
  /// In it, this message translates to:
  /// **'Da definire'**
  String get eventToDefine;

  /// No description provided for @scheduledUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Spesa non disponibile'**
  String get scheduledUnavailable;

  /// No description provided for @scheduledInMonth.
  ///
  /// In it, this message translates to:
  /// **'Nel mese di {month}'**
  String scheduledInMonth(Object month);

  /// No description provided for @scheduledPastDate.
  ///
  /// In it, this message translates to:
  /// **'Data passata'**
  String get scheduledPastDate;

  /// No description provided for @scheduledUncertainAmount.
  ///
  /// In it, this message translates to:
  /// **'Importo da definire'**
  String get scheduledUncertainAmount;

  /// No description provided for @scheduledFixedAmount.
  ///
  /// In it, this message translates to:
  /// **'Importo certo'**
  String get scheduledFixedAmount;

  /// No description provided for @scheduledPrudent.
  ///
  /// In it, this message translates to:
  /// **'Stima prudenziale'**
  String get scheduledPrudent;

  /// No description provided for @scheduledToDecide.
  ///
  /// In it, this message translates to:
  /// **'Da decidere'**
  String get scheduledToDecide;

  /// No description provided for @scheduledPaidBy.
  ///
  /// In it, this message translates to:
  /// **'A carico di'**
  String get scheduledPaidBy;

  /// No description provided for @scheduledDaysBefore.
  ///
  /// In it, this message translates to:
  /// **'{days, plural, =0{Il giorno stesso} =1{1 giorno prima} other{{days} giorni prima}}'**
  String scheduledDaysBefore(num days);

  /// No description provided for @scheduledRecordedTitle.
  ///
  /// In it, this message translates to:
  /// **'Spesa registrata'**
  String get scheduledRecordedTitle;

  /// No description provided for @scheduledUnderEstimate.
  ///
  /// In it, this message translates to:
  /// **'Hai speso {amount} in meno della stima prudenziale.'**
  String scheduledUnderEstimate(Object amount);

  /// No description provided for @scheduledOverEstimate.
  ///
  /// In it, this message translates to:
  /// **'Hai superato la stima di {amount}: il budget è già aggiornato.'**
  String scheduledOverEstimate(Object amount);

  /// No description provided for @scheduledConvert.
  ///
  /// In it, this message translates to:
  /// **'Converti la stima nella spesa reale'**
  String get scheduledConvert;

  /// No description provided for @scheduledMarkPaid.
  ///
  /// In it, this message translates to:
  /// **'Registra come pagata'**
  String get scheduledMarkPaid;

  /// No description provided for @scheduledCancelConfirm.
  ///
  /// In it, this message translates to:
  /// **'Annullare la spesa?'**
  String get scheduledCancelConfirm;

  /// No description provided for @scheduledCancelMessage.
  ///
  /// In it, this message translates to:
  /// **'Non verrà più considerata nelle previsioni (potrai ripristinarla).'**
  String get scheduledCancelMessage;

  /// No description provided for @scheduledCancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla spesa'**
  String get scheduledCancel;

  /// No description provided for @scheduledRestore.
  ///
  /// In it, this message translates to:
  /// **'Ripristina nelle previsioni'**
  String get scheduledRestore;

  /// No description provided for @scheduledRecordedOn.
  ///
  /// In it, this message translates to:
  /// **'Registrata il {date} per {amount}'**
  String scheduledRecordedOn(Object date, Object amount);

  /// No description provided for @scheduledDeleteConfirm.
  ///
  /// In it, this message translates to:
  /// **'Eliminare definitivamente?'**
  String get scheduledDeleteConfirm;

  /// No description provided for @scheduledDeleteMessage.
  ///
  /// In it, this message translates to:
  /// **'La spesa programmata verrà rimossa.'**
  String get scheduledDeleteMessage;

  /// No description provided for @scheduledFormRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci titolo e importo'**
  String get scheduledFormRequired;

  /// No description provided for @scheduledFormEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica spesa programmata'**
  String get scheduledFormEdit;

  /// No description provided for @scheduledFormNew.
  ///
  /// In it, this message translates to:
  /// **'Pianifica una spesa'**
  String get scheduledFormNew;

  /// No description provided for @scheduledFormHint.
  ///
  /// In it, this message translates to:
  /// **'Verrà accantonata nella previsione di liquidità e nel budget.'**
  String get scheduledFormHint;

  /// No description provided for @scheduledFormWhat.
  ///
  /// In it, this message translates to:
  /// **'Cosa?'**
  String get scheduledFormWhat;

  /// No description provided for @scheduledFormWhatHint.
  ///
  /// In it, this message translates to:
  /// **'es. Viaggio estivo, revisione auto…'**
  String get scheduledFormWhatHint;

  /// No description provided for @scheduledFormRange.
  ///
  /// In it, this message translates to:
  /// **'Range stimato: {min} – {max}'**
  String scheduledFormRange(Object min, Object max);

  /// No description provided for @scheduledFormScale.
  ///
  /// In it, this message translates to:
  /// **'Scala fino a {max}'**
  String scheduledFormScale(Object max);

  /// No description provided for @scheduledFormIncreaseScale.
  ///
  /// In it, this message translates to:
  /// **'Aumenta scala'**
  String get scheduledFormIncreaseScale;

  /// No description provided for @scheduledFormEngineHint.
  ///
  /// In it, this message translates to:
  /// **'Il motore previsionale accantona la stima prudenziale ({max}) e ti ricorderà di convertirla nella spesa reale.'**
  String scheduledFormEngineHint(Object max);

  /// No description provided for @scheduledFormWholeMonth.
  ///
  /// In it, this message translates to:
  /// **'Data non precisa (tutto il mese)'**
  String get scheduledFormWholeMonth;

  /// No description provided for @scheduledFormWholeMonthHint.
  ///
  /// In it, this message translates to:
  /// **'Es. \"ad agosto\", senza un giorno preciso'**
  String get scheduledFormWholeMonthHint;

  /// No description provided for @scheduledFormAccount.
  ///
  /// In it, this message translates to:
  /// **'Conto da cui uscirà (opzionale)'**
  String get scheduledFormAccount;

  /// No description provided for @scheduledFormDontKnow.
  ///
  /// In it, this message translates to:
  /// **'Non so ancora'**
  String get scheduledFormDontKnow;

  /// No description provided for @scheduledFormSplitRule.
  ///
  /// In it, this message translates to:
  /// **'Ripartita con la regola {rule}'**
  String scheduledFormSplitRule(Object rule);

  /// No description provided for @scheduledFormNotes.
  ///
  /// In it, this message translates to:
  /// **'Note (opzionale)'**
  String get scheduledFormNotes;

  /// No description provided for @coupleInviteTooltip.
  ///
  /// In it, this message translates to:
  /// **'Invita / codice coppia'**
  String get coupleInviteTooltip;

  /// No description provided for @coupleTabLedger.
  ///
  /// In it, this message translates to:
  /// **'Bilancio'**
  String get coupleTabLedger;

  /// No description provided for @inviteLinked.
  ///
  /// In it, this message translates to:
  /// **'{a} e {b} sono collegati'**
  String inviteLinked(Object a, Object b);

  /// No description provided for @inviteWaiting.
  ///
  /// In it, this message translates to:
  /// **'In attesa che il partner si unisca'**
  String get inviteWaiting;

  /// No description provided for @inviteCopied.
  ///
  /// In it, this message translates to:
  /// **'Codice copiato'**
  String get inviteCopied;

  /// No description provided for @inviteCopy.
  ///
  /// In it, this message translates to:
  /// **'Copia'**
  String get inviteCopy;

  /// No description provided for @inviteRegenerated.
  ///
  /// In it, this message translates to:
  /// **'Nuovo codice generato'**
  String get inviteRegenerated;

  /// No description provided for @inviteRegenerate.
  ///
  /// In it, this message translates to:
  /// **'Rigenera'**
  String get inviteRegenerate;

  /// No description provided for @inviteCloudHint.
  ///
  /// In it, this message translates to:
  /// **'Il partner deve installare FinCouple, scegliere \"Sincronizza con il partner\" e unirsi con questo codice.'**
  String get inviteCloudHint;

  /// No description provided for @inviteLocalHint.
  ///
  /// In it, this message translates to:
  /// **'Sei in modalità {mode}: il pairing tra telefoni richiede la modalità Cloud (Impostazioni → Sincronizzazione).'**
  String inviteLocalHint(Object mode);

  /// No description provided for @ledgerNotPaired.
  ///
  /// In it, this message translates to:
  /// **'Il partner non si è ancora unito'**
  String get ledgerNotPaired;

  /// No description provided for @ledgerNotPairedHint.
  ///
  /// In it, this message translates to:
  /// **'Condividi il codice invito per iniziare a dividere le spese.'**
  String get ledgerNotPairedHint;

  /// No description provided for @ledgerShowCode.
  ///
  /// In it, this message translates to:
  /// **'Mostra codice'**
  String get ledgerShowCode;

  /// No description provided for @ledgerSettleUp.
  ///
  /// In it, this message translates to:
  /// **'Salda il conto'**
  String get ledgerSettleUp;

  /// No description provided for @ledgerLastSettlement.
  ///
  /// In it, this message translates to:
  /// **'Ultimo pareggio: {when} · {amount}'**
  String ledgerLastSettlement(Object when, Object amount);

  /// No description provided for @ledgerMonthShared.
  ///
  /// In it, this message translates to:
  /// **'Spese di coppia di {month}'**
  String ledgerMonthShared(Object month);

  /// No description provided for @ledgerPaidBy.
  ///
  /// In it, this message translates to:
  /// **'Pagato da {name}'**
  String ledgerPaidBy(Object name);

  /// No description provided for @ledgerFromJoint.
  ///
  /// In it, this message translates to:
  /// **'Dal conto cointestato'**
  String get ledgerFromJoint;

  /// No description provided for @ledgerEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa condivisa da un conto personale'**
  String get ledgerEmpty;

  /// No description provided for @ledgerItemSettled.
  ///
  /// In it, this message translates to:
  /// **'{name} ha saldato · {when}'**
  String ledgerItemSettled(Object name, Object when);

  /// No description provided for @ledgerItemShared.
  ///
  /// In it, this message translates to:
  /// **'Pagata da {payer} · quota di {other} {amount}'**
  String ledgerItemShared(Object payer, Object other, Object amount);

  /// No description provided for @ledgerChooseAccount.
  ///
  /// In it, this message translates to:
  /// **'Scegli il conto da cui parte il bonifico'**
  String get ledgerChooseAccount;

  /// No description provided for @ledgerEvenTitle.
  ///
  /// In it, this message translates to:
  /// **'Conti in pari!'**
  String get ledgerEvenTitle;

  /// No description provided for @ledgerEvenMessage.
  ///
  /// In it, this message translates to:
  /// **'Il bonifico di pareggio è stato registrato.'**
  String get ledgerEvenMessage;

  /// No description provided for @ledgerPartialDone.
  ///
  /// In it, this message translates to:
  /// **'Pareggio parziale registrato'**
  String get ledgerPartialDone;

  /// No description provided for @ledgerSendsTransfer.
  ///
  /// In it, this message translates to:
  /// **'{debtor} invia un bonifico a {creditor}.'**
  String ledgerSendsTransfer(Object debtor, Object creditor);

  /// No description provided for @ledgerFromAccountOf.
  ///
  /// In it, this message translates to:
  /// **'Dal conto di {name}'**
  String ledgerFromAccountOf(Object name);

  /// No description provided for @ledgerToAccountOf.
  ///
  /// In it, this message translates to:
  /// **'Al conto di {name}'**
  String ledgerToAccountOf(Object name);

  /// No description provided for @ledgerCreditorPrivate.
  ///
  /// In it, this message translates to:
  /// **'I conti di {name} sono privati: l\'accredito verrà registrato senza conto.'**
  String ledgerCreditorPrivate(Object name);

  /// No description provided for @ledgerOnlyDebtor.
  ///
  /// In it, this message translates to:
  /// **'Solo {name} può registrare il bonifico dal proprio conto.'**
  String ledgerOnlyDebtor(Object name);

  /// No description provided for @ledgerRecording.
  ///
  /// In it, this message translates to:
  /// **'Registrazione…'**
  String get ledgerRecording;

  /// No description provided for @ledgerRecordTransfer.
  ///
  /// In it, this message translates to:
  /// **'Registra bonifico di {amount}'**
  String ledgerRecordTransfer(Object amount);

  /// No description provided for @shoppingAddHint.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi alla lista…'**
  String get shoppingAddHint;

  /// No description provided for @shoppingEmpty.
  ///
  /// In it, this message translates to:
  /// **'Lista vuota'**
  String get shoppingEmpty;

  /// No description provided for @shoppingEmptyHint.
  ///
  /// In it, this message translates to:
  /// **'Ciò che aggiungete compare subito sul telefono del partner.'**
  String get shoppingEmptyHint;

  /// No description provided for @shoppingAddedBy.
  ///
  /// In it, this message translates to:
  /// **'di {name}'**
  String shoppingAddedBy(Object name);

  /// No description provided for @shoppingClearDone.
  ///
  /// In it, this message translates to:
  /// **'Svuota presi'**
  String get shoppingClearDone;

  /// No description provided for @shoppingRecord.
  ///
  /// In it, this message translates to:
  /// **'Registra spesa'**
  String get shoppingRecord;

  /// No description provided for @wishlistEmpty.
  ///
  /// In it, this message translates to:
  /// **'La vostra wishlist è vuota'**
  String get wishlistEmpty;

  /// No description provided for @wishlistEmptyHint.
  ///
  /// In it, this message translates to:
  /// **'Annotate acquisti per la casa o idee regalo: si trasformano in un obiettivo o in una spesa con un tocco.'**
  String get wishlistEmptyHint;

  /// No description provided for @wishlistCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 desiderio in lista} other{{count} desideri in lista}}'**
  String wishlistCount(num count);

  /// No description provided for @wishlistDone.
  ///
  /// In it, this message translates to:
  /// **'Realizzati'**
  String get wishlistDone;

  /// No description provided for @wishlistFab.
  ///
  /// In it, this message translates to:
  /// **'Desiderio'**
  String get wishlistFab;

  /// No description provided for @wishlistSurpriseFor.
  ///
  /// In it, this message translates to:
  /// **'Regalo a sorpresa per {name}'**
  String wishlistSurpriseFor(Object name);

  /// No description provided for @wishlistAddedBy.
  ///
  /// In it, this message translates to:
  /// **'Aggiunto da {name}'**
  String wishlistAddedBy(Object name);

  /// No description provided for @wishlistBecameGoal.
  ///
  /// In it, this message translates to:
  /// **'Diventato obiettivo'**
  String get wishlistBecameGoal;

  /// No description provided for @wishlistBought.
  ///
  /// In it, this message translates to:
  /// **'Acquistato'**
  String get wishlistBought;

  /// No description provided for @wishlistToGoal.
  ///
  /// In it, this message translates to:
  /// **'Trasforma in obiettivo'**
  String get wishlistToGoal;

  /// No description provided for @wishlistRecordPurchase.
  ///
  /// In it, this message translates to:
  /// **'Registra acquisto'**
  String get wishlistRecordPurchase;

  /// No description provided for @wishlistNameRequired.
  ///
  /// In it, this message translates to:
  /// **'Dai un nome al desiderio'**
  String get wishlistNameRequired;

  /// No description provided for @wishlistNew.
  ///
  /// In it, this message translates to:
  /// **'Nuovo desiderio'**
  String get wishlistNew;

  /// No description provided for @wishlistEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica desiderio'**
  String get wishlistEdit;

  /// No description provided for @wishlistForUs.
  ///
  /// In it, this message translates to:
  /// **'Per noi'**
  String get wishlistForUs;

  /// No description provided for @wishlistGiftFor.
  ///
  /// In it, this message translates to:
  /// **'Regalo per {name}'**
  String wishlistGiftFor(Object name);

  /// No description provided for @wishlistHiddenFrom.
  ///
  /// In it, this message translates to:
  /// **'{name} non vedrà questo elemento.'**
  String wishlistHiddenFrom(Object name);

  /// No description provided for @wishlistWhat.
  ///
  /// In it, this message translates to:
  /// **'Cosa desiderate?'**
  String get wishlistWhat;

  /// No description provided for @wishlistEstimate.
  ///
  /// In it, this message translates to:
  /// **'Costo stimato'**
  String get wishlistEstimate;

  /// No description provided for @wishlistNotes.
  ///
  /// In it, this message translates to:
  /// **'Note o link (opzionale)'**
  String get wishlistNotes;

  /// No description provided for @wishlistEstimateValue.
  ///
  /// In it, this message translates to:
  /// **'Stima: {amount}'**
  String wishlistEstimateValue(Object amount);

  /// No description provided for @scanFailed.
  ///
  /// In it, this message translates to:
  /// **'Scansione non riuscita: {error}'**
  String scanFailed(Object error);

  /// No description provided for @scanArchive.
  ///
  /// In it, this message translates to:
  /// **'Archivio'**
  String get scanArchive;

  /// No description provided for @scanHeadline.
  ///
  /// In it, this message translates to:
  /// **'Totale, data, esercente e macroarea in un attimo'**
  String get scanHeadline;

  /// No description provided for @scanPrivacy.
  ///
  /// In it, this message translates to:
  /// **'Il riconoscimento del testo avviene interamente sul telefono con Google ML Kit: gratuito e privato. Potrai sempre correggere i dati prima di salvare.'**
  String get scanPrivacy;

  /// No description provided for @scanTakePhoto.
  ///
  /// In it, this message translates to:
  /// **'Scatta una foto'**
  String get scanTakePhoto;

  /// No description provided for @scanTakePhotoHint.
  ///
  /// In it, this message translates to:
  /// **'Appoggia lo scontrino su una superficie scura e ben illuminata'**
  String get scanTakePhotoHint;

  /// No description provided for @scanGallery.
  ///
  /// In it, this message translates to:
  /// **'Scegli dalla galleria'**
  String get scanGallery;

  /// No description provided for @scanGalleryHint.
  ///
  /// In it, this message translates to:
  /// **'Anche screenshot di fatture e ricevute online'**
  String get scanGalleryHint;

  /// No description provided for @scanReading.
  ///
  /// In it, this message translates to:
  /// **'Leggo lo scontrino…'**
  String get scanReading;

  /// No description provided for @scanReadingHint.
  ///
  /// In it, this message translates to:
  /// **'Estraggo totale, data ed esercente'**
  String get scanReadingHint;

  /// No description provided for @scanCropTitle.
  ///
  /// In it, this message translates to:
  /// **'Ritaglia lo scontrino'**
  String get scanCropTitle;

  /// No description provided for @scanCropDone.
  ///
  /// In it, this message translates to:
  /// **'Fatto'**
  String get scanCropDone;

  /// No description provided for @receiptDefaultTitle.
  ///
  /// In it, this message translates to:
  /// **'Scontrino'**
  String get receiptDefaultTitle;

  /// No description provided for @reviewNothing.
  ///
  /// In it, this message translates to:
  /// **'Nessuna scansione da revisionare'**
  String get reviewNothing;

  /// No description provided for @reviewTitle.
  ///
  /// In it, this message translates to:
  /// **'Conferma scontrino'**
  String get reviewTitle;

  /// No description provided for @reviewCheckFields.
  ///
  /// In it, this message translates to:
  /// **'Controlla importo e conto'**
  String get reviewCheckFields;

  /// No description provided for @reviewSavedTitle.
  ///
  /// In it, this message translates to:
  /// **'Scontrino archiviato'**
  String get reviewSavedTitle;

  /// No description provided for @reviewSavedWarranty.
  ///
  /// In it, this message translates to:
  /// **'Ti ricorderemo la fine della garanzia il {date}.'**
  String reviewSavedWarranty(Object date);

  /// No description provided for @reviewSavedAmount.
  ///
  /// In it, this message translates to:
  /// **'{amount} registrati su {account}.'**
  String reviewSavedAmount(Object amount, Object account);

  /// No description provided for @reviewSaving.
  ///
  /// In it, this message translates to:
  /// **'Archivio lo scontrino…'**
  String get reviewSaving;

  /// No description provided for @reviewNotRecognized.
  ///
  /// In it, this message translates to:
  /// **'Testo non riconosciuto'**
  String get reviewNotRecognized;

  /// No description provided for @reviewRecognized.
  ///
  /// In it, this message translates to:
  /// **'Dati riconosciuti'**
  String get reviewRecognized;

  /// No description provided for @reviewManual.
  ///
  /// In it, this message translates to:
  /// **'Inserisci i dati a mano: la foto resta comunque in archivio.'**
  String get reviewManual;

  /// No description provided for @reviewConfidence.
  ///
  /// In it, this message translates to:
  /// **'Affidabilità {percent} · controlla prima di salvare.'**
  String reviewConfidence(Object percent);

  /// No description provided for @reviewSuggestedCategory.
  ///
  /// In it, this message translates to:
  /// **'Macroarea (suggerita: {category})'**
  String reviewSuggestedCategory(Object category);

  /// No description provided for @reviewWarranty.
  ///
  /// In it, this message translates to:
  /// **'Promemoria garanzia'**
  String get reviewWarranty;

  /// No description provided for @reviewWarrantySuggested.
  ///
  /// In it, this message translates to:
  /// **'Sembra un prodotto con garanzia legale'**
  String get reviewWarrantySuggested;

  /// No description provided for @reviewWarrantyHint.
  ///
  /// In it, this message translates to:
  /// **'Elettronica, elettrodomestici…'**
  String get reviewWarrantyHint;

  /// No description provided for @reviewMonths.
  ///
  /// In it, this message translates to:
  /// **'{months} mesi'**
  String reviewMonths(Object months);

  /// No description provided for @reviewWarrantyExpiry.
  ///
  /// In it, this message translates to:
  /// **'Scadenza: {date}'**
  String reviewWarrantyExpiry(Object date);

  /// No description provided for @reviewSave.
  ///
  /// In it, this message translates to:
  /// **'Salva spesa e scontrino'**
  String get reviewSave;

  /// No description provided for @reviewRawText.
  ///
  /// In it, this message translates to:
  /// **'Testo riconosciuto'**
  String get reviewRawText;

  /// No description provided for @reviewCloudNote.
  ///
  /// In it, this message translates to:
  /// **'La foto compressa resta in locale su questo telefono; importo, esercente, testo OCR e garanzia si sincronizzano con il partner su Firestore.'**
  String get reviewCloudNote;

  /// No description provided for @receiptTotal.
  ///
  /// In it, this message translates to:
  /// **'Totale'**
  String get receiptTotal;

  /// No description provided for @receiptMerchant.
  ///
  /// In it, this message translates to:
  /// **'Esercente'**
  String get receiptMerchant;

  /// No description provided for @reviewDateMissing.
  ///
  /// In it, this message translates to:
  /// **'Data non trovata: impostata a oggi'**
  String get reviewDateMissing;

  /// No description provided for @reviewDateRead.
  ///
  /// In it, this message translates to:
  /// **'Data letta dallo scontrino'**
  String get reviewDateRead;

  /// No description provided for @reviewWhichAccount.
  ///
  /// In it, this message translates to:
  /// **'Quale liquidità diminuire?'**
  String get reviewWhichAccount;

  /// No description provided for @receiptUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Scontrino non disponibile'**
  String get receiptUnavailable;

  /// No description provided for @receiptPhotoUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Foto non disponibile su questo telefono'**
  String get receiptPhotoUnavailable;

  /// No description provided for @receiptLoadingPhoto.
  ///
  /// In it, this message translates to:
  /// **'Carico la foto…'**
  String get receiptLoadingPhoto;

  /// No description provided for @receiptArchivedBy.
  ///
  /// In it, this message translates to:
  /// **'Archiviato da'**
  String get receiptArchivedBy;

  /// No description provided for @receiptWarrantyMonths.
  ///
  /// In it, this message translates to:
  /// **'Garanzia {months} mesi'**
  String receiptWarrantyMonths(Object months);

  /// No description provided for @receiptExpired.
  ///
  /// In it, this message translates to:
  /// **'Scaduta'**
  String get receiptExpired;

  /// No description provided for @receiptExpiresOn.
  ///
  /// In it, this message translates to:
  /// **'Scade il {date}'**
  String receiptExpiresOn(Object date);

  /// No description provided for @receiptLinkedTx.
  ///
  /// In it, this message translates to:
  /// **'Movimento collegato: {title} · {account}'**
  String receiptLinkedTx(Object title, Object account);

  /// No description provided for @receiptOcrText.
  ///
  /// In it, this message translates to:
  /// **'Testo OCR'**
  String get receiptOcrText;

  /// No description provided for @receiptDeleteConfirm.
  ///
  /// In it, this message translates to:
  /// **'Eliminare lo scontrino?'**
  String get receiptDeleteConfirm;

  /// No description provided for @receiptDeleteMessage.
  ///
  /// In it, this message translates to:
  /// **'Il movimento collegato resterà nello storico.'**
  String get receiptDeleteMessage;

  /// No description provided for @receiptDelete.
  ///
  /// In it, this message translates to:
  /// **'Elimina scontrino'**
  String get receiptDelete;

  /// No description provided for @receiptsSearchHint.
  ///
  /// In it, this message translates to:
  /// **'Cerca esercente, prodotto, data…'**
  String get receiptsSearchHint;

  /// No description provided for @receiptsWarrantiesExpiring.
  ///
  /// In it, this message translates to:
  /// **'Garanzie ({count} in scadenza)'**
  String receiptsWarrantiesExpiring(Object count);

  /// No description provided for @receiptsWithWarranty.
  ///
  /// In it, this message translates to:
  /// **'Con garanzia'**
  String get receiptsWithWarranty;

  /// No description provided for @receiptsEmpty.
  ///
  /// In it, this message translates to:
  /// **'Archivio vuoto'**
  String get receiptsEmpty;

  /// No description provided for @receiptsEmptyHint.
  ///
  /// In it, this message translates to:
  /// **'Scansiona il primo scontrino: verrà salvato qui con la sua garanzia.'**
  String get receiptsEmptyHint;

  /// No description provided for @receiptsWarrantyExpiring.
  ///
  /// In it, this message translates to:
  /// **'Garanzia in scadenza {when}'**
  String receiptsWarrantyExpiring(Object when);

  /// No description provided for @receiptsWarrantyExpired.
  ///
  /// In it, this message translates to:
  /// **'Garanzia scaduta'**
  String get receiptsWarrantyExpired;

  /// No description provided for @exportPeriodMonth.
  ///
  /// In it, this message translates to:
  /// **'Mese corrente'**
  String get exportPeriodMonth;

  /// No description provided for @exportPeriodThreeMonths.
  ///
  /// In it, this message translates to:
  /// **'Ultimi 3 mesi'**
  String get exportPeriodThreeMonths;

  /// No description provided for @exportPeriodYear.
  ///
  /// In it, this message translates to:
  /// **'Anno in corso'**
  String get exportPeriodYear;

  /// No description provided for @exportPeriodAll.
  ///
  /// In it, this message translates to:
  /// **'Tutto lo storico'**
  String get exportPeriodAll;

  /// No description provided for @exportColDate.
  ///
  /// In it, this message translates to:
  /// **'Data'**
  String get exportColDate;

  /// No description provided for @exportColType.
  ///
  /// In it, this message translates to:
  /// **'Tipo'**
  String get exportColType;

  /// No description provided for @exportColSubcategory.
  ///
  /// In it, this message translates to:
  /// **'Sottocategoria'**
  String get exportColSubcategory;

  /// No description provided for @exportColSplit.
  ///
  /// In it, this message translates to:
  /// **'Ripartizione'**
  String get exportColSplit;

  /// No description provided for @exportColShare.
  ///
  /// In it, this message translates to:
  /// **'Quota {name}'**
  String exportColShare(Object name);

  /// No description provided for @exportColFixed.
  ///
  /// In it, this message translates to:
  /// **'Fissa'**
  String get exportColFixed;

  /// No description provided for @commonYes.
  ///
  /// In it, this message translates to:
  /// **'Sì'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In it, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @exportSheetTransactions.
  ///
  /// In it, this message translates to:
  /// **'Movimenti'**
  String get exportSheetTransactions;

  /// No description provided for @exportSheetMonthly.
  ///
  /// In it, this message translates to:
  /// **'Mensile'**
  String get exportSheetMonthly;

  /// No description provided for @exportSheetCategories.
  ///
  /// In it, this message translates to:
  /// **'Macroaree'**
  String get exportSheetCategories;

  /// No description provided for @exportSheetAccounts.
  ///
  /// In it, this message translates to:
  /// **'Conti'**
  String get exportSheetAccounts;

  /// No description provided for @exportColMonth.
  ///
  /// In it, this message translates to:
  /// **'Mese'**
  String get exportColMonth;

  /// No description provided for @exportColFixedPlural.
  ///
  /// In it, this message translates to:
  /// **'Fisse'**
  String get exportColFixedPlural;

  /// No description provided for @exportColVariable.
  ///
  /// In it, this message translates to:
  /// **'Variabili'**
  String get exportColVariable;

  /// No description provided for @exportColSavings.
  ///
  /// In it, this message translates to:
  /// **'Risparmio'**
  String get exportColSavings;

  /// No description provided for @exportColSavingsRate.
  ///
  /// In it, this message translates to:
  /// **'Tasso di risparmio'**
  String get exportColSavingsRate;

  /// No description provided for @exportColRate.
  ///
  /// In it, this message translates to:
  /// **'Tasso'**
  String get exportColRate;

  /// No description provided for @exportColShareOfExpenses.
  ///
  /// In it, this message translates to:
  /// **'% delle uscite'**
  String get exportColShareOfExpenses;

  /// No description provided for @exportColShareOfIncome.
  ///
  /// In it, this message translates to:
  /// **'% delle entrate'**
  String get exportColShareOfIncome;

  /// No description provided for @exportColGoal.
  ///
  /// In it, this message translates to:
  /// **'Obiettivo'**
  String get exportColGoal;

  /// No description provided for @exportColSaved.
  ///
  /// In it, this message translates to:
  /// **'Accantonato'**
  String get exportColSaved;

  /// No description provided for @exportColProgress.
  ///
  /// In it, this message translates to:
  /// **'Avanzamento'**
  String get exportColProgress;

  /// No description provided for @exportColOwner.
  ///
  /// In it, this message translates to:
  /// **'Titolare'**
  String get exportColOwner;

  /// No description provided for @exportColVisibility.
  ///
  /// In it, this message translates to:
  /// **'Visibilità'**
  String get exportColVisibility;

  /// No description provided for @exportColBalance.
  ///
  /// In it, this message translates to:
  /// **'Saldo'**
  String get exportColBalance;

  /// No description provided for @exportPdfTitle.
  ///
  /// In it, this message translates to:
  /// **'Report FinCouple'**
  String get exportPdfTitle;

  /// No description provided for @exportPdfHeader.
  ///
  /// In it, this message translates to:
  /// **'FinCouple - Report finanziario'**
  String get exportPdfHeader;

  /// No description provided for @exportPdfFooter.
  ///
  /// In it, this message translates to:
  /// **'Generato il {date} - pagina {page}/{pages}'**
  String exportPdfFooter(Object date, Object page, Object pages);

  /// No description provided for @exportPdfPeriod.
  ///
  /// In it, this message translates to:
  /// **'Periodo: {from} - {to}'**
  String exportPdfPeriod(Object from, Object to);

  /// No description provided for @exportVariableCosts.
  ///
  /// In it, this message translates to:
  /// **'Spese variabili'**
  String get exportVariableCosts;

  /// No description provided for @exportFixedShare.
  ///
  /// In it, this message translates to:
  /// **'Fisse / totale'**
  String get exportFixedShare;

  /// No description provided for @exportPdfByCategory.
  ///
  /// In it, this message translates to:
  /// **'Spese per macroarea'**
  String get exportPdfByCategory;

  /// No description provided for @exportPdfMonthly.
  ///
  /// In it, this message translates to:
  /// **'Andamento mensile'**
  String get exportPdfMonthly;

  /// No description provided for @exportPdfTruncated.
  ///
  /// In it, this message translates to:
  /// **'Ultimi {count} movimenti: l\'elenco completo è nell\'export CSV o Excel.'**
  String exportPdfTruncated(Object count);

  /// No description provided for @exportShareSubject.
  ///
  /// In it, this message translates to:
  /// **'Report FinCouple · {period}'**
  String exportShareSubject(Object period);

  /// No description provided for @exportShareTitle.
  ///
  /// In it, this message translates to:
  /// **'Esporta {format}'**
  String exportShareTitle(Object format);

  /// No description provided for @analyticsScreenTitle.
  ///
  /// In it, this message translates to:
  /// **'Analisi & Report'**
  String get analyticsScreenTitle;

  /// No description provided for @exportPrintFailed.
  ///
  /// In it, this message translates to:
  /// **'Stampa non disponibile: {error}'**
  String exportPrintFailed(Object error);

  /// No description provided for @exportFailed.
  ///
  /// In it, this message translates to:
  /// **'Esportazione non riuscita: {error}'**
  String exportFailed(Object error);

  /// No description provided for @exportTitle.
  ///
  /// In it, this message translates to:
  /// **'Esporta i dati'**
  String get exportTitle;

  /// No description provided for @exportScope.
  ///
  /// In it, this message translates to:
  /// **'Ambito: {scope} · solo i dati che puoi vedere'**
  String exportScope(Object scope);

  /// No description provided for @exportPrint.
  ///
  /// In it, this message translates to:
  /// **'Anteprima e stampa PDF'**
  String get exportPrint;

  /// No description provided for @exportPrintHint.
  ///
  /// In it, this message translates to:
  /// **'Dialogo di stampa nativo (AirPrint / Android)'**
  String get exportPrintHint;

  /// No description provided for @exportCsvHint.
  ///
  /// In it, this message translates to:
  /// **'Testo separato, si apre con Excel e Numbers'**
  String get exportCsvHint;

  /// No description provided for @exportXlsxHint.
  ///
  /// In it, this message translates to:
  /// **'Fogli: Movimenti, Mensile, Macroaree, Obiettivi, Conti'**
  String get exportXlsxHint;

  /// No description provided for @exportPdfHint.
  ///
  /// In it, this message translates to:
  /// **'Report impaginato con KPI, macroaree e movimenti'**
  String get exportPdfHint;

  /// No description provided for @analyticsFixedVsVariable.
  ///
  /// In it, this message translates to:
  /// **'Spese fisse vs variabili'**
  String get analyticsFixedVsVariable;

  /// No description provided for @analyticsFixedAmount.
  ///
  /// In it, this message translates to:
  /// **'Fisse {amount} ({percent})'**
  String analyticsFixedAmount(Object amount, Object percent);

  /// No description provided for @analyticsVariableAmount.
  ///
  /// In it, this message translates to:
  /// **'Variabili {amount}'**
  String analyticsVariableAmount(Object amount);

  /// No description provided for @analyticsInvested.
  ///
  /// In it, this message translates to:
  /// **'Investiti e accantonati: {amount}'**
  String analyticsInvested(Object amount);

  /// No description provided for @analyticsWhereMoneyGoes.
  ///
  /// In it, this message translates to:
  /// **'Dove finiscono i soldi'**
  String get analyticsWhereMoneyGoes;

  /// No description provided for @analyticsWhereMoneyGoesHint.
  ///
  /// In it, this message translates to:
  /// **'Quota di ogni macroarea sulle uscite e sul reddito del mese'**
  String get analyticsWhereMoneyGoesHint;

  /// No description provided for @analyticsNoExpenses.
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa in questo mese'**
  String get analyticsNoExpenses;

  /// No description provided for @analyticsLastSixMonths.
  ///
  /// In it, this message translates to:
  /// **'Ultimi 6 mesi'**
  String get analyticsLastSixMonths;

  /// No description provided for @analyticsVsPrevious.
  ///
  /// In it, this message translates to:
  /// **'Confronto con il mese precedente'**
  String get analyticsVsPrevious;

  /// No description provided for @analyticsTopMerchants.
  ///
  /// In it, this message translates to:
  /// **'Esercenti principali'**
  String get analyticsTopMerchants;

  /// No description provided for @analyticsShares.
  ///
  /// In it, this message translates to:
  /// **'{expenses} uscite · {income} reddito'**
  String analyticsShares(Object expenses, Object income);

  /// No description provided for @analyticsNew.
  ///
  /// In it, this message translates to:
  /// **'nuova'**
  String get analyticsNew;

  /// No description provided for @demoAccBrokerage.
  ///
  /// In it, this message translates to:
  /// **'Conto titoli PAC'**
  String get demoAccBrokerage;

  /// No description provided for @demoAccCarLoan.
  ///
  /// In it, this message translates to:
  /// **'Finanziamento auto'**
  String get demoAccCarLoan;

  /// No description provided for @demoIncomeLessons.
  ///
  /// In it, this message translates to:
  /// **'Lezioni private'**
  String get demoIncomeLessons;

  /// No description provided for @demoRent.
  ///
  /// In it, this message translates to:
  /// **'Affitto'**
  String get demoRent;

  /// No description provided for @demoUtilities.
  ///
  /// In it, this message translates to:
  /// **'Luce e gas'**
  String get demoUtilities;

  /// No description provided for @demoFiber.
  ///
  /// In it, this message translates to:
  /// **'Internet fibra'**
  String get demoFiber;

  /// No description provided for @demoPhone.
  ///
  /// In it, this message translates to:
  /// **'Telefono'**
  String get demoPhone;

  /// No description provided for @demoCarInsurance.
  ///
  /// In it, this message translates to:
  /// **'Assicurazione auto'**
  String get demoCarInsurance;

  /// No description provided for @demoHouseShare.
  ///
  /// In it, this message translates to:
  /// **'Quota conto casa'**
  String get demoHouseShare;

  /// No description provided for @demoEtfPlan.
  ///
  /// In it, this message translates to:
  /// **'PAC ETF mondo'**
  String get demoEtfPlan;

  /// No description provided for @demoCarLoanPayment.
  ///
  /// In it, this message translates to:
  /// **'Rata finanziamento auto'**
  String get demoCarLoanPayment;

  /// No description provided for @demoSavingsTransfer.
  ///
  /// In it, this message translates to:
  /// **'Accantonamento deposito'**
  String get demoSavingsTransfer;

  /// No description provided for @demoGoalCar.
  ///
  /// In it, this message translates to:
  /// **'Auto usata senza finanziamento'**
  String get demoGoalCar;

  /// No description provided for @demoGoalEmergency.
  ///
  /// In it, this message translates to:
  /// **'Fondo emergenza di coppia'**
  String get demoGoalEmergency;

  /// No description provided for @demoGoalHouse.
  ///
  /// In it, this message translates to:
  /// **'Anticipo casa'**
  String get demoGoalHouse;

  /// No description provided for @demoGoalPhoto.
  ///
  /// In it, this message translates to:
  /// **'Corso di fotografia'**
  String get demoGoalPhoto;

  /// No description provided for @demoGoalBike.
  ///
  /// In it, this message translates to:
  /// **'Bici da corsa'**
  String get demoGoalBike;

  /// No description provided for @demoGoalAnniversary.
  ///
  /// In it, this message translates to:
  /// **'Regalo anniversario'**
  String get demoGoalAnniversary;

  /// No description provided for @demoGoalGreece.
  ///
  /// In it, this message translates to:
  /// **'Vacanza in Grecia'**
  String get demoGoalGreece;

  /// No description provided for @demoLocalMarket.
  ///
  /// In it, this message translates to:
  /// **'Mercato rionale'**
  String get demoLocalMarket;

  /// No description provided for @demoSushiDelivery.
  ///
  /// In it, this message translates to:
  /// **'Delivery sushi'**
  String get demoSushiDelivery;

  /// No description provided for @demoPharmacy.
  ///
  /// In it, this message translates to:
  /// **'Farmacia comunale'**
  String get demoPharmacy;

  /// No description provided for @demoAtm.
  ///
  /// In it, this message translates to:
  /// **'Prelievo bancomat'**
  String get demoAtm;

  /// No description provided for @demoCardTopUp.
  ///
  /// In it, this message translates to:
  /// **'Ricarica carta'**
  String get demoCardTopUp;

  /// No description provided for @demoPacRevaluation.
  ///
  /// In it, this message translates to:
  /// **'Rivalutazione PAC'**
  String get demoPacRevaluation;

  /// No description provided for @demoMarketValueNote.
  ///
  /// In it, this message translates to:
  /// **'Valore di mercato aggiornato'**
  String get demoMarketValueNote;

  /// No description provided for @demoMonthEndSettle.
  ///
  /// In it, this message translates to:
  /// **'Pareggio di fine mese'**
  String get demoMonthEndSettle;

  /// No description provided for @demoWasher.
  ///
  /// In it, this message translates to:
  /// **'Lavatrice 9 kg classe A'**
  String get demoWasher;

  /// No description provided for @demoHeadphones.
  ///
  /// In it, this message translates to:
  /// **'Cuffie Bluetooth'**
  String get demoHeadphones;

  /// No description provided for @demoSummerTrip.
  ///
  /// In it, this message translates to:
  /// **'Viaggio estivo in Puglia'**
  String get demoSummerTrip;

  /// No description provided for @demoSummerTripNote.
  ///
  /// In it, this message translates to:
  /// **'Non ancora prenotato: volo + masseria'**
  String get demoSummerTripNote;

  /// No description provided for @demoMomGift.
  ///
  /// In it, this message translates to:
  /// **'Regalo compleanno mamma'**
  String get demoMomGift;

  /// No description provided for @demoAnniversaryDinner.
  ///
  /// In it, this message translates to:
  /// **'Cena anniversario'**
  String get demoAnniversaryDinner;

  /// No description provided for @demoCarService.
  ///
  /// In it, this message translates to:
  /// **'Revisione auto'**
  String get demoCarService;

  /// No description provided for @demoDentist.
  ///
  /// In it, this message translates to:
  /// **'Dentista (pulizia + otturazione)'**
  String get demoDentist;

  /// No description provided for @demoCarTax.
  ///
  /// In it, this message translates to:
  /// **'Bollo auto'**
  String get demoCarTax;

  /// No description provided for @demoBoiler.
  ///
  /// In it, this message translates to:
  /// **'Manutenzione caldaia'**
  String get demoBoiler;

  /// No description provided for @demoRobotVacuum.
  ///
  /// In it, this message translates to:
  /// **'Robot aspirapolvere'**
  String get demoRobotVacuum;

  /// No description provided for @demoRobotVacuumNote.
  ///
  /// In it, this message translates to:
  /// **'Con mappatura laser'**
  String get demoRobotVacuumNote;

  /// No description provided for @demoEspresso.
  ///
  /// In it, this message translates to:
  /// **'Macchina da caffè espresso'**
  String get demoEspresso;

  /// No description provided for @demoSofa.
  ///
  /// In it, this message translates to:
  /// **'Divano nuovo per il soggiorno'**
  String get demoSofa;

  /// No description provided for @demoForMarcoBirthday.
  ///
  /// In it, this message translates to:
  /// **'Per il compleanno di Marco'**
  String get demoForMarcoBirthday;

  /// No description provided for @demoSpaWeekend.
  ///
  /// In it, this message translates to:
  /// **'Weekend alle terme'**
  String get demoSpaWeekend;

  /// No description provided for @demoSurpriseGiulia.
  ///
  /// In it, this message translates to:
  /// **'Sorpresa per Giulia'**
  String get demoSurpriseGiulia;

  /// No description provided for @demoDetergent.
  ///
  /// In it, this message translates to:
  /// **'Detersivo lavatrice'**
  String get demoDetergent;

  /// No description provided for @demoBakingPaper.
  ///
  /// In it, this message translates to:
  /// **'Carta forno'**
  String get demoBakingPaper;

  /// No description provided for @demoCoffeeBeans.
  ///
  /// In it, this message translates to:
  /// **'Caffè in grani'**
  String get demoCoffeeBeans;

  /// No description provided for @demoOliveOil.
  ///
  /// In it, this message translates to:
  /// **'Olio extravergine'**
  String get demoOliveOil;

  /// No description provided for @demoBread.
  ///
  /// In it, this message translates to:
  /// **'Pane integrale'**
  String get demoBread;

  /// No description provided for @languageDemoTitle.
  ///
  /// In it, this message translates to:
  /// **'Tradurre anche i dati demo?'**
  String get languageDemoTitle;

  /// No description provided for @languageDemoMessage.
  ///
  /// In it, this message translates to:
  /// **'I dati di esempio sono stati creati in un\'altra lingua: possono essere rigenerati nella lingua appena scelta.'**
  String get languageDemoMessage;

  /// No description provided for @instrumentEtf.
  ///
  /// In it, this message translates to:
  /// **'ETF'**
  String get instrumentEtf;

  /// No description provided for @instrumentStock.
  ///
  /// In it, this message translates to:
  /// **'Azione'**
  String get instrumentStock;

  /// No description provided for @instrumentBond.
  ///
  /// In it, this message translates to:
  /// **'Obbligazione'**
  String get instrumentBond;

  /// No description provided for @instrumentCrypto.
  ///
  /// In it, this message translates to:
  /// **'Crypto / ETC'**
  String get instrumentCrypto;

  /// No description provided for @instrumentFund.
  ///
  /// In it, this message translates to:
  /// **'Fondo'**
  String get instrumentFund;

  /// No description provided for @instrumentOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get instrumentOther;

  /// No description provided for @marketOpen.
  ///
  /// In it, this message translates to:
  /// **'Mercato aperto'**
  String get marketOpen;

  /// No description provided for @marketPre.
  ///
  /// In it, this message translates to:
  /// **'Pre-mercato'**
  String get marketPre;

  /// No description provided for @marketAfterHours.
  ///
  /// In it, this message translates to:
  /// **'After-hours'**
  String get marketAfterHours;

  /// No description provided for @marketClosed.
  ///
  /// In it, this message translates to:
  /// **'Mercato chiuso'**
  String get marketClosed;

  /// No description provided for @marketUnknown.
  ///
  /// In it, this message translates to:
  /// **'Quotazione non disponibile'**
  String get marketUnknown;

  /// No description provided for @portfolioTitle.
  ///
  /// In it, this message translates to:
  /// **'Portafoglio titoli'**
  String get portfolioTitle;

  /// No description provided for @portfolioHoldingsValue.
  ///
  /// In it, this message translates to:
  /// **'Controvalore titoli'**
  String get portfolioHoldingsValue;

  /// No description provided for @portfolioCash.
  ///
  /// In it, this message translates to:
  /// **'Liquidità non investita'**
  String get portfolioCash;

  /// No description provided for @portfolioCashAdjust.
  ///
  /// In it, this message translates to:
  /// **'Aggiorna liquidità'**
  String get portfolioCashAdjust;

  /// No description provided for @portfolioCashAdjustHint.
  ///
  /// In it, this message translates to:
  /// **'Inserisci la liquidità disponibile sul conto: la differenza viene registrata come rettifica.'**
  String get portfolioCashAdjustHint;

  /// No description provided for @portfolioCashUpdated.
  ///
  /// In it, this message translates to:
  /// **'Liquidità aggiornata'**
  String get portfolioCashUpdated;

  /// No description provided for @portfolioTotal.
  ///
  /// In it, this message translates to:
  /// **'Valore totale del conto'**
  String get portfolioTotal;

  /// No description provided for @portfolioToday.
  ///
  /// In it, this message translates to:
  /// **'Oggi'**
  String get portfolioToday;

  /// No description provided for @portfolioGain.
  ///
  /// In it, this message translates to:
  /// **'Plus/minus latente'**
  String get portfolioGain;

  /// No description provided for @portfolioCostBasis.
  ///
  /// In it, this message translates to:
  /// **'Costo di carico'**
  String get portfolioCostBasis;

  /// No description provided for @portfolioEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessuno strumento'**
  String get portfolioEmptyTitle;

  /// No description provided for @portfolioEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi ETF, azioni, obbligazioni o crypto: il valore del conto seguirà le quotazioni di mercato.'**
  String get portfolioEmptyMessage;

  /// No description provided for @portfolioAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi strumento'**
  String get portfolioAdd;

  /// No description provided for @portfolioUpdatedAt.
  ///
  /// In it, this message translates to:
  /// **'Prezzi aggiornati · {time}'**
  String portfolioUpdatedAt(Object time);

  /// No description provided for @portfolioRefreshing.
  ///
  /// In it, this message translates to:
  /// **'Aggiornamento quotazioni…'**
  String get portfolioRefreshing;

  /// No description provided for @portfolioStale.
  ///
  /// In it, this message translates to:
  /// **'Quotazioni non aggiornate: uso l\'ultimo prezzo salvato.'**
  String get portfolioStale;

  /// No description provided for @portfolioRateLimited.
  ///
  /// In it, this message translates to:
  /// **'Troppe richieste alle fonti di mercato: riprovo tra qualche minuto.'**
  String get portfolioRateLimited;

  /// No description provided for @portfolioBalanceOnlyNote.
  ///
  /// In it, this message translates to:
  /// **'Conto \"Solo saldo\" di {name}: vedi il valore totale, non gli strumenti.'**
  String portfolioBalanceOnlyNote(Object name);

  /// No description provided for @portfolioPositions.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 strumento} other{{count} strumenti}}'**
  String portfolioPositions(num count);

  /// No description provided for @portfolioSourceManual.
  ///
  /// In it, this message translates to:
  /// **'Prezzo manuale'**
  String get portfolioSourceManual;

  /// No description provided for @portfolioSourceCost.
  ///
  /// In it, this message translates to:
  /// **'Al prezzo di carico'**
  String get portfolioSourceCost;

  /// No description provided for @portfolioSourceNone.
  ///
  /// In it, this message translates to:
  /// **'Senza prezzo'**
  String get portfolioSourceNone;

  /// No description provided for @portfolioFxMissing.
  ///
  /// In it, this message translates to:
  /// **'Cambio non disponibile'**
  String get portfolioFxMissing;

  /// No description provided for @portfolioLiveData.
  ///
  /// In it, this message translates to:
  /// **'Quotazioni: Yahoo Finance, BCE, CoinGecko'**
  String get portfolioLiveData;

  /// No description provided for @portfolioQuantity.
  ///
  /// In it, this message translates to:
  /// **'Quantità'**
  String get portfolioQuantity;

  /// No description provided for @portfolioQuantityBondHint.
  ///
  /// In it, this message translates to:
  /// **'Obbligazioni: valore nominale (es. 10.000)'**
  String get portfolioQuantityBondHint;

  /// No description provided for @portfolioAvgCost.
  ///
  /// In it, this message translates to:
  /// **'Prezzo medio di carico (PMC)'**
  String get portfolioAvgCost;

  /// No description provided for @portfolioAvgCostShort.
  ///
  /// In it, this message translates to:
  /// **'PMC'**
  String get portfolioAvgCostShort;

  /// No description provided for @portfolioAvgCostHint.
  ///
  /// In it, this message translates to:
  /// **'Facoltativo, in euro per quota (commissioni incluse): serve per la plusvalenza.'**
  String get portfolioAvgCostHint;

  /// No description provided for @portfolioBondPriceHint.
  ///
  /// In it, this message translates to:
  /// **'Obbligazioni: prezzo in % del nominale (es. 98,45)'**
  String get portfolioBondPriceHint;

  /// No description provided for @portfolioPrice.
  ///
  /// In it, this message translates to:
  /// **'Prezzo'**
  String get portfolioPrice;

  /// No description provided for @portfolioPriceInEur.
  ///
  /// In it, this message translates to:
  /// **'≈ {price} in euro'**
  String portfolioPriceInEur(Object price);

  /// No description provided for @portfolioMarketValue.
  ///
  /// In it, this message translates to:
  /// **'Controvalore'**
  String get portfolioMarketValue;

  /// No description provided for @portfolioQuantityValue.
  ///
  /// In it, this message translates to:
  /// **'{quantity} quote'**
  String portfolioQuantityValue(Object quantity);

  /// No description provided for @holdingSearchHint.
  ///
  /// In it, this message translates to:
  /// **'Cerca per nome, ticker o ISIN'**
  String get holdingSearchHint;

  /// No description provided for @holdingSearchEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun risultato: puoi inserire lo strumento a mano.'**
  String get holdingSearchEmpty;

  /// No description provided for @holdingSearchError.
  ///
  /// In it, this message translates to:
  /// **'Ricerca non disponibile: controlla la connessione o inserisci il ticker a mano.'**
  String get holdingSearchError;

  /// No description provided for @holdingSearchSearching.
  ///
  /// In it, this message translates to:
  /// **'Ricerca in corso…'**
  String get holdingSearchSearching;

  /// No description provided for @holdingManualEntry.
  ///
  /// In it, this message translates to:
  /// **'Inserisci a mano'**
  String get holdingManualEntry;

  /// No description provided for @holdingSymbol.
  ///
  /// In it, this message translates to:
  /// **'Ticker / Simbolo'**
  String get holdingSymbol;

  /// No description provided for @holdingSymbolHint.
  ///
  /// In it, this message translates to:
  /// **'Es. VWCE.DE, SWDA.MI, AAPL, BTC-EUR (vuoto se non quotato online)'**
  String get holdingSymbolHint;

  /// No description provided for @holdingName.
  ///
  /// In it, this message translates to:
  /// **'Nome dello strumento'**
  String get holdingName;

  /// No description provided for @holdingType.
  ///
  /// In it, this message translates to:
  /// **'Tipologia'**
  String get holdingType;

  /// No description provided for @holdingCurrency.
  ///
  /// In it, this message translates to:
  /// **'Valuta di quotazione'**
  String get holdingCurrency;

  /// No description provided for @holdingManualPrice.
  ///
  /// In it, this message translates to:
  /// **'Prezzo attuale (manuale)'**
  String get holdingManualPrice;

  /// No description provided for @holdingManualPriceHint.
  ///
  /// In it, this message translates to:
  /// **'Usato se lo strumento non ha una quotazione online'**
  String get holdingManualPriceHint;

  /// No description provided for @holdingDeductCash.
  ///
  /// In it, this message translates to:
  /// **'Scala il costo dalla liquidità del conto'**
  String get holdingDeductCash;

  /// No description provided for @holdingDeductCashHint.
  ///
  /// In it, this message translates to:
  /// **'La liquidità scende del costo (quantità × PMC) e il totale del conto non cambia. Disattiva se la posizione non era compresa nel saldo.'**
  String get holdingDeductCashHint;

  /// No description provided for @holdingNew.
  ///
  /// In it, this message translates to:
  /// **'Nuovo strumento'**
  String get holdingNew;

  /// No description provided for @holdingEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica strumento'**
  String get holdingEdit;

  /// No description provided for @holdingSaved.
  ///
  /// In it, this message translates to:
  /// **'{name} aggiunto al portafoglio'**
  String holdingSaved(Object name);

  /// No description provided for @holdingUpdated.
  ///
  /// In it, this message translates to:
  /// **'Strumento aggiornato'**
  String get holdingUpdated;

  /// No description provided for @holdingDeleteConfirm.
  ///
  /// In it, this message translates to:
  /// **'Eliminare {name}?'**
  String holdingDeleteConfirm(Object name);

  /// No description provided for @holdingDeleteMessage.
  ///
  /// In it, this message translates to:
  /// **'La posizione esce dal portafoglio. Le compravendite registrate restano tra i movimenti del conto.'**
  String get holdingDeleteMessage;

  /// No description provided for @holdingDeleted.
  ///
  /// In it, this message translates to:
  /// **'Strumento eliminato'**
  String get holdingDeleted;

  /// No description provided for @holdingErrorName.
  ///
  /// In it, this message translates to:
  /// **'Inserisci il nome o il ticker dello strumento'**
  String get holdingErrorName;

  /// No description provided for @holdingErrorQuantity.
  ///
  /// In it, this message translates to:
  /// **'Inserisci una quantità maggiore di zero'**
  String get holdingErrorQuantity;

  /// No description provided for @holdingErrorCurrency.
  ///
  /// In it, this message translates to:
  /// **'Valuta non valida (es. EUR, USD)'**
  String get holdingErrorCurrency;

  /// No description provided for @holdingErrorDuplicate.
  ///
  /// In it, this message translates to:
  /// **'{symbol} è già nel portafoglio: usa \"Acquista\" per aumentare la posizione.'**
  String holdingErrorDuplicate(Object symbol);

  /// No description provided for @holdingBuy.
  ///
  /// In it, this message translates to:
  /// **'Acquista'**
  String get holdingBuy;

  /// No description provided for @holdingSell.
  ///
  /// In it, this message translates to:
  /// **'Vendi'**
  String get holdingSell;

  /// No description provided for @holdingPosition.
  ///
  /// In it, this message translates to:
  /// **'La tua posizione'**
  String get holdingPosition;

  /// No description provided for @holdingTrades.
  ///
  /// In it, this message translates to:
  /// **'Operazioni'**
  String get holdingTrades;

  /// No description provided for @holdingNoTrades.
  ///
  /// In it, this message translates to:
  /// **'Nessuna compravendita registrata'**
  String get holdingNoTrades;

  /// No description provided for @holdingLastPrice.
  ///
  /// In it, this message translates to:
  /// **'Ultimo prezzo'**
  String get holdingLastPrice;

  /// No description provided for @tradeBuyTitle.
  ///
  /// In it, this message translates to:
  /// **'Acquisto · {name}'**
  String tradeBuyTitle(Object name);

  /// No description provided for @tradeSellTitle.
  ///
  /// In it, this message translates to:
  /// **'Vendita · {name}'**
  String tradeSellTitle(Object name);

  /// No description provided for @tradeQuantity.
  ///
  /// In it, this message translates to:
  /// **'Quote'**
  String get tradeQuantity;

  /// No description provided for @tradeAvailable.
  ///
  /// In it, this message translates to:
  /// **'Disponibili: {quantity}'**
  String tradeAvailable(Object quantity);

  /// No description provided for @tradeSellAll.
  ///
  /// In it, this message translates to:
  /// **'Vendi tutto'**
  String get tradeSellAll;

  /// No description provided for @tradePrice.
  ///
  /// In it, this message translates to:
  /// **'Prezzo per quota (€)'**
  String get tradePrice;

  /// No description provided for @tradeFees.
  ///
  /// In it, this message translates to:
  /// **'Commissioni (€)'**
  String get tradeFees;

  /// No description provided for @tradeTotalBuy.
  ///
  /// In it, this message translates to:
  /// **'Totale da pagare'**
  String get tradeTotalBuy;

  /// No description provided for @tradeTotalSell.
  ///
  /// In it, this message translates to:
  /// **'Incasso netto'**
  String get tradeTotalSell;

  /// No description provided for @tradeFunding.
  ///
  /// In it, this message translates to:
  /// **'Fondi da'**
  String get tradeFunding;

  /// No description provided for @tradeFundingCash.
  ///
  /// In it, this message translates to:
  /// **'Liquidità del conto'**
  String get tradeFundingCash;

  /// No description provided for @tradeFundingTransferHint.
  ///
  /// In it, this message translates to:
  /// **'Viene registrato anche il giroconto da {account}'**
  String tradeFundingTransferHint(Object account);

  /// No description provided for @tradeErrorQuantity.
  ///
  /// In it, this message translates to:
  /// **'Quantità non valida'**
  String get tradeErrorQuantity;

  /// No description provided for @tradeErrorTooMany.
  ///
  /// In it, this message translates to:
  /// **'Puoi vendere al massimo {quantity} quote'**
  String tradeErrorTooMany(Object quantity);

  /// No description provided for @tradeErrorPrice.
  ///
  /// In it, this message translates to:
  /// **'Inserisci il prezzo per quota'**
  String get tradeErrorPrice;

  /// No description provided for @tradeSavedBuy.
  ///
  /// In it, this message translates to:
  /// **'Acquisto registrato: {quantity} quote di {name}'**
  String tradeSavedBuy(Object quantity, Object name);

  /// No description provided for @tradeSavedSell.
  ///
  /// In it, this message translates to:
  /// **'Vendita registrata: {quantity} quote di {name}'**
  String tradeSavedSell(Object quantity, Object name);

  /// No description provided for @tradeRealizedGain.
  ///
  /// In it, this message translates to:
  /// **'Plusvalenza realizzata: {amount}'**
  String tradeRealizedGain(Object amount);

  /// No description provided for @tradeMarketPrice.
  ///
  /// In it, this message translates to:
  /// **'Prezzo di mercato: {price}'**
  String tradeMarketPrice(Object price);

  /// No description provided for @tradeBuyMerchant.
  ///
  /// In it, this message translates to:
  /// **'Acquisto {name}'**
  String tradeBuyMerchant(Object name);

  /// No description provided for @tradeSellMerchant.
  ///
  /// In it, this message translates to:
  /// **'Vendita {name}'**
  String tradeSellMerchant(Object name);

  /// No description provided for @tradeNote.
  ///
  /// In it, this message translates to:
  /// **'{quantity} quote × {price}'**
  String tradeNote(Object quantity, Object price);

  /// No description provided for @tradeTransferMerchant.
  ///
  /// In it, this message translates to:
  /// **'Giroconto per acquisto {name}'**
  String tradeTransferMerchant(Object name);

  /// No description provided for @txKindBuy.
  ///
  /// In it, this message translates to:
  /// **'Acquisto quote'**
  String get txKindBuy;

  /// No description provided for @txKindSell.
  ///
  /// In it, this message translates to:
  /// **'Vendita quote'**
  String get txKindSell;

  /// No description provided for @accountBalanceNow.
  ///
  /// In it, this message translates to:
  /// **'Saldo attuale'**
  String get accountBalanceNow;

  /// No description provided for @accountRecent.
  ///
  /// In it, this message translates to:
  /// **'Ultimi movimenti del conto'**
  String get accountRecent;

  /// No description provided for @accountNoActivity.
  ///
  /// In it, this message translates to:
  /// **'Nessun movimento su questo conto'**
  String get accountNoActivity;

  /// No description provided for @accountNotFound.
  ///
  /// In it, this message translates to:
  /// **'Conto non disponibile'**
  String get accountNotFound;

  /// No description provided for @accountsOverviewTitle.
  ///
  /// In it, this message translates to:
  /// **'I vostri conti'**
  String get accountsOverviewTitle;

  /// No description provided for @accountsOverviewMine.
  ///
  /// In it, this message translates to:
  /// **'I miei conti'**
  String get accountsOverviewMine;

  /// No description provided for @privacyOnlyYou.
  ///
  /// In it, this message translates to:
  /// **'Visibile solo a te'**
  String get privacyOnlyYou;

  /// No description provided for @privacyPartnerSeesTotal.
  ///
  /// In it, this message translates to:
  /// **'{name} vede solo il saldo'**
  String privacyPartnerSeesTotal(Object name);

  /// No description provided for @privacyPartnerSeesAll.
  ///
  /// In it, this message translates to:
  /// **'Visibile anche a {name}'**
  String privacyPartnerSeesAll(Object name);

  /// No description provided for @privacyJoint.
  ///
  /// In it, this message translates to:
  /// **'Conto di coppia'**
  String get privacyJoint;

  /// No description provided for @privacyYouSeeTotal.
  ///
  /// In it, this message translates to:
  /// **'Vedi solo il saldo'**
  String get privacyYouSeeTotal;

  /// No description provided for @privacySharedWithYou.
  ///
  /// In it, this message translates to:
  /// **'Condiviso con te'**
  String get privacySharedWithYou;

  /// No description provided for @salaryDayTitle.
  ///
  /// In it, this message translates to:
  /// **'Giorno di stipendio!'**
  String get salaryDayTitle;

  /// No description provided for @salaryDayTitleOf.
  ///
  /// In it, this message translates to:
  /// **'Giorno di stipendio di {name}!'**
  String salaryDayTitleOf(Object name);

  /// No description provided for @salaryConfirmPrompt.
  ///
  /// In it, this message translates to:
  /// **'Conferma l\'importo netto accreditato su {account}.'**
  String salaryConfirmPrompt(Object account);

  /// No description provided for @salaryExpected.
  ///
  /// In it, this message translates to:
  /// **'Netto atteso'**
  String get salaryExpected;

  /// No description provided for @salaryConfirmAmount.
  ///
  /// In it, this message translates to:
  /// **'Conferma {amount}'**
  String salaryConfirmAmount(Object amount);

  /// No description provided for @salaryLater.
  ///
  /// In it, this message translates to:
  /// **'Più tardi'**
  String get salaryLater;

  /// No description provided for @salaryAnticipated.
  ///
  /// In it, this message translates to:
  /// **'Accredito anticipato a {day}: il giorno di paga cade nel weekend o in un festivo.'**
  String salaryAnticipated(Object day);

  /// No description provided for @salaryWaiting.
  ///
  /// In it, this message translates to:
  /// **'{days, plural, =1{Da confermare da 1 giorno} other{Da confermare da {days} giorni}}'**
  String salaryWaiting(num days);

  /// No description provided for @salarySheetTitle.
  ///
  /// In it, this message translates to:
  /// **'Stipendio di {month}'**
  String salarySheetTitle(Object month);

  /// No description provided for @salaryAmountLabel.
  ///
  /// In it, this message translates to:
  /// **'Netto accreditato'**
  String get salaryAmountLabel;

  /// No description provided for @salaryAccountLabel.
  ///
  /// In it, this message translates to:
  /// **'Accreditato su'**
  String get salaryAccountLabel;

  /// No description provided for @salaryCreditDate.
  ///
  /// In it, this message translates to:
  /// **'Accredito del {day}'**
  String salaryCreditDate(Object day);

  /// No description provided for @salaryExtrasIncluded.
  ///
  /// In it, this message translates to:
  /// **'Comprende {extras}'**
  String salaryExtrasIncluded(Object extras);

  /// No description provided for @salaryDelta.
  ///
  /// In it, this message translates to:
  /// **'{delta} rispetto all\'atteso'**
  String salaryDelta(Object delta);

  /// No description provided for @salaryDeltaHint.
  ///
  /// In it, this message translates to:
  /// **'Straordinari, bonus, rimborsi o trattenute? Modifica pure l\'importo.'**
  String get salaryDeltaHint;

  /// No description provided for @salaryNotReceived.
  ///
  /// In it, this message translates to:
  /// **'Non è arrivato'**
  String get salaryNotReceived;

  /// No description provided for @salaryNotReceivedConfirm.
  ///
  /// In it, this message translates to:
  /// **'Segnare lo stipendio come non arrivato?'**
  String get salaryNotReceivedConfirm;

  /// No description provided for @salaryNotReceivedMessage.
  ///
  /// In it, this message translates to:
  /// **'Questo mese lo stipendio conterà zero e l\'eventuale accredito registrato in automatico viene eliminato.'**
  String get salaryNotReceivedMessage;

  /// No description provided for @salaryConfirmed.
  ///
  /// In it, this message translates to:
  /// **'Stipendio confermato: Budget libero e Capacità PAC aggiornati'**
  String get salaryConfirmed;

  /// No description provided for @salaryMarkedMissing.
  ///
  /// In it, this message translates to:
  /// **'Stipendio segnato come non arrivato'**
  String get salaryMarkedMissing;

  /// No description provided for @salaryConfirmedBadge.
  ///
  /// In it, this message translates to:
  /// **'Confermato'**
  String get salaryConfirmedBadge;

  /// No description provided for @salaryMissingBadge.
  ///
  /// In it, this message translates to:
  /// **'Non arrivato'**
  String get salaryMissingBadge;

  /// No description provided for @salaryPendingBadge.
  ///
  /// In it, this message translates to:
  /// **'Da confermare'**
  String get salaryPendingBadge;

  /// No description provided for @salaryBudgetDetail.
  ///
  /// In it, this message translates to:
  /// **'Confermato · accreditato il {day}'**
  String salaryBudgetDetail(Object day);

  /// No description provided for @salaryBudgetMissing.
  ///
  /// In it, this message translates to:
  /// **'Non arrivato questo mese'**
  String get salaryBudgetMissing;

  /// No description provided for @salaryMerchantWithExtras.
  ///
  /// In it, this message translates to:
  /// **'{label} + {extras}'**
  String salaryMerchantWithExtras(Object label, Object extras);

  /// No description provided for @salaryErrorAccount.
  ///
  /// In it, this message translates to:
  /// **'Scegli il conto di accredito'**
  String get salaryErrorAccount;

  /// No description provided for @salaryMonthStatus.
  ///
  /// In it, this message translates to:
  /// **'{month}: {status}'**
  String salaryMonthStatus(Object month, Object status);

  /// No description provided for @notifSalaryBody.
  ///
  /// In it, this message translates to:
  /// **'Conferma l\'importo netto accreditato (atteso {amount}).'**
  String notifSalaryBody(Object amount);

  /// No description provided for @notifSalaryReminderTitle.
  ///
  /// In it, this message translates to:
  /// **'Stipendio da confermare'**
  String get notifSalaryReminderTitle;

  /// No description provided for @notifSalaryReminderBody.
  ///
  /// In it, this message translates to:
  /// **'{label} di {month}: tocca per confermare l\'importo reale.'**
  String notifSalaryReminderBody(Object label, Object month);

  /// No description provided for @homeSectionActions.
  ///
  /// In it, this message translates to:
  /// **'Da fare'**
  String get homeSectionActions;

  /// No description provided for @homeSectionAccounts.
  ///
  /// In it, this message translates to:
  /// **'Conti e coppia'**
  String get homeSectionAccounts;

  /// No description provided for @homeShortcuts.
  ///
  /// In it, this message translates to:
  /// **'Scorciatoie'**
  String get homeShortcuts;

  /// No description provided for @homeRefreshed.
  ///
  /// In it, this message translates to:
  /// **'Dati aggiornati'**
  String get homeRefreshed;

  /// No description provided for @homeQuotesFailed.
  ///
  /// In it, this message translates to:
  /// **'Dati aggiornati, quotazioni non disponibili'**
  String get homeQuotesFailed;

  /// No description provided for @monthCloseTitle.
  ///
  /// In it, this message translates to:
  /// **'Chiusura di {month}'**
  String monthCloseTitle(Object month);

  /// No description provided for @monthCloseInProgress.
  ///
  /// In it, this message translates to:
  /// **'{days, plural, =0{Ultimo giorno del mese} =1{Manca 1 giorno} other{Mancano {days} giorni}}'**
  String monthCloseInProgress(num days);

  /// No description provided for @monthCloseIncome.
  ///
  /// In it, this message translates to:
  /// **'Entrate reali'**
  String get monthCloseIncome;

  /// No description provided for @monthCloseExpenses.
  ///
  /// In it, this message translates to:
  /// **'Spese'**
  String get monthCloseExpenses;

  /// No description provided for @monthCloseSaved.
  ///
  /// In it, this message translates to:
  /// **'Risparmiato'**
  String get monthCloseSaved;

  /// No description provided for @monthCloseSavingsRate.
  ///
  /// In it, this message translates to:
  /// **'Tasso di risparmio {rate}'**
  String monthCloseSavingsRate(Object rate);

  /// No description provided for @monthCloseOverspent.
  ///
  /// In it, this message translates to:
  /// **'Spese oltre le entrate di {amount}'**
  String monthCloseOverspent(Object amount);

  /// No description provided for @monthCloseTopCategories.
  ///
  /// In it, this message translates to:
  /// **'Dove sono andati i soldi'**
  String get monthCloseTopCategories;

  /// No description provided for @monthCloseNoData.
  ///
  /// In it, this message translates to:
  /// **'Ancora nessun movimento questo mese'**
  String get monthCloseNoData;

  /// No description provided for @txFilterPerson.
  ///
  /// In it, this message translates to:
  /// **'Persona'**
  String get txFilterPerson;

  /// No description provided for @txFilterType.
  ///
  /// In it, this message translates to:
  /// **'Tipo'**
  String get txFilterType;

  /// No description provided for @txTypePersonal.
  ///
  /// In it, this message translates to:
  /// **'Personale'**
  String get txTypePersonal;

  /// No description provided for @txTypeCouple.
  ///
  /// In it, this message translates to:
  /// **'Di coppia'**
  String get txTypeCouple;

  /// No description provided for @txTypeTransfer.
  ///
  /// In it, this message translates to:
  /// **'Giroconti'**
  String get txTypeTransfer;

  /// No description provided for @txTypeIncome.
  ///
  /// In it, this message translates to:
  /// **'Entrate'**
  String get txTypeIncome;

  /// No description provided for @txTypeInvest.
  ///
  /// In it, this message translates to:
  /// **'Titoli'**
  String get txTypeInvest;

  /// No description provided for @txFiltersActive.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 filtro attivo} other{{count} filtri attivi}}'**
  String txFiltersActive(num count);

  /// No description provided for @txResults.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Nessun risultato} =1{1 movimento} other{{count} movimenti}}'**
  String txResults(num count);

  /// No description provided for @txEditFromDetail.
  ///
  /// In it, this message translates to:
  /// **'Questo movimento si gestisce dalla sua scheda'**
  String get txEditFromDetail;

  /// No description provided for @txPersonalTitle.
  ///
  /// In it, this message translates to:
  /// **'Spesa personale'**
  String get txPersonalTitle;

  /// No description provided for @txPersonalDesc.
  ///
  /// In it, this message translates to:
  /// **'Solo tua: non entra nel \"Chi deve cosa\"'**
  String get txPersonalDesc;

  /// No description provided for @txCoupleTitle.
  ///
  /// In it, this message translates to:
  /// **'Spesa di coppia'**
  String get txCoupleTitle;

  /// No description provided for @txCoupleDesc.
  ///
  /// In it, this message translates to:
  /// **'Divisa con {name}: entra nel \"Chi deve cosa\"'**
  String txCoupleDesc(Object name);

  /// No description provided for @txTransferHint.
  ///
  /// In it, this message translates to:
  /// **'Sposta denaro tra due conti: non conta né come entrata né come spesa.'**
  String get txTransferHint;

  /// No description provided for @scheduledDeleted.
  ///
  /// In it, this message translates to:
  /// **'Spesa programmata eliminata'**
  String get scheduledDeleted;

  /// No description provided for @tradeRealizedLabel.
  ///
  /// In it, this message translates to:
  /// **'Plusvalenza realizzata'**
  String get tradeRealizedLabel;

  /// No description provided for @accountTransferFrom.
  ///
  /// In it, this message translates to:
  /// **'Giroconto'**
  String get accountTransferFrom;

  /// No description provided for @accountSplitCash.
  ///
  /// In it, this message translates to:
  /// **'Liquidità {cash} · Titoli {holdings}'**
  String accountSplitCash(Object cash, Object holdings);

  /// No description provided for @accountSeeActivity.
  ///
  /// In it, this message translates to:
  /// **'Tutti i movimenti del conto'**
  String get accountSeeActivity;

  /// No description provided for @monthCloseExpected.
  ///
  /// In it, this message translates to:
  /// **'+{amount} attesi'**
  String monthCloseExpected(Object amount);

  /// No description provided for @monthCloseAwaiting.
  ///
  /// In it, this message translates to:
  /// **'Entrate previste ancora in arrivo: {amount}'**
  String monthCloseAwaiting(Object amount);

  /// No description provided for @errorAccountNotFound.
  ///
  /// In it, this message translates to:
  /// **'Conto non trovato'**
  String get errorAccountNotFound;

  /// No description provided for @marketErrorNoPrice.
  ///
  /// In it, this message translates to:
  /// **'Nessun prezzo per {symbol}'**
  String marketErrorNoPrice(Object symbol);

  /// No description provided for @marketErrorInvalidResponse.
  ///
  /// In it, this message translates to:
  /// **'Risposta di mercato non valida'**
  String get marketErrorInvalidResponse;

  /// No description provided for @marketErrorUnreachable.
  ///
  /// In it, this message translates to:
  /// **'Fonte dati non raggiungibile'**
  String get marketErrorUnreachable;

  /// No description provided for @marketErrorRateLimit.
  ///
  /// In it, this message translates to:
  /// **'Troppe richieste, riprova tra qualche minuto'**
  String get marketErrorRateLimit;

  /// No description provided for @marketErrorTimeout.
  ///
  /// In it, this message translates to:
  /// **'Richiesta scaduta'**
  String get marketErrorTimeout;

  /// No description provided for @marketErrorOffline.
  ///
  /// In it, this message translates to:
  /// **'Rete non disponibile'**
  String get marketErrorOffline;

  /// No description provided for @reminderBudgetExceededTitle.
  ///
  /// In it, this message translates to:
  /// **'Soglia {category} superata'**
  String reminderBudgetExceededTitle(Object category);

  /// No description provided for @reminderBudgetNearTitle.
  ///
  /// In it, this message translates to:
  /// **'Soglia {category} vicina'**
  String reminderBudgetNearTitle(Object category);

  /// No description provided for @reminderBudgetMessage.
  ///
  /// In it, this message translates to:
  /// **'Spesi {spent} su {limit} questo mese'**
  String reminderBudgetMessage(Object spent, Object limit);

  /// No description provided for @budgetsSectionTitle.
  ///
  /// In it, this message translates to:
  /// **'Soglie mensili'**
  String get budgetsSectionTitle;

  /// No description provided for @budgetsAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi soglia'**
  String get budgetsAdd;

  /// No description provided for @budgetsEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica soglia'**
  String get budgetsEdit;

  /// No description provided for @budgetsEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessuna soglia impostata'**
  String get budgetsEmptyTitle;

  /// No description provided for @budgetsEmptyMessage.
  ///
  /// In it, this message translates to:
  /// **'Imposta un tetto mensile per le spese che vuoi tenere d\'occhio, come Alimentari o Ristoranti.'**
  String get budgetsEmptyMessage;

  /// No description provided for @budgetsMonthlyLimit.
  ///
  /// In it, this message translates to:
  /// **'Soglia mensile'**
  String get budgetsMonthlyLimit;

  /// No description provided for @budgetsScopeCouple.
  ///
  /// In it, this message translates to:
  /// **'Soglia di coppia'**
  String get budgetsScopeCouple;

  /// No description provided for @budgetsScopePersonal.
  ///
  /// In it, this message translates to:
  /// **'Soglia personale'**
  String get budgetsScopePersonal;

  /// No description provided for @budgetsPrivateTitle.
  ///
  /// In it, this message translates to:
  /// **'Visibile solo a te'**
  String get budgetsPrivateTitle;

  /// No description provided for @budgetsPrivateSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Il partner non vedrà questa soglia personale'**
  String get budgetsPrivateSubtitle;

  /// No description provided for @budgetsRemaining.
  ///
  /// In it, this message translates to:
  /// **'Restano {amount}'**
  String budgetsRemaining(Object amount);

  /// No description provided for @budgetsOver.
  ///
  /// In it, this message translates to:
  /// **'Oltre di {amount}'**
  String budgetsOver(Object amount);

  /// No description provided for @budgetsOfLimit.
  ///
  /// In it, this message translates to:
  /// **'{spent} su {limit}'**
  String budgetsOfLimit(Object spent, Object limit);

  /// No description provided for @budgetsSaved.
  ///
  /// In it, this message translates to:
  /// **'Soglia salvata'**
  String get budgetsSaved;

  /// No description provided for @budgetsDeleted.
  ///
  /// In it, this message translates to:
  /// **'Soglia rimossa'**
  String get budgetsDeleted;

  /// No description provided for @budgetsAllUsed.
  ///
  /// In it, this message translates to:
  /// **'Hai già impostato una soglia per tutte le categorie.'**
  String get budgetsAllUsed;

  /// No description provided for @budgetsSummaryOver.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 soglia superata} other{{count} soglie superate}}'**
  String budgetsSummaryOver(num count);

  /// No description provided for @budgetsSummaryOnTrack.
  ///
  /// In it, this message translates to:
  /// **'Tutte le soglie in linea'**
  String get budgetsSummaryOnTrack;

  /// No description provided for @insightsSectionTitle.
  ///
  /// In it, this message translates to:
  /// **'In evidenza'**
  String get insightsSectionTitle;

  /// No description provided for @insightVsPrevMonth.
  ///
  /// In it, this message translates to:
  /// **'{delta} vs mese prec.'**
  String insightVsPrevMonth(Object delta);

  /// No description provided for @insightCategorySpikeTitle.
  ///
  /// In it, this message translates to:
  /// **'{category} sopra la media'**
  String insightCategorySpikeTitle(Object category);

  /// No description provided for @insightCategorySpikeBody.
  ///
  /// In it, this message translates to:
  /// **'+{delta} rispetto alla media 3 mesi ({avg})'**
  String insightCategorySpikeBody(Object delta, Object avg);

  /// No description provided for @insightCategorySavedTitle.
  ///
  /// In it, this message translates to:
  /// **'Risparmio su {category}'**
  String insightCategorySavedTitle(Object category);

  /// No description provided for @insightCategorySavedBody.
  ///
  /// In it, this message translates to:
  /// **'−{delta} rispetto alla media 3 mesi ({avg})'**
  String insightCategorySavedBody(Object delta, Object avg);

  /// No description provided for @insightSavingsUpTitle.
  ///
  /// In it, this message translates to:
  /// **'Tasso di risparmio in crescita'**
  String get insightSavingsUpTitle;

  /// No description provided for @insightSavingsUpBody.
  ///
  /// In it, this message translates to:
  /// **'+{points} punti percentuali rispetto al mese scorso'**
  String insightSavingsUpBody(Object points);

  /// No description provided for @insightSavingsDownTitle.
  ///
  /// In it, this message translates to:
  /// **'Risparmio in calo'**
  String get insightSavingsDownTitle;

  /// No description provided for @insightSavingsDownBody.
  ///
  /// In it, this message translates to:
  /// **'−{points} punti percentuali rispetto al mese scorso'**
  String insightSavingsDownBody(Object points);

  /// No description provided for @analyticsTapCategoryHint.
  ///
  /// In it, this message translates to:
  /// **'Tocca una categoria per vedere i movimenti'**
  String get analyticsTapCategoryHint;

  /// No description provided for @analyticsTotalSpent.
  ///
  /// In it, this message translates to:
  /// **'Totale spese'**
  String get analyticsTotalSpent;

  /// No description provided for @jointFundingTitle.
  ///
  /// In it, this message translates to:
  /// **'Ricarica conto cointestato'**
  String get jointFundingTitle;

  /// No description provided for @jointFundingSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Spese fisse mensili su {account}'**
  String jointFundingSubtitle(Object account);

  /// No description provided for @jointFundingMonthlyNeed.
  ///
  /// In it, this message translates to:
  /// **'Fabbisogno mensile'**
  String get jointFundingMonthlyNeed;

  /// No description provided for @jointFundingOfTarget.
  ///
  /// In it, this message translates to:
  /// **'{paid} / {target}'**
  String jointFundingOfTarget(Object paid, Object target);

  /// No description provided for @jointFundingDone.
  ///
  /// In it, this message translates to:
  /// **'Quota coperta'**
  String get jointFundingDone;

  /// No description provided for @jointFundingRemaining.
  ///
  /// In it, this message translates to:
  /// **'Mancano {amount}'**
  String jointFundingRemaining(Object amount);

  /// No description provided for @jointFundingTransferCta.
  ///
  /// In it, this message translates to:
  /// **'Versa {amount}'**
  String jointFundingTransferCta(Object amount);

  /// No description provided for @jointFundingAllCovered.
  ///
  /// In it, this message translates to:
  /// **'Conto cointestato coperto per questo mese'**
  String get jointFundingAllCovered;

  /// No description provided for @portfolioAllocationTitle.
  ///
  /// In it, this message translates to:
  /// **'Allocazione portafoglio'**
  String get portfolioAllocationTitle;

  /// No description provided for @portfolioCashSlice.
  ///
  /// In it, this message translates to:
  /// **'Liquidità'**
  String get portfolioCashSlice;

  /// No description provided for @portfolioCurrencyExposure.
  ///
  /// In it, this message translates to:
  /// **'Esposizione valutaria'**
  String get portfolioCurrencyExposure;

  /// No description provided for @portfolioMetricToday.
  ///
  /// In it, this message translates to:
  /// **'Oggi'**
  String get portfolioMetricToday;

  /// No description provided for @portfolioMetricTotal.
  ///
  /// In it, this message translates to:
  /// **'Totale'**
  String get portfolioMetricTotal;

  /// No description provided for @portfolioWeight.
  ///
  /// In it, this message translates to:
  /// **'{percent} del portafoglio'**
  String portfolioWeight(Object percent);

  /// No description provided for @monthCloseRecapTitle.
  ///
  /// In it, this message translates to:
  /// **'Riepilogo di {month}'**
  String monthCloseRecapTitle(Object month);

  /// No description provided for @monthCloseChecklistTitle.
  ///
  /// In it, this message translates to:
  /// **'Controlli di fine mese'**
  String get monthCloseChecklistTitle;

  /// No description provided for @monthCloseCheckSalariesOk.
  ///
  /// In it, this message translates to:
  /// **'Stipendi del mese confermati'**
  String get monthCloseCheckSalariesOk;

  /// No description provided for @monthCloseCheckSalariesPending.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 stipendio da confermare} other{{count} stipendi da confermare}}'**
  String monthCloseCheckSalariesPending(num count);

  /// No description provided for @monthCloseCheckLedgerEven.
  ///
  /// In it, this message translates to:
  /// **'Conti tra partner in pari'**
  String get monthCloseCheckLedgerEven;

  /// No description provided for @monthCloseCheckLedgerOpen.
  ///
  /// In it, this message translates to:
  /// **'Pareggio aperto di {amount}'**
  String monthCloseCheckLedgerOpen(Object amount);

  /// No description provided for @monthCloseOpenAnalytics.
  ///
  /// In it, this message translates to:
  /// **'Apri analisi completa'**
  String get monthCloseOpenAnalytics;

  /// No description provided for @monthCloseExportPdf.
  ///
  /// In it, this message translates to:
  /// **'Condividi report PDF'**
  String get monthCloseExportPdf;

  /// No description provided for @recurringSummaryTitle.
  ///
  /// In it, this message translates to:
  /// **'Impegni mensili attivi'**
  String get recurringSummaryTitle;

  /// No description provided for @recurringAnnualTotal.
  ///
  /// In it, this message translates to:
  /// **'{amount} / anno'**
  String recurringAnnualTotal(Object amount);

  /// No description provided for @recurringFixedBills.
  ///
  /// In it, this message translates to:
  /// **'Spese fisse'**
  String get recurringFixedBills;

  /// No description provided for @recurringSubscriptions.
  ///
  /// In it, this message translates to:
  /// **'Abbonamenti'**
  String get recurringSubscriptions;

  /// No description provided for @recurringAutoPac.
  ///
  /// In it, this message translates to:
  /// **'Risparmio e PAC'**
  String get recurringAutoPac;

  /// No description provided for @recurringIncomeShare.
  ///
  /// In it, this message translates to:
  /// **'{percent} delle entrate mensili'**
  String recurringIncomeShare(Object percent);

  /// No description provided for @txYourShare.
  ///
  /// In it, this message translates to:
  /// **'Tua quota {amount}'**
  String txYourShare(Object amount);

  /// No description provided for @txPartnerShare.
  ///
  /// In it, this message translates to:
  /// **'Quota {name} {amount}'**
  String txPartnerShare(Object name, Object amount);

  /// No description provided for @txDuplicate.
  ///
  /// In it, this message translates to:
  /// **'Duplica'**
  String get txDuplicate;

  /// No description provided for @txSwapAccounts.
  ///
  /// In it, this message translates to:
  /// **'Inverti conti'**
  String get txSwapAccounts;

  /// No description provided for @txResetFilters.
  ///
  /// In it, this message translates to:
  /// **'Azzera filtri'**
  String get txResetFilters;

  /// No description provided for @txPickAnyMonth.
  ///
  /// In it, this message translates to:
  /// **'Scegli un mese…'**
  String get txPickAnyMonth;

  /// No description provided for @whatIfApplyToGoal.
  ///
  /// In it, this message translates to:
  /// **'Applica all\'obiettivo'**
  String get whatIfApplyToGoal;

  /// No description provided for @whatIfApplied.
  ///
  /// In it, this message translates to:
  /// **'Quota mensile aggiornata a {amount}'**
  String whatIfApplied(Object amount);

  /// No description provided for @goalWithdrawAll.
  ///
  /// In it, this message translates to:
  /// **'Preleva tutto'**
  String get goalWithdrawAll;

  /// No description provided for @goalRemaining.
  ///
  /// In it, this message translates to:
  /// **'Restante'**
  String get goalRemaining;

  /// No description provided for @shoppingItemRemoved.
  ///
  /// In it, this message translates to:
  /// **'Voce rimossa'**
  String get shoppingItemRemoved;

  /// No description provided for @shoppingCleared.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 voce completata rimossa} other{{count} voci completate rimosse}}'**
  String shoppingCleared(num count);

  /// No description provided for @themePreviewMerchant.
  ///
  /// In it, this message translates to:
  /// **'Supermercato'**
  String get themePreviewMerchant;

  /// No description provided for @settingsTooltip.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get settingsTooltip;

  /// No description provided for @calendarPrevMonth.
  ///
  /// In it, this message translates to:
  /// **'Mese precedente'**
  String get calendarPrevMonth;

  /// No description provided for @calendarNextMonth.
  ///
  /// In it, this message translates to:
  /// **'Mese successivo'**
  String get calendarNextMonth;

  /// No description provided for @calendarPrudentialSeries.
  ///
  /// In it, this message translates to:
  /// **'Prudenziale'**
  String get calendarPrudentialSeries;

  /// No description provided for @calendarOptimisticSeries.
  ///
  /// In it, this message translates to:
  /// **'Ottimistico'**
  String get calendarOptimisticSeries;

  /// No description provided for @holdingMoreActions.
  ///
  /// In it, this message translates to:
  /// **'Azioni strumento'**
  String get holdingMoreActions;

  /// No description provided for @cloudShowPassword.
  ///
  /// In it, this message translates to:
  /// **'Mostra password'**
  String get cloudShowPassword;

  /// No description provided for @cloudHidePassword.
  ///
  /// In it, this message translates to:
  /// **'Nascondi password'**
  String get cloudHidePassword;

  /// No description provided for @securityNotifDenied.
  ///
  /// In it, this message translates to:
  /// **'Consenti le notifiche nelle impostazioni del dispositivo'**
  String get securityNotifDenied;

  /// No description provided for @importTitle.
  ///
  /// In it, this message translates to:
  /// **'Importa estratto conto'**
  String get importTitle;

  /// No description provided for @importSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Carica un file CSV o Excel (.xlsx) dal tuo home banking'**
  String get importSubtitle;

  /// No description provided for @importStepAccount.
  ///
  /// In it, this message translates to:
  /// **'Conto di destinazione'**
  String get importStepAccount;

  /// No description provided for @importSelectFile.
  ///
  /// In it, this message translates to:
  /// **'Scegli file CSV o Excel'**
  String get importSelectFile;

  /// No description provided for @importSelectFileHint.
  ///
  /// In it, this message translates to:
  /// **'Separatori, date e importi italiani o internazionali riconosciuti in automatico'**
  String get importSelectFileHint;

  /// No description provided for @importPasteCsv.
  ///
  /// In it, this message translates to:
  /// **'Incolla testo CSV'**
  String get importPasteCsv;

  /// No description provided for @importPasteCsvHint.
  ///
  /// In it, this message translates to:
  /// **'Utile se hai copiato i movimenti dalla banca'**
  String get importPasteCsvHint;

  /// No description provided for @importUseSample.
  ///
  /// In it, this message translates to:
  /// **'Prova con estratto di esempio'**
  String get importUseSample;

  /// No description provided for @importAnalyze.
  ///
  /// In it, this message translates to:
  /// **'Analizza movimenti'**
  String get importAnalyze;

  /// No description provided for @importParseError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile leggere il file: {error}'**
  String importParseError(Object error);

  /// No description provided for @importEmptyResult.
  ///
  /// In it, this message translates to:
  /// **'Nessun movimento valido trovato nel file. Verifica le colonne o il formato.'**
  String get importEmptyResult;

  /// No description provided for @importSummary.
  ///
  /// In it, this message translates to:
  /// **'{selected} selezionati · {duplicates} duplicati saltati'**
  String importSummary(num selected, num duplicates);

  /// No description provided for @importFilterAll.
  ///
  /// In it, this message translates to:
  /// **'Tutti ({count})'**
  String importFilterAll(num count);

  /// No description provided for @importFilterSelected.
  ///
  /// In it, this message translates to:
  /// **'Selezionati ({count})'**
  String importFilterSelected(num count);

  /// No description provided for @importFilterDuplicates.
  ///
  /// In it, this message translates to:
  /// **'Duplicati ({count})'**
  String importFilterDuplicates(num count);

  /// No description provided for @importDuplicatesBadge.
  ///
  /// In it, this message translates to:
  /// **'Già presente'**
  String get importDuplicatesBadge;

  /// No description provided for @importPossibleDuplicateBadge.
  ///
  /// In it, this message translates to:
  /// **'Possibile duplicato'**
  String get importPossibleDuplicateBadge;

  /// No description provided for @importInFileDuplicateBadge.
  ///
  /// In it, this message translates to:
  /// **'Duplicato nel file'**
  String get importInFileDuplicateBadge;

  /// No description provided for @importDuplicateMatchHint.
  ///
  /// In it, this message translates to:
  /// **'Simile a «{title}» del {date}'**
  String importDuplicateMatchHint(Object title, Object date);

  /// No description provided for @importShareExpensesToggle.
  ///
  /// In it, this message translates to:
  /// **'Segna le uscite come spese di coppia'**
  String get importShareExpensesToggle;

  /// No description provided for @importShareExpensesHint.
  ///
  /// In it, this message translates to:
  /// **'Entrano nel conteggio «Chi deve cosa» con la regola di ripartizione attiva'**
  String get importShareExpensesHint;

  /// No description provided for @importColumnsToggle.
  ///
  /// In it, this message translates to:
  /// **'Regola colonne ({format})'**
  String importColumnsToggle(Object format);

  /// No description provided for @importColDate.
  ///
  /// In it, this message translates to:
  /// **'Colonna data'**
  String get importColDate;

  /// No description provided for @importColDescription.
  ///
  /// In it, this message translates to:
  /// **'Colonna descrizione'**
  String get importColDescription;

  /// No description provided for @importColAmount.
  ///
  /// In it, this message translates to:
  /// **'Colonna importo'**
  String get importColAmount;

  /// No description provided for @importCta.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Importa 1 movimento} other{Importa {count} movimenti}}'**
  String importCta(num count);

  /// No description provided for @importSuccess.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 movimento importato} other{{count} movimenti importati}}'**
  String importSuccess(num count);

  /// No description provided for @importQuickAction.
  ///
  /// In it, this message translates to:
  /// **'Importa estratto'**
  String get importQuickAction;

  /// No description provided for @importSelectAll.
  ///
  /// In it, this message translates to:
  /// **'Seleziona nuovi'**
  String get importSelectAll;

  /// No description provided for @importDeselectAll.
  ///
  /// In it, this message translates to:
  /// **'Deseleziona tutti'**
  String get importDeselectAll;

  /// No description provided for @importEditRowTitle.
  ///
  /// In it, this message translates to:
  /// **'Modifica riga importata'**
  String get importEditRowTitle;

  /// No description provided for @importKindExpense.
  ///
  /// In it, this message translates to:
  /// **'Uscita'**
  String get importKindExpense;

  /// No description provided for @importKindIncome.
  ///
  /// In it, this message translates to:
  /// **'Entrata'**
  String get importKindIncome;

  /// No description provided for @importAccountAction.
  ///
  /// In it, this message translates to:
  /// **'Importa CSV/Excel'**
  String get importAccountAction;

  /// No description provided for @importDataCardTitle.
  ///
  /// In it, this message translates to:
  /// **'Importa estratto conto'**
  String get importDataCardTitle;

  /// No description provided for @importDataCardHint.
  ///
  /// In it, this message translates to:
  /// **'CSV o Excel (.xlsx) bancari con rilevamento duplicati e categorie'**
  String get importDataCardHint;

  /// No description provided for @importChangeFile.
  ///
  /// In it, this message translates to:
  /// **'Cambia file'**
  String get importChangeFile;

  /// No description provided for @widgetSafeToday.
  ///
  /// In it, this message translates to:
  /// **'Puoi spendere oggi'**
  String get widgetSafeToday;

  /// No description provided for @widgetLeftMonth.
  ///
  /// In it, this message translates to:
  /// **'Nel mese'**
  String get widgetLeftMonth;

  /// No description provided for @widgetCoupleEven.
  ///
  /// In it, this message translates to:
  /// **'Coppia in pari'**
  String get widgetCoupleEven;

  /// No description provided for @widgetCoupleOwes.
  ///
  /// In it, this message translates to:
  /// **'{from} deve a {to}'**
  String widgetCoupleOwes(Object from, Object to);

  /// No description provided for @widgetQuickExpense.
  ///
  /// In it, this message translates to:
  /// **'Spesa'**
  String get widgetQuickExpense;

  /// No description provided for @widgetHideAmountsTitle.
  ///
  /// In it, this message translates to:
  /// **'Nascondi importi nei widget'**
  String get widgetHideAmountsTitle;

  /// No description provided for @widgetHideAmountsHint.
  ///
  /// In it, this message translates to:
  /// **'Mostra importi mascherati nei widget della schermata Home anche senza Privacy Occhio'**
  String get widgetHideAmountsHint;

  /// No description provided for @pdfMonthlyTitle.
  ///
  /// In it, this message translates to:
  /// **'Report mensile di coppia'**
  String get pdfMonthlyTitle;

  /// No description provided for @pdfMonthlySubtitle.
  ///
  /// In it, this message translates to:
  /// **'Entrate, categorie, budget, pareggio e patrimonio di {month}'**
  String pdfMonthlySubtitle(Object month);

  /// No description provided for @pdfMonthlyShare.
  ///
  /// In it, this message translates to:
  /// **'Condividi PDF'**
  String get pdfMonthlyShare;

  /// No description provided for @pdfMonthlyPreview.
  ///
  /// In it, this message translates to:
  /// **'Anteprima'**
  String get pdfMonthlyPreview;

  /// No description provided for @pdfSectionBudgets.
  ///
  /// In it, this message translates to:
  /// **'Stato delle soglie mensili'**
  String get pdfSectionBudgets;

  /// No description provided for @pdfSectionLedger.
  ///
  /// In it, this message translates to:
  /// **'Pareggio tra partner (Chi deve cosa)'**
  String get pdfSectionLedger;

  /// No description provided for @pdfSectionNetWorth.
  ///
  /// In it, this message translates to:
  /// **'Fotografia del patrimonio netto'**
  String get pdfSectionNetWorth;

  /// No description provided for @pdfSectionPortfolio.
  ///
  /// In it, this message translates to:
  /// **'Riepilogo Conto Titoli'**
  String get pdfSectionPortfolio;

  /// No description provided for @pdfBudgetStatusOk.
  ///
  /// In it, this message translates to:
  /// **'In linea'**
  String get pdfBudgetStatusOk;

  /// No description provided for @pdfBudgetStatusWarn.
  ///
  /// In it, this message translates to:
  /// **'Attenzione'**
  String get pdfBudgetStatusWarn;

  /// No description provided for @pdfBudgetStatusOver.
  ///
  /// In it, this message translates to:
  /// **'Superata'**
  String get pdfBudgetStatusOver;

  /// No description provided for @pdfLedgerPaidThisMonth.
  ///
  /// In it, this message translates to:
  /// **'Spese di coppia pagate nel periodo'**
  String get pdfLedgerPaidThisMonth;

  /// No description provided for @pdfLedgerBalance.
  ///
  /// In it, this message translates to:
  /// **'Saldo dare/avere'**
  String get pdfLedgerBalance;

  /// No description provided for @pdfJointFundingLine.
  ///
  /// In it, this message translates to:
  /// **'Conto cointestato {account}: versati {paid} su {target} stimati'**
  String pdfJointFundingLine(Object account, Object paid, Object target);

  /// No description provided for @pdfNetWorthLiquidity.
  ///
  /// In it, this message translates to:
  /// **'Liquidità'**
  String get pdfNetWorthLiquidity;

  /// No description provided for @pdfNetWorthGoals.
  ///
  /// In it, this message translates to:
  /// **'Salvadanai'**
  String get pdfNetWorthGoals;

  /// No description provided for @pdfNetWorthInvestments.
  ///
  /// In it, this message translates to:
  /// **'Investimenti'**
  String get pdfNetWorthInvestments;

  /// No description provided for @pdfNetWorthDebts.
  ///
  /// In it, this message translates to:
  /// **'Debiti'**
  String get pdfNetWorthDebts;

  /// No description provided for @pdfNetWorthTotal.
  ///
  /// In it, this message translates to:
  /// **'Patrimonio netto'**
  String get pdfNetWorthTotal;

  /// No description provided for @pdfPortfolioSummary.
  ///
  /// In it, this message translates to:
  /// **'Controvalore {value} · Costo {cost} · P/L {gain}'**
  String pdfPortfolioSummary(Object value, Object cost, Object gain);

  /// No description provided for @pdfColCategory.
  ///
  /// In it, this message translates to:
  /// **'Macroarea'**
  String get pdfColCategory;

  /// No description provided for @pdfColSpent.
  ///
  /// In it, this message translates to:
  /// **'Speso'**
  String get pdfColSpent;

  /// No description provided for @pdfColLimit.
  ///
  /// In it, this message translates to:
  /// **'Soglia'**
  String get pdfColLimit;

  /// No description provided for @pdfColStatus.
  ///
  /// In it, this message translates to:
  /// **'Stato'**
  String get pdfColStatus;

  /// No description provided for @pdfColDelta.
  ///
  /// In it, this message translates to:
  /// **'Residuo'**
  String get pdfColDelta;

  /// No description provided for @exportPeriodSelectedMonth.
  ///
  /// In it, this message translates to:
  /// **'Mese selezionato ({month})'**
  String exportPeriodSelectedMonth(Object month);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
