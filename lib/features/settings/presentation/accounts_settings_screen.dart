import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/ids.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/finance_badges.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/sheets.dart';
import '../../transactions/application/transaction_service.dart';

/// Gestione dei conti "Mio, Tuo, Nostro" con la matrice privacy.
class AccountsSettingsScreen extends ConsumerWidget {
  const AccountsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fabData = ref.watch(financeDataOrNullProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.settingsAccounts),
        actions: const [PrivacyEyeButton()],
      ),
      floatingActionButton: fabData == null
          ? null
          : FloatingActionButton.extended(
              heroTag: 'fab-accounts',
              onPressed: () => showAccountForm(context, fabData),
              icon: const Icon(AppIcons.add),
              label: Text(context.l10n.accountsNew),
            ),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final l10n = context.l10n;
          final sections = <(String, List<Account>)>[
            (
              l10n.accountsMine(data.me.displayName),
              data.accountsOf(data.me.id, includeArchived: true),
            ),
            if (data.other != null)
              (
                l10n.accountsOf(data.other!.displayName),
                data.accountsOf(data.other!.id, includeArchived: true),
              ),
            (
              l10n.accountsJoint,
              data.accounts.where((a) => a.isJoint).toList(),
            ),
          ];
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
            children: [
              MutedBox(
                child: Row(
                  children: [
                    const Icon(AppIcons.shieldCheck),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.accountsPrivacyNote,
                        style: context.text.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              for (final (title, accounts) in sections) ...[
                SectionHeader(title),
                if (accounts.isEmpty)
                  Text(l10n.accountsNone, style: context.text.bodySmall)
                else
                  AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      children: [
                        for (final (i, a) in accounts.indexed) ...[
                          if (i > 0)
                            const Divider(height: 1, indent: 68, endIndent: 16),
                          _AccountRow(account: a, data: data),
                        ],
                      ],
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({required this.account, required this.data});

  final Account account;
  final FinanceData data;

  bool get _editable =>
      data.mode != DataMode.cloud ||
      account.isJoint ||
      account.ownerId == data.me.id;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final access = data.accessFor(account);
    final tint = accountColor(context, account, data);
    return Opacity(
      opacity: account.isArchived ? 0.5 : 1,
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 14, right: 6),
        horizontalTitleGap: 10,
        onTap: access == AccountAccess.hidden
            ? null
            : () {
                Haptics.light();
                context.push('/accounts/${account.id}');
              },
        leading: IconBadge(icon: account.type.icon, tint: tint, size: 38),
        title: LayoutBuilder(
          builder: (context, constraints) => Row(
            children: [
              Expanded(
                child: Text(
                  account.isArchived
                      ? l10n.accountsClosedName(account.name)
                      : account.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth * 0.55,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: MoneyText(
                    data.balanceOf(account.id),
                    style: context.text.titleSmall,
                  ),
                ),
              ),
            ],
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(account.type.label, style: context.text.bodySmall),
              PrivacyBadge(account: account, data: data),
            ],
          ),
        ),
        trailing: _editable
            ? IconButton(
                tooltip: l10n.commonEdit,
                visualDensity: VisualDensity.compact,
                icon: const Icon(AppIcons.edit, size: 19),
                onPressed: () {
                  Haptics.light();
                  showAccountForm(context, data, account: account);
                },
              )
            : (access == AccountAccess.hidden
                  ? null
                  : const Icon(AppIcons.chevronRight)),
      ),
    );
  }
}

/// Form di creazione/modifica conto.
Future<void> showAccountForm(
  BuildContext context,
  FinanceData data, {
  Account? account,
}) {
  return showAppSheet<void>(
    context,
    expand: true,
    builder: (_) => _AccountForm(account: account),
  );
}

class _AccountForm extends ConsumerStatefulWidget {
  const _AccountForm({this.account});

  final Account? account;

