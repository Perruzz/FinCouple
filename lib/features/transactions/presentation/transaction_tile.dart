import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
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
    this.perspectiveAccountId,
  });

  final FinTransaction tx;
  final FinanceData data;
  final VoidCallback? onTap;
  final bool showDate;

  /// Nel dettaglio di un conto l'importo è l'effetto su quel conto (un
  /// giroconto in entrata è positivo).
  final String? perspectiveAccountId;

  IconData? get _kindIcon => switch (tx.kind) {
    _ when tx.isBuy => AppIcons.buy,
    _ when tx.isSell => AppIcons.sell,
    TxKind.transfer => AppIcons.swap,
    TxKind.settlement => AppIcons.duoHandshake,
    TxKind.adjustment => AppIcons.chartUp,
    TxKind.goalDeposit => AppIcons.duoSavings,
    TxKind.goalWithdrawal => AppIcons.savings,
    TxKind.income => AppIcons.arrowDownLeft,
    TxKind.expense => null,
  };

  /// Segno dell'importo dal punto di vista della coppia (o del conto).
  int get _signedAmount => perspectiveAccountId != null
      ? tx.effectOn(perspectiveAccountId!)
      : _coupleSignedAmount;

  bool get _isGlobalNeutralMove =>
      perspectiveAccountId == null &&
      (tx.kind == TxKind.transfer || tx.kind == TxKind.settlement);

  int get _coupleSignedAmount => switch (tx.kind) {
    TxKind.income || TxKind.goalWithdrawal => tx.amountCents,
    TxKind.adjustment => tx.amountCents,
    TxKind.expense || TxKind.goalDeposit => -tx.amountCents,
    TxKind.transfer || TxKind.settlement => tx.amountCents.abs(),
  };

  @override
  Widget build(BuildContext context) {
    final payer = data.partnerById(tx.partnerId);
    final fin = context.fin;
    final subtitleParts = <String>[
      if (showDate) Dates.relative(tx.occurredOn),
      if (tx.isTrade)
        tx.isBuy ? context.l10n.txKindBuy : context.l10n.txKindSell,
      if (tx.kind.hasTarget)
        '${data.accountLabel(tx.accountId)} → ${tx.toAccountId == null ? data.nameOf(_receiverId()) : data.accountLabel(tx.toAccountId)}'
      else
        data.accountLabel(tx.accountId),
    ];
    final myShare = tx.isShared ? data.shareOf(tx, data.me.id) : null;
    // Giroconti, pareggi globali, obiettivi e compravendite spostano denaro
    // senza essere entrate o uscite: importo neutro.
    final neutral =
        _isGlobalNeutralMove ||
        tx.kind.isGoal ||
        tx.isTrade ||
        (perspectiveAccountId == null && tx.kind == TxKind.transfer);

    return InkWell(
      onTap: onTap == null
          ? null
          : () {
              Haptics.light();
              onTap!();
            },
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
                        Icon(AppIcons.users, size: 14, color: fin.joint),
                      ],
                      if (tx.receiptId != null) ...[
                        const SizedBox(width: 4),
                        Icon(
                          AppIcons.receipt,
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
                  showSign: !_isGlobalNeutralMove,
                  animate: false,
                  color: neutral
                      ? context.colors.onSurface
                      : (_signedAmount > 0
                            ? fin.positive
                            : context.colors.onSurface),
                  style: context.text.titleSmall,
                ),
                if (myShare != null && myShare != tx.amountCents)
                  Text(
                    context.l10n.txYourShare(context.money(myShare)),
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
