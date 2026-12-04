// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FinCouple';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get dateToday => 'Today';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String get dateTomorrow => 'Tomorrow';

  @override
  String dateInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
      one: 'In 1 day',
    );
    return '$_temp0';
  }

  @override
  String dateAtTime(Object day, Object time) {
    return '$day at $time';
  }

  @override
  String get countdownExpired => 'overdue';

  @override
  String get countdownToday => 'today';

  @override
  String get countdownTomorrow => 'tomorrow';

  @override
  String countdownDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'in 1 day',
    );
    return '$_temp0';
  }

  @override
  String countdownMonths(num months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'in $months months',
      one: 'in 1 month',
    );
    return '$_temp0';
  }

  @override
  String countdownYears(Object years) {
    return 'in $years years';
  }

  @override
  String get lockTitle => 'FinCouple is locked';

  @override
  String get lockFailed => 'Authentication failed, please try again.';

  @override
  String get lockPrompt => 'Unlock with your phone\'s biometrics or passcode.';

  @override
  String get lockVerifying => 'Verifying…';

  @override
  String get lockUnlock => 'Unlock';

  @override
  String get biometricFace => 'Face unlock';

  @override
  String get biometricFingerprint => 'Fingerprint';

  @override
  String get biometricGeneric => 'Biometrics';

  @override
  String get biometricDeviceCode => 'Device passcode';

  @override
  String get biometricUnlockReason => 'Unlock FinCouple to see your finances';

  @override
  String get securityTitle => 'Security & privacy';

  @override
  String securityConfirmEnable(Object method) {
    return 'Confirm to enable unlocking with $method';
  }

  @override
  String securityEnabledSnack(Object method) {
    return '$method unlock enabled';
  }

  @override
  String securityUnlockWith(Object method) {
    return 'Unlock with $method';
  }

  @override
  String get securityUnlockHint =>
      'Required at launch and when returning from the background';

  @override
  String get securityUnavailable => 'Not available on this device';

  @override
  String get securityAutoLock => 'Auto-lock';

  @override
  String get securityLockImmediately => 'Immediately';

  @override
  String securityLockAfterSeconds(Object seconds) {
    return 'After $seconds s';
  }

  @override
  String securityLockAfterMinutes(num minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'After $minutes minutes',
      one: 'After 1 minute',
    );
    return '$_temp0';
  }

  @override
  String get securityPrivacyEye => 'Privacy Eye';

  @override
  String get securityPrivacyEyeHint =>
      'Blurs every balance (also from the eye icon on Home)';

  @override
  String get securityNotificationsSection => 'Notifications & feedback';

  @override
  String get securityReminders => 'Smart reminders';

  @override
  String get securityRemindersHint =>
      'Pending expenses, warranties, debits, goals';

  @override
  String get securityHaptics => 'Haptic feedback';

  @override
  String get securityStorageNote =>
      'Data is stored in the phone\'s local database. In cloud mode, Firestore security rules stop your partner from reading private accounts and the transactions of \"Balance only\" accounts, even on the server. With the lock enabled, the app switcher preview is blurred.';

  @override
  String get privacyShow => 'Show amounts';

  @override
  String get privacyHide => 'Hide amounts';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonErrorTitle => 'Something went wrong';

  @override
  String get commonOurs => 'Ours';

  @override
  String get commonClose => 'Close';

  @override
  String get scopeMe => 'Me';

  @override
  String get scopeCouple => 'Couple';

  @override
  String dayOfMonthValue(Object day) {
    return 'day $day';
  }

  @override
  String get chartIncome => 'Income';

  @override
  String get chartExpenses => 'Expenses';

  @override
  String get keypadConfirm => 'Confirm amount';

  @override
  String get keypadDelete => 'Delete';

  @override
  String get celebrationHooray => 'Hooray!';

  @override
  String get dataModeDemo => 'Demo';

  @override
  String get dataModeDemoDesc => 'Sample data, all on this phone';

  @override
  String get dataModeLocal => 'Local';

  @override
  String get dataModeLocalDesc => 'Real data on this phone only';

  @override
  String get dataModeCloud => 'Cloud';

  @override
  String get dataModeCloudDesc => 'Real-time sync with Firebase';

  @override
  String get accountTypeChecking => 'Current account';

  @override
  String get accountTypePrepaid => 'Prepaid card';

  @override
  String get accountTypeCash => 'Cash';

  @override
  String get accountTypeSavings => 'Savings account';

  @override
  String get accountTypeInvestment => 'Brokerage / investment plan';

  @override
  String get accountTypeCreditCard => 'Credit card';

  @override
  String get accountTypeLoan => 'Loan / Mortgage';

  @override
  String get visibilityPrivate => 'Private';

  @override
  String get visibilityPrivateDesc => 'Hidden from your partner';

  @override
  String get visibilityBalanceOnly => 'Balance only';

  @override
  String get visibilityBalanceOnlyDesc => 'Your partner sees only the total';

  @override
  String get visibilityTransparent => 'Transparent';

  @override
  String get visibilityTransparentDesc => 'Full visibility of transactions';

  @override
  String get txKindExpense => 'Expense';

  @override
  String get txKindIncome => 'Income';

  @override
  String get txKindTransfer => 'Transfer';

  @override
  String get txKindSettlement => 'Settle-up';

  @override
  String get txKindAdjustment => 'Adjustment';

  @override
  String get txKindGoalDeposit => 'Goal deposit';

  @override
  String get txKindGoalWithdrawal => 'Goal withdrawal';

  @override
  String get splitEqual => '50 / 50';

  @override
  String get splitEqualDesc => 'Half each';

  @override
  String get splitProportional => 'Proportional';

  @override
  String get splitProportionalDesc => 'Based on your salaries';

  @override
  String get splitCustom => 'Custom';

  @override
  String get splitCustomDesc => 'A percentage you choose';

  @override
  String get splitExact => 'Exact amounts';

  @override
  String get splitExactDesc => 'Shares in euros';

  @override
  String get splitFullA => 'All paid by A';

  @override
  String get splitFullADesc => '100% to partner A';

  @override
  String get splitFullB => 'All paid by B';

  @override
  String get splitFullBDesc => '100% to partner B';

  @override
  String get incomeKindSalary => 'Salary';

  @override
  String get incomeKindVariable => 'Variable income';

  @override
  String get incomeKindOther => 'Other income';

  @override
  String get frequencyWeekly => 'Weekly';

  @override
  String get frequencyMonthly => 'Monthly';

  @override
  String get frequencyBimonthly => 'Every 2 months';

  @override
  String get frequencyQuarterly => 'Quarterly';

  @override
  String get frequencySemiannual => 'Every 6 months';

  @override
  String get frequencyYearly => 'Yearly';

  @override
  String get scheduledStatusPlanned => 'Planned';

  @override
  String get scheduledStatusConverted => 'Recorded';

  @override
  String get scheduledStatusCancelled => 'Cancelled';

  @override
  String get goalKindEmergency => 'Emergency fund';

  @override
  String get goalKindCar => 'Car';

  @override
  String get goalKindHouse => 'Home';

  @override
  String get goalKindTravel => 'Travel';

  @override
  String get goalKindTech => 'Tech';

  @override
  String get goalKindEducation => 'Education';

  @override
  String get goalKindWedding => 'Wedding';

  @override
  String get goalKindOther => 'Other';

  @override
  String get wishlistTypeWishlist => 'Wishlist';

  @override
  String get wishlistTypeShopping => 'Shopping list';

  @override
  String get wishlistTypeGift => 'Gift idea';

  @override
  String get macroCasa => 'Home & Utilities';

  @override
  String get macroAlimentari => 'Groceries & Supermarket';

  @override
  String get macroRistoranti => 'Dining & Leisure';

  @override
  String get macroTrasporti => 'Transport & Car';

  @override
  String get macroViaggi => 'Travel & Holidays';

  @override
  String get macroSalute => 'Health & Wellbeing';

  @override
  String get macroAbbonamenti => 'Subscriptions & Services';

  @override
  String get macroShopping => 'Shopping & Personal';

  @override
  String get macroRisparmio => 'Savings & Investments';

  @override
  String get subRentMortgage => 'Rent / Mortgage';

  @override
  String get subElectricity => 'Electricity';

  @override
  String get subGas => 'Gas';

  @override
  String get subWater => 'Water';

  @override
  String get subInternet => 'Internet';

  @override
  String get subCondoFees => 'Building fees';

  @override
  String get subMaintenance => 'Maintenance';

  @override
  String get subFurniture => 'Furniture';

  @override
  String get subPropertyTaxes => 'Property taxes';

  @override
  String get subSupermarket => 'Supermarket';

  @override
  String get subMarket => 'Market';

  @override
  String get subBakery => 'Bakery';

  @override
  String get subButcher => 'Butcher';

  @override
  String get subDiscount => 'Discount store';

  @override
  String get subOnlineGroceries => 'Online groceries';

  @override
  String get subRestaurant => 'Restaurant';

  @override
  String get subPizzeria => 'Pizzeria';

  @override
  String get subBarCafe => 'Bar & Café';

  @override
  String get subDelivery => 'Food delivery';

  @override
  String get subCinemaEvents => 'Cinema & Events';

  @override
  String get subHobbies => 'Hobbies';

  @override
  String get subNightsOut => 'Nights out';

  @override
  String get subFuel => 'Fuel';

  @override
  String get subInsurance => 'Insurance';

  @override
  String get subCarTax => 'Road tax';

  @override
  String get subCarMaintenance => 'Car maintenance';

  @override
  String get subParking => 'Parking';

  @override
  String get subTolls => 'Tolls';

  @override
  String get subPublicTransport => 'Public transport';

  @override
  String get subTrains => 'Trains';

  @override
  String get subTaxiSharing => 'Taxi & ride sharing';

  @override
  String get subFlights => 'Flights';

  @override
  String get subHotels => 'Hotels & stays';

  @override
  String get subExperiences => 'Experiences';

  @override
  String get subTravelMeals => 'Meals while traveling';

  @override
  String get subSouvenirs => 'Souvenirs';

  @override
  String get subPharmacy => 'Pharmacy';

  @override
  String get subDoctor => 'Doctor visits';

  @override
  String get subDentist => 'Dentist';

  @override
  String get subGym => 'Gym';

  @override
  String get subPersonalCare => 'Personal care';

  @override
  String get subHealthInsurance => 'Health insurance';

  @override
  String get subStreaming => 'Streaming';

  @override
  String get subMusic => 'Music';

  @override
  String get subPhone => 'Phone plans';

  @override
  String get subCloudSoftware => 'Cloud & software';

  @override
  String get subMagazines => 'Magazines';

  @override
  String get subBankFees => 'Bank fees';

  @override
  String get subClothing => 'Clothing';

  @override
  String get subElectronics => 'Electronics';

  @override
  String get subAppliances => 'Appliances';

  @override
  String get subGifts => 'Gifts';

  @override
  String get subBooks => 'Books';

  @override
  String get subPets => 'Pets';

  @override
  String get subMisc => 'Miscellaneous';

  @override
  String get subEtf => 'Investment plan / ETF';

  @override
  String get subPensionFund => 'Pension fund';

  @override
  String get subSavingsAccount => 'Savings account';

  @override
  String get subGoals => 'Goals';

  @override
  String get commonPartner => 'Partner';

  @override
  String get accountUnavailable => 'Account unavailable';

  @override
  String accountPrivateOf(Object name) {
    return '$name\'s private account';
  }

  @override
  String splitAllOn(Object name) {
    return 'All on $name';
  }

  @override
  String splitProportionalRatio(Object ratio) {
    return 'Proportional $ratio';
  }

  @override
  String splitCustomRatio(Object ratio) {
    return 'Custom $ratio';
  }

  @override
  String get paletteMatchaSageDesc => 'Pastel sage green & cream';

  @override
  String get paletteLavenderMistDesc => 'Lavender lilac & soft wisteria';

  @override
  String get palettePeachBlossomDesc => 'Warm peach & apricot';

  @override
  String get paletteSkySereneDesc => 'Powder blue & mist';

  @override
  String get paletteButtercreamSandDesc => 'Butter yellow & warm sand';

  @override
  String get themeTitle => 'Theme & colors';

  @override
  String get themeBrightness => 'Brightness';

  @override
  String get themeModeSystem => 'System';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get themeModeSystemHint =>
      'Follows your phone\'s light or dark setting.';

  @override
  String get themeModeLightHint => 'Always in the Light Pastel variant.';

  @override
  String get themeModeDarkHint =>
      'Always in the Soft Dark variant, easier on the eyes at night.';

  @override
  String get themePalette => 'Pastel palette';

  @override
  String get themeLivePreview => 'Live preview';

  @override
  String get themePreviewAction => 'Action';

  @override
  String get commonMine => 'Mine';

  @override
  String get commonYours => 'Yours';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String languageSystemHint(Object language) {
    return 'Follows your phone\'s language · now $language';
  }

  @override
  String get languageItalianHint =>
      'Interface, reports and demo data in Italian';

  @override
  String get languageEnglishHint =>
      'Interface, reports and demo data in English';

  @override
  String get languageFormats => 'Formats';

  @override
  String get languageFormatAmount => 'Amounts';

  @override
  String get languageFormatDate => 'Dates';

  @override
  String get languageNote =>
      'If your phone uses a language other than Italian or English, \"System\" keeps the app in Italian. The currency is always the euro.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String settingsProfileSubtitle(Object couple, Object mode) {
    return '$couple · $mode mode';
  }

  @override
  String get settingsFinances => 'Finances';

  @override
  String get settingsAccounts => 'Accounts & privacy';

  @override
  String get settingsAccountsHint =>
      'Mine, Yours, Ours · what your partner sees';

  @override
  String get settingsIncomes => 'Salaries & income';

  @override
  String get settingsIncomesHint => 'Net pay, payday, 13th/14th month, raises';

  @override
  String get settingsRecurring => 'Fixed & recurring expenses';

  @override
  String get settingsRecurringHint =>
      'Rent, bills, subscriptions, automatic investments';

  @override
  String get settingsSplit => 'Couple expense split';

  @override
  String get settingsAppearance => 'Appearance & security';

  @override
  String get settingsBiometricOn => 'Biometric unlock on';

  @override
  String get settingsBiometricOff => 'Biometric unlock off';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsCloudSync => 'Cloud sync';

  @override
  String settingsSyncError(Object message) {
    return 'Error: $message';
  }

  @override
  String settingsSyncOffline(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Offline · $count changes queued',
      one: 'Offline · 1 change queued',
    );
    return '$_temp0';
  }

  @override
  String get settingsSyncRealtime => 'Firebase · real time on';

  @override
  String get settingsSyncConnected => 'Firebase connected';

  @override
  String settingsSyncInactive(Object mode) {
    return 'Off ($mode)';
  }

  @override
  String get settingsExport => 'Export & manage data';

  @override
  String get settingsExportHint => 'CSV, Excel, PDF · data reset';

  @override
  String get settingsCoupleCode => 'Couple code';

  @override
  String get settingsApp => 'App';

  @override
  String get settingsFooter =>
      'Personal & couple finances · open-source project';

  @override
  String get dataExportTitle => 'Export CSV, Excel or PDF';

  @override
  String dataVisibleTransactions(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visible transactions',
      one: '1 visible transaction',
    );
    return '$_temp0';
  }

  @override
  String get dataManage => 'Manage';

  @override
  String get dataRegenerateDemo => 'Regenerate demo data';

  @override
  String get dataRegenerateDemoHint =>
      'Recreates 12 months of sample data up to today, in the current language';

  @override
  String get dataRegenerateDemoConfirm => 'Regenerate the demo?';

  @override
  String get dataRegenerateDemoMessage =>
      'The current demo data will be replaced.';

  @override
  String get dataDemoRegenerated => 'Demo regenerated';

  @override
  String get dataExitDemo => 'Exit the demo';

  @override
  String get dataWipeLocal => 'Delete all local data';

  @override
  String get dataWipeCloudHint =>
      'Clears this phone (your data on Firebase stays)';

  @override
  String get dataWipeLocalHint => 'Back to the initial setup';

  @override
  String get dataWipeLocalMessage =>
      'All data on this phone, including receipt photos, will be permanently deleted. Export a backup first if you need one.';

  @override
  String get dataWipeCloudMessage =>
      'This phone will be cleared and you\'ll go back to the welcome screen. Your data on Firebase stays safe.';

  @override
  String dataWipeCloudPendingMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'There are still $count unsynced changes that will be lost. If you can, go back online and sync before continuing.',
      one: 'There is still 1 unsynced change that will be lost. If you can, go back online and sync before continuing.',
    );
    return '$_temp0';
  }

  @override
  String get dataExitDemoMessage => 'You\'ll go back to the welcome screen.';

  @override
  String get dataExitDemoConfirm => 'Exit the demo?';

  @override
  String get dataWipeConfirm => 'Delete the data?';

  @override
  String dataModeFooter(Object mode, Object description) {
    return '$mode mode: $description.';
  }

  @override
  String get cloudSynced => 'All synced';

  @override
  String get cloudSyncing => 'Syncing';

  @override
  String get cloudOffline => 'Offline';

  @override
  String get cloudSyncError => 'Sync error';

  @override
  String get cloudNotSignedIn => 'Not signed in';

  @override
  String get cloudRealtime => 'Real time';

  @override
  String get cloudConnected => 'Connected';

  @override
  String get cloudDisconnected => 'Not connected';

  @override
  String get cloudQueued => 'Queued changes';

  @override
  String get cloudLastSync => 'Last sync';

  @override
  String get cloudSyncNow => 'Sync now';

  @override
  String get cloudFirebaseProject => 'Firebase project';

  @override
  String get cloudInvitePartner => 'Invite your partner';

  @override
  String get cloudSignOut => 'Sign out';

  @override
  String get cloudSignOutHint =>
      'Your data stays on Firebase; this phone is cleared';

  @override
  String get cloudSignOutConfirm => 'Sign out?';

  @override
  String get cloudSignOutMessage =>
      'This phone will be cleared. Your cloud data stays safe and comes back the next time you sign in.';

  @override
  String get cloudSignOutAction => 'Sign out';

  @override
  String cloudCurrentMode(Object mode) {
    return 'Current mode: $mode';
  }

  @override
  String get cloudSetupExplainDemo =>
      'To sync two phones (Android + iPhone) in real time you need the Firebase project configured in the app, with Email/Password sign-in, Firestore and the repository\'s security rules. Switching to the cloud creates a new couple space: the demo data on this phone will be replaced.';

  @override
  String get cloudSetupExplainLocal =>
      'To sync two phones (Android + iPhone) in real time you need the Firebase project configured in the app, with Email/Password sign-in, Firestore and the repository\'s security rules. Switching to the cloud creates a new couple space: the local data on this phone will be replaced.';

  @override
  String get cloudSwitchConfirm => 'Switch to the cloud?';

  @override
  String get cloudSwitchMessage =>
      'You\'ll go back to the initial setup to sign in to Firebase and link your partner.';

  @override
  String get cloudSwitchMessageLocal =>
      'You\'ll go back to the initial setup to sign in to Firebase and link your partner. The local data on this phone will be deleted: export a backup first if you need one.';

  @override
  String get commonContinue => 'Continue';

  @override
  String cloudConfigured(Object project) {
    return 'Firebase is configured in this build (project $project).';
  }

  @override
  String get cloudNotConfigured =>
      'Firebase isn\'t configured in this build: you need your project\'s android/app/google-services.json and ios/Runner/GoogleService-Info.plist (see the README).';

  @override
  String get cloudSetup => 'Set up sync';

  @override
  String get profileTitle => 'Profile & couple';

  @override
  String profileOtherReadOnly(Object name) {
    return '$name\'s profile can only be edited from their phone.';
  }

  @override
  String get profileCoupleSpace => 'Couple space';

  @override
  String get commonName => 'Name';

  @override
  String get profileNameUpdated => 'Name updated';

  @override
  String get commonSave => 'Save';

  @override
  String get profilePartnerA => 'Partner A';

  @override
  String get profilePartnerB => 'Partner B';

  @override
  String get profileUpdated => 'Profile updated';

  @override
  String get splitTitle => 'Expense split';

  @override
  String get splitSaved => 'Rules updated: they apply to future expenses';

  @override
  String get splitFrozenNote =>
      'Each expense\'s shares are \"frozen\" when it\'s recorded: changing the rule doesn\'t alter your history.';

  @override
  String get splitZeroIncomesBoth =>
      'No salaries entered: until there\'s income, the proportional split stays at 50/50.';

  @override
  String splitZeroIncomeOne(Object name) {
    return '$name\'s salary is zero: with the proportional split, the other partner pays all shared expenses.';
  }

  @override
  String splitSampleTitle(Object amount) {
    return 'On a $amount expense';
  }

  @override
  String get splitBufferTitle => 'Investment safety buffer';

  @override
  String splitBufferHint(Object percent) {
    return 'Keep $percent% of the surplus aside before suggesting it as investable';
  }

  @override
  String get accountsNew => 'New account';

  @override
  String accountsMine(Object name) {
    return 'Mine · $name';
  }

  @override
  String accountsOf(Object name) {
    return '$name\'s';
  }

  @override
  String get accountsJoint => 'Ours · joint';

  @override
  String get accountsPrivacyNote =>
      'Private: hidden from your partner · Balance only: your partner sees just the total · Transparent: full visibility. Joint accounts are always transparent.';

  @override
  String get accountsNone => 'No accounts';

  @override
  String accountsClosedName(Object name) {
    return '$name (closed)';
  }

  @override
  String get accountsJointLabel => 'Joint';

  @override
  String get accountsBalanceOnlyYou => 'you see only the balance';

  @override
  String get accountsNameRequired => 'Give the account a name';

  @override
  String get accountsDeleteInUse =>
      'This account has linked transactions or plans: close it instead of deleting it.';

  @override
  String get accountsDeleteConfirm => 'Delete the account?';

  @override
  String accountsDeleteMessage(Object name) {
    return '\"$name\" has no linked transactions or plans and will be deleted.';
  }

  @override
  String get commonDelete => 'Delete';

  @override
  String get accountsEdit => 'Edit account';

  @override
  String get accountsPersonal => 'Personal';

  @override
  String get accountsNameLabel => 'Account name';

  @override
  String get accountsDebtLabel => 'Remaining debt (negative)';

  @override
  String get accountsCurrentBalance => 'Current balance';

  @override
  String get accountsMarketValue => 'Update market value';

  @override
  String get accountsAdjustBalance => 'Adjust balance (optional)';

  @override
  String get accountsAdjustHint =>
      'Creates an adjustment transaction, so your history stays consistent.';

  @override
  String get accountsVisibility => 'Visibility for your partner';

  @override
  String get accountsCloseConfirm => 'Close the account?';

  @override
  String get accountsCloseMessage =>
      'The account is archived: its transactions stay in your history and reports.';

  @override
  String get accountsClose => 'Close account';

  @override
  String get accountsReopen => 'Reopen account';

  @override
  String get accountsDelete => 'Delete account';

  @override
  String get commonAdd => 'Add';

  @override
  String get incomesNone => 'No income set up';

  @override
  String incomesEndedOn(Object date) {
    return 'Ended on $date';
  }

  @override
  String incomesPayDay(Object day) {
    return 'Paid on day $day';
  }

  @override
  String get incomesThirteenthShort => '13th month';

  @override
  String get incomesFourteenthShort => '14th month';

  @override
  String get incomesAutoPost => 'recorded automatically';

  @override
  String get incomesManualPost => 'recorded manually';

  @override
  String get incomesHistory => 'History';

  @override
  String incomesValidRange(Object from, Object to) {
    return 'from $from to $to';
  }

  @override
  String incomesValidFrom(Object from) {
    return 'from $from';
  }

  @override
  String get incomesAmountRequired => 'Enter the net amount';

  @override
  String get incomesEdit => 'Edit income';

  @override
  String get incomesNew => 'New income';

  @override
  String get commonDescription => 'Description';

  @override
  String get incomesVariableAverage => 'Estimated monthly average';

  @override
  String get incomesNetMonthly => 'Net monthly pay';

  @override
  String get incomesPayDayLabel => 'Payday';

  @override
  String get incomesThirteenth => '13th-month pay';

  @override
  String get incomesFourteenth => '14th-month pay';

  @override
  String get incomesAmortize => 'Spread extra pay across the budget';

  @override
  String get incomesAmortizeHint =>
      'The monthly budget includes 1/12 of the 13th and 14th month pay';

  @override
  String get incomesAutoPostToggle => 'Record the payment automatically';

  @override
  String get incomesAccount => 'Paid into';

  @override
  String get incomesEffectiveTitle => 'When does the change apply?';

  @override
  String get incomesEffectiveHint =>
      'Earlier months keep using the old amount.';

  @override
  String get incomesStopConfirm => 'Stop this income?';

  @override
  String get incomesStopMessage =>
      'The income stops from today; your history stays unchanged.';

  @override
  String get incomesStopAction => 'Stop';

  @override
  String get incomesStop => 'Stop income (job change)';

  @override
  String get recurringTitle => 'Recurring expenses';

  @override
  String get recurringFab => 'Recurring';

  @override
  String get recurringMonthlyEquivalent =>
      'Monthly equivalent of recurring expenses';

  @override
  String get recurringExpenses => 'Expenses';

  @override
  String get recurringEmptyTitle => 'No recurring expenses';

  @override
  String get recurringEmptyMessage =>
      'Rent, bills and subscriptions record themselves.';

  @override
  String get recurringAdd => 'Add recurring item';

  @override
  String get recurringTransfers => 'Automatic transfers';

  @override
  String get recurringTransfersHint =>
      'Contributions to the joint account, investment plans, loan instalments…';

  @override
  String get recurringShared => 'shared';

  @override
  String get recurringPaused => 'paused';

  @override
  String recurringNext(Object when) {
    return 'next: $when';
  }

  @override
  String recurringPerMonth(Object amount) {
    return '$amount/month';
  }

  @override
  String get recurringResume => 'Resume';

  @override
  String get recurringPause => 'Pause';

  @override
  String get recurringRequired => 'Title, amount and account are required';

  @override
  String get recurringDifferentTarget =>
      'Choose a different destination account';

  @override
  String get recurringEdit => 'Edit recurring item';

  @override
  String get recurringNew => 'New recurring item';

  @override
  String get recurringEditHint =>
      'Changes apply to upcoming due dates: transactions already recorded don\'t change.';

  @override
  String get commonTitle => 'Title';

  @override
  String get recurringTitleHint => 'e.g. Rent, Netflix, ETF plan';

  @override
  String get recurringAmount => 'Amount per due date';

  @override
  String get recurringDay => 'Debit day';

  @override
  String recurringFromMonth(Object month) {
    return 'From $month';
  }

  @override
  String get recurringFirstMonth => 'Month of the first due date';

  @override
  String get recurringFromAccount => 'From account';

  @override
  String get recurringChargedAccount => 'Charged account';

  @override
  String get recurringToAccount => 'To account';

  @override
  String get commonMacroarea => 'Category';

  @override
  String get recurringCoupleExpense => 'Couple expense';

  @override
  String recurringSplitAs(Object mode) {
    return 'Split $mode';
  }

  @override
  String get recurringFixed => 'Fixed expense';

  @override
  String get recurringFixedHint =>
      'Excluded from the variable budget (rent, bills…)';

  @override
  String get recurringAutoPost => 'Record automatically when due';

  @override
  String recurringReminder(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Reminder $days days before',
      one: 'Reminder 1 day before',
      zero: 'Reminder on the day',
    );
    return '$_temp0';
  }

  @override
  String get recurringDeleteConfirm => 'Delete the recurring item?';

  @override
  String get recurringDeleteMessage =>
      'Transactions already recorded stay in your history.';

  @override
  String get recurringDelete => 'Delete recurring item';

  @override
  String get notifUpdateTitle => 'A new version of FinCouple is available';

  @override
  String notifUpdateBody(Object version) {
    return 'FinCouple $version · Tap to update from GitHub';
  }

  @override
  String get notifUpdatesChannel => 'App updates';

  @override
  String get notifUpdatesChannelDesc =>
      'Alerts you when a new version is released';

  @override
  String get notifRemindersChannel => 'FinCouple reminders';

  @override
  String get notifRemindersChannelDesc =>
      'Due dates, estimates to confirm and warranties';

  @override
  String updateUpToDate(Object version) {
    return 'You already have the latest version ($version)';
  }

  @override
  String get updateNoReleases => 'No releases published on GitHub';

  @override
  String get updateCheckFailed => 'Check failed';

  @override
  String get updateTitle => 'App updates';

  @override
  String updateInstalled(Object version) {
    return 'Installed version $version';
  }

  @override
  String get updateLastCheckNever => 'Last check: never';

  @override
  String updateLastCheck(Object when) {
    return 'Last check: $when';
  }

  @override
  String updateAvailableShort(Object version) {
    return 'FinCouple $version available';
  }

  @override
  String get updateWhatsNew => 'What\'s new';

  @override
  String get updateAutoCheck => 'Daily automatic check';

  @override
  String get updateAutoCheckAndroid =>
      'Every 24 hours, even with the app closed: notifies you of new versions';

  @override
  String get updateAutoCheckIos =>
      'When you open the app, every 24 hours: notifies you of new versions';

  @override
  String get updateChecking => 'Checking…';

  @override
  String get updateCheckNow => 'Check for updates';

  @override
  String updateBrowserFailed(Object url) {
    return 'Couldn\'t open the browser: visit $url';
  }

  @override
  String get updateNewVersion => 'New version available';

  @override
  String updatePublishedOn(Object date, Object name) {
    return 'Published on $date · $name';
  }

  @override
  String get updateDownload => 'Download the update from GitHub';

  @override
  String get updateApkHint =>
      'Download the APK and open it to install over the current version: your data stays on the phone.';

  @override
  String get updateReleasePageHint =>
      'Opens the GitHub release page with installation instructions.';

  @override
  String get updateLater => 'Later';

  @override
  String get updateNoNotes => 'No release notes for this version.';

  @override
  String updateBannerTitle(Object version) {
    return 'FinCouple $version is available';
  }

  @override
  String get updateBannerHint => 'Tap for what\'s new and the download';

  @override
  String get commonHide => 'Hide';

  @override
  String get updateErrorRateLimit =>
      'GitHub is rate-limiting requests: try again later.';

  @override
  String updateErrorStatus(Object status) {
    return 'GitHub isn\'t available ($status).';
  }

  @override
  String get updateErrorTimeout => 'The check took too long.';

  @override
  String get updateErrorInvalid => 'Invalid response from GitHub.';

  @override
  String get updateErrorOffline => 'You\'re offline: check your connection.';

  @override
  String get welcomeSlide1Title => 'Mine, Yours, Ours';

  @override
  String get welcomeSlide1Body =>
      'Personal and joint accounts with a tailored privacy matrix: private, balance only or transparent.';

  @override
  String get welcomeSlide2Title => 'Goals & reverse budgeting';

  @override
  String get welcomeSlide2Body =>
      'See how much you can spend today without touching the car, the house or the emergency fund — and how much to invest each month.';

  @override
  String get welcomeSlide3Title => 'Receipts, calendar, forecasts';

  @override
  String get welcomeSlide3Body =>
      'Scan receipts on your phone, plan \"to be defined\" expenses and see your real cash for the days ahead.';

  @override
  String get welcomeSkip => 'Skip';

  @override
  String get welcomeStart => 'Let\'s start';

  @override
  String get commonNext => 'Next';

  @override
  String modeDemoFailed(Object error) {
    return 'Couldn\'t start the demo: $error';
  }

  @override
  String get modeDemoLoading => 'Preparing 12 months of sample data…';

  @override
  String get modeTitle => 'How would you like to start?';

  @override
  String get modeSubtitle => 'You can change mode at any time from Settings.';

  @override
  String get modeDemoTitle => 'Explore the demo';

  @override
  String get modeDemoBody =>
      'A sample couple with a year of transactions, goals, receipts and to-be-defined expenses. No setup needed.';

  @override
  String get modeDemoBadge => 'Best way to try it';

  @override
  String get modeLocalTitle => 'Just on this phone';

  @override
  String get modeLocalBody =>
      'Set up salaries, accounts and privacy for both of you on a single device. Everything stays offline.';

  @override
  String get modeCloudTitle => 'Sync with your partner';

  @override
  String get modeCloudBody =>
      'Each of you uses your own phone (Android or iPhone): Firebase syncs everything in real time, even offline, and security rules protect private accounts.';

  @override
  String get wizardNameRequired => 'Enter your name';

  @override
  String get wizardPartnerNameRequired => 'Enter your partner\'s name';

  @override
  String get wizardAccountRequired => 'Add at least one account';

  @override
  String get wizardPartnerAccountRequired =>
      'Add at least one account for your partner';

  @override
  String get wizardDoneTitle => 'All set!';

  @override
  String get wizardDoneMessage =>
      'Your couple space is ready. You can change everything from Settings.';

  @override
  String wizardSaveError(Object error) {
    return 'Error while saving: $error';
  }

  @override
  String get wizardCreating => 'Creating your couple space…';

  @override
  String wizardStep(Object step, Object total) {
    return 'Step $step of $total';
  }

  @override
  String get wizardFinish => 'Finish setup';

  @override
  String get wizardThePartner => 'your partner';

  @override
  String get wizardYourSalary => 'Your salary';

  @override
  String wizardPartnerSalary(Object name) {
    return '$name\'s salary';
  }

  @override
  String get wizardYourAccounts => 'Your accounts';

  @override
  String get wizardYourAccountsHint =>
      'Main account, cards, cash, brokerage… and who can see them.';

  @override
  String wizardPartnerAccounts(Object name) {
    return '$name\'s accounts';
  }

  @override
  String get wizardPartnerAccountsHint =>
      'In local mode you can set up both from here.';

  @override
  String get wizardWhoTitle => 'Who are you?';

  @override
  String get wizardWhoHint =>
      'Your name and avatar identify you throughout the app (\"Mine\", \"Yours\", \"Ours\").';

  @override
  String get wizardYourName => 'Your name';

  @override
  String get wizardPartnerName => 'Partner\'s name';

  @override
  String get wizardCoupleName => 'Couple space name (optional)';

  @override
  String get wizardSalaryHint =>
      'Net monthly pay, payday and extra monthly payments. A future raise won\'t change your history.';

  @override
  String get wizardNetSalary => 'Net monthly salary';

  @override
  String get wizardThirteenth => '13th-month pay (December)';

  @override
  String get wizardFourteenth => '14th-month pay (July)';

  @override
  String get wizardVariable => 'Variable income (monthly average, optional)';

  @override
  String get wizardVariableHint => 'Freelance work, overtime, rent income…';

  @override
  String wizardYearly(Object yearly, Object monthly) {
    return 'Net per year $yearly · monthly equivalent $monthly';
  }

  @override
  String get commonRemove => 'Remove';

  @override
  String get wizardDebtLabel => 'Remaining debt (negative, e.g. -4800)';

  @override
  String get wizardOtherAccount => 'Another account';

  @override
  String get wizardJointTitle => 'The \"Ours\" account';

  @override
  String get wizardJointHint =>
      'A joint account for rent, bills and groceries: always transparent to both of you.';

  @override
  String get wizardHasJoint => 'We have a joint account';

  @override
  String get wizardSplitTitle => 'How do you split shared expenses?';

  @override
  String get wizardSplitHint =>
      'This is the default rule: you can pick a different one for any single expense.';

  @override
  String wizardSplitWithSalaries(Object ratio) {
    return 'With your salaries: $ratio';
  }

  @override
  String wizardSplitShares(Object mine, Object partner) {
    return 'Your share: $mine% · partner: $partner%';
  }

  @override
  String get wizardThemeTitle => 'Choose your style';

  @override
  String get wizardThemeHint =>
      'Five pastel palettes, each with a light and a dark variant. The preview is live.';

  @override
  String get draftMainAccount => 'Main account';

  @override
  String get draftHouseAccount => 'Household account';

  @override
  String get onboardingVariableIncome => 'Variable income';

  @override
  String get cloudConnectInvalid =>
      'A valid email and a password of at least 6 characters.';

  @override
  String get cloudConnectDownloadFailed =>
      'Couldn\'t download the data: check your connection and try again.';

  @override
  String get cloudConnectIntro =>
      'Each partner signs in with their own account. Firebase keeps the data in sync in real time (even offline) and Firestore security rules protect each account\'s privacy.';

  @override
  String get cloudConnectStep1 => '1 · Firebase project';

  @override
  String get cloudConnectLinked => 'Linked';

  @override
  String cloudConnectProject(Object project) {
    return 'Project $project: authentication and the Firestore database (free Spark plan) are configured by google-services.json (Android) and GoogleService-Info.plist (iOS).';
  }

  @override
  String get cloudConnectNotConfigured =>
      'Firebase isn\'t configured in this build: add your project\'s android/app/google-services.json and ios/Runner/GoogleService-Info.plist and rebuild (see the README). Meanwhile you can use the demo or local mode.';

  @override
  String get cloudConnectStep2 => '2 · Your account';

  @override
  String cloudConnectSignedInAs(Object email) {
    return 'Signed in as $email';
  }

  @override
  String get cloudConnectSignIn => 'Sign in';

  @override
  String get cloudConnectSignUp => 'Sign up';

  @override
  String get cloudConnectEmail => 'Email';

  @override
  String get cloudConnectPassword => 'Password';

  @override
  String get cloudConnectCreateAccount => 'Create account';

  @override
  String get cloudConnectDemoFirst =>
      'You can always start with the demo and switch to the cloud later.';

  @override
  String get cloudConnectNotYet => 'Firebase not set up yet?';

  @override
  String get pairCodeLength => 'The invite code has 6 characters';

  @override
  String get pairCreate => 'Create the space';

  @override
  String get pairJoin => 'Join';

  @override
  String get pairWho => 'Who are you?';

  @override
  String get pairSpaceName => 'Space name (e.g. The Smiths)';

  @override
  String get pairCreateInvite => 'Create and get an invite';

  @override
  String get pairInviteCode => 'Invite code';

  @override
  String get pairScanQr => 'Scan QR';

  @override
  String get pairInviteTitle => 'Invite your partner';

  @override
  String get pairInviteHint =>
      'On their phone: Sync with your partner → Join → scan the QR code or type the code.';

  @override
  String pairJoined(Object name) {
    return '$name has joined!';
  }

  @override
  String get pairWaiting =>
      'Waiting for your partner… you can carry on meanwhile.';

  @override
  String get pairContinueSetup => 'Continue with the setup';

  @override
  String get pairScanTitle => 'Scan your partner\'s QR code';

  @override
  String pairCameraUnavailable(Object code) {
    return 'Camera unavailable ($code). Type the code by hand.';
  }

  @override
  String get cloudErrSignIn => 'Sign-in failed.';

  @override
  String get cloudErrSignUp => 'Sign-up failed.';

  @override
  String get cloudErrNotConfigured =>
      'Firebase isn\'t configured in this build (see the README).';

  @override
  String get cloudErrSignInFirst => 'Sign in with your account first.';

  @override
  String get cloudErrAlreadyPaired =>
      'This account already belongs to a couple space.';

  @override
  String get cloudErrInviteCode =>
      'Couldn\'t generate the invite code: try again.';

  @override
  String get cloudDefaultCoupleName => 'Our couple';

  @override
  String get cloudErrInvalidCode => 'Invalid invite code.';

  @override
  String get cloudErrJoinDenied =>
      'Couldn\'t join: the couple space is already full or the Firestore rules aren\'t published.';

  @override
  String get cloudErrPhoto => 'Photo unavailable.';

  @override
  String get cloudErrCredentials => 'Wrong email or password.';

  @override
  String get cloudErrEmailInUse => 'This email is already registered: sign in.';

  @override
  String get cloudErrInvalidEmail => 'Invalid email address.';

  @override
  String get cloudErrWeakPassword =>
      'Password too weak: use at least 6 characters.';

  @override
  String get cloudErrDisabled => 'This account has been disabled.';

  @override
  String get cloudErrTooMany =>
      'Too many attempts: try again in a few minutes.';

  @override
  String get cloudErrOffline => 'No connection: try again when you\'re online.';

  @override
  String get cloudErrEmailDisabled =>
      'Email/password sign-in isn\'t enabled: turn it on in Firebase Console → Authentication.';

  @override
  String cloudErrAuth(Object code) {
    return 'Authentication error ($code).';
  }

  @override
  String get cloudErrPermission =>
      'Operation not allowed by the Firebase security rules.';

  @override
  String get cloudErrSessionExpired => 'Session expired: sign in again.';

  @override
  String get cloudErrNotFound =>
      'Data not found: make sure you created the Firestore database.';

  @override
  String get cloudErrNotReady =>
      'Firestore database not ready (see the README).';

  @override
  String cloudErrFirebase(Object code) {
    return 'Firebase error ($code).';
  }

  @override
  String get syncOfflinePending =>
      'Offline: your changes will be sent as soon as possible';

  @override
  String get syncOfflineIdle =>
      'Offline: your data stays available on this phone';

  @override
  String get syncConnecting => 'Connecting to Firebase…';

  @override
  String get syncInProgress => 'Syncing…';

  @override
  String get syncSending => 'Sending changes…';

  @override
  String get syncRulesDenied =>
      'Access denied by Firestore: check that firestore.rules is published and that you belong to the couple (see the README).';

  @override
  String get syncRejected =>
      'Some changes were rejected by the Firestore security rules.';

  @override
  String get homeFabTooltip => 'Long-press to scan a receipt';

  @override
  String get homeFab => 'Quick expense';

  @override
  String get homeGoodMorning => 'Good morning';

  @override
  String get homeGoodAfternoon => 'Good afternoon';

  @override
  String get homeGoodEvening => 'Good evening';

  @override
  String get navGoals => 'Goals';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get homeRecent => 'Recent transactions';

  @override
  String get navHome => 'Home';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get navTransactionsTab => 'Activity';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navCouple => 'Couple';

  @override
  String get homeFreeBudget => 'Free budget';

  @override
  String get homeCanSpendToday => 'You can spend today';

  @override
  String homeOverBudget(Object amount) {
    return 'You\'re over this month\'s budget by $amount';
  }

  @override
  String homeRemaining(num days, Object left, Object total) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$left left of $total · $days days',
      one: '$left left of $total · 1 day',
    );
    return '$_temp0';
  }

  @override
  String get homePacSurplus => 'Investable';

  @override
  String get commonPerMonthSuffix => '/mo';

  @override
  String get homeFixedCosts => 'Fixed costs';

  @override
  String get homePartialData =>
      'Partial data: some of your partner\'s accounts are private.';

  @override
  String get liquidityTitle => 'Real liquidity';

  @override
  String get liquiditySubtitle => 'Current balance − upcoming planned expenses';

  @override
  String get liquidityEmpty => 'Add an account to see the forecast.';

  @override
  String get liquidityHorizon => 'Forecast horizon';

  @override
  String liquidityNextDays(Object days) {
    return 'Next $days days';
  }

  @override
  String liquidityDays(Object days) {
    return '$days days';
  }

  @override
  String get liquidityOk => 'Comfortable';

  @override
  String get liquidityWarning => 'Watch out';

  @override
  String get liquidityDanger => 'Alert';

  @override
  String liquidityFormula(Object balance, Object upcoming) {
    return '$balance − $upcoming planned';
  }

  @override
  String get liquidityNoAccounts => 'No visible liquid accounts';

  @override
  String get liquidityPartial => 'Includes visible accounts only.';

  @override
  String liquidityUpcomingTitle(Object name) {
    return 'Upcoming expenses · $name';
  }

  @override
  String liquidityUpcomingSubtitle(Object days, Object inflows) {
    return 'Next $days days · expected income $inflows';
  }

  @override
  String get liquidityPrudentTotal => 'Prudent total';

  @override
  String reminderEstimateOverdue(Object title) {
    return '$title: estimate to update';
  }

  @override
  String reminderEstimateMessage(Object min, Object max) {
    return 'You estimated $min – $max. Turn the estimate into the real expense as soon as you get the quote.';
  }

  @override
  String reminderScheduledMessage(Object amount, Object account) {
    return 'Planned expense of $amount on $account.';
  }

  @override
  String reminderOverdueTitle(Object title) {
    return '$title: has it been paid?';
  }

  @override
  String get reminderOverdueMessage =>
      'The due date has passed: record the expense or cancel it.';

  @override
  String reminderRecurringMessage(Object amount, Object account) {
    return '$amount from $account.';
  }

  @override
  String reminderWarrantyTitle(Object item, Object when) {
    return '$item warranty $when';
  }

  @override
  String reminderWarrantyMessage(Object date) {
    return 'Check that everything works before $date.';
  }

  @override
  String reminderSettlementTitle(
    Object debtor,
    Object amount,
    Object creditor,
  ) {
    return '$debtor owes $creditor $amount';
  }

  @override
  String get reminderSettlementMessage =>
      'Record a settle-up transfer with \"Settle up\".';

  @override
  String reminderGoalBehindTitle(Object name) {
    return '$name is behind';
  }

  @override
  String reminderGoalBehindMessage(Object amount, Object month) {
    return 'You need $amount/month to get there by $month.';
  }

  @override
  String reminderLiquidityTitle(Object name) {
    return 'Cash is tight · $name';
  }

  @override
  String reminderLiquidityMessage(Object upcoming, Object balance) {
    return 'Planned expenses of $upcoming against a balance of $balance.';
  }

  @override
  String reminderSalaryTitle(Object name, Object when) {
    return '$name\'s salary $when';
  }

  @override
  String reminderSalaryMessage(Object amount, Object account) {
    return '$amount coming into $account.';
  }

  @override
  String notifEstimateTitle(Object title) {
    return '$title: time to settle the amount';
  }

  @override
  String notifScheduledTitle(Object title) {
    return '$title coming up';
  }

  @override
  String notifEstimateBody(Object min, Object max) {
    return 'Estimate $min – $max: turn it into the real expense.';
  }

  @override
  String notifScheduledBody(Object amount, Object date) {
    return '$amount due on $date.';
  }

  @override
  String get notifWarrantyTitle => 'Warranty expiring';

  @override
  String notifWarrantyBody(Object item, Object date) {
    return '$item: the warranty expires on $date.';
  }

  @override
  String notifRecurringTitle(Object title, Object date) {
    return '$title on $date';
  }

  @override
  String notifRecurringBody(Object amount, Object account) {
    return 'Debit of $amount on $account.';
  }

  @override
  String notifGoalTitle(Object name) {
    return '$name: one month to go';
  }

  @override
  String notifGoalBody(Object amount) {
    return '$amount left to reach the goal.';
  }

  @override
  String homeDemoBanner(Object name) {
    return 'Demo mode · $name\'s view';
  }

  @override
  String homeLocalBanner(Object name) {
    return 'Local mode · $name\'s view';
  }

  @override
  String homeViewerSwitched(Object name) {
    return 'You now see the app as $name: private accounts disappear.';
  }

  @override
  String get homeOffline => 'You\'re offline';

  @override
  String get homeReminders => 'Reminders';

  @override
  String get quickScan => 'Scan';

  @override
  String get quickSettle => 'Settle up';

  @override
  String get quickReport => 'Reports';

  @override
  String get quickNetWorth => 'Net worth';

  @override
  String get quickReceipts => 'Receipts';

  @override
  String get quickWhatIf => 'What-if';

  @override
  String homeMonthExpenses(Object month) {
    return '$month spending';
  }

  @override
  String homeVsLastMonth(Object percent) {
    return '$percent vs last month';
  }

  @override
  String get ledgerWhoOwes => 'Who owes what';

  @override
  String get ledgerSettled => 'You\'re even';

  @override
  String ledgerOwes(Object debtor, Object creditor) {
    return '$debtor owes $creditor';
  }

  @override
  String get txEmptyTitle => 'No transactions';

  @override
  String get txEmptyMessage => 'Record your first expense in seconds.';

  @override
  String get goalsEmptyTitle => 'No goals';

  @override
  String get goalsEmptyMessage =>
      'Create a savings pot for a car, a home or travel.';

  @override
  String get goalsCreate => 'Create goal';

  @override
  String get txErrorAmount => 'Enter an amount';

  @override
  String get txErrorAccount => 'Choose the account';

  @override
  String get txErrorCategory => 'Choose the category';

  @override
  String get txSettlementMerchant => 'Settle-up';

  @override
  String txGoalWithdrawalMerchant(Object goal) {
    return 'Withdrawal from $goal';
  }

  @override
  String txGoalDepositMerchant(Object goal) {
    return 'Deposit to $goal';
  }

  @override
  String get txMarketValueMerchant => 'Market value update';

  @override
  String get txAdjustmentMerchant => 'Balance adjustment';

  @override
  String get txUpdated => 'Transaction updated';

  @override
  String txSaved(Object kind, Object amount) {
    return 'Transaction saved · $kind $amount';
  }

  @override
  String get commonUndo => 'Undo';

  @override
  String txSaveFailed(Object error) {
    return 'Couldn\'t save: $error';
  }

  @override
  String txConvertTitle(Object title) {
    return 'Convert \"$title\"';
  }

  @override
  String get txEditTitle => 'Edit transaction';

  @override
  String get txNewTitle => 'New transaction';

  @override
  String txConvertEstimate(Object min, Object max) {
    return 'Estimate: $min – $max';
  }

  @override
  String get txScanReceipt => 'Scan receipt';

  @override
  String get txTransferShort => 'Transfer';

  @override
  String get txCategoryOptional => 'Category (optional)';

  @override
  String get txIntoAccount => 'Into account';

  @override
  String get txChargedAccount => 'Account';

  @override
  String get commonDate => 'Date';

  @override
  String get txType => 'Type';

  @override
  String get txIndividual => 'Individual';

  @override
  String get txShared => 'Shared';

  @override
  String get txMerchant => 'Merchant or description';

  @override
  String get txNote => 'Note (optional)';

  @override
  String get txFixedHint =>
      'Bills, rent, instalments: excluded from variable spending';

  @override
  String get commonSaving => 'Saving…';

  @override
  String get txSplitRule => 'Split rule';

  @override
  String txShareOf(Object name) {
    return '$name\'s share (€)';
  }

  @override
  String get txNoAccounts => 'No accounts available: add one from Settings.';

  @override
  String get txOtherDate => 'Other date';

  @override
  String get txFab => 'Transaction';

  @override
  String get txSearch => 'Search';

  @override
  String get receiptsArchiveTitle => 'Receipt archive';

  @override
  String get analyticsTitle => 'Insights';

  @override
  String get txSearchHint => 'Search merchant, note, category…';

  @override
  String get txNoResults => 'No results';

  @override
  String get txNoneYet => 'No transactions yet';

  @override
  String get txNoResultsHint => 'Try changing the search filters.';

  @override
  String get txNoneYetHint => 'Record your first expense in under 5 seconds.';

  @override
  String get txAddExpense => 'Add expense';

  @override
  String get txDeleted => 'Transaction deleted';

  @override
  String get txFilterAll => 'All';

  @override
  String get txFilterMine => 'Mine';

  @override
  String get txFilterReset => 'Reset';

  @override
  String get txFilterAllCategories => 'All categories';

  @override
  String get txFilterAccount => 'Account';

  @override
  String get txFilterAllAccounts => 'All accounts';

  @override
  String txJointAccountName(Object name) {
    return '$name (joint)';
  }

  @override
  String get txFilterPeriod => 'Period';

  @override
  String get txFilterAllTime => 'All time';

  @override
  String get txDetailTitle => 'Transaction details';

  @override
  String get txUnavailable => 'Transaction unavailable';

  @override
  String get txUnavailableHint =>
      'It may have been deleted or isn\'t visible to you.';

  @override
  String get txTo => 'To';

  @override
  String get txPartnerAccount => 'Partner\'s account';

  @override
  String get txReceivedBy => 'Received by';

  @override
  String get txPaidBy => 'Paid by';

  @override
  String get txVariableExpense => 'Variable expense';

  @override
  String get txNoteLabel => 'Note';

  @override
  String txCoupleExpenseWith(Object rule) {
    return 'Couple expense · $rule';
  }

  @override
  String get txSharesFrozen => 'Shares are frozen at the time of the expense.';

  @override
  String get txReceiptAttached => 'Receipt attached';

  @override
  String txWarrantyUntil(Object date) {
    return 'Warranty until $date';
  }

  @override
  String get txFromRecurring => 'Created by a recurring expense';

  @override
  String get txLinkedGoal => 'Linked goal';

  @override
  String get txFromScheduled => 'Converted from a planned expense';

  @override
  String get commonEdit => 'Edit';

  @override
  String get txDeleteConfirm => 'Delete the transaction?';

  @override
  String get txDeleteMessage =>
      'Account balances and the couple balance will be recalculated.';

  @override
  String get txDeleteScheduledMessage =>
      'Account balances and the couple balance will be recalculated, and the planned expense will go back to the calendar as still to record.';

  @override
  String get budgetIncludesBothExtras =>
      'Includes the 13th and 14th month pay, spread out';

  @override
  String get budgetIncludesExtra =>
      'Includes the extra month\'s pay, spread out';

  @override
  String budgetGoalBy(Object month) {
    return 'By $month';
  }

  @override
  String get budgetDueThisMonth => 'Due this month';

  @override
  String budgetProvisionMonths(Object months) {
    return 'Set aside over $months months';
  }

  @override
  String get budgetRecordedThisMonth => 'Recorded this month';

  @override
  String get goalsFab => 'Goal';

  @override
  String get goalsTitle => 'Goals & investing';

  @override
  String get netWorthTitle => 'Net worth';

  @override
  String get whatIfTitle => 'What-if simulator';

  @override
  String whatIfTeaser(Object amount) {
    return '\"If I save $amount more a month, when can I buy the car?\"';
  }

  @override
  String get goalsInPots => 'In savings pots';

  @override
  String get goalsEmptyLong =>
      'A car, a home deposit, an emergency fund, travel: give your dreams a name and a date.';

  @override
  String get goalsCouple => 'Shared';

  @override
  String goalsPersonalOf(Object name) {
    return '$name\'s personal goals';
  }

  @override
  String get goalsAchieved => 'Goals reached';

  @override
  String get goalHealthCompleted => 'Reached';

  @override
  String get goalHealthOnTrack => 'On track';

  @override
  String get goalHealthBehind => 'Behind';

  @override
  String get goalHealthOverdue => 'Overdue';

  @override
  String get goalCompleted => 'Completed';

  @override
  String goalByWhen(Object month, Object countdown) {
    return 'By $month · $countdown';
  }

  @override
  String goalOf(Object amount) {
    return 'of $amount';
  }

  @override
  String goalMonthlyPlanned(Object amount) {
    return '$amount/month planned';
  }

  @override
  String get goalUnavailable => 'Goal unavailable';

  @override
  String get goalUnavailableHint => 'It may have been deleted or be private.';

  @override
  String get goalDeleteConfirm => 'Delete the goal?';

  @override
  String get goalDeleteMessage => 'Deposits stay in your account history.';

  @override
  String goalOfMissing(Object target, Object missing) {
    return 'of $target · $missing to go';
  }

  @override
  String get goalDeposit => 'Deposit';

  @override
  String get goalWithdraw => 'Withdraw';

  @override
  String goalPersonalOf(Object name) {
    return '$name\'s personal goal';
  }

  @override
  String get goalDeadline => 'Deadline';

  @override
  String get goalPlannedMonthly => 'Monthly plan';

  @override
  String get goalRequiredMonthly => 'Required monthly amount';

  @override
  String get goalProjected => 'Estimated arrival';

  @override
  String goalContributions(Object count) {
    return 'Deposits ($count)';
  }

  @override
  String get goalNoContributions => 'No deposits';

  @override
  String goalInitialIncluded(Object amount) {
    return 'Includes $amount already saved when it was created.';
  }

  @override
  String goalWithdrawFrom(Object name) {
    return 'Withdraw from $name';
  }

  @override
  String goalDepositTo(Object name) {
    return 'Deposit to $name';
  }

  @override
  String goalWithdrawHint(Object saved) {
    return 'The money goes back to the chosen account (saved: $saved).';
  }

  @override
  String get goalDepositHint =>
      'The money is set aside in the pot and taken out of the account\'s available cash.';

  @override
  String get commonAmount => 'Amount';

  @override
  String goalWithdrawTooMuch(Object saved) {
    return 'You can withdraw at most $saved.';
  }

  @override
  String get goalReachedTitle => 'Goal reached!';

  @override
  String goalReachedMessage(Object name, Object amount) {
    return '\"$name\" is complete: $amount set aside. Well done!';
  }

  @override
  String get goalWithdrawDone => 'Withdrawal recorded';

  @override
  String get goalDepositDone => 'Deposit recorded';

  @override
  String get goalFormRequired => 'Enter the goal\'s name and amount';

  @override
  String get goalFormEdit => 'Edit goal';

  @override
  String get goalFormNew => 'New goal';

  @override
  String get goalFormName => 'Goal name';

  @override
  String get goalFormNameHint => 'e.g. A used car with no loan';

  @override
  String get goalFormTarget => 'Target';

  @override
  String get goalFormInitialEdit => 'Already saved (initial)';

  @override
  String get goalFormInitial => 'Already saved';

  @override
  String get goalFormDate => 'Target date';

  @override
  String get goalFormPrivateHint =>
      'Your partner can\'t see it (perfect for a surprise gift)';

  @override
  String goalFormRequiredMonthly(Object amount) {
    return 'You need $amount a month to get there';
  }

  @override
  String get goalFormEngineHint =>
      'The reverse budgeting engine sets this aside before working out your free budget.';

  @override
  String get goalFormCustomPlan => 'Set a different monthly amount';

  @override
  String get goalFormMonthly => 'Monthly amount';

  @override
  String get goalFormIcon => 'Icon';

  @override
  String get goalFormColor => 'Color';

  @override
  String get goalFormPriority => 'Priority';

  @override
  String get goalPriorityHigh => 'High';

  @override
  String get goalPriorityMedium => 'Medium';

  @override
  String get goalPriorityLow => 'Low';

  @override
  String get goalFormSave => 'Save changes';

  @override
  String budgetTitle(Object scope) {
    return 'Reverse budgeting · $scope';
  }

  @override
  String get budgetSubtitle => 'Goals first, then what\'s left to spend.';

  @override
  String get budgetIncome => 'Monthly income';

  @override
  String get budgetFixed => 'Fixed & recurring expenses';

  @override
  String get budgetAutoInvest => 'Automatic investments';

  @override
  String get budgetGoals => 'Saving for goals';

  @override
  String get budgetScheduled => 'Planned expenses';

  @override
  String get budgetFree => 'Free budget to spend';

  @override
  String get budgetSpent => 'Already spent (variable) this month';

  @override
  String get budgetExpected => 'Expected variable spending';

  @override
  String get budgetPacTitle =>
      'Investable surplus (monthly investing capacity)';

  @override
  String budgetPacHint(Object percent, Object amount) {
    return 'After expected spending and a $percent buffer ($amount)';
  }

  @override
  String get budgetPrivateExcluded =>
      'Your partner\'s private accounts aren\'t included.';

  @override
  String budgetOfIncome(Object percent) {
    return '$percent of income';
  }

  @override
  String get budgetNoItems => 'No items';

  @override
  String netWorthOf(Object scope) {
    return 'Net worth · $scope';
  }

  @override
  String netWorthVsLastMonth(Object amount) {
    return '$amount vs last month';
  }

  @override
  String netWorthIn12Months(Object amount) {
    return '$amount in 12 months';
  }

  @override
  String get netWorthPartialNote =>
      'Your partner\'s private accounts aren\'t included; for \"Balance only\" accounts the history is estimated.';

  @override
  String get netWorthLiquidity => 'Account cash';

  @override
  String get netWorthGoals => 'Goal pots';

  @override
  String get netWorthInvestments => 'Investments';

  @override
  String get netWorthDebts => 'Debts';

  @override
  String get whatIfEmpty => 'No goals to simulate';

  @override
  String get whatIfEmptyHint => 'Create a savings goal first.';

  @override
  String whatIfQuestion(Object name) {
    return 'If I change my monthly saving for \"$name\" by…';
  }

  @override
  String whatIfDelta(Object amount) {
    return '$amount / month';
  }

  @override
  String get whatIfMonthsAhead => 'Months earlier';

  @override
  String get whatIfMonthsLate => 'Months later';

  @override
  String get whatIfTooLow => 'Amount too low';

  @override
  String whatIfFinish(Object month) {
    return 'Finish line: $month';
  }

  @override
  String get whatIfPacLeft => 'Left to invest';

  @override
  String whatIfBefore(Object amount) {
    return 'Before: $amount/month';
  }

  @override
  String get whatIfCurrent => 'Current amount';

  @override
  String get whatIfNew => 'New amount';

  @override
  String get whatIfMonthsNeeded => 'Months needed';

  @override
  String get whatIfDeadline => 'Goal deadline';

  @override
  String get whatIfMeets =>
      'With this amount you\'ll reach the goal by the target date.';

  @override
  String get whatIfMisses =>
      'With this amount you\'ll miss the target date: consider moving it or saving more.';

  @override
  String get whatIfPacWarning =>
      'Careful: this amount exceeds the surplus you can safely invest.';

  @override
  String get eventSalary => 'Salary';

  @override
  String get eventExtraSalary => 'Extra month\'s pay';

  @override
  String get eventRecurring => 'Recurring debit';

  @override
  String get eventTransfer => 'Planned transfer';

  @override
  String get eventScheduled => 'Planned expense';

  @override
  String get eventUncertain => 'To-be-defined expense';

  @override
  String get eventGoalDeadline => 'Goal deadline';

  @override
  String get eventWarranty => 'Warranty ends';

  @override
  String eventWarrantyTitle(Object item) {
    return 'Warranty · $item';
  }

  @override
  String get eventJointAccount => 'Joint account';

  @override
  String get calendarPlan => 'Plan';

  @override
  String get calendarWeekView => 'Week view';

  @override
  String get calendarMonthView => 'Month view';

  @override
  String get calendarDay => 'Day';

  @override
  String get calendarUpcoming => 'Upcoming';

  @override
  String get calendarForecast => 'Forecast';

  @override
  String get calendarFormatMonth => 'Month';

  @override
  String get calendarFormatTwoWeeks => '2 weeks';

  @override
  String get calendarFormatWeek => 'Week';

  @override
  String get calendarQuietDay => 'A quiet day';

  @override
  String get calendarQuietDayHint => 'No due dates or transactions.';

  @override
  String get calendarRecorded => 'Recorded transactions';

  @override
  String get calendarNoEvents => 'No events in the next 90 days';

  @override
  String calendarMonthOutflows(Object amount) {
    return 'Outflows $amount';
  }

  @override
  String get calendarProjectedTitle => 'Projected cash · 60 days';

  @override
  String get calendarProjectedHint =>
      'Solid line: prudent estimate (maximum of to-be-defined expenses). Dashed: optimistic scenario.';

  @override
  String get calendarNoLiquid => 'No liquid accounts in this view';

  @override
  String calendarLowestPoint(Object amount, Object date) {
    return 'Lowest point: $amount on $date';
  }

  @override
  String eventBy(Object date) {
    return 'by $date';
  }

  @override
  String get eventRecorded => 'Recorded';

  @override
  String get eventToDefine => 'To define';

  @override
  String get scheduledUnavailable => 'Expense unavailable';

  @override
  String scheduledInMonth(Object month) {
    return 'During $month';
  }

  @override
  String get scheduledPastDate => 'Date passed';

  @override
  String get scheduledUncertainAmount => 'Amount to be defined';

  @override
  String get scheduledFixedAmount => 'Fixed amount';

  @override
  String get scheduledPrudent => 'Prudent estimate';

  @override
  String get scheduledToDecide => 'To decide';

  @override
  String get scheduledPaidBy => 'Paid by';

  @override
  String scheduledDaysBefore(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before',
      one: '1 day before',
      zero: 'On the day',
    );
    return '$_temp0';
  }

  @override
  String get scheduledRecordedTitle => 'Expense recorded';

  @override
  String scheduledUnderEstimate(Object amount) {
    return 'You spent $amount less than the prudent estimate.';
  }

  @override
  String scheduledOverEstimate(Object amount) {
    return 'You went $amount over the estimate: your budget is already updated.';
  }

  @override
  String get scheduledConvert => 'Turn the estimate into the real expense';

  @override
  String get scheduledMarkPaid => 'Record as paid';

  @override
  String get scheduledCancelConfirm => 'Cancel the expense?';

  @override
  String get scheduledCancelMessage =>
      'It won\'t be counted in forecasts any more (you can restore it).';

  @override
  String get scheduledCancel => 'Cancel expense';

  @override
  String get scheduledRestore => 'Restore to forecasts';

  @override
  String scheduledRecordedOn(Object date, Object amount) {
    return 'Recorded on $date for $amount';
  }

  @override
  String get scheduledDeleteConfirm => 'Delete permanently?';

  @override
  String get scheduledDeleteMessage => 'The planned expense will be removed.';

  @override
  String get scheduledFormRequired => 'Enter a title and an amount';

  @override
  String get scheduledFormEdit => 'Edit planned expense';

  @override
  String get scheduledFormNew => 'Plan an expense';

  @override
  String get scheduledFormHint =>
      'It will be set aside in the cash forecast and the budget.';

  @override
  String get scheduledFormWhat => 'What?';

  @override
  String get scheduledFormWhatHint => 'e.g. Summer trip, car service…';

  @override
  String scheduledFormRange(Object min, Object max) {
    return 'Estimated range: $min – $max';
  }

  @override
  String scheduledFormScale(Object max) {
    return 'Scale up to $max';
  }

  @override
  String get scheduledFormIncreaseScale => 'Increase scale';

  @override
  String scheduledFormEngineHint(Object max) {
    return 'The forecast engine sets aside the prudent estimate ($max) and will remind you to turn it into the real expense.';
  }

  @override
  String get scheduledFormWholeMonth => 'No exact date (whole month)';

  @override
  String get scheduledFormWholeMonthHint =>
      'E.g. \"in August\", with no exact day';

  @override
  String get scheduledFormAccount => 'Account it will come from (optional)';

  @override
  String get scheduledFormDontKnow => 'Not sure yet';

  @override
  String scheduledFormSplitRule(Object rule) {
    return 'Split using the $rule rule';
  }

  @override
  String get scheduledFormNotes => 'Notes (optional)';

  @override
  String get coupleInviteTooltip => 'Invite / couple code';

  @override
  String get coupleTabLedger => 'Balance';

  @override
  String inviteLinked(Object a, Object b) {
    return '$a and $b are linked';
  }

  @override
  String get inviteWaiting => 'Waiting for your partner to join';

  @override
  String get inviteCopied => 'Code copied';

  @override
  String get inviteCopy => 'Copy';

  @override
  String get inviteRegenerated => 'New code generated';

  @override
  String get inviteRegenerate => 'Regenerate';

  @override
  String get inviteCloudHint =>
      'Your partner needs to install FinCouple, choose \"Sync with your partner\" and join with this code.';

  @override
  String inviteLocalHint(Object mode) {
    return 'You\'re in $mode mode: pairing two phones needs Cloud mode (Settings → Cloud sync).';
  }

  @override
  String get ledgerNotPaired => 'Your partner hasn\'t joined yet';

  @override
  String get ledgerNotPairedHint =>
      'Share the invite code to start splitting expenses.';

  @override
  String get ledgerShowCode => 'Show code';

  @override
  String get ledgerSettleUp => 'Settle up';

  @override
  String ledgerLastSettlement(Object when, Object amount) {
    return 'Last settle-up: $when · $amount';
  }

  @override
  String ledgerMonthShared(Object month) {
    return '$month couple expenses';
  }

  @override
  String ledgerPaidBy(Object name) {
    return 'Paid by $name';
  }

  @override
  String get ledgerFromJoint => 'From the joint account';

  @override
  String get ledgerEmpty => 'No shared expenses from a personal account';

  @override
  String ledgerItemSettled(Object name, Object when) {
    return '$name settled up · $when';
  }

  @override
  String ledgerItemShared(Object payer, Object other, Object amount) {
    return 'Paid by $payer · $other\'s share $amount';
  }

  @override
  String get ledgerChooseAccount =>
      'Choose the account the transfer comes from';

  @override
  String get ledgerEvenTitle => 'All square!';

  @override
  String get ledgerEvenMessage => 'The settle-up transfer has been recorded.';

  @override
  String get ledgerPartialDone => 'Partial settle-up recorded';

  @override
  String ledgerSendsTransfer(Object debtor, Object creditor) {
    return '$debtor sends a transfer to $creditor.';
  }

  @override
  String ledgerFromAccountOf(Object name) {
    return 'From $name\'s account';
  }

  @override
  String ledgerToAccountOf(Object name) {
    return 'To $name\'s account';
  }

  @override
  String ledgerCreditorPrivate(Object name) {
    return '$name\'s accounts are private: the credit will be recorded without an account.';
  }

  @override
  String ledgerOnlyDebtor(Object name) {
    return 'Only $name can record the transfer from their own account.';
  }

  @override
  String get ledgerRecording => 'Recording…';

  @override
  String ledgerRecordTransfer(Object amount) {
    return 'Record $amount transfer';
  }

  @override
  String get shoppingAddHint => 'Add to the list…';

  @override
  String get shoppingEmpty => 'Empty list';

  @override
  String get shoppingEmptyHint =>
      'Whatever you add shows up on your partner\'s phone right away.';

  @override
  String shoppingAddedBy(Object name) {
    return 'by $name';
  }

  @override
  String get shoppingClearDone => 'Clear picked items';

  @override
  String get shoppingRecord => 'Record expense';

  @override
  String get wishlistEmpty => 'Your wishlist is empty';

  @override
  String get wishlistEmptyHint =>
      'Note down things for the home or gift ideas: they turn into a goal or an expense with one tap.';

  @override
  String wishlistCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wishes on the list',
      one: '1 wish on the list',
    );
    return '$_temp0';
  }

  @override
  String get wishlistDone => 'Fulfilled';

  @override
  String get wishlistFab => 'Wish';

  @override
  String wishlistSurpriseFor(Object name) {
    return 'Surprise gift for $name';
  }

  @override
  String wishlistAddedBy(Object name) {
    return 'Added by $name';
  }

  @override
  String get wishlistBecameGoal => 'Turned into a goal';

  @override
  String get wishlistBought => 'Bought';

  @override
  String get wishlistToGoal => 'Turn into a goal';

  @override
  String get wishlistRecordPurchase => 'Record purchase';

  @override
  String get wishlistNameRequired => 'Give the wish a name';

  @override
  String get wishlistNew => 'New wish';

  @override
  String get wishlistEdit => 'Edit wish';

  @override
  String get wishlistForUs => 'For us';

  @override
  String wishlistGiftFor(Object name) {
    return 'Gift for $name';
  }

  @override
  String wishlistHiddenFrom(Object name) {
    return '$name won\'t see this item.';
  }

  @override
  String get wishlistWhat => 'What would you like?';

  @override
  String get wishlistEstimate => 'Estimated cost';

  @override
  String get wishlistNotes => 'Notes or link (optional)';

  @override
  String wishlistEstimateValue(Object amount) {
    return 'Estimate: $amount';
  }

  @override
  String scanFailed(Object error) {
    return 'Scan failed: $error';
  }

  @override
  String get scanArchive => 'Archive';

  @override
  String get scanHeadline => 'Total, date, merchant and category in a moment';

  @override
  String get scanPrivacy =>
      'Text recognition runs entirely on your phone with Google ML Kit: free and private. You can always correct the data before saving.';

  @override
  String get scanTakePhoto => 'Take a photo';

  @override
  String get scanTakePhotoHint =>
      'Place the receipt on a dark, well-lit surface';

  @override
  String get scanGallery => 'Choose from gallery';

  @override
  String get scanGalleryHint =>
      'Screenshots of online invoices and receipts work too';

  @override
  String get scanReading => 'Reading the receipt…';

  @override
  String get scanReadingHint => 'Extracting total, date and merchant';

  @override
  String get scanCropTitle => 'Crop the receipt';

  @override
  String get scanCropDone => 'Done';

  @override
  String get receiptDefaultTitle => 'Receipt';

  @override
  String get reviewNothing => 'No scan to review';

  @override
  String get reviewTitle => 'Confirm receipt';

  @override
  String get reviewCheckFields => 'Check the amount and the account';

  @override
  String get reviewSavedTitle => 'Receipt archived';

  @override
  String reviewSavedWarranty(Object date) {
    return 'We\'ll remind you when the warranty ends on $date.';
  }

  @override
  String reviewSavedAmount(Object amount, Object account) {
    return '$amount recorded on $account.';
  }

  @override
  String get reviewSaving => 'Archiving the receipt…';

  @override
  String get reviewNotRecognized => 'Text not recognized';

  @override
  String get reviewRecognized => 'Data recognized';

  @override
  String get reviewManual =>
      'Enter the data by hand: the photo is archived anyway.';

  @override
  String reviewConfidence(Object percent) {
    return 'Confidence $percent · check before saving.';
  }

  @override
  String reviewSuggestedCategory(Object category) {
    return 'Category (suggested: $category)';
  }

  @override
  String get reviewWarranty => 'Warranty reminder';

  @override
  String get reviewWarrantySuggested =>
      'Looks like a product with a legal warranty';

  @override
  String get reviewWarrantyHint => 'Electronics, appliances…';

  @override
  String reviewMonths(Object months) {
    return '$months months';
  }

  @override
  String reviewWarrantyExpiry(Object date) {
    return 'Expires: $date';
  }

  @override
  String get reviewSave => 'Save expense and receipt';

  @override
  String get reviewRawText => 'Recognized text';

  @override
  String get reviewCloudNote =>
      'The compressed photo stays locally on this device; amount, merchant, OCR text and warranty sync with your partner via Firestore.';

  @override
  String get receiptTotal => 'Total';

  @override
  String get receiptMerchant => 'Merchant';

  @override
  String get reviewDateMissing => 'Date not found: set to today';

  @override
  String get reviewDateRead => 'Date read from the receipt';

  @override
  String get reviewWhichAccount => 'Which account did you pay from?';

  @override
  String get receiptUnavailable => 'Receipt unavailable';

  @override
  String get receiptPhotoUnavailable => 'Photo not available on this phone';

  @override
  String get receiptLoadingPhoto => 'Loading the photo…';

  @override
  String get receiptArchivedBy => 'Archived by';

  @override
  String receiptWarrantyMonths(Object months) {
    return '$months-month warranty';
  }

  @override
  String get receiptExpired => 'Expired';

  @override
  String receiptExpiresOn(Object date) {
    return 'Expires on $date';
  }

  @override
  String receiptLinkedTx(Object title, Object account) {
    return 'Linked transaction: $title · $account';
  }

  @override
  String get receiptOcrText => 'OCR text';

  @override
  String get receiptDeleteConfirm => 'Delete the receipt?';

  @override
  String get receiptDeleteMessage =>
      'The linked transaction will stay in your history.';

  @override
  String get receiptDelete => 'Delete receipt';

  @override
  String get receiptsSearchHint => 'Search merchant, product, date…';

  @override
  String receiptsWarrantiesExpiring(Object count) {
    return 'Warranties ($count expiring)';
  }

  @override
  String get receiptsWithWarranty => 'With warranty';

  @override
  String get receiptsEmpty => 'Empty archive';

  @override
  String get receiptsEmptyHint =>
      'Scan your first receipt: it will be saved here with its warranty.';

  @override
  String receiptsWarrantyExpiring(Object when) {
    return 'Warranty expiring $when';
  }

  @override
  String get receiptsWarrantyExpired => 'Warranty expired';

  @override
  String get exportPeriodMonth => 'This month';

  @override
  String get exportPeriodThreeMonths => 'Last 3 months';

  @override
  String get exportPeriodYear => 'This year';

  @override
  String get exportPeriodAll => 'All history';

  @override
  String get exportColDate => 'Date';

  @override
  String get exportColType => 'Type';

  @override
  String get exportColSubcategory => 'Subcategory';

  @override
  String get exportColSplit => 'Split';

  @override
  String exportColShare(Object name) {
    return '$name\'s share';
  }

  @override
  String get exportColFixed => 'Fixed';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get exportSheetTransactions => 'Transactions';

  @override
  String get exportSheetMonthly => 'Monthly';

  @override
  String get exportSheetCategories => 'Categories';

  @override
  String get exportSheetAccounts => 'Accounts';

  @override
  String get exportColMonth => 'Month';

  @override
  String get exportColFixedPlural => 'Fixed';

  @override
  String get exportColVariable => 'Variable';

  @override
  String get exportColSavings => 'Savings';

  @override
  String get exportColSavingsRate => 'Savings rate';

  @override
  String get exportColRate => 'Rate';

  @override
  String get exportColShareOfExpenses => '% of expenses';

  @override
  String get exportColShareOfIncome => '% of income';

  @override
  String get exportColGoal => 'Goal';

  @override
  String get exportColSaved => 'Saved';

  @override
  String get exportColProgress => 'Progress';

  @override
  String get exportColOwner => 'Owner';

  @override
  String get exportColVisibility => 'Visibility';

  @override
  String get exportColBalance => 'Balance';

  @override
  String get exportPdfTitle => 'FinCouple report';

  @override
  String get exportPdfHeader => 'FinCouple - Financial report';

  @override
  String exportPdfFooter(Object date, Object page, Object pages) {
    return 'Generated on $date - page $page/$pages';
  }

  @override
  String exportPdfPeriod(Object from, Object to) {
    return 'Period: $from - $to';
  }

  @override
  String get exportVariableCosts => 'Variable costs';

  @override
  String get exportFixedShare => 'Fixed / total';

  @override
  String get exportPdfByCategory => 'Spending by category';

  @override
  String get exportPdfMonthly => 'Monthly trend';

  @override
  String exportPdfTruncated(Object count) {
    return 'Last $count transactions: the full list is in the CSV or Excel export.';
  }

  @override
  String exportShareSubject(Object period) {
    return 'FinCouple report · $period';
  }

  @override
  String exportShareTitle(Object format) {
    return 'Export $format';
  }

  @override
  String get analyticsScreenTitle => 'Insights & reports';

  @override
  String exportPrintFailed(Object error) {
    return 'Printing unavailable: $error';
  }

  @override
  String exportFailed(Object error) {
    return 'Export failed: $error';
  }

  @override
  String get exportTitle => 'Export data';

  @override
  String exportScope(Object scope) {
    return 'Scope: $scope · only data you can see';
  }

  @override
  String get exportPrint => 'PDF preview & print';

  @override
  String get exportPrintHint => 'Native print dialog (AirPrint / Android)';

  @override
  String get exportCsvHint => 'Delimited text that opens in Excel and Numbers';

  @override
  String get exportXlsxHint =>
      'Sheets: Transactions, Monthly, Categories, Goals, Accounts';

  @override
  String get exportPdfHint =>
      'Formatted report with KPIs, categories and transactions';

  @override
  String get analyticsFixedVsVariable => 'Fixed vs variable spending';

  @override
  String analyticsFixedAmount(Object amount, Object percent) {
    return 'Fixed $amount ($percent)';
  }

  @override
  String analyticsVariableAmount(Object amount) {
    return 'Variable $amount';
  }

  @override
  String analyticsInvested(Object amount) {
    return 'Invested and set aside: $amount';
  }

  @override
  String get analyticsWhereMoneyGoes => 'Where the money goes';

  @override
  String get analyticsWhereMoneyGoesHint =>
      'Each category\'s share of the month\'s spending and income';

  @override
  String get analyticsNoExpenses => 'No spending this month';

  @override
  String get analyticsLastSixMonths => 'Last 6 months';

  @override
  String get analyticsVsPrevious => 'Compared with the previous month';

  @override
  String get analyticsTopMerchants => 'Top merchants';

  @override
  String analyticsShares(Object expenses, Object income) {
    return '$expenses of spending · $income of income';
  }

  @override
  String get analyticsNew => 'new';

  @override
  String get demoAccBrokerage => 'Investment account';

  @override
  String get demoAccCarLoan => 'Car loan';

  @override
  String get demoIncomeLessons => 'Private lessons';

  @override
  String get demoRent => 'Rent';

  @override
  String get demoUtilities => 'Electricity and gas';

  @override
  String get demoFiber => 'Fiber internet';

  @override
  String get demoPhone => 'Phone';

  @override
  String get demoCarInsurance => 'Car insurance';

  @override
  String get demoHouseShare => 'Household account contribution';

  @override
  String get demoEtfPlan => 'World ETF plan';

  @override
  String get demoCarLoanPayment => 'Car loan payment';

  @override
  String get demoSavingsTransfer => 'Savings transfer';

  @override
  String get demoGoalCar => 'Used car with no loan';

  @override
  String get demoGoalEmergency => 'Couple emergency fund';

  @override
  String get demoGoalHouse => 'House deposit';

  @override
  String get demoGoalPhoto => 'Photography course';

  @override
  String get demoGoalBike => 'Road bike';

  @override
  String get demoGoalAnniversary => 'Anniversary gift';

  @override
  String get demoGoalGreece => 'Holiday in Greece';

  @override
  String get demoLocalMarket => 'Neighborhood market';

  @override
  String get demoSushiDelivery => 'Sushi delivery';

  @override
  String get demoPharmacy => 'Town pharmacy';

  @override
  String get demoAtm => 'ATM withdrawal';

  @override
  String get demoCardTopUp => 'Card top-up';

  @override
  String get demoPacRevaluation => 'Investment revaluation';

  @override
  String get demoMarketValueNote => 'Market value updated';

  @override
  String get demoMonthEndSettle => 'End-of-month settle-up';

  @override
  String get demoWasher => '9 kg class A washing machine';

  @override
  String get demoHeadphones => 'Bluetooth headphones';

  @override
  String get demoSummerTrip => 'Summer trip to Apulia';

  @override
  String get demoSummerTripNote => 'Not booked yet: flight + farmhouse';

  @override
  String get demoMomGift => 'Mom\'s birthday gift';

  @override
  String get demoAnniversaryDinner => 'Anniversary dinner';

  @override
  String get demoCarService => 'Car inspection';

  @override
  String get demoDentist => 'Dentist (cleaning + filling)';

  @override
  String get demoCarTax => 'Car road tax';

  @override
  String get demoBoiler => 'Boiler service';

  @override
  String get demoRobotVacuum => 'Robot vacuum';

  @override
  String get demoRobotVacuumNote => 'With laser mapping';

  @override
  String get demoEspresso => 'Espresso machine';

  @override
  String get demoSofa => 'New living-room sofa';

  @override
  String get demoForMarcoBirthday => 'For Marco\'s birthday';

  @override
  String get demoSpaWeekend => 'Spa weekend';

  @override
  String get demoSurpriseGiulia => 'A surprise for Giulia';

  @override
  String get demoDetergent => 'Laundry detergent';

  @override
  String get demoBakingPaper => 'Baking paper';

  @override
  String get demoCoffeeBeans => 'Coffee beans';

  @override
  String get demoOliveOil => 'Extra virgin olive oil';

  @override
  String get demoBread => 'Wholemeal bread';

  @override
  String get languageDemoTitle => 'Translate the demo data too?';

  @override
  String get languageDemoMessage =>
      'The sample data was created in another language: it can be regenerated in the language you just picked.';

  @override
  String get instrumentEtf => 'ETF';

  @override
  String get instrumentStock => 'Stock';

  @override
  String get instrumentBond => 'Bond';

  @override
  String get instrumentCrypto => 'Crypto / ETC';

  @override
  String get instrumentFund => 'Fund';

  @override
  String get instrumentOther => 'Other';

  @override
  String get marketOpen => 'Market open';

  @override
  String get marketPre => 'Pre-market';

  @override
  String get marketAfterHours => 'After hours';

  @override
  String get marketClosed => 'Market closed';

  @override
  String get marketUnknown => 'No live quote';

  @override
  String get portfolioTitle => 'Portfolio';

  @override
  String get portfolioHoldingsValue => 'Holdings value';

  @override
  String get portfolioCash => 'Uninvested cash';

  @override
  String get portfolioCashAdjust => 'Update cash';

  @override
  String get portfolioCashAdjustHint =>
      'Enter the cash available in the account: the difference is recorded as an adjustment.';

  @override
  String get portfolioCashUpdated => 'Cash updated';

  @override
  String get portfolioTotal => 'Total account value';

  @override
  String get portfolioToday => 'Today';

  @override
  String get portfolioGain => 'Unrealized gain';

  @override
  String get portfolioCostBasis => 'Cost basis';

  @override
  String get portfolioEmptyTitle => 'No holdings yet';

  @override
  String get portfolioEmptyMessage =>
      'Add ETFs, stocks, bonds or crypto: the account value will follow market prices.';

  @override
  String get portfolioAdd => 'Add holding';

  @override
  String portfolioUpdatedAt(Object time) {
    return 'Prices as of $time';
  }

  @override
  String get portfolioRefreshing => 'Updating prices…';

  @override
  String get portfolioStale =>
      'Prices not updated: showing the last saved price.';

  @override
  String get portfolioRateLimited =>
      'Too many requests to market data sources: retrying in a few minutes.';

  @override
  String portfolioBalanceOnlyNote(Object name) {
    return '$name\'s balance-only account: you see the total value, not the holdings.';
  }

  @override
  String portfolioPositions(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count holdings',
      one: '1 holding',
    );
    return '$_temp0';
  }

  @override
  String get portfolioSourceManual => 'Manual price';

  @override
  String get portfolioSourceCost => 'At cost';

  @override
  String get portfolioSourceNone => 'No price';

  @override
  String get portfolioFxMissing => 'FX rate unavailable';

  @override
  String get portfolioLiveData => 'Prices: Yahoo Finance, ECB, CoinGecko';

  @override
  String get portfolioQuantity => 'Quantity';

  @override
  String get portfolioQuantityBondHint => 'Bonds: nominal value (e.g. 10,000)';

  @override
  String get portfolioAvgCost => 'Average cost per unit';

  @override
  String get portfolioAvgCostShort => 'Avg cost';

  @override
  String get portfolioAvgCostHint =>
      'Optional, in euros per unit (fees included): used to compute gains.';

  @override
  String get portfolioBondPriceHint => 'Bonds: price as % of par (e.g. 98.45)';

  @override
  String get portfolioPrice => 'Price';

  @override
  String portfolioPriceInEur(Object price) {
    return '≈ $price in euros';
  }

  @override
  String get portfolioMarketValue => 'Market value';

  @override
  String portfolioQuantityValue(Object quantity) {
    return '$quantity units';
  }

  @override
  String get holdingSearchHint => 'Search by name, ticker or ISIN';

  @override
  String get holdingSearchEmpty =>
      'No results: you can enter the holding manually.';

  @override
  String get holdingSearchError =>
      'Search unavailable: check your connection or enter the ticker manually.';

  @override
  String get holdingSearchSearching => 'Searching…';

  @override
  String get holdingManualEntry => 'Enter manually';

  @override
  String get holdingSymbol => 'Ticker / Symbol';

  @override
  String get holdingSymbolHint =>
      'E.g. VWCE.DE, SWDA.MI, AAPL, BTC-EUR (blank if not quoted online)';

  @override
  String get holdingName => 'Instrument name';

  @override
  String get holdingType => 'Type';

  @override
  String get holdingCurrency => 'Quote currency';

  @override
  String get holdingManualPrice => 'Current price (manual)';

  @override
  String get holdingManualPriceHint =>
      'Used when the instrument has no online quote';

  @override
  String get holdingDeductCash => 'Deduct the cost from the account\'s cash';

  @override
  String get holdingDeductCashHint =>
      'Cash goes down by the cost (quantity × average cost) and the account total stays the same. Turn off if the holding wasn\'t part of the balance.';

  @override
  String get holdingNew => 'New holding';

  @override
  String get holdingEdit => 'Edit holding';

  @override
  String holdingSaved(Object name) {
    return '$name added to the portfolio';
  }

  @override
  String get holdingUpdated => 'Holding updated';

  @override
  String holdingDeleteConfirm(Object name) {
    return 'Delete $name?';
  }

  @override
  String get holdingDeleteMessage =>
      'The holding leaves the portfolio. Recorded trades stay in the account\'s activity.';

  @override
  String get holdingDeleted => 'Holding deleted';

  @override
  String get holdingErrorName => 'Enter the instrument name or ticker';

  @override
  String get holdingErrorQuantity => 'Enter a quantity greater than zero';

  @override
  String get holdingErrorCurrency => 'Invalid currency (e.g. EUR, USD)';

  @override
  String holdingErrorDuplicate(Object symbol) {
    return '$symbol is already in the portfolio: use \"Buy\" to add to it.';
  }

  @override
  String get holdingBuy => 'Buy';

  @override
  String get holdingSell => 'Sell';

  @override
  String get holdingPosition => 'Your position';

  @override
  String get holdingTrades => 'Trades';

  @override
  String get holdingNoTrades => 'No trades recorded';

  @override
  String get holdingLastPrice => 'Last price';

  @override
  String tradeBuyTitle(Object name) {
    return 'Buy · $name';
  }

  @override
  String tradeSellTitle(Object name) {
    return 'Sell · $name';
  }

  @override
  String get tradeQuantity => 'Units';

  @override
  String tradeAvailable(Object quantity) {
    return 'Available: $quantity';
  }

  @override
  String get tradeSellAll => 'Sell all';

  @override
  String get tradePrice => 'Price per unit (€)';

  @override
  String get tradeFees => 'Fees (€)';

  @override
  String get tradeTotalBuy => 'Total to pay';

  @override
  String get tradeTotalSell => 'Net proceeds';

  @override
  String get tradeFunding => 'Funded from';

  @override
  String get tradeFundingCash => 'Account cash';

  @override
  String tradeFundingTransferHint(Object account) {
    return 'A transfer from $account is recorded too';
  }

  @override
  String get tradeErrorQuantity => 'Invalid quantity';

  @override
  String tradeErrorTooMany(Object quantity) {
    return 'You can sell at most $quantity units';
  }

  @override
  String get tradeErrorPrice => 'Enter the price per unit';

  @override
  String tradeSavedBuy(Object quantity, Object name) {
    return 'Purchase recorded: $quantity units of $name';
  }

  @override
  String tradeSavedSell(Object quantity, Object name) {
    return 'Sale recorded: $quantity units of $name';
  }

  @override
  String tradeRealizedGain(Object amount) {
    return 'Realized gain: $amount';
  }

  @override
  String tradeMarketPrice(Object price) {
    return 'Market price: $price';
  }

  @override
  String tradeBuyMerchant(Object name) {
    return 'Buy $name';
  }

  @override
  String tradeSellMerchant(Object name) {
    return 'Sell $name';
  }

  @override
  String tradeNote(Object quantity, Object price) {
    return '$quantity units × $price';
  }

  @override
  String tradeTransferMerchant(Object name) {
    return 'Transfer to buy $name';
  }

  @override
  String get txKindBuy => 'Units bought';

  @override
  String get txKindSell => 'Units sold';

  @override
  String get accountBalanceNow => 'Current balance';

  @override
  String get accountRecent => 'Recent account activity';

  @override
  String get accountNoActivity => 'No activity on this account';

  @override
  String get accountNotFound => 'Account unavailable';

  @override
  String get accountsOverviewTitle => 'Your accounts';

  @override
  String get accountsOverviewMine => 'My accounts';

  @override
  String get privacyOnlyYou => 'Only you can see it';

  @override
  String privacyPartnerSeesTotal(Object name) {
    return '$name sees the balance only';
  }

  @override
  String privacyPartnerSeesAll(Object name) {
    return '$name can see it too';
  }

  @override
  String get privacyJoint => 'Couple account';

  @override
  String get privacyYouSeeTotal => 'You see the balance only';

  @override
  String get privacySharedWithYou => 'Shared with you';

  @override
  String get salaryDayTitle => 'Payday!';

  @override
  String salaryDayTitleOf(Object name) {
    return '$name\'s payday!';
  }

  @override
  String salaryConfirmPrompt(Object account) {
    return 'Confirm the net amount credited to $account.';
  }

  @override
  String get salaryExpected => 'Expected net';

  @override
  String salaryConfirmAmount(Object amount) {
    return 'Confirm $amount';
  }

  @override
  String get salaryLater => 'Later';

  @override
  String salaryAnticipated(Object day) {
    return 'Credit brought forward to $day: payday falls on a weekend or holiday.';
  }

  @override
  String salaryWaiting(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Waiting for $days days',
      one: 'Waiting for 1 day',
    );
    return '$_temp0';
  }

  @override
  String salarySheetTitle(Object month) {
    return '$month salary';
  }

  @override
  String get salaryAmountLabel => 'Net amount credited';

  @override
  String get salaryAccountLabel => 'Credited to';

  @override
  String salaryCreditDate(Object day) {
    return 'Credited on $day';
  }

  @override
  String salaryExtrasIncluded(Object extras) {
    return 'Includes $extras';
  }

  @override
  String salaryDelta(Object delta) {
    return '$delta vs expected';
  }

  @override
  String get salaryDeltaHint =>
      'Overtime, bonus, refunds or deductions? Just edit the amount.';

  @override
  String get salaryNotReceived => 'Not received';

  @override
  String get salaryNotReceivedConfirm => 'Mark the salary as not received?';

  @override
  String get salaryNotReceivedMessage =>
      'This month the salary counts as zero and any automatically recorded credit is removed.';

  @override
  String get salaryConfirmed =>
      'Salary confirmed: free budget and investing capacity updated';

  @override
  String get salaryMarkedMissing => 'Salary marked as not received';

  @override
  String get salaryConfirmedBadge => 'Confirmed';

  @override
  String get salaryMissingBadge => 'Not received';

  @override
  String get salaryPendingBadge => 'To confirm';

  @override
  String salaryBudgetDetail(Object day) {
    return 'Confirmed · credited on $day';
  }

  @override
  String get salaryBudgetMissing => 'Not received this month';

  @override
  String salaryMerchantWithExtras(Object label, Object extras) {
    return '$label + $extras';
  }

  @override
  String get salaryErrorAccount => 'Choose the account it was credited to';

  @override
  String salaryMonthStatus(Object month, Object status) {
    return '$month: $status';
  }

  @override
  String notifSalaryBody(Object amount) {
    return 'Confirm the net amount credited (expected $amount).';
  }

  @override
  String get notifSalaryReminderTitle => 'Salary to confirm';

  @override
  String notifSalaryReminderBody(Object label, Object month) {
    return '$label for $month: tap to confirm the actual amount.';
  }

  @override
  String get homeSectionActions => 'To do';

  @override
  String get homeSectionAccounts => 'Accounts & couple';

  @override
  String get homeShortcuts => 'Shortcuts';

  @override
  String get homeRefreshed => 'Data refreshed';

  @override
  String get homeQuotesFailed => 'Data refreshed, prices unavailable';

  @override
  String monthCloseTitle(Object month) {
    return '$month close';
  }

  @override
  String monthCloseInProgress(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
      zero: 'Last day of the month',
    );
    return '$_temp0';
  }

  @override
  String get monthCloseIncome => 'Actual income';

  @override
  String get monthCloseExpenses => 'Spending';

  @override
  String get monthCloseSaved => 'Saved';

  @override
  String monthCloseSavingsRate(Object rate) {
    return 'Savings rate $rate';
  }

  @override
  String monthCloseOverspent(Object amount) {
    return 'Spending above income by $amount';
  }

  @override
  String get monthCloseTopCategories => 'Where the money went';

  @override
  String get monthCloseNoData => 'No activity yet this month';

  @override
  String get txFilterPerson => 'Person';

  @override
  String get txFilterType => 'Type';

  @override
  String get txTypePersonal => 'Personal';

  @override
  String get txTypeCouple => 'Couple';

  @override
  String get txTypeTransfer => 'Transfers';

  @override
  String get txTypeIncome => 'Income';

  @override
  String get txTypeInvest => 'Investments';

  @override
  String txFiltersActive(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active filters',
      one: '1 active filter',
    );
    return '$_temp0';
  }

  @override
  String txResults(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get txEditFromDetail => 'Manage this entry from its detail page';

  @override
  String get txPersonalTitle => 'Personal expense';

  @override
  String get txPersonalDesc => 'Yours only: not in \"Who owes what\"';

  @override
  String get txCoupleTitle => 'Couple expense';

  @override
  String txCoupleDesc(Object name) {
    return 'Split with $name: goes into \"Who owes what\"';
  }

  @override
  String get txTransferHint =>
      'Moves money between two accounts: it counts neither as income nor as spending.';

  @override
  String get scheduledDeleted => 'Scheduled expense deleted';

  @override
  String get tradeRealizedLabel => 'Realized gain';

  @override
  String get accountTransferFrom => 'Transfer';

  @override
  String accountSplitCash(Object cash, Object holdings) {
    return 'Cash $cash · Holdings $holdings';
  }

  @override
  String get accountSeeActivity => 'All account activity';

  @override
  String monthCloseExpected(Object amount) {
    return '+$amount expected';
  }

  @override
  String monthCloseAwaiting(Object amount) {
    return 'Expected income still to come: $amount';
  }

  @override
  String get errorAccountNotFound => 'Account not found';

  @override
  String marketErrorNoPrice(Object symbol) {
    return 'No price for $symbol';
  }

  @override
  String get marketErrorInvalidResponse => 'Invalid market response';

  @override
  String get marketErrorUnreachable => 'Market source unreachable';

  @override
  String get marketErrorRateLimit =>
      'Too many requests, try again in a few minutes';

  @override
  String get marketErrorTimeout => 'Request timed out';

  @override
  String get marketErrorOffline => 'Network unavailable';

  @override
  String reminderBudgetExceededTitle(Object category) {
    return '$category budget exceeded';
  }

  @override
  String reminderBudgetNearTitle(Object category) {
    return '$category budget almost full';
  }

  @override
  String reminderBudgetMessage(Object spent, Object limit) {
    return 'Spent $spent of $limit this month';
  }

  @override
  String get budgetsSectionTitle => 'Monthly budgets';

  @override
  String get budgetsAdd => 'Add budget';

  @override
  String get budgetsEdit => 'Edit budget';

  @override
  String get budgetsEmptyTitle => 'No monthly limits set';

  @override
  String get budgetsEmptyMessage =>
      'Set a monthly cap for categories you want to keep in check, like Groceries or Dining.';

  @override
  String get budgetsMonthlyLimit => 'Monthly limit';

  @override
  String get budgetsScopeCouple => 'Couple budget';

  @override
  String get budgetsScopePersonal => 'Personal budget';

  @override
  String get budgetsPrivateTitle => 'Only visible to you';

  @override
  String get budgetsPrivateSubtitle =>
      'Your partner won\'t see this personal budget';

  @override
  String budgetsRemaining(Object amount) {
    return '$amount left';
  }

  @override
  String budgetsOver(Object amount) {
    return 'Over by $amount';
  }

  @override
  String budgetsOfLimit(Object spent, Object limit) {
    return '$spent of $limit';
  }

  @override
  String get budgetsSaved => 'Budget saved';

  @override
  String get budgetsDeleted => 'Budget removed';

  @override
  String get budgetsAllUsed => 'You already have a budget for every category.';

  @override
  String budgetsSummaryOver(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgets exceeded',
      one: '1 budget exceeded',
    );
    return '$_temp0';
  }

  @override
  String get budgetsSummaryOnTrack => 'All budgets on track';

  @override
  String get insightsSectionTitle => 'Highlights';

  @override
  String insightVsPrevMonth(Object delta) {
    return '$delta vs last mo.';
  }

  @override
  String insightCategorySpikeTitle(Object category) {
    return '$category above average';
  }

  @override
  String insightCategorySpikeBody(Object delta, Object avg) {
    return '+$delta vs your 3-month average ($avg)';
  }

  @override
  String insightCategorySavedTitle(Object category) {
    return 'Saved on $category';
  }

  @override
  String insightCategorySavedBody(Object delta, Object avg) {
    return '−$delta vs your 3-month average ($avg)';
  }

  @override
  String get insightSavingsUpTitle => 'Savings rate climbing';

  @override
  String insightSavingsUpBody(Object points) {
    return '+$points percentage points vs last month';
  }

  @override
  String get insightSavingsDownTitle => 'Savings rate lower';

  @override
  String insightSavingsDownBody(Object points) {
    return '−$points percentage points vs last month';
  }

  @override
  String get analyticsTapCategoryHint => 'Tap a category to inspect activity';

  @override
  String get analyticsTotalSpent => 'Total spent';

  @override
  String get jointFundingTitle => 'Joint account funding';

  @override
  String jointFundingSubtitle(Object account) {
    return 'Monthly fixed bills on $account';
  }

  @override
  String get jointFundingMonthlyNeed => 'Monthly need';

  @override
  String jointFundingOfTarget(Object paid, Object target) {
    return '$paid / $target';
  }

  @override
  String get jointFundingDone => 'Share covered';

  @override
  String jointFundingRemaining(Object amount) {
    return '$amount left';
  }

  @override
  String jointFundingTransferCta(Object amount) {
    return 'Transfer $amount';
  }

  @override
  String get jointFundingAllCovered => 'Joint account funded for this month';

  @override
  String get portfolioAllocationTitle => 'Portfolio allocation';

  @override
  String get portfolioCashSlice => 'Cash';

  @override
  String get portfolioCurrencyExposure => 'Currency exposure';

  @override
  String get portfolioMetricToday => 'Today';

  @override
  String get portfolioMetricTotal => 'Total P&L';

  @override
  String portfolioWeight(Object percent) {
    return '$percent of portfolio';
  }

  @override
  String monthCloseRecapTitle(Object month) {
    return '$month recap';
  }

  @override
  String get monthCloseChecklistTitle => 'Month-end checklist';

  @override
  String get monthCloseCheckSalariesOk => 'Monthly salaries confirmed';

  @override
  String monthCloseCheckSalariesPending(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count salaries to confirm',
      one: '1 salary to confirm',
    );
    return '$_temp0';
  }

  @override
  String get monthCloseCheckLedgerEven => 'Couple balance settled';

  @override
  String monthCloseCheckLedgerOpen(Object amount) {
    return 'Open couple balance of $amount';
  }

  @override
  String get monthCloseOpenAnalytics => 'Open full analytics';

  @override
  String get monthCloseExportPdf => 'Share PDF report';

  @override
  String get recurringSummaryTitle => 'Active monthly commitments';

  @override
  String recurringAnnualTotal(Object amount) {
    return '$amount / year';
  }

  @override
  String get recurringFixedBills => 'Fixed bills';

  @override
  String get recurringSubscriptions => 'Subscriptions';

  @override
  String get recurringAutoPac => 'Savings & PAC';

  @override
  String recurringIncomeShare(Object percent) {
    return '$percent of monthly income';
  }

  @override
  String txYourShare(Object amount) {
    return 'Your share $amount';
  }

  @override
  String txPartnerShare(Object name, Object amount) {
    return '$name\'s share $amount';
  }

  @override
  String get txDuplicate => 'Duplicate';

  @override
  String get txSwapAccounts => 'Swap accounts';

  @override
  String get txResetFilters => 'Reset filters';

  @override
  String get txPickAnyMonth => 'Choose month…';

  @override
  String get whatIfApplyToGoal => 'Apply to goal';

  @override
  String whatIfApplied(Object amount) {
    return 'Monthly plan updated to $amount';
  }

  @override
  String get goalWithdrawAll => 'Withdraw all';

  @override
  String get goalRemaining => 'Remaining';

  @override
  String get shoppingItemRemoved => 'Item removed';

  @override
  String shoppingCleared(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count completed items removed',
      one: '1 completed item removed',
    );
    return '$_temp0';
  }

  @override
  String get themePreviewMerchant => 'Grocery store';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get calendarPrevMonth => 'Previous month';

  @override
  String get calendarNextMonth => 'Next month';

  @override
  String get calendarPrudentialSeries => 'Prudential';

  @override
  String get calendarOptimisticSeries => 'Optimistic';

  @override
  String get holdingMoreActions => 'Instrument actions';

  @override
  String get cloudShowPassword => 'Show password';

  @override
  String get cloudHidePassword => 'Hide password';

  @override
  String get securityNotifDenied => 'Allow notifications in device settings';

  @override
  String get importTitle => 'Import bank statement';

  @override
  String get importSubtitle =>
      'Load a CSV or Excel (.xlsx) file exported from your bank';

  @override
  String get importStepAccount => 'Destination account';

  @override
  String get importSelectFile => 'Choose CSV or Excel file';

  @override
  String get importSelectFileHint =>
      'Separators, Italian/international dates and amounts detected automatically';

  @override
  String get importPasteCsv => 'Paste CSV text';

  @override
  String get importPasteCsvHint =>
      'Handy if you copied rows directly from online banking';

  @override
  String get importUseSample => 'Try with sample statement';

  @override
  String get importAnalyze => 'Analyze rows';

  @override
  String importParseError(Object error) {
    return 'Unable to read file: $error';
  }

  @override
  String get importEmptyResult =>
      'No valid transactions found in this file. Check the columns or format.';

  @override
  String importSummary(num selected, num duplicates) {
    return '$selected selected · $duplicates duplicates skipped';
  }

  @override
  String importFilterAll(num count) {
    return 'All ($count)';
  }

  @override
  String importFilterSelected(num count) {
    return 'Selected ($count)';
  }

  @override
  String importFilterDuplicates(num count) {
    return 'Duplicates ($count)';
  }

  @override
  String get importDuplicatesBadge => 'Already in account';

  @override
  String get importPossibleDuplicateBadge => 'Possible duplicate';

  @override
  String get importInFileDuplicateBadge => 'Duplicate in file';

  @override
  String importDuplicateMatchHint(Object title, Object date) {
    return 'Similar to \"$title\" on $date';
  }

  @override
  String get importShareExpensesToggle =>
      'Mark expenses as shared with partner';

  @override
  String get importShareExpensesHint =>
      'Included in \"Who owes whom\" using your active split rule';

  @override
  String importColumnsToggle(Object format) {
    return 'Adjust columns ($format)';
  }

  @override
  String get importColDate => 'Date column';

  @override
  String get importColDescription => 'Description column';

  @override
  String get importColAmount => 'Amount column';

  @override
  String importCta(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count transactions',
      one: 'Import 1 transaction',
    );
    return '$_temp0';
  }

  @override
  String importSuccess(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions imported',
      one: '1 transaction imported',
    );
    return '$_temp0';
  }

  @override
  String get importQuickAction => 'Import statement';

  @override
  String get importSelectAll => 'Select new';

  @override
  String get importDeselectAll => 'Clear all';

  @override
  String get importEditRowTitle => 'Edit imported row';

  @override
  String get importKindExpense => 'Expense';

  @override
  String get importKindIncome => 'Income';

  @override
  String get importAccountAction => 'Import CSV/Excel';

  @override
  String get importDataCardTitle => 'Import bank statement';

  @override
  String get importDataCardHint =>
      'Bank CSV or Excel (.xlsx) with duplicate detection and smart categories';

  @override
  String get importChangeFile => 'Change file';

  @override
  String get widgetSafeToday => 'Safe today';

  @override
  String get widgetLeftMonth => 'This month';

  @override
  String get widgetCoupleEven => 'All settled';

  @override
  String widgetCoupleOwes(Object from, Object to) {
    return '$from owes $to';
  }

  @override
  String get widgetQuickExpense => 'Expense';

  @override
  String get widgetHideAmountsTitle => 'Mask amounts in widgets';

  @override
  String get widgetHideAmountsHint =>
      'Hide figures in Home Screen widgets even when Privacy Eye is off';

  @override
  String get pdfMonthlyTitle => 'Monthly couple report';

  @override
  String pdfMonthlySubtitle(Object month) {
    return 'Income, categories, budgets, settlement and net worth for $month';
  }

  @override
  String get pdfMonthlyShare => 'Share PDF';

  @override
  String get pdfMonthlyPreview => 'Preview';

  @override
  String get pdfSectionBudgets => 'Monthly category budgets';

  @override
  String get pdfSectionLedger => 'Partner settlement (Who owes whom)';

  @override
  String get pdfSectionNetWorth => 'Net worth snapshot';

  @override
  String get pdfSectionPortfolio => 'Investment portfolio summary';

  @override
  String get pdfBudgetStatusOk => 'On track';

  @override
  String get pdfBudgetStatusWarn => 'Near limit';

  @override
  String get pdfBudgetStatusOver => 'Exceeded';

  @override
  String get pdfLedgerPaidThisMonth => 'Couple expenses paid in period';

  @override
  String get pdfLedgerBalance => 'Current balance';

  @override
  String pdfJointFundingLine(Object account, Object paid, Object target) {
    return 'Joint account $account: $paid transferred of $target estimated';
  }

  @override
  String get pdfNetWorthLiquidity => 'Liquidity';

  @override
  String get pdfNetWorthGoals => 'Savings goals';

  @override
  String get pdfNetWorthInvestments => 'Investments';

  @override
  String get pdfNetWorthDebts => 'Debts';

  @override
  String get pdfNetWorthTotal => 'Net worth';

  @override
  String pdfPortfolioSummary(Object value, Object cost, Object gain) {
    return 'Value $value · Cost $cost · P/L $gain';
  }

  @override
  String get pdfColCategory => 'Category';

  @override
  String get pdfColSpent => 'Spent';

  @override
  String get pdfColLimit => 'Limit';

  @override
  String get pdfColStatus => 'Status';

  @override
  String get pdfColDelta => 'Remaining';

  @override
  String exportPeriodSelectedMonth(Object month) {
    return 'Selected month ($month)';
  }
}
