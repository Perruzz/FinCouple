import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/data/repositories/finance_repository.dart';
import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/ids.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/utils/dates.dart';
import '../domain/salary_engine.dart';

part 'salary_service.g.dart';

/// Esito di una conferma, con quanto serve per annullarla ("Annulla").
class SalaryConfirmation {
  const SalaryConfirmation({
    required this.confirmation,
    required this.transaction,
    required this.previousMain,
    required this.removedExtras,
  });

  final IncomeConfirmation confirmation;

  /// Accredito registrato (null se lo stipendio non è arrivato).
  final FinTransaction? transaction;

  /// Accredito automatico com'era prima della conferma (null se assente).
  final FinTransaction? previousMain;

  /// 13ª/14ª registrate a parte e assorbite nell'accredito confermato.
  final List<FinTransaction> removedExtras;
}

@Riverpod(keepAlive: true)
SalaryService salaryService(Ref ref) => SalaryService(ref);

/// Conferma dello stipendio reale del mese.
class SalaryService {
  SalaryService(this._ref);

  final Ref _ref;

  FinanceRepository get _repo => _ref.read(financeRepositoryProvider);

  /// Registra l'importo netto davvero accreditato ([amountCents] = 0: non
  /// arrivato). L'accredito usa l'id deterministico del mese, quindi
  /// sostituisce quello registrato in automatico e la registrazione
  /// automatica non lo duplica più; 13ª e 14ª confluiscono nell'importo.
  Future<SalaryConfirmation> confirm(
    SalaryOccurrence occurrence, {
    required FinanceData data,
    required int amountCents,
    String? accountId,
  }) async {
    if (amountCents < 0) throw ArgumentError.value(amountCents);
    final account = accountId ?? occurrence.income.accountId;
    if (amountCents > 0 && account == null) {
      throw ArgumentError(L10n.current.salaryErrorAccount);
    }
    final now = DateTime.now();
    final income = occurrence.income;
    final previousMain = await _repo.getTransaction(
      occurrence.mainTransactionId,
    );
    final removedExtras = <FinTransaction>[];
    FinTransaction? transaction;

    await _repo.inTransaction(() async {
      if (amountCents > 0) {
        transaction = FinTransaction(
          id: occurrence.mainTransactionId,
          coupleId: data.couple.id,
          kind: TxKind.income,
          amountCents: amountCents,
          accountId: account!,
          partnerId: income.partnerId,
          occurredOn: occurrence.creditDate,
          merchant: occurrence.merchant,
          isShared: false,
          shareACents: 0,
          shareBCents: 0,
          isFixed: true,
          createdAt: previousMain?.createdAt ?? now,
          updatedAt: now,
        );
        await _repo.saveTransaction(transaction!);
      } else if (previousMain != null && previousMain.deletedAt == null) {
        await _repo.saveTransaction(previousMain.copyWith(deletedAt: now));
      }
      for (final extra in occurrence.extras) {
        final posted = await _repo.getTransaction(
          Ids.incomeOccurrence(
            income.seriesId,
            occurrence.payDate,
            extra: extra.key,
          ),
        );
        if (posted != null && posted.deletedAt == null) {
          removedExtras.add(posted);
          await _repo.saveTransaction(posted.copyWith(deletedAt: now));
        }
      }
      final confirmation = IncomeConfirmation(
        id: Ids.incomeConfirmation(income.seriesId, occurrence.month),
        coupleId: data.couple.id,
        partnerId: income.partnerId,
        seriesId: income.seriesId,
        incomeId: income.id,
        month: occurrence.month,
        payDate: occurrence.creditDate,
        expectedCents: occurrence.expectedCents,
        amountCents: amountCents,
        accountId: amountCents > 0 ? account : null,
        transactionId: transaction?.id,
        confirmedAt: now,
        createdAt: occurrence.confirmation?.createdAt ?? now,
        updatedAt: now,
      );
      await _repo.saveConfirmation(confirmation);
    });

    return SalaryConfirmation(
      confirmation: (await _repo.getConfirmation(
        Ids.incomeConfirmation(income.seriesId, occurrence.month),
      ))!,
      transaction: transaction,
      previousMain: previousMain,
      removedExtras: removedExtras,
    );
  }

  /// Annulla una conferma appena fatta: tutto torna com'era.
  Future<void> undo(SalaryConfirmation result) async {
    final now = DateTime.now();
    await _repo.inTransaction(() async {
      await _repo.saveConfirmation(
        result.confirmation.copyWith(deletedAt: now),
      );
      final previous = result.previousMain;
      if (previous != null) {
        await _repo.saveTransaction(previous);
      } else if (result.transaction != null) {
        await _repo.saveTransaction(
          result.transaction!.copyWith(deletedAt: now),
        );
      }
      for (final extra in result.removedExtras) {
        await _repo.saveTransaction(extra.copyWith(deletedAt: null));
      }
    });
  }
}

/// Stipendi rimandati con "Più tardi": tornano il giorno dopo.
@Riverpod(keepAlive: true)
class SalarySnooze extends _$SalarySnooze {
  static const _key = 'salary.snoozed';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  Set<String> build() => forDay(Dates.today());

  /// Chiavi rimandate nella giornata [day] (gestisce il cambio di mezzanotte).
  Set<String> forDay(DateTime day) {
    final iso = Dates.iso(day);
    final entries = _prefs.getStringList(_key);
    return {
      for (final e in entries ?? const <String>[])
        if (e.endsWith('@$iso')) e.substring(0, e.length - iso.length - 1),
    };
  }

  Future<void> snooze(String occurrenceKey, {DateTime? onDay}) async {
    final iso = Dates.iso(onDay ?? Dates.today());
    final kept = [
      for (final e in _prefs.getStringList(_key) ?? const <String>[])
        if (e.endsWith('@$iso')) e,
      '$occurrenceKey@$iso',
    ];
    await _prefs.setStringList(_key, kept);
    state = forDay(onDay ?? Dates.today());
  }

  Future<void> clear() async {
    await _prefs.remove(_key);
    state = const {};
  }
}

/// Stipendi da confermare mostrati in cima alla Home.
@riverpod
List<SalaryOccurrence> pendingSalaries(Ref ref) {
  final data = ref.watch(financeDataOrNullProvider);
  if (data == null) return const [];
  ref.watch(salarySnoozeProvider);
  final snoozed = ref.read(salarySnoozeProvider.notifier).forDay(data.today);
  return SalaryEngine(data, snoozed: snoozed).pending();
}
