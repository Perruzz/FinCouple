import 'package:material_ui/material_ui.dart';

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

/// Modalità dati dell'app.
enum DataMode {
  demo('Demo', 'Dati di esempio, tutto in locale'),
  local('Locale', 'Dati reali solo su questo telefono'),
  cloud('Cloud', 'Sincronizzazione in tempo reale con Firebase');

  const DataMode(this.label, this.description);
  final String label;
  final String description;
}

/// Tipologie di conto.
enum AccountType {
  checking('Conto corrente', Icons.account_balance_rounded, isLiquid: true),
  prepaid('Carta prepagata', Icons.credit_card_rounded, isLiquid: true),
  cash('Contanti', Icons.payments_rounded, isLiquid: true),
  savings('Conto deposito', Icons.savings_rounded),
  investment('Conto titoli / PAC', Icons.trending_up_rounded),
  creditCard('Carta di credito', Icons.credit_score_rounded, isLiability: true),
  loan('Prestito / Mutuo', Icons.request_quote_rounded, isLiability: true);

  const AccountType(
    this.label,
    this.icon, {
    this.isLiquid = false,
    this.isLiability = false,
  });

  final String label;
  final IconData icon;

  /// Liquidità spendibile nel quotidiano (usata per l'indicatore spese future).
  final bool isLiquid;

  /// Passività: il saldo è tipicamente negativo e rientra nei debiti.
  final bool isLiability;

  bool get isInvestment => this == AccountType.investment;
  bool get isCashLike => isLiquid || this == AccountType.savings;
}

/// Matrice privacy di un conto individuale verso il partner.
enum AccountVisibility {
  private('Privato', 'Invisibile al partner', Icons.lock_rounded),
  balanceOnly(
    'Solo saldo',
    'Il partner vede solo il totale',
    Icons.visibility_outlined,
  ),
  transparent(
    'Trasparente',
    'Visibilità completa dei movimenti',
    Icons.visibility_rounded,
  );

  const AccountVisibility(this.label, this.description, this.icon);
  final String label;
  final String description;
  final IconData icon;
}

/// Tipologia di movimento.
enum TxKind {
  expense('Spesa'),
  income('Entrata'),
  transfer('Trasferimento'),
  settlement('Pareggio'),
  adjustment('Rettifica'),
  goalDeposit('Versamento obiettivo'),
  goalWithdrawal('Prelievo obiettivo');

  const TxKind(this.label);
  final String label;

  bool get isGoal => this == goalDeposit || this == goalWithdrawal;
  bool get hasTarget => this == transfer || this == settlement;
}

/// Regole di ripartizione delle spese di coppia.
enum SplitMode {
  equal('50 / 50', 'Metà ciascuno'),
  proportional('Proporzionale', 'In base agli stipendi'),
  custom('Personalizzata', 'Percentuale scelta da voi'),
  exact('Importi esatti', 'Quote in euro'),
  fullA('Tutto a carico di A', '100% al partner A'),
  fullB('Tutto a carico di B', '100% al partner B');

  const SplitMode(this.label, this.description);
  final String label;
  final String description;

  /// Modalità selezionabili come regola predefinita della coppia.
  static const coupleDefaults = [equal, proportional, custom];
}

enum IncomeKind {
  salary('Stipendio'),
  variable('Entrata variabile'),
  other('Altra entrata');

  const IncomeKind(this.label);
  final String label;
}

enum Frequency {
  weekly('Settimanale', 0),
  monthly('Mensile', 1),
  bimonthly('Bimestrale', 2),
  quarterly('Trimestrale', 3),
  semiannual('Semestrale', 6),
  yearly('Annuale', 12);

  const Frequency(this.label, this.monthStep);
  final String label;

  /// Passo in mesi (0 per la frequenza settimanale).
  final int monthStep;

  /// Fattore per convertire l'importo di una ricorrenza in equivalente mensile.
  double get monthlyFactor => this == weekly ? 52 / 12 : 1 / monthStep;
}

enum RecurringKind {
  expense('Spesa'),
  transfer('Trasferimento');

  const RecurringKind(this.label);
  final String label;
}

enum ScheduledStatus {
  planned('Pianificata'),
  converted('Registrata'),
  cancelled('Annullata');

  const ScheduledStatus(this.label);
  final String label;
}

enum GoalKind {
  emergency('Fondo emergenza', '🛟'),
  car('Auto', '🚗'),
  house('Casa', '🏡'),
  travel('Viaggio', '✈️'),
  tech('Tecnologia', '💻'),
  education('Formazione', '🎓'),
  wedding('Matrimonio', '💍'),
  other('Altro', '🎯');

  const GoalKind(this.label, this.emoji);
  final String label;
  final String emoji;
}

enum WishlistType {
  wishlist('Wishlist', Icons.favorite_rounded),
  shopping('Lista spesa', Icons.shopping_basket_rounded),
  gift('Idea regalo', Icons.card_giftcard_rounded);

  const WishlistType(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Ambito di calcolo: io, il partner o la coppia nel suo insieme.
enum BudgetScope { me, partner, couple }
