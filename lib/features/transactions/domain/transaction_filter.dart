import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/macroarea.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';

/// Di chi è il movimento: chi l'ha pagato (spese di coppia) o il titolare
/// del conto.
enum TxPersonFilter { all, me, partner }

/// Natura del movimento.
enum TxTypeFilter {
  all,

  /// Spese personali (non divise con il partner).
  personal,

  /// Spese di coppia e pareggi ("Chi deve cosa").
  couple,

  /// Giroconti tra conti.
  transfer,

  /// Entrate.
  income,

  /// Acquisti e vendite di quote nei Conti Titoli.
  investment,
}

/// Ricerca e filtri combinabili dell'elenco movimenti.
class TransactionFilter {
  const TransactionFilter({
    this.query = '',
    this.person = TxPersonFilter.all,
    this.type = TxTypeFilter.all,
    this.macroarea,
    this.accountId,
    this.month,
  });

  final String query;
  final TxPersonFilter person;
  final TxTypeFilter type;
  final Macroarea? macroarea;
  final String? accountId;
  final DateTime? month;

  /// Numero di filtri attivi (la ricerca testuale esclusa).
  int get activeCount => [
    person != TxPersonFilter.all,
    type != TxTypeFilter.all,
    macroarea != null,
    accountId != null,
    month != null,
  ].where((active) => active).length;

  bool get hasFilters => activeCount > 0;
  bool get isSearching => query.trim().isNotEmpty;

  TransactionFilter copyWith({
    String? query,
    TxPersonFilter? person,
    TxTypeFilter? type,
    Object? macroarea = _keep,
    Object? accountId = _keep,
    Object? month = _keep,
  }) => TransactionFilter(
    query: query ?? this.query,
    person: person ?? this.person,
    type: type ?? this.type,
    macroarea: identical(macroarea, _keep)
        ? this.macroarea
        : macroarea as Macroarea?,
    accountId: identical(accountId, _keep)
        ? this.accountId
        : accountId as String?,
    month: identical(month, _keep) ? this.month : month as DateTime?,
  );

  /// Stessa ricerca, filtri azzerati.
  TransactionFilter cleared() => TransactionFilter(query: query);

  static const _keep = Object();

  List<FinTransaction> apply(FinanceData data) {
    final normalizedQuery = query.trim().toLowerCase();
    return data.transactions
        .where((t) => _matches(t, data, normalizedQuery))
        .toList();
  }

  bool matches(FinTransaction t, FinanceData data) =>
      _matches(t, data, query.trim().toLowerCase());

  bool _matches(FinTransaction t, FinanceData data, String q) {
    if (macroarea != null && t.macroarea != macroarea) return false;
    if (accountId != null &&
        t.accountId != accountId &&
        t.toAccountId != accountId) {
      return false;
    }
    if (month != null && !Dates.isSameMonth(t.occurredOn, month!)) {
      return false;
    }
    if (!_matchesPerson(t, data) || !_matchesType(t)) return false;
    return _matchesQuery(t, data, q);
  }

  bool _matchesPerson(FinTransaction t, FinanceData data) {
    final partnerId = switch (person) {
      TxPersonFilter.all => null,
      TxPersonFilter.me => data.me.id,
      TxPersonFilter.partner => data.other?.id,
    };
    if (person == TxPersonFilter.all) return true;
    if (partnerId == null) return false;
    final who = t.isShared || t.kind == TxKind.settlement
        ? t.partnerId
        : data.ownerOf(t);
    return who == partnerId;
  }

  bool _matchesType(FinTransaction t) => switch (type) {
    TxTypeFilter.all => true,
    TxTypeFilter.personal => t.kind == TxKind.expense && !t.isShared,
    TxTypeFilter.couple => t.isShared || t.kind == TxKind.settlement,
    TxTypeFilter.transfer => t.kind == TxKind.transfer,
    TxTypeFilter.income => t.kind == TxKind.income,
    TxTypeFilter.investment => t.isTrade,
  };

  bool _matchesQuery(FinTransaction t, FinanceData data, String q) {
    if (q.isEmpty) return true;
    final abs = t.amountCents.abs();
    final dotAmount = (abs / 100).toStringAsFixed(2);
    final commaAmount = dotAmount.replaceAll('.', ',');
    final holding = data.holdingById(t.holdingId);
    final haystack = [
      t.merchant,
      t.note,
      t.subcategory,
      if (t.subcategory != null) Macroarea.subcategoryLabel(t.subcategory!),
      t.macroarea?.label,
      data.accountLabel(t.accountId),
      if (t.toAccountId != null) data.accountLabel(t.toAccountId),
      holding?.name,
      holding?.symbol,
      // Importo: trova sia formato IT ("12,50") sia EN ("12.50") e parziali.
      Money.plain(abs),
      dotAmount,
      commaAmount,
    ].whereType<String>().join(' ').toLowerCase();
    return haystack.contains(q);
  }
}
