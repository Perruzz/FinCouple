import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/celebration.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/progress.dart';
import '../../../core/widgets/sheets.dart';
import '../../transactions/application/transaction_service.dart';
import '../application/ledger_providers.dart';
import '../domain/ledger_engine.dart';

/// Ledger di coppia: chi deve cosa e "Salda il conto".
class LedgerTab extends ConsumerWidget {
  const LedgerTab({super.key, required this.data});

  final FinanceData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(ledgerProvider);
    if (ledger == null) return const LoadingView();
    if (!data.isPaired) {
      return EmptyState(
        icon: AppIcons.duoEnvelope,
        actionIcon: AppIcons.qrCode,
        title: 'Il partner non si è ancora unito',
        message: 'Condividi il codice invito per iniziare a dividere le spese.',
        actionLabel: 'Mostra codice',
        onAction: () => context.push('/couple/invite'),
      );
    }
    final fin = context.fin;
    final totalPaid = ledger.paidByAThisMonth + ledger.paidByBThisMonth;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
      children: [
        HeroCard(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PartnerAvatar(
                    partner: ledger.debtor ?? ledger.partnerA,
                    size: 54,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child:
                        Icon(
                              ledger.isSettled
                                  ? AppIcons.duoHeart
                                  : AppIcons.forward,
                              color: context.colors.primary,
                              size: 30,
                            )
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .moveX(
                              begin: -3,
                              end: 3,
                              duration: 900.ms,
                              curve: Curves.easeInOut,
                            ),
                  ),
                  PartnerAvatar(
                    partner: ledger.creditor ?? ledger.partnerB,
                    size: 54,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                ledger.isSettled
                    ? 'Siete in pari'
                    : '${ledger.debtor!.displayName} deve a ${ledger.creditor!.displayName}',
                style: context.text.titleMedium,
              ),
              const SizedBox(height: 4),
              if (ledger.isSettled)
                IconBadge(
                  icon: AppIcons.duoConfetti,
                  tint: fin.positive,
                  size: 52,
                ).animate().scale(
                  begin: const Offset(0.6, 0.6),
                  duration: 600.ms,
                  curve: Curves.elasticOut,
                )
              else
                MoneyText(
                  ledger.amount,
                  countUp: true,
                  style: context.text.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: ledger.isSettled
                      ? null
                      : () => showSettleSheet(context, data, ledger),
                  icon: const Icon(AppIcons.duoHandshake),
                  label: const Text('Salda il conto'),
                ),
              ),
              if (ledger.lastSettlement != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Ultimo pareggio: ${Dates.relative(ledger.lastSettlement!.occurredOn)} · ${Money.format(ledger.lastSettlement!.amountCents)}',
                  style: context.text.labelSmall,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Spese di coppia di ${Dates.monthName(data.today)}',
                style: context.text.titleSmall,
              ),
              const SizedBox(height: 4),
              MoneyText(
                ledger.sharedThisMonth,
                style: context.text.headlineSmall,
              ),
              const SizedBox(height: 12),
              SegmentedBar(
                segments: [
                  (ledger.paidByAThisMonth.toDouble(), fin.partnerA),
                  (ledger.paidByBThisMonth.toDouble(), fin.partnerB),
                  ((ledger.sharedThisMonth - totalPaid).toDouble(), fin.joint),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  _Legend(
                    color: fin.partnerA,
                    label: 'Pagato da ${ledger.partnerA!.displayName}',
                    cents: ledger.paidByAThisMonth,
                  ),
                  _Legend(
                    color: fin.partnerB,
                    label: 'Pagato da ${ledger.partnerB!.displayName}',
                    cents: ledger.paidByBThisMonth,
                  ),
                  _Legend(
                    color: fin.joint,
                    label: 'Dal conto cointestato',
                    cents: ledger.sharedThisMonth - totalPaid,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SectionHeader('Storico'),
        if (ledger.items.isEmpty)
          const EmptyState(
            icon: AppIcons.duoHandshake,
            title: 'Nessuna spesa condivisa da un conto personale',
            compact: true,
          )
        else
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            child: Column(
              children: [
                for (final item in ledger.items.take(60))
                  _LedgerRow(item: item, data: data),
              ],
            ),
          ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({
    required this.color,
    required this.label,
    required this.cents,
  });

  final Color color;
  final String label;
  final int cents;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LegendDot(color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            '$label · ${Money.formatRounded(cents)}',
            style: context.text.labelSmall,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _LedgerRow extends StatelessWidget {
  const _LedgerRow({required this.item, required this.data});

  final LedgerItem item;
  final FinanceData data;

  @override
  Widget build(BuildContext context) {
    final payer = data.partnerById(item.payerId);
    final isSettlement = item.type == LedgerItemType.settlement;
    final other = payer?.id == data.partnerA?.id
        ? data.partnerB
        : data.partnerA;
    final share = item.deltaA.abs();
    return ListTile(
      onTap: () => context.push('/transactions/${item.tx.id}'),
      leading: MacroareaIcon(
        macroarea: item.tx.macroarea,
        icon: isSettlement ? AppIcons.duoHandshake : null,
        size: 40,
      ),
      title: Text(item.tx.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        isSettlement
            ? '${payer?.displayName} ha saldato · ${Dates.relative(item.tx.occurredOn)}'
            : 'Pagata da ${payer?.displayName} · quota di ${other?.displayName} ${Money.format(share)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        Money.format(item.tx.amountCents),
        style: context.text.titleSmall,
      ),
    );
  }
}

/// Bottom sheet "Salda il conto": registra il bonifico di pareggio.
Future<void> showSettleSheet(
  BuildContext context,
  FinanceData data,
  LedgerSummary ledger,
) {
  return showAppSheet<void>(
    context,
    builder: (_) => _SettleSheet(data: data, ledger: ledger),
  );
}

class _SettleSheet extends ConsumerStatefulWidget {
  const _SettleSheet({required this.data, required this.ledger});

  final FinanceData data;
  final LedgerSummary ledger;

  @override
  ConsumerState<_SettleSheet> createState() => _SettleSheetState();
}

class _SettleSheetState extends ConsumerState<_SettleSheet> {
  late int _amount = widget.ledger.amount;
  String? _from;
  String? _to;
  bool _saving = false;

  Partner get _debtor => widget.ledger.debtor!;
  Partner get _creditor => widget.ledger.creditor!;

  List<Account> get _fromAccounts => widget.data
      .accountsOf(_debtor.id)
      .where((a) => a.type.isCashLike)
      .toList();
  List<Account> get _toAccounts => widget.data
      .accountsOf(_creditor.id)
      .where((a) => a.type.isCashLike)
      .toList();

  @override
  void initState() {
    super.initState();
    _from = _fromAccounts.firstOrNull?.id;
    _to = _toAccounts.firstOrNull?.id;
  }

  Future<void> _save() async {
    if (_from == null || _amount <= 0) {
      showSnack(context, 'Scegli il conto da cui parte il bonifico');
      return;
    }
    setState(() => _saving = true);
    await ref
        .read(transactionServiceProvider)
        .settle(
          data: widget.data,
          debtorId: _debtor.id,
          amountCents: _amount,
          fromAccountId: _from!,
          toAccountId: _to,
        );
    if (!mounted) return;
    final settled = _amount >= widget.ledger.amount;
    if (settled) {
      await showCelebration(
        context,
        title: 'Conti in pari!',
        message: 'Il bonifico di pareggio è stato registrato.',
        icon: AppIcons.duoHandshake,
        tint: context.fin.positive,
      );
    } else {
      showSnack(context, 'Pareggio parziale registrato');
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final canWriteFrom =
        widget.data.writableAccounts.any((a) => a.id == _from) ||
        _fromAccounts.isEmpty;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Salda il conto', style: context.text.titleLarge),
            const SizedBox(height: 4),
            Text(
              '${_debtor.displayName} invia un bonifico a ${_creditor.displayName}.',
              style: context.text.bodySmall,
            ),
            const SizedBox(height: 16),
            EuroField(
              label: 'Importo',
              initialCents: _amount,
              onChanged: (c) => setState(() => _amount = c ?? 0),
            ),
            const SizedBox(height: 16),
            Text(
              'Dal conto di ${_debtor.displayName}',
              style: context.text.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in _fromAccounts)
                  ChoiceChip(
                    label: Text(a.name),
                    selected: _from == a.id,
                    onSelected: (_) => setState(() => _from = a.id),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Al conto di ${_creditor.displayName}',
              style: context.text.labelLarge,
            ),
            const SizedBox(height: 8),
            if (_toAccounts.isEmpty)
              Text(
                'I conti di ${_creditor.displayName} sono privati: l\'accredito verrà registrato senza conto.',
                style: context.text.bodySmall,
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final a in _toAccounts)
                    ChoiceChip(
                      label: Text(a.name),
                      selected: _to == a.id,
                      onSelected: (_) => setState(() => _to = a.id),
                    ),
                ],
              ),
            if (!canWriteFrom) ...[
              const SizedBox(height: 12),
              MutedBox(
                child: Text(
                  'Solo ${_debtor.displayName} può registrare il bonifico dal proprio conto.',
                  style: context.text.bodySmall,
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving || !canWriteFrom ? null : _save,
                child: Text(
                  _saving
                      ? 'Registrazione…'
                      : 'Registra bonifico di ${Money.format(_amount)}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
