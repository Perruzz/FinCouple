import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/money_text.dart';
import 'ledger_tab.dart';
import 'shopping_tab.dart';
import 'wishlist_tab.dart';

/// Sezione di coppia: bilancio "chi deve cosa", wishlist e lista della spesa.
class CoupleScreen extends ConsumerWidget {
  const CoupleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: FinanceDataBuilder(
          builder: (context, data) => NestedScrollView(
            headerSliverBuilder: (context, _) => [
              SliverAppBar(
                pinned: true,
                title: Text(data.couple.name),
                actions: [
                  const PrivacyEyeButton(),
                  _Members(data: data),
                  IconButton(
                    tooltip: context.l10n.coupleInviteTooltip,
                    onPressed: () => context.push('/couple/invite'),
                    icon: const Icon(AppIcons.qrCode),
                  ),
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(56),
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: context.fin.surfaceMuted,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: TabBar(
                      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                      tabs: [
                        for (final label in [
                          context.l10n.coupleTabLedger,
                          WishlistType.wishlist.label,
                          WishlistType.shopping.label,
                        ])
                          // Testo intero anche in inglese o su schermi
                          // stretti: si riduce invece di essere tagliato.
                          Tab(
                            height: 38,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(label, maxLines: 1),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            body: RefreshIndicator(
              // Forza la sincronizzazione con il partner.
              onRefresh: () =>
                  ref.read(syncControllerProvider.notifier).syncNow(),
              notificationPredicate: (n) => n.depth == 1,
              child: TabBarView(
                children: [
                  LedgerTab(data: data),
                  WishlistTab(data: data),
                  ShoppingTab(data: data),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Members extends StatelessWidget {
  const _Members({required this.data});

  final FinanceData data;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 34,
      child: Stack(
        children: [
          for (final (i, p) in data.partners.indexed)
            Positioned(
              left: i * 22.0,
              child: PartnerAvatar(partner: p, size: 34),
            ),
        ],
      ),
    );
  }
}
