import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/entities.dart';
import '../../../core/domain/enums.dart';
import '../../../core/domain/finance_data.dart';
import '../../../core/domain/ids.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/sheets.dart';
import '../../transactions/application/transaction_service.dart';

/// Gestione dei conti "Mio, Tuo, Nostro" con la matrice privacy.
class AccountsSettingsScreen extends ConsumerWidget {
  const AccountsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Conti e privacy')),
      floatingActionButton: FinanceDataBuilder(
        builder: (context, data) => FloatingActionButton.extended(
          heroTag: 'fab-accounts',
          onPressed: () => showAccountForm(context, data),
          icon: const Icon(AppIcons.add),
          label: const Text('Nuovo conto'),
        ),
      ),
      body: FinanceDataBuilder(
        builder: (context, data) {
          final sections = <(String, List<Account>)>[
            (
              'Miei · ${data.me.displayName}',
              data.accountsOf(data.me.id, includeArchived: true),
            ),
            if (data.other != null)
              (
                'Di ${data.other!.displayName}',
                data.accountsOf(data.other!.id, includeArchived: true),
              ),
            (
              'Nostri · cointestati',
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
                        'Privato: invisibile al partner · Solo saldo: il partner vede solo il totale · Trasparente: visibilità completa. I conti cointestati sono sempre trasparenti.',
                        style: context.text.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              for (final (title, accounts) in sections) ...[
                SectionHeader(title),
                if (accounts.isEmpty)
                  Text('Nessun conto', style: context.text.bodySmall)
                else
                  AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      children: [
                        for (final a in accounts)
                          _AccountRow(account: a, data: data),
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
    final access = data.accessFor(account);
    return Opacity(
      opacity: account.isArchived ? 0.5 : 1,
      child: ListTile(
        onTap: _editable
            ? () => showAccountForm(context, data, account: account)
            : null,
        leading: Icon(
          account.type.icon,
          color: accountColor(context, account, data),
        ),
        title: Text(
          account.isArchived ? '${account.name} (chiuso)' : account.name,
        ),
        subtitle: Text(
          '${account.type.label} · ${account.isJoint ? 'Cointestato' : account.visibility.label}'
          '${access == AccountAccess.balanceOnly ? ' · vedi solo il saldo' : ''}',
        ),
        trailing: MoneyText(
          data.balanceOf(account.id),
          style: context.text.titleSmall,
        ),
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
      showSnack(context, 'Dai un nome al conto');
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

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(financeDataOrNullProvider);
    if (data == null) return const SizedBox(height: 200, child: LoadingView());
    final account = widget.account;
    final canChooseOwner =
        !_isEdit &&
        !_joint &&
        data.mode != DataMode.cloud &&
        data.other != null;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(title: _isEdit ? 'Modifica conto' : 'Nuovo conto'),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!_isEdit)
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: false,
                          label: Text('Personale'),
                          icon: Icon(AppIcons.user),
                        ),
                        ButtonSegment(
                          value: true,
                          label: Text('Cointestato'),
                          icon: Icon(AppIcons.users),
                        ),
                      ],
                      selected: {_joint},
                      showSelectedIcon: false,
                      onSelectionChanged: (s) =>
                          setState(() => _joint = s.first),
                    ),
                  if (canChooseOwner) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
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
                            onSelected: (_) => setState(() => _ownerId = p.id),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  TextField(
                    controller: _name,
                    decoration: const InputDecoration(
                      labelText: 'Nome del conto',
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
                          ? 'Debito residuo (negativo)'
                          : 'Saldo attuale',
                      allowNegative: true,
                      onChanged: (c) => _opening = c ?? 0,
                    )
                  else ...[
                    InfoRow(
                      label: 'Saldo attuale',
                      value: MoneyText(data.balanceOf(account!.id)),
                    ),
                    EuroField(
                      label: _type.isInvestment
                          ? 'Aggiorna valore di mercato'
                          : 'Rettifica saldo (opzionale)',
                      helper: 'Crea un movimento di rettifica: lo storico resta coerente.',
                      allowNegative: true,
                      onChanged: (c) => _newBalance = c,
                    ),
                  ],
                  if (!_joint) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Visibilità per il partner',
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
                            title: 'Chiudere il conto?',
                            message: 'Il conto viene archiviato: i movimenti restano nello storico e nei report.',
                            confirmLabel: 'Chiudi conto',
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
                        account.isArchived ? 'Riapri conto' : 'Chiudi conto',
                      ),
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
                child: const Text('Salva'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
