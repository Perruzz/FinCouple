import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:fincouple/core/data/local/app_database.dart';
import 'package:fincouple/core/data/repositories/finance_repository.dart';
import 'package:fincouple/core/domain/entities/entities.dart';
import 'package:fincouple/core/domain/enums.dart';
import 'package:fincouple/core/domain/finance_data.dart';
import 'package:fincouple/core/domain/icon_keys.dart';
import 'package:fincouple/core/sync/firestore_codec.dart';
import 'package:fincouple/core/sync/sync_engine.dart';
import 'package:fincouple/core/sync/sync_visibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _couple = 'couple';
const _anna = 'anna';
const _luca = 'luca';
final _t0 = DateTime(2026, 11);

Account _account(
  String id, {
  String? owner,
  bool joint = false,
  AccountVisibility visibility = AccountVisibility.transparent,
}) => Account(
  id: id,
  coupleId: _couple,
  ownerId: joint ? null : owner,
  isJoint: joint,
  name: 'Conto $id',
  type: AccountType.checking,
  visibility: joint ? AccountVisibility.transparent : visibility,
  openingBalanceCents: 100000,
  openingDate: DateTime(2026),
  colorIndex: 0,
  sortOrder: 0,
  createdAt: _t0,
  updatedAt: _t0,
);

FinTransaction _tx(
  String id,
  String accountId, {
  String partner = _anna,
  TxKind kind = TxKind.expense,
  int amount = 1000,
  String? to,
  bool shared = false,
  String? goal,
}) => FinTransaction(
  id: id,
  coupleId: _couple,
  kind: kind,
  amountCents: amount,
  accountId: accountId,
  toAccountId: to,
  partnerId: partner,
  occurredOn: DateTime(2026, 11, 10),
  category: kind == TxKind.expense ? 'alimentari' : null,
  isShared: shared,
  splitMode: shared ? SplitMode.equal : null,
  shareACents: shared ? amount ~/ 2 : 0,
  shareBCents: shared ? amount - amount ~/ 2 : 0,
  isFixed: false,
  goalId: goal,
  createdAt: _t0,
  updatedAt: _t0,
);

Goal _goal(String id, {String? owner, bool isPrivate = false}) => Goal(
  id: id,
  coupleId: _couple,
  ownerId: owner,
  name: 'Obiettivo $id',
  iconKey: IconKeys.target,
  colorIndex: 0,
  kind: GoalKind.travel,
  targetCents: 300000,
  targetDate: DateTime(2027, 6, 30),
  initialSavedCents: 0,
  priority: 2,
  isPrivate: isPrivate,
  createdAt: _t0,
  updatedAt: _t0,
);

Partner _partner(String id, PartnerRole role) => Partner(
  id: id,
  coupleId: _couple,
  userId: 'uid-$id',
  displayName: role == PartnerRole.a ? 'Anna' : 'Luca',
  iconKey: IconKeys.smiley,
  colorIndex: role.index,
  role: role,
  createdAt: _t0,
  updatedAt: _t0,
);

/// Un telefono: database locale, repository e SyncEngine sullo stesso
/// Firestore finto (il "server" condiviso dai due partner).
class _Phone {
  _Phone(this.remote, this.partnerId)
    : db = AppDatabase(NativeDatabase.memory());

  final FakeFirebaseFirestore remote;
  final String partnerId;
  final AppDatabase db;
  SyncEngine? engine;

  late final FinanceRepository repo = FinanceRepository(
    db,
    enqueueForSync: true,
    onLocalWrite: () => engine?.schedulePush(),
  );

  Future<void> start(SharedPreferences prefs) async {
    engine = SyncEngine(
      db: db,
      firestore: remote,
      coupleId: _couple,
      partnerId: partnerId,
      prefs: prefs,
      reconcileDelay: Duration.zero,
      offlineGrace: const Duration(minutes: 1),
      debounce: const Duration(milliseconds: 5),
    );
    await engine!.start();
    await settle();
  }

  /// Lascia correre snapshot, push, riconciliazione e saldo attuale.
  Future<void> settle() async {
    for (var i = 0; i < 10; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 25));
      await engine!.flush();
    }
  }

  Future<Map<String, FinTransaction>> transactions() async => {
    for (final t in await db.select(db.transactions).get()) t.id: t,
  };

  Future<Map<String, Account>> accounts() async => {
    for (final a in await db.select(db.accounts).get()) a.id: a,
  };

  Future<void> dispose() async {
    await engine?.dispose();
    await db.close();
  }
}