  @override
  ConsumerState<_AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends ConsumerState<_AccountForm> {
  late final TextEditingController _name = TextEditingController(
    text: widget.account?.name ?? '',
  );
  late AccountType _type = widget.account?.type ?? AccountType.checking;
  late AccountVisibility _visibility =
      widget.account?.visibility ?? AccountVisibility.transparent;
  late int _opening = widget.account?.openingBalanceCents ?? 0;
  late bool _joint = widget.account?.isJoint ?? false;
  String? _ownerId;
  int? _newBalance;

  bool get _isEdit => widget.account != null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save(FinanceData data) async {
    if (_name.text.trim().isEmpty) {
      await Haptics.error();
      if (mounted) showSnack(context, context.l10n.accountsNameRequired);
      return;
    }
    final repo = ref.read(financeRepositoryProvider);
    final now = DateTime.now();
    if (_isEdit) {
      final updated = widget.account!.copyWith(
        name: _name.text.trim(),
        type: _type,
        visibility: _joint ? AccountVisibility.transparent : _visibility,
      );
      await repo.saveAccount(updated);
      if (_newBalance != null) {
        await ref
            .read(transactionServiceProvider)
            .adjustBalance(
              data: data,
              account: updated,
              newBalanceCents: _newBalance!,
            );
      }
    } else {
      final ownerId = _joint ? null : (_ownerId ?? data.me.id);
      await repo.saveAccount(
        Account(
          id: Ids.newId(),
          coupleId: data.couple.id,
          ownerId: ownerId,
          isJoint: _joint,
          name: _name.text.trim(),
          type: _type,
          visibility: _joint ? AccountVisibility.transparent : _visibility,
          openingBalanceCents: _opening,
          openingDate: Dates.today(),
          colorIndex: _joint ? 6 : (data.partnerById(ownerId)?.colorIndex ?? 0),
          sortOrder: data.accounts.length,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    await Haptics.success();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete(Account account) async {
    final l10n = context.l10n;
    final repo = ref.read(financeRepositoryProvider);
    if (await repo.isAccountInUse(account.id)) {
      if (mounted) showSnack(context, l10n.accountsDeleteInUse);
      return;
    }
    if (!mounted) return;
    final ok = await confirmAction(
      context,
      title: l10n.accountsDeleteConfirm,
      message: l10n.accountsDeleteMessage(account.name),
      confirmLabel: l10n.commonDelete,
      destructive: true,
    );
    if (!ok) return;
    await repo.deleteAccount(account);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = ref.watch(financeDataOrNullProvider);
    if (data == null) return const SizedBox(height: 200, child: LoadingView());
    final account = widget.account;
    // Un conto senza movimenti né pianificazioni si può eliminare; con dati
    // collegati si archivia, così saldi e storico restano coerenti.
    final unused =
        account != null &&
        !data.allTransactions.any(
          (t) => t.accountId == account.id || t.toAccountId == account.id,
        ) &&
        !data.incomes.any((i) => i.accountId == account.id) &&
        !data.allRecurring.any(
          (r) => r.accountId == account.id || r.toAccountId == account.id,
        ) &&
        !data.allScheduled.any((s) => s.accountId == account.id);
    final canChooseOwner =
        !_isEdit &&
        !_joint &&
        data.mode != DataMode.cloud &&
        data.other != null;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(title: _isEdit ? l10n.accountsEdit : l10n.accountsNew),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!_isEdit)
                    SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(
                          value: false,
                          label: Text(l10n.accountsPersonal),
                          icon: const Icon(AppIcons.user),
                        ),
                        ButtonSegment(
                          value: true,
                          label: Text(l10n.accountsJointLabel),
                          icon: const Icon(AppIcons.users),
                        ),
                      ],
                      selected: {_joint},
                      showSelectedIcon: false,
                      onSelectionChanged: (s) {
                        Haptics.selection();
                        setState(() => _joint = s.first);
                      },
                    ),
                  if (canChooseOwner) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final p in data.partners)
                          ChoiceChip(
                            avatar: PartnerAvatar(
                              partner: p,
                              size: 22,
                              ring: false,
                            ),
                            label: Text(p.displayName),
                            selected: (_ownerId ?? data.me.id) == p.id,
                            onSelected: (_) {
                              Haptics.selection();
                              setState(() => _ownerId = p.id);
                            },
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  TextField(
                    controller: _name,
                    decoration: InputDecoration(
                      labelText: l10n.accountsNameLabel,
                    ),
                  ),
                  const SizedBox(height: 14),
                  AccountTypeSelector(
                    value: _type,
                    onChanged: (t) => setState(() => _type = t),
                  ),
                  const SizedBox(height: 14),
                  if (!_isEdit)
                    EuroField(
                      label: _type.isLiability
                          ? l10n.accountsDebtLabel
                          : l10n.accountsCurrentBalance,
                      allowNegative: true,
                      onChanged: (c) => _opening = c ?? 0,
                    )
                  else ...[
                    InfoRow(
                      label: l10n.accountsCurrentBalance,
                      value: MoneyText(data.balanceOf(account!.id)),
                    ),
                    EuroField(
                      label: data.holdingsOf(account.id).isNotEmpty
                          ? l10n.portfolioCash
                          : _type.isInvestment
                          ? l10n.accountsMarketValue
                          : l10n.accountsAdjustBalance,
                      helper: l10n.accountsAdjustHint,
                      allowNegative: true,
                      onChanged: (c) => _newBalance = c,
                    ),
                  ],
                  if (!_joint) ...[
                    const SizedBox(height: 16),
                    Text(
                      l10n.accountsVisibility,
                      style: context.text.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    VisibilitySelector(
                      value: _visibility,
                      onChanged: (v) => setState(() => _visibility = v),
                    ),
                  ],
                  if (_isEdit) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final repo = ref.read(financeRepositoryProvider);
                        if (account.isArchived) {
                          await repo.restoreAccount(account);
                        } else {
                          final ok = await confirmAction(
                            context,
                            title: l10n.accountsCloseConfirm,
                            message: l10n.accountsCloseMessage,
                            confirmLabel: l10n.accountsClose,
                          );
                          if (!ok) return;
                          await repo.archiveAccount(account);
                        }
                        if (context.mounted) Navigator.of(context).pop();
                      },
                      icon: Icon(
                        account!.isArchived
                            ? AppIcons.unarchive
                            : AppIcons.archive,
                      ),
                      label: Text(
                        account.isArchived
                            ? l10n.accountsReopen
                            : l10n.accountsClose,
                      ),
                    ),
                    if (unused)
                      TextButton.icon(
                        onPressed: () => _delete(account),
                        style: TextButton.styleFrom(
                          foregroundColor: context.colors.error,
                        ),
                        icon: const Icon(AppIcons.delete),
                        label: Text(l10n.accountsDelete),
                      ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => _save(data),
                child: Text(l10n.commonSave),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
