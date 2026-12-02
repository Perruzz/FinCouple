import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/money_text.dart';

/// Riga di un movimento (liste, Home, dettaglio obiettivi).
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.tx,
    required this.data,
    this.onTap,
    this.showDate = true,
  });

  final FinTransaction tx;
  final FinanceData data;
  final VoidCallback? onTap;
  final bool showDate;

  IconData? get _kindIcon => switch (tx.kind) {
    TxKind.transfer => Icons.swap_horiz_rounded,
    TxKind.settlement => Icons.handshake_rounded,
    TxKind.adjustment => Icons.auto_graph_rounded,
    TxKind.goalDeposit => Icons.savings_rounded,
    TxKind.goalWithdrawal => Icons.savings_outlined,
    TxKind.income => Icons.south_west_rounded,
    TxKind.expense => null,
  };

  /// Segno dell'importo dal punto di vista della coppia.
  int get _signedAmount => switch (tx.kind) {
    TxKind.income || TxKind.goalWithdrawal => tx.amountCents,
    TxKind.adjustment => tx.amountCents,
    TxKind.expense || TxKind.goalDeposit => -tx.amountCents,
    TxKind.transfer || TxKind.settlement => -tx.amountCents,
  };

  @override
  Widget build(BuildContext context) {
    final payer = data.partnerById(tx.partnerId);
    final fin = context.fin;
    final subtitleParts = <String>[
      if (showDate) Dates.relative(tx.occurredOn),
      if (tx.kind.hasTarget)
        '${data.accountLabel(tx.accountId)} → ${tx.toAccountId == null ? data.nameOf(_receiverId()) : data.accountLabel(tx.toAccountId)}'
      else
        data.accountLabel(tx.accountId),
    ];
    final myShare = tx.isShared ? data.shareOf(tx, data.me.id) : null;
    final neutral = tx.kind == TxKind.transfer || tx.kind.isGoal;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                MacroareaIcon(
                  macroarea: tx.macroarea,
                  icon: _kindIcon,
                  size: 44,
                ),
                if (payer != null)
                  Positioned(
                    right: -4,
                    bottom: -4,
                    child: PartnerAvatar(partner: payer, size: 20, ring: false),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          tx.title,
                          style: context.text.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (tx.isShared) ...[
                        const SizedBox(width: 6),
                        Icon(
                          Icons.people_alt_rounded,
                          size: 14,
                          color: fin.joint,
                        ),
                      ],
                      if (tx.receiptId != null) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.receipt_rounded,
                          size: 13,
                          color: fin.textSecondary,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitleParts.join(' · '),
                    style: context.text.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                MoneyText(
                  _signedAmount,
                  showSign: true,
                  animate: false,
                  color: neutral
                      ? context.colors.onSurface
                      : (_signedAmount > 0
                            ? fin.positive
                            : context.colors.onSurface),
                  style: context.text.titleSmall,
                ),
                if (myShare != null && myShare != tx.amountCents)
                  MoneyText(
                    myShare,
                    animate: false,
                    style: context.text.labelSmall?.copyWith(
                      color: fin.textSecondary,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String? _receiverId() {
    final a = data.partnerA;
    final b = data.partnerB;
    if (a == null || b == null) return null;
    return tx.partnerId == a.id ? b.id : a.id;
  }
}