Future<void> _seedRemote(FakeFirebaseFirestore remote) async {
  final couple = Couple(
    id: _couple,
    name: 'Anna & Luca',
    inviteCode: 'ABC234',
    splitMode: SplitMode.equal,
    splitRatioABp: 5000,
    safetyBufferBp: 1000,
    createdBy: 'uid-anna',
    createdAt: _t0,
    updatedAt: _t0,
  );
  await remote.doc(FirestorePaths.couple(_couple)).set({
    ...couple.toJson(),
    'updated_at': Timestamp.now(),
    'members': {'uid-anna': _anna, 'uid-luca': _luca},
  });
  for (final p in [
    _partner(_anna, PartnerRole.a),
    _partner(_luca, PartnerRole.b),
  ]) {
    await remote
        .doc('${FirestorePaths.collection(_couple, 'partners')}/${p.id}')
        .set(FirestoreCodec.encode(p));
  }
}

void main() {
  setUpAll(() async {
    Intl.defaultLocale = 'it_IT';
    await initializeDateFormatting('it_IT');
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    // cloud_firestore memorizza la factory dei FieldValue al primo utilizzo:
    // il fake deve installare la propria prima di qualsiasi serverTimestamp().
    FakeFirebaseFirestore();
  });

  group('Visibilità "Mio, Tuo, Nostro" per la copia condivisa', () {
    final private = _account(
      'priv',
      owner: _anna,
      visibility: AccountVisibility.private,
    );
    final mineTransparent = _account('tra', owner: _anna);
    final mineBalance = _account(
      'bal',
      owner: _anna,
      visibility: AccountVisibility.balanceOnly,
    );
    final joint = _account('joint', joint: true);
    final lucas = _account(
      'luca',
      owner: _luca,
      visibility: AccountVisibility.private,
    );

    bool visible(FinTransaction t, {Account? target, Goal? goal}) =>
        SyncVisibility.isCoupleVisible(
          t,
          source: private,
          target: target,
          goal: goal,
        );

    test('spese di coppia e pareggi sempre visibili', () {
      expect(visible(_tx('a', 'priv', shared: true)), isTrue);
      expect(
        visible(
          _tx('b', 'priv', kind: TxKind.settlement, to: 'luca'),
          target: lucas,
        ),
        isTrue,
      );
      expect(visible(_tx('c', 'priv')), isFalse);
    });

    test('giroconti: visibili se il conto di arrivo è visibile al partner', () {
      FinTransaction giro(String to) =>
          _tx('g', 'priv', kind: TxKind.transfer, to: to);
      expect(visible(giro('joint'), target: joint), isTrue);
      expect(visible(giro('luca'), target: lucas), isTrue);
      expect(visible(giro('tra'), target: mineTransparent), isTrue);
      expect(visible(giro('bal'), target: mineBalance), isFalse);
    });

    test('versamenti: visibili sugli obiettivi non privati del proprietario', () {
      FinTransaction deposit(String goal) =>
          _tx('d', 'priv', kind: TxKind.goalDeposit, goal: goal);
      expect(visible(deposit('c'), goal: _goal('c')), isTrue);
      expect(
        visible(deposit('p'), goal: _goal('p', owner: _anna, isPrivate: true)),
        isFalse,
      );
      expect(
        visible(deposit('q'), goal: _goal('q', owner: _anna)),
        isTrue,
      );
    });

    test('conti cointestati: nessuna copia, basta il percorso del conto', () {
      expect(
        SyncVisibility.isCoupleVisible(_tx('j', 'joint'), source: joint),
        isFalse,
      );
      expect(SyncVisibility.hasFullAccess(joint, _luca), isTrue);
      expect(SyncVisibility.hasFullAccess(mineBalance, _luca), isFalse);
      expect(SyncVisibility.hasFullAccess(mineBalance, _anna), isTrue);
    });

    test('scontrini: seguono la visibilità del movimento collegato', () {
      final receipt = Receipt(
        id: 'r',
        coupleId: _couple,
        ownerId: _anna,
        transactionId: 't',
        createdAt: _t0,
        updatedAt: _t0,
      );
      expect(
        SyncVisibility.isReceiptVisibleToPartner(
          receipt,
          tx: _tx('t', 'priv'),
          source: private,
        ),
        isFalse,
      );
      expect(
        SyncVisibility.isReceiptVisibleToPartner(
          receipt,
          tx: _tx('t', 'tra'),
          source: mineTransparent,
        ),
        isTrue,
      );
      expect(
        SyncVisibility.isReceiptVisibleToPartner(
          receipt,
          tx: _tx('t', 'priv', shared: true),
          source: private,
        ),
        isTrue,
      );
    });
  });

  group('FirestoreCodec', () {
    test('updated_at del server, campi del pairing esclusi, foto locale omessa', () {
      final couple = Couple(
        id: _couple,
        name: 'Casa',
        inviteCode: 'ABC234',
        splitMode: SplitMode.proportional,
        splitRatioABp: 5000,
        safetyBufferBp: 1000,
        createdBy: 'uid-anna',
        createdAt: _t0,
        updatedAt: _t0,
      );
      final doc = FirestoreCodec.encode(couple);
      expect(doc['updated_at'], isA<FieldValue>());
      expect(doc.containsKey('invite_code'), isFalse);
      expect(doc.containsKey('created_by'), isFalse);

      final receipt = Receipt(
        id: 'r',
        coupleId: _couple,
        ownerId: _anna,
        localPath: '/data/r.jpg',
        createdAt: _t0,
        updatedAt: _t0,
      );
      expect(FirestoreCodec.encode(receipt)['local_path'], isNull);
    });

    test('i Timestamp tornano stringhe ISO e il cursore non perde precisione', () {
      final ts = Timestamp(1764583200, 123456000);
      final json = FirestoreCodec.decode({'id': 'x', 'updated_at': ts});
      expect(json['updated_at'], '2025-12-01T10:00:00.123456Z');
      expect(
        FirestoreCodec.decodeCursor(FirestoreCodec.encodeCursor(ts)),
        ts,
      );
      expect(FirestoreCodec.decodeCursor('rotto'), isNull);
    });
  });

  group('SyncEngine su Firestore', () {
    late FakeFirebaseFirestore remote;
    late SharedPreferences prefs;
    late _Phone anna;
    late _Phone luca;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      remote = FakeFirebaseFirestore();
      await _seedRemote(remote);
      anna = _Phone(remote, _anna);
      luca = _Phone(remote, _luca);
    });

    tearDown(() async {
      await anna.dispose();
      await luca.dispose();
    });

    Future<bool> exists(String path) async =>
        (await remote.doc(path).get()).exists;

    String txPath(String account, String id) =>
        FirestorePaths.accountTransaction(_couple, account, id);

    String sharedPath(String id) =>
        FirestorePaths.sharedTransaction(_couple, id);

    /// Anna: conto privato, conto "Solo saldo", conto cointestato.
    Future<void> annaPublishes() async {
      await anna.start(prefs);
      final repo = anna.repo;
      await repo.saveAccount(
        _account('a-priv', owner: _anna, visibility: AccountVisibility.private),
      );
      await repo.saveAccount(
        _account(
          'a-bal',
          owner: _anna,
          visibility: AccountVisibility.balanceOnly,
        ),
      );
      await repo.saveAccount(_account('joint', joint: true));
      await repo.saveTransaction(_tx('t-priv', 'a-priv'));
      await repo.saveTransaction(
        _tx('t-shared', 'a-priv', shared: true, amount: 3000),
      );
      await repo.saveTransaction(
        _tx(
          't-giro',
          'a-priv',
          kind: TxKind.transfer,
          amount: 50000,
          to: 'joint',
        ),
      );
      await repo.saveTransaction(_tx('t-bal', 'a-bal', amount: 2500));
      await anna.settle();
    }

    test(
      'pubblica i movimenti sotto il conto, la copia condivisa e il saldo attuale',
      () async {
        await annaPublishes();

        expect(await exists(txPath('a-priv', 't-priv')), isTrue);
        expect(await exists(txPath('a-bal', 't-bal')), isTrue);
        expect(await exists(sharedPath('t-shared')), isTrue);
        expect(await exists(sharedPath('t-giro')), isTrue);
        expect(await exists(sharedPath('t-priv')), isFalse);
        expect(await exists(sharedPath('t-bal')), isFalse);

        final tx = (await remote.doc(txPath('a-priv', 't-shared')).get())
            .data()!;
        expect(tx['updated_by'], _anna);
        expect(tx['updated_at'], isA<Timestamp>());

        // Saldo attuale pubblicato con la stessa formula di FinanceData.
        final balance = await remote
            .doc(FirestorePaths.account(_couple, 'a-bal'))
            .get();
        expect(balance.data()!['balance_cache_cents'], 100000 - 2500);
        final privBalance = await remote
            .doc(FirestorePaths.account(_couple, 'a-priv'))
            .get();
        expect(
          privBalance.data()!['balance_cache_cents'],
          100000 - 1000 - 3000 - 50000,
        );

        expect(await anna.db.select(anna.db.outboxEntries).get(), isEmpty);
        expect(anna.engine!.status.phase, SyncPhase.idle);
      },
    );

    test(
      'Conto Titoli: posizioni sotto il conto e totale pubblicato con i titoli',
      () async {
        await anna.start(prefs);
        final repo = anna.repo;
        await repo.saveQuotes([
          MarketQuote(
            symbol: 'VWCE.DE',
            currency: 'EUR',
            price: 120,
            marketState: MarketState.open,
            fetchedAt: DateTime.now(),
            source: 'test',
          ),
        ]);
        await repo.saveAccount(
          _account(
            'a-bal',
            owner: _anna,
            visibility: AccountVisibility.balanceOnly,
          ),
        );
        await repo.saveAccount(_account('a-tra', owner: _anna));
        Holding holding(String id, String account, double qty) => Holding(
          id: id,
          coupleId: _couple,
          accountId: account,
          symbol: 'VWCE.DE',
          name: 'Vanguard FTSE All-World',
          type: InstrumentType.etf,
          currency: 'EUR',
          quantity: qty,
          avgCost: 100,
          createdAt: _t0,
          updatedAt: _t0,
        );
        await repo.saveHolding(holding('h-bal', 'a-bal', 10));
        await repo.saveHolding(holding('h-tra', 'a-tra', 5));
        // Acquisto di quote: rettifica di liquidità collegata alla posizione.
        await repo.saveTransaction(
          _tx(
            't-buy',
            'a-tra',
            kind: TxKind.adjustment,
            amount: -24000,
          ).copyWith(holdingId: 'h-tra', quantity: 1.75, category: null),
        );
        await anna.settle();

        String holdingPath(String account, String id) =>
            FirestorePaths.accountHolding(_couple, account, id);
        expect(await exists(holdingPath('a-bal', 'h-bal')), isTrue);
        expect(await exists(holdingPath('a-tra', 'h-tra')), isTrue);
        final account = await remote
            .doc(FirestorePaths.account(_couple, 'a-bal'))
            .get();
        // Liquidità + 10 quote × € 120: è il totale che vede il partner.
        expect(account.data()!['balance_cache_cents'], 100000 + 120000);

        await luca.start(prefs);
        final lucaHoldings = await luca.db.select(luca.db.holdings).get();
        expect(lucaHoldings.map((h) => h.id), ['h-tra']);
        expect(lucaHoldings.single.quantity, 5);
        final trade = (await luca.transactions())['t-buy']!;
        expect(trade.isBuy, isTrue);
        expect(trade.quantity, 1.75);
        expect(
          (await luca.accounts())['a-bal']!.balanceCacheCents,
          220000,
        );

        // Il conto diventa privato: le posizioni spariscono dal partner.
        await repo.saveAccount(
          _account(
            'a-tra',
            owner: _anna,
            visibility: AccountVisibility.private,
          ),
        );
        await anna.settle();
        await luca.settle();
        expect(await luca.db.select(luca.db.holdings).get(), isEmpty);
      },
    );

    test('stipendio confermato sincronizzato con il partner', () async {
      await anna.start(prefs);
      final confirmation = IncomeConfirmation(
        id: 'conf-1',
        coupleId: _couple,
        partnerId: _anna,
        seriesId: 'series-a',
        incomeId: 'income-a',
        month: DateTime(2026, 11),
        payDate: DateTime(2026, 11, 27),
        expectedCents: 215000,
        amountCents: 238000,
        accountId: 'a-tra',
        transactionId: 't-salary',
        confirmedAt: _t0,
        createdAt: _t0,
        updatedAt: _t0,
      );
      await anna.repo.saveConfirmation(confirmation);
      await anna.settle();
      expect(
        await exists(
          '${FirestorePaths.collection(_couple, FirestorePaths.incomeConfirmations)}/conf-1',
        ),
        isTrue,
      );
      await luca.start(prefs);
      final received = await luca.db.select(luca.db.incomeConfirmations).get();
      expect(received.single.amountCents, 238000);
      expect(received.single.month, DateTime(2026, 11));
      expect(received.single.deltaCents, 23000);
    });

    test('il partner riceve solo ciò che la privacy consente', () async {
      await annaPublishes();
      await luca.start(prefs);

      final txs = await luca.transactions();
      expect(txs.keys, containsAll(<String>['t-shared', 't-giro']));
      expect(txs.containsKey('t-priv'), isFalse);
      expect(txs.containsKey('t-bal'), isFalse);

      final accounts = await luca.accounts();
      expect(accounts.keys, containsAll(<String>['a-bal', 'joint']));
      expect(accounts.containsKey('a-priv'), isFalse);
      expect(accounts['a-bal']!.balanceCacheCents, 97500);

      // Luca vede il saldo del conto "Solo saldo" senza i movimenti e il
      // conto cointestato comprensivo del giroconto dal conto privato.
      final couple = await (luca.db.select(
        luca.db.couples,
      )).getSingle();
      final data = FinanceData(
        mode: DataMode.cloud,
        viewerId: _luca,
        couple: couple,
        partners: await luca.db.select(luca.db.partners).get(),
        allAccounts: accounts.values.toList(),
        allTransactions: txs.values.toList(),
        incomes: const [],
        allRecurring: const [],
        allScheduled: const [],
        allGoals: const [],
        allReceipts: const [],
        allWishlist: const [],
      );
      expect(data.balanceOf('a-bal'), 97500);
      expect(data.balanceOf('joint'), 150000);
      expect(data.accessFor(accounts['a-bal']!), AccountAccess.balanceOnly);
    });

    test(
      'cambio di conto e fine della condivisione: lapide, revoca e pulizia dal partner',
      () async {
        await annaPublishes();
        await luca.start(prefs);
        expect((await luca.transactions()).containsKey('t-shared'), isTrue);

        final current = (await anna.repo.getTransaction('t-shared'))!;
        await anna.repo.saveTransaction(
          current.copyWith(
            accountId: 'a-bal',
            isShared: false,
            splitMode: null,
            shareACents: 0,
            shareBCents: 0,
          ),
        );
        await anna.settle();
        await luca.settle();

        final old = (await remote.doc(txPath('a-priv', 't-shared')).get())
            .data()!;
        expect(old['tombstone'], isTrue);
        expect(old.containsKey('amount_cents'), isFalse);
        expect(await exists(txPath('a-bal', 't-shared')), isTrue);
        final revoked = (await remote.doc(sharedPath('t-shared')).get())
            .data()!;
        expect(revoked['revoked'], isTrue);
        expect(revoked.containsKey('amount_cents'), isFalse);

        expect((await anna.transactions())['t-shared']!.accountId, 'a-bal');
        expect((await luca.transactions()).containsKey('t-shared'), isFalse);
      },
    );

    test(
      'conto reso privato: il partner perde il conto e i movimenti non condivisi',
      () async {
        await anna.start(prefs);
        await anna.repo.saveAccount(_account('a-tra', owner: _anna));
        await anna.repo.saveTransaction(_tx('t-tra', 'a-tra'));
        await anna.repo.saveTransaction(
          _tx('t-tra-shared', 'a-tra', shared: true),
        );
        await anna.settle();

        await luca.start(prefs);
        expect(
          (await luca.transactions()).keys,
          containsAll(<String>['t-tra', 't-tra-shared']),
        );

        final account = (await anna.accounts())['a-tra']!;
        await anna.repo.saveAccount(
          account.copyWith(visibility: AccountVisibility.private),
        );
        await anna.settle();
        await luca.settle();

        expect((await luca.accounts()).containsKey('a-tra'), isFalse);
        final txs = await luca.transactions();
        expect(txs.containsKey('t-tra'), isFalse);
        expect(txs.containsKey('t-tra-shared'), isTrue);
      },
    );

    test('le idee regalo restano nascoste al destinatario', () async {
      await anna.start(prefs);
      WishlistItem item(String id, String? forPartner) => WishlistItem(
        id: id,
        coupleId: _couple,
        addedBy: _anna,
        listType: forPartner == null ? WishlistType.wishlist : WishlistType.gift,
        title: 'Idea $id',
        priority: 2,
        forPartnerId: forPartner,
        isDone: false,
        createdAt: _t0,
        updatedAt: _t0,
      );
      await anna.repo.saveWishlistItem(item('w-open', null));
      await anna.repo.saveWishlistItem(item('w-gift', _luca));
      await anna.settle();

      await luca.start(prefs);
      final ids = {
        for (final w in await luca.db.select(luca.db.wishlistItems).get()) w.id,
      };
      expect(ids, contains('w-open'));
      expect(ids, isNot(contains('w-gift')));
    });

    test('le modifiche locali non ancora inviate non vengono sovrascritte', () async {
      await anna.start(prefs);
      await anna.repo.saveAccount(_account('joint', joint: true));
      await anna.repo.saveTransaction(_tx('t-j', 'joint', amount: 1000));
      await anna.settle();
      await luca.start(prefs);

      // Luca modifica offline (outbox in attesa) mentre Anna pubblica.
      await luca.engine!.dispose();
      luca.engine = null;
      final mine = (await luca.repo.getTransaction('t-j'))!;
      await luca.repo.saveTransaction(mine.copyWith(amountCents: 4200));
      await anna.repo.saveTransaction(
        (await anna.repo.getTransaction('t-j'))!.copyWith(amountCents: 1500),
      );
      await anna.settle();

      await luca.start(prefs);
      // L'ultima scrittura (quella di Luca, inviata dopo) vince ovunque.
      expect((await luca.transactions())['t-j']!.amountCents, 4200);
      await anna.settle();
      expect((await anna.transactions())['t-j']!.amountCents, 4200);
    });

    test(
      'soglie mensili (category_budgets): privacy Mio/Tuo/Nostro rispettata in sync',
      () async {
        await anna.start(prefs);
        CategoryBudget budget(
          String id, {
          String? ownerId,
          String category = 'alimentari',
          int limit = 50000,
          bool isPrivate = false,
        }) => CategoryBudget(
          id: id,
          coupleId: _couple,
          ownerId: ownerId,
          category: category,
          monthlyLimitCents: limit,
          isPrivate: isPrivate,
          createdAt: _t0,
          updatedAt: _t0,
        );

        await anna.repo.saveCategoryBudget(budget('cb-couple'));
        await anna.repo.saveCategoryBudget(
          budget(
            'cb-anna-pub',
            ownerId: _anna,
            category: 'ristoranti',
            limit: 20000,
          ),
        );
        await anna.repo.saveCategoryBudget(
          budget(
            'cb-anna-priv',
            ownerId: _anna,
            category: 'shopping',
            limit: 15000,
            isPrivate: true,
          ),
        );
        await anna.settle();

        await luca.start(prefs);
        final lucaIds = {
          for (final b in await luca.db.select(luca.db.categoryBudgets).get())
            b.id,
        };
        expect(lucaIds, containsAll(<String>['cb-couple', 'cb-anna-pub']));
        expect(lucaIds, isNot(contains('cb-anna-priv')));

        // Anna rende privata anche la soglia ristoranti: scompare da Luca.
        final pub = (await anna.repo.getCategoryBudget('cb-anna-pub'))!;
        await anna.repo.saveCategoryBudget(pub.copyWith(isPrivate: true));
        await anna.settle();
        await luca.settle();

        final lucaIdsAfter = {
          for (final b in await luca.db.select(luca.db.categoryBudgets).get())
            b.id,
        };
        expect(lucaIdsAfter, contains('cb-couple'));
        expect(lucaIdsAfter, isNot(contains('cb-anna-pub')));
      },
    );

    test(
      'spesa condivisa revocata e poi ricondivisa torna visibile al partner',
      () async {
        await annaPublishes();
        await luca.start(prefs);
        expect((await luca.transactions()).containsKey('t-shared'), isTrue);

        // Revoca condivisione.
        final tx = (await anna.repo.getTransaction('t-shared'))!;
        await anna.repo.saveTransaction(
          tx.copyWith(
            isShared: false,
            splitMode: null,
            shareACents: 0,
            shareBCents: 0,
          ),
        );
        await anna.settle();
        await luca.settle();
        expect((await luca.transactions()).containsKey('t-shared'), isFalse);

        // Ricondivisione: il documento in shared_transactions torna attivo.
        final unshared = (await anna.repo.getTransaction('t-shared'))!;
        await anna.repo.saveTransaction(
          unshared.copyWith(
            isShared: true,
            splitMode: SplitMode.equal,
            shareACents: 1500,
            shareBCents: 1500,
          ),
        );
        await anna.settle();
        await luca.settle();
        expect((await luca.transactions()).containsKey('t-shared'), isTrue);
      },
    );
  });
}
