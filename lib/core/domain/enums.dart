import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_icons.dart';
import 'icon_keys.dart';

/// Conversione tra i nomi degli enum Dart (camelCase) e i valori salvati nel
/// database e su Firestore (snake_case), es. `AccountType.creditCard` ⇄
/// `credit_card`.
String enumToDb(Enum value) => value.name.replaceAllMapped(
  RegExp('[A-Z]'),
  (m) => '_${m.group(0)!.toLowerCase()}',
);

T enumFromDb<T extends Enum>(List<T> values, String raw, {T? fallback}) {
  final camel = raw.replaceAllMapped(
    RegExp('_([a-z])'),
    (m) => m.group(1)!.toUpperCase(),
  );
  for (final v in values) {
    if (v.name == camel) return v;
  }
  if (fallback != null) return fallback;
  throw ArgumentError('Valore "$raw" non valido per ${T.toString()}');
}

T? enumFromDbOrNull<T extends Enum>(List<T> values, Object? raw) {
  if (raw is! String || raw.isEmpty) return null;
  final camel = raw.replaceAllMapped(
    RegExp('_([a-z])'),
    (m) => m.group(1)!.toUpperCase(),
  );
  for (final v in values) {
    if (v.name == camel) return v;
  }
  return null;
}

/// Ruolo del partner nello spazio di coppia: A ha creato lo spazio, B si è unito.
enum PartnerRole { a, b }

// Le etichette sono getter tradotti nella lingua attiva ([L10n.current]):
// su database e Firestore si salva sempre e solo il nome dell'enum.

/// Modalità dati dell'app.
enum DataMode {
  demo,
  local,
  cloud;

  String get label {
    final l10n = L10n.current;
    return switch (this) {
      demo => l10n.dataModeDemo,
      local => l10n.dataModeLocal,
      cloud => l10n.dataModeCloud,
    };
  }

  String get description {
    final l10n = L10n.current;
    return switch (this) {
      demo => l10n.dataModeDemoDesc,
      local => l10n.dataModeLocalDesc,
      cloud => l10n.dataModeCloudDesc,
    };
  }
}

/// Tipologie di conto.
enum AccountType {
  checking(AppIcons.duoBank, isLiquid: true),
  prepaid(AppIcons.duoCreditCard, isLiquid: true),
  cash(AppIcons.duoCash, isLiquid: true),
  savings(AppIcons.duoSavings),
  investment(AppIcons.duoInvestment),
  creditCard(AppIcons.duoCardholder, isLiability: true),
  loan(AppIcons.duoLoan, isLiability: true);

  const AccountType(
    this.icon, {
    this.isLiquid = false,
    this.isLiability = false,
  });

  final IconData icon;

  /// Liquidità spendibile nel quotidiano (usata per l'indicatore spese future).
  final bool isLiquid;

  /// Passività: il saldo è tipicamente negativo e rientra nei debiti.
  final bool isLiability;

  String get label {
    final l10n = L10n.current;
    return switch (this) {
      checking => l10n.accountTypeChecking,
      prepaid => l10n.accountTypePrepaid,
      cash => l10n.accountTypeCash,
      savings => l10n.accountTypeSavings,
      investment => l10n.accountTypeInvestment,
      creditCard => l10n.accountTypeCreditCard,
      loan => l10n.accountTypeLoan,
    };
  }

  bool get isInvestment => this == AccountType.investment;
  bool get isCashLike => isLiquid || this == AccountType.savings;
}

/// Matrice privacy di un conto individuale verso il partner.
enum AccountVisibility {
  private(AppIcons.lock),
  balanceOnly(AppIcons.coins),
  transparent(AppIcons.eye);

  const AccountVisibility(this.icon);
  final IconData icon;

  String get label {
    final l10n = L10n.current;
    return switch (this) {
      private => l10n.visibilityPrivate,
      balanceOnly => l10n.visibilityBalanceOnly,
      transparent => l10n.visibilityTransparent,
    };
  }

  String get description {
    final l10n = L10n.current;
    return switch (this) {
      private => l10n.visibilityPrivateDesc,
      balanceOnly => l10n.visibilityBalanceOnlyDesc,
      transparent => l10n.visibilityTransparentDesc,
    };
  }
}

/// Tipologia di movimento.
enum TxKind {
  expense,
  income,
  transfer,
  settlement,
  adjustment,
  goalDeposit,
  goalWithdrawal;

  String get label {
    final l10n = L10n.current;
    return switch (this) {
      expense => l10n.txKindExpense,
      income => l10n.txKindIncome,
      transfer => l10n.txKindTransfer,
      settlement => l10n.txKindSettlement,
      adjustment => l10n.txKindAdjustment,
      goalDeposit => l10n.txKindGoalDeposit,
      goalWithdrawal => l10n.txKindGoalWithdrawal,
    };
  }

  bool get isGoal => this == goalDeposit || this == goalWithdrawal;
  bool get hasTarget => this == transfer || this == settlement;
}

/// Regole di ripartizione delle spese di coppia.
enum SplitMode {
  equal,
  proportional,
  custom,
  exact,
  fullA,
  fullB;

  String get label {
    final l10n = L10n.current;
    return switch (this) {
      equal => l10n.splitEqual,
      proportional => l10n.splitProportional,
      custom => l10n.splitCustom,
      exact => l10n.splitExact,
      fullA => l10n.splitFullA,
      fullB => l10n.splitFullB,
    };
  }

