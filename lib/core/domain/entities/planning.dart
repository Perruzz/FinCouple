import '../../utils/dates.dart';
import '../enums.dart';
import '../macroarea.dart';
import 'sync_entity.dart';

/// Spesa fissa o ricorrente (affitto, bollette, abbonamenti, PAC automatico...).
class RecurringRule implements SyncEntity {
  const RecurringRule({
    required this.id,
    required this.coupleId,
    this.ownerId,
    required this.accountId,
    this.toAccountId,
    required this.kind,
    required this.title,
    required this.amountCents,
    this.category,
    this.subcategory,
    required this.frequency,
    required this.dayOfMonth,
    required this.startDate,
    this.endDate,
    required this.isShared,
    this.splitMode,
    this.splitRatioABp,
    required this.isFixed,
    required this.autoPost,
    required this.isPaused,
    required this.reminderDaysBefore,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  final String id;
  final String coupleId;

  /// Proprietario (null se la regola appartiene al conto cointestato).
  final String? ownerId;
  final String accountId;
  final String? toAccountId;
  final RecurringKind kind;
  final String title;
  final int amountCents;
  final String? category;
  final String? subcategory;
  final Frequency frequency;
  final int dayOfMonth;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isShared;
  final SplitMode? splitMode;
  final int? splitRatioABp;
  final bool isFixed;

  /// Registra automaticamente il movimento alla scadenza.
  final bool autoPost;
  final bool isPaused;
  final int reminderDaysBefore;
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? deletedAt;

  @override
  String get tableName => 'recurring_rules';

  Macroarea? get macroarea => Macroarea.tryParse(category);

  /// Equivalente mensile in centesimi (annuale / 12, bimestrale / 2...).
  int get monthlyEquivalentCents =>
      (amountCents * frequency.monthlyFactor).round();

  bool isActiveOn(DateTime day) {
    if (isPaused) return false;
    final d = Dates.dateOnly(day);
    if (d.isBefore(Dates.dateOnly(startDate))) return false;
    if (endDate != null && d.isAfter(Dates.dateOnly(endDate!))) return false;
    return true;
  }

  /// Scadenze comprese tra [from] e [to] (estremi inclusi).
  List<DateTime> occurrencesBetween(DateTime from, DateTime to) {
    final result = <DateTime>[];
    final start = Dates.dateOnly(startDate);
    final rangeFrom = Dates.dateOnly(from);
    final rangeTo = Dates.dateOnly(to);
    if (rangeTo.isBefore(start)) return result;
    final limit = endDate != null && endDate!.isBefore(rangeTo)
        ? Dates.dateOnly(endDate!)
        : rangeTo;

    if (frequency == Frequency.weekly) {
      var current = start;
      if (current.isBefore(rangeFrom)) {
        final weeks = (Dates.daysBetween(current, rangeFrom) / 7).floor();
        current = Dates.addDays(current, weeks * 7);
      }
      while (!current.isAfter(limit)) {
        if (!current.isBefore(rangeFrom) && !current.isBefore(start)) {
          result.add(current);
        }
        current = Dates.addDays(current, 7);
      }
      return result;
    }

    final step = frequency.monthStep;
    // Primo mese utile: il mese di partenza, poi multipli del passo.
    var monthIndex = 0;
    final firstMonthsAhead = Dates.monthDiff(start, rangeFrom);
    if (firstMonthsAhead > 0) {
      monthIndex = (firstMonthsAhead ~/ step) * step;
      if (monthIndex > 0) monthIndex -= step;
    }
    while (true) {
      final date = Dates.clampedDay(
        start.year,
        start.month + monthIndex,
        dayOfMonth,
      );
      if (date.isAfter(limit)) break;
      if (!date.isBefore(rangeFrom) && !date.isBefore(start)) result.add(date);
      monthIndex += step;
      if (monthIndex > 1200) break;
    }
    return result;
  }

  /// Prossima scadenza a partire da [from] (inclusa).
  DateTime? nextOccurrence(DateTime from) {
    final anchor = Dates.dateOnly(startDate).isAfter(Dates.dateOnly(from))
        ? Dates.dateOnly(startDate)
        : Dates.dateOnly(from);
    final list = occurrencesBetween(anchor, Dates.addMonths(anchor, 13));
    return list.isEmpty ? null : list.first;
  }

  RecurringRule copyWith({
    Object? ownerId = unset,
    String? accountId,
    Object? toAccountId = unset,
    RecurringKind? kind,
    String? title,
    int? amountCents,
    Object? category = unset,
    Object? subcategory = unset,
    Frequency? frequency,
    int? dayOfMonth,
    DateTime? startDate,
    Object? endDate = unset,
    bool? isShared,
    Object? splitMode = unset,
    Object? splitRatioABp = unset,
    bool? isFixed,
    bool? autoPost,
    bool? isPaused,
    int? reminderDaysBefore,
    DateTime? updatedAt,
    Object? deletedAt = unset,
  }) {
    return RecurringRule(
      id: id,
      coupleId: coupleId,
      ownerId: identical(ownerId, unset) ? this.ownerId : ownerId as String?,
      accountId: accountId ?? this.accountId,
      toAccountId: identical(toAccountId, unset)
          ? this.toAccountId
          : toAccountId as String?,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      amountCents: amountCents ?? this.amountCents,
      category: identical(category, unset)
          ? this.category
          : category as String?,
      subcategory: identical(subcategory, unset)
          ? this.subcategory
          : subcategory as String?,
      frequency: frequency ?? this.frequency,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      startDate: startDate ?? this.startDate,
      endDate: identical(endDate, unset) ? this.endDate : endDate as DateTime?,
      isShared: isShared ?? this.isShared,
      splitMode: identical(splitMode, unset)
          ? this.splitMode
          : splitMode as SplitMode?,
      splitRatioABp: identical(splitRatioABp, unset)
          ? this.splitRatioABp
          : splitRatioABp as int?,
      isFixed: isFixed ?? this.isFixed,
      autoPost: autoPost ?? this.autoPost,
      isPaused: isPaused ?? this.isPaused,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: identical(deletedAt, unset)
          ? this.deletedAt
          : deletedAt as DateTime?,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
    'id': id,
    'couple_id': coupleId,
    'owner_id': ownerId,
    'account_id': accountId,
    'to_account_id': toAccountId,
    'kind': enumToDb(kind),
    'title': title,
    'amount_cents': amountCents,
    'category': category,
    'subcategory': subcategory,
    'frequency': enumToDb(frequency),
    'day_of_month': dayOfMonth,
    'start_date': Dates.toIsoDate(startDate),
    'end_date': Dates.toIsoDate(endDate),
    'is_shared': isShared,
    'split_mode': splitMode == null ? null : enumToDb(splitMode!),
    'split_ratio_a_bp': splitRatioABp,
    'is_fixed': isFixed,
    'auto_post': autoPost,
    'is_paused': isPaused,
    'reminder_days_before': reminderDaysBefore,
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'deleted_at': deletedAt?.toUtc().toIso8601String(),
  };

  factory RecurringRule.fromJson(Map<String, dynamic> json) => RecurringRule(
    id: json['id'] as String,
    coupleId: json['couple_id'] as String,
    ownerId: json['owner_id'] as String?,
    accountId: json['account_id'] as String,
    toAccountId: json['to_account_id'] as String?,
    kind: enumFromDb(
      RecurringKind.values,
      json['kind'] as String? ?? 'expense',
      fallback: RecurringKind.expense,
    ),
    title: json['title'] as String? ?? 'Spesa ricorrente',
    amountCents: Json.toInt(json['amount_cents']),
    category: json['category'] as String?,
    subcategory: json['subcategory'] as String?,
    frequency: enumFromDb(
      Frequency.values,
      json['frequency'] as String? ?? 'monthly',
      fallback: Frequency.monthly,
    ),
    dayOfMonth: Json.toInt(json['day_of_month'], 1),
    startDate: Dates.parseIsoDate(json['start_date']) ?? Dates.today(),
    endDate: Dates.parseIsoDate(json['end_date']),
    isShared: Json.toBool(json['is_shared']),
    splitMode: enumFromDbOrNull(SplitMode.values, json['split_mode']),
    splitRatioABp: Json.toIntOrNull(json['split_ratio_a_bp']),
    isFixed: Json.toBool(json['is_fixed'], true),
    autoPost: Json.toBool(json['auto_post'], true),
    isPaused: Json.toBool(json['is_paused']),
    reminderDaysBefore: Json.toInt(json['reminder_days_before'], 2),
    createdAt: Dates.parseTimestamp(json['created_at']) ?? DateTime.now(),
    updatedAt: Dates.parseTimestamp(json['updated_at']) ?? DateTime.now(),
    deletedAt: Dates.parseTimestamp(json['deleted_at']),
  );
}

/// Spesa programmata: certa oppure "Da Definire" con un range min–max.
class ScheduledExpense implements SyncEntity {
  const ScheduledExpense({
    required this.id,
    required this.coupleId,
    this.ownerId,
    this.accountId,
    required this.title,
    this.category,
    this.note,
    required this.dueDate,
    this.periodEnd,
    required this.isUncertain,
    required this.amountCents,
    this.minAmountCents,
    this.maxAmountCents,
    required this.status,
    this.convertedTransactionId,
    required this.reminderDaysBefore,
    required this.isShared,
    this.splitMode,
    this.splitRatioABp,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  final String id;
  final String coupleId;
  final String? ownerId;
  final String? accountId;
  final String title;
  final String? category;
  final String? note;

  /// Data (o inizio del periodo) prevista.
  final DateTime dueDate;

  /// Fine del periodo per eventi "ad Agosto" senza giorno preciso.
  final DateTime? periodEnd;
  final bool isUncertain;

  /// Importo certo, oppure stima prudenziale (= massimo) se incerta.
  final int amountCents;
  final int? minAmountCents;
  final int? maxAmountCents;
  final ScheduledStatus status;
  final String? convertedTransactionId;
  final int reminderDaysBefore;
  final bool isShared;
  final SplitMode? splitMode;
  final int? splitRatioABp;
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? deletedAt;

  @override
  String get tableName => 'scheduled_expenses';

  Macroarea? get macroarea => Macroarea.tryParse(category);

  bool get isPlanned => status == ScheduledStatus.planned;

  /// Stima prudenziale usata dal motore previsionale.
  int get prudentialCents =>
      isUncertain ? (maxAmountCents ?? amountCents) : amountCents;

  /// Stima ottimistica (minimo del range).
  int get optimisticCents =>
      isUncertain ? (minAmountCents ?? amountCents) : amountCents;

  /// Valore centrale del range (proposto quando si converte la stima).
  int get midpointCents => isUncertain
      ? (((minAmountCents ?? amountCents) + (maxAmountCents ?? amountCents)) /
                2)
            .round()
      : amountCents;

  DateTime get reminderDate => Dates.addDays(dueDate, -reminderDaysBefore);

  ScheduledExpense copyWith({
    Object? ownerId = unset,
    Object? accountId = unset,
    String? title,
    Object? category = unset,
    Object? note = unset,
    DateTime? dueDate,
    Object? periodEnd = unset,
    bool? isUncertain,
    int? amountCents,
    Object? minAmountCents = unset,
    Object? maxAmountCents = unset,
    ScheduledStatus? status,
    Object? convertedTransactionId = unset,
    int? reminderDaysBefore,
    bool? isShared,
    Object? splitMode = unset,
    Object? splitRatioABp = unset,
    DateTime? updatedAt,
    Object? deletedAt = unset,
  }) {
    return ScheduledExpense(
      id: id,
      coupleId: coupleId,
      ownerId: identical(ownerId, unset) ? this.ownerId : ownerId as String?,
      accountId: identical(accountId, unset)
          ? this.accountId
          : accountId as String?,
      title: title ?? this.title,
      category: identical(category, unset)
          ? this.category
          : category as String?,
      note: identical(note, unset) ? this.note : note as String?,
      dueDate: dueDate ?? this.dueDate,
      periodEnd: identical(periodEnd, unset)
          ? this.periodEnd
          : periodEnd as DateTime?,
      isUncertain: isUncertain ?? this.isUncertain,
      amountCents: amountCents ?? this.amountCents,
      minAmountCents: identical(minAmountCents, unset)
          ? this.minAmountCents
          : minAmountCents as int?,
      maxAmountCents: identical(maxAmountCents, unset)
          ? this.maxAmountCents
          : maxAmountCents as int?,
      status: status ?? this.status,
      convertedTransactionId: identical(convertedTransactionId, unset)
          ? this.convertedTransactionId
          : convertedTransactionId as String?,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      isShared: isShared ?? this.isShared,
      splitMode: identical(splitMode, unset)
          ? this.splitMode
          : splitMode as SplitMode?,
      splitRatioABp: identical(splitRatioABp, unset)
          ? this.splitRatioABp
          : splitRatioABp as int?,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: identical(deletedAt, unset)
          ? this.deletedAt
          : deletedAt as DateTime?,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
    'id': id,
    'couple_id': coupleId,
    'owner_id': ownerId,
    'account_id': accountId,
    'title': title,
    'category': category,
    'note': note,
    'due_date': Dates.toIsoDate(dueDate),
    'period_end': Dates.toIsoDate(periodEnd),
    'is_uncertain': isUncertain,
    'amount_cents': amountCents,
    'min_amount_cents': minAmountCents,
    'max_amount_cents': maxAmountCents,
    'status': enumToDb(status),
    'converted_transaction_id': convertedTransactionId,
    'reminder_days_before': reminderDaysBefore,
    'is_shared': isShared,
    'split_mode': splitMode == null ? null : enumToDb(splitMode!),
    'split_ratio_a_bp': splitRatioABp,
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'deleted_at': deletedAt?.toUtc().toIso8601String(),
  };

  factory ScheduledExpense.fromJson(Map<String, dynamic> json) =>
      ScheduledExpense(
        id: json['id'] as String,
        coupleId: json['couple_id'] as String,
        ownerId: json['owner_id'] as String?,
        accountId: json['account_id'] as String?,
        title: json['title'] as String? ?? 'Spesa programmata',
        category: json['category'] as String?,
        note: json['note'] as String?,
        dueDate: Dates.parseIsoDate(json['due_date']) ?? Dates.today(),
        periodEnd: Dates.parseIsoDate(json['period_end']),
        isUncertain: Json.toBool(json['is_uncertain']),
        amountCents: Json.toInt(json['amount_cents']),
        minAmountCents: Json.toIntOrNull(json['min_amount_cents']),
        maxAmountCents: Json.toIntOrNull(json['max_amount_cents']),
        status: enumFromDb(
          ScheduledStatus.values,
          json['status'] as String? ?? 'planned',
          fallback: ScheduledStatus.planned,
        ),
        convertedTransactionId: json['converted_transaction_id'] as String?,
        reminderDaysBefore: Json.toInt(json['reminder_days_before'], 14),
        isShared: Json.toBool(json['is_shared']),
        splitMode: enumFromDbOrNull(SplitMode.values, json['split_mode']),
        splitRatioABp: Json.toIntOrNull(json['split_ratio_a_bp']),
        createdAt: Dates.parseTimestamp(json['created_at']) ?? DateTime.now(),
        updatedAt: Dates.parseTimestamp(json['updated_at']) ?? DateTime.now(),
        deletedAt: Dates.parseTimestamp(json['deleted_at']),
      );
}
