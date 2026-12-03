import 'package:fincouple/core/domain/enums.dart';
import 'package:fincouple/core/domain/finance_data.dart';
import 'package:fincouple/features/calendar_forecast/domain/forecast_engine.dart';
import 'package:fincouple/features/couple_sync/domain/ledger_engine.dart';
import 'package:fincouple/features/dashboard/domain/reminder_engine.dart';
import 'package:fincouple/features/goals_pac/domain/budget_engine.dart';
import 'package:fincouple/features/onboarding/data/demo_seed.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('it_IT'));

  final now = DateTime(2026, 12, 2);
  late DemoSeedResult seed;
  late FinanceData data;

  setUp(() {
    seed = DemoSeed(now: now).generate();
    final b = seed.bundle;
    data = FinanceData(
      mode: DataMode.demo,
      viewerId: seed.partnerAId,
      couple: b.couples.single,
      partners: b.partners,
      allAccounts: b.accounts,
      allTransactions: [...b.transactions]
        ..sort((x, y) => y.occurredOn.compareTo(x.occurredOn)),
      incomes: b.incomes,
      allRecurring: b.recurring,
      allScheduled: b.scheduled,
      allGoals: b.goals,
      allReceipts: b.receipts,
      allWishlist: b.wishlist,
      now: now,
    );
  });

  test('12 mesi di dati coerenti', () {
    final b = seed.bundle;
    expect(b.partners, hasLength(2));
    expect(b.accounts, hasLength(9));
    expect(b.transactions.length, greaterThan(500));
    expect(
      b.transactions.map((t) => t.id).toSet(),
      hasLength(b.transactions.length),
      reason: 'ID univoci',
    );
    for (final t in b.transactions.where((t) => t.isShared)) {
      expect(t.shareACents + t.shareBCents, t.amountCents);
    }
    expect(b.transactions.every((t) => !t.occurredOn.isAfter(now)), isTrue);
  });

  test('nessun conto liquido in rosso', () {
    for (final a in data.allAccounts.where((a) => a.type.isCashLike)) {
      expect(data.balanceOf(a.id), greaterThan(0), reason: a.name);
    }
  });

  test('i motori producono numeri plausibili', () {
    final couple = BudgetEngine(data).compute(BudgetScope.couple);
    expect(couple.income, greaterThan(400000));
    expect(couple.safeToSpendMonth, greaterThan(0));
    expect(couple.goalsProvision, greaterThan(0));

    final ledger = LedgerEngine.compute(data);
    expect(ledger.amount, lessThan(50000), reason: 'pareggi mensili');

    final forecast = ForecastEngine(data);
    final indicators = forecast.liquidityIndicators();
    expect(
      indicators.map((i) => i.kind),
      containsAll([
        LiquidityScopeKind.me,
        LiquidityScopeKind.partner,
        LiquidityScopeKind.joint,
      ]),
    );

    final reminders = ReminderEngine(
      data,
      forecast: forecast,
      ledger: ledger,
    ).current();
    expect(
      reminders.any((r) => r.kind == ReminderKind.convertEstimate),
      isTrue,
      reason: 'regalo "da definire" entro 14 giorni',
    );
    expect(
      reminders.any((r) => r.kind == ReminderKind.warranty),
      isTrue,
      reason: 'lavatrice in scadenza',
    );
  });

  test('privacy demo: Marco non vede i conti privati di nessuno, Giulia non vede il deposito', () {
    final marcoView = FinanceData(
      mode: DataMode.demo,
      viewerId: seed.partnerBId,
      couple: data.couple,
      partners: data.partners,
      allAccounts: data.allAccounts,
      allTransactions: data.allTransactions,
      incomes: data.incomes,
      allRecurring: data.allRecurring,
      allScheduled: data.allScheduled,
      allGoals: data.allGoals,
      allReceipts: data.allReceipts,
      allWishlist: data.allWishlist,
      now: now,
    );
    expect(data.accounts.any((a) => a.name == 'Conto deposito'), isFalse);
    expect(marcoView.accounts.any((a) => a.name == 'Conto deposito'), isTrue);
    expect(data.goals.any((g) => g.name == 'Regalo anniversario'), isFalse);
    expect(marcoView.wishlist.any((w) => w.title == 'Smartwatch'), isFalse);
    expect(data.wishlist.any((w) => w.title == 'Weekend alle terme'), isFalse);
  });
}