  String get description {
    final l10n = L10n.current;
    return switch (this) {
      equal => l10n.splitEqualDesc,
      proportional => l10n.splitProportionalDesc,
      custom => l10n.splitCustomDesc,
      exact => l10n.splitExactDesc,
      fullA => l10n.splitFullADesc,
      fullB => l10n.splitFullBDesc,
    };
  }

  /// Modalità selezionabili come regola predefinita della coppia.
  static const coupleDefaults = [equal, proportional, custom];
}

enum IncomeKind {
  salary,
  variable,
  other;

  String get label {
    final l10n = L10n.current;
    return switch (this) {
      salary => l10n.incomeKindSalary,
      variable => l10n.incomeKindVariable,
      other => l10n.incomeKindOther,
    };
  }
}

enum Frequency {
  weekly(0),
  monthly(1),
  bimonthly(2),
  quarterly(3),
  semiannual(6),
  yearly(12);

  const Frequency(this.monthStep);

  /// Passo in mesi (0 per la frequenza settimanale).
  final int monthStep;

  String get label {
    final l10n = L10n.current;
    return switch (this) {
      weekly => l10n.frequencyWeekly,
      monthly => l10n.frequencyMonthly,
      bimonthly => l10n.frequencyBimonthly,
      quarterly => l10n.frequencyQuarterly,
      semiannual => l10n.frequencySemiannual,
      yearly => l10n.frequencyYearly,
    };
  }

  /// Fattore per convertire l'importo di una ricorrenza in equivalente mensile.
  double get monthlyFactor => this == weekly ? 52 / 12 : 1 / monthStep;
}

enum RecurringKind {
  expense,
  transfer;

  String get label => switch (this) {
    expense => TxKind.expense.label,
    transfer => TxKind.transfer.label,
  };
}

enum ScheduledStatus {
  planned,
  converted,
  cancelled;

  String get label {
    final l10n = L10n.current;
    return switch (this) {
      planned => l10n.scheduledStatusPlanned,
      converted => l10n.scheduledStatusConverted,
      cancelled => l10n.scheduledStatusCancelled,
    };
  }
}

enum GoalKind {
  emergency(IconKeys.lifebuoy),
  car(IconKeys.car),
  house(IconKeys.house),
  travel(IconKeys.airplane),
  tech(IconKeys.laptop),
  education(IconKeys.graduation),
  wedding(IconKeys.champagne),
  other(IconKeys.target);

  const GoalKind(this.iconKey);

  /// Icona predefinita della tipologia (chiave di [IconKeys]).
  final String iconKey;

  String get label {
    final l10n = L10n.current;
    return switch (this) {
      emergency => l10n.goalKindEmergency,
      car => l10n.goalKindCar,
      house => l10n.goalKindHouse,
      travel => l10n.goalKindTravel,
      tech => l10n.goalKindTech,
      education => l10n.goalKindEducation,
      wedding => l10n.goalKindWedding,
      other => l10n.goalKindOther,
    };
  }
}

enum WishlistType {
  wishlist(AppIcons.duoHeart),
  shopping(AppIcons.duoBasket),
  gift(AppIcons.duoGift);

  const WishlistType(this.icon);
  final IconData icon;

  String get label {
    final l10n = L10n.current;
    return switch (this) {
      wishlist => l10n.wishlistTypeWishlist,
      shopping => l10n.wishlistTypeShopping,
      gift => l10n.wishlistTypeGift,
    };
  }
}

/// Ambito di calcolo: io, il partner o la coppia nel suo insieme.
enum BudgetScope { me, partner, couple }

/// Tipologia di strumento finanziario in un Conto Titoli.
enum InstrumentType {
  etf(AppIcons.duoInvestment),
  stock(AppIcons.duoStock),
  bond(AppIcons.duoBond),
  crypto(AppIcons.duoCrypto),
  fund(AppIcons.duoReport),
  other(AppIcons.duoCoins);

  const InstrumentType(this.icon);
  final IconData icon;

  String get label {
    final l10n = L10n.current;
    return switch (this) {
      etf => l10n.instrumentEtf,
      stock => l10n.instrumentStock,
      bond => l10n.instrumentBond,
      crypto => l10n.instrumentCrypto,
      fund => l10n.instrumentFund,
      other => l10n.instrumentOther,
    };
  }

  /// Le obbligazioni (es. BTP) si quotano in percentuale del nominale: la
  /// quantità è il valore nominale e un prezzo di 98,45 vale il 98,45%.
  double get priceFactor => this == bond ? 0.01 : 1;

  /// Mercato aperto 24 ore su 24, 7 giorni su 7.
  bool get tradesAroundTheClock => this == crypto;

  /// Tipologia a partire dal `quoteType` di Yahoo Finance.
  static InstrumentType fromYahoo(String? quoteType) =>
      switch ((quoteType ?? '').toUpperCase()) {
        'ETF' => etf,
        'EQUITY' => stock,
        'CRYPTOCURRENCY' => crypto,
        'MUTUALFUND' => fund,
        'BOND' => bond,
        _ => other,
      };
}

/// Stato della borsa su cui è quotato uno strumento.
enum MarketState {
  open,
  preMarket,
  afterHours,
  closed,
  unknown;

  bool get isOpen => this == open;

  String get label {
    final l10n = L10n.current;
    return switch (this) {
      open => l10n.marketOpen,
      preMarket => l10n.marketPre,
      afterHours => l10n.marketAfterHours,
      closed => l10n.marketClosed,
      unknown => l10n.marketUnknown,
    };
  }
}
