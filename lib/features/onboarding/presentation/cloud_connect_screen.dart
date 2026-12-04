import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/repositories/finance_repository.dart';
import '../../../core/domain/enums.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/services/cloud_service.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/sheets.dart';

/// Stato del progetto Firebase e accesso con email e password.
class CloudConnectScreen extends ConsumerStatefulWidget {
  const CloudConnectScreen({super.key});

  @override
  ConsumerState<CloudConnectScreen> createState() => _CloudConnectScreenState();
}

class _CloudConnectScreenState extends ConsumerState<CloudConnectScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = false;
  bool _busy = false;
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _authenticate() async {
    final email = _email.text.trim();
    final password = _password.text;
    if (!email.contains('@') || password.length < 6) {
      setState(() => _error = context.l10n.cloudConnectInvalid);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final cloud = CloudService.instance;
    try {
      if (_signUp) {
        await cloud.signUp(email, password);
      } else {
        await cloud.signIn(email, password);
      }
      ref.invalidate(cloudUserProvider);
      await Haptics.success();

      // Telefono nuovo ma account già in coppia: si riparte dai dati cloud.
      final membership = await cloud.existingMembership();
      if (!mounted) return;
      if (membership != null) {
        await _restoreExisting(membership);
      } else {
        await context.push<void>('/onboarding/pair');
      }
    } catch (e) {
      setState(() => _error = CloudService.describeError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreExisting(PairingResult membership) async {
    final repo = ref.read(financeRepositoryProvider);
    await repo.wipeAll();
    await ref
        .read(sessionControllerProvider.notifier)
        .prepare(
          mode: DataMode.cloud,
          coupleId: membership.coupleId,
          partnerId: membership.partnerId,
        );
    await _waitForSync();
    final couple = await ref
        .read(financeRepositoryProvider)
        .getCouple(membership.coupleId);
    if (couple == null) {
      if (mounted) {
        setState(
          () => _error = context.l10n.cloudConnectDownloadFailed,
        );
      }
      return;
    }
    await ref
        .read(sessionControllerProvider.notifier)
        .start(
          mode: DataMode.cloud,
          coupleId: membership.coupleId,
          partnerId: membership.partnerId,
        );
  }

  /// Attende che il SyncEngine abbia scaricato i dati della coppia.
  Future<void> _waitForSync() async {
    ref.read(syncControllerProvider);
    final repo = ref.read(financeRepositoryProvider);
    final coupleId = ref.read(sessionControllerProvider).coupleId!;
    for (var i = 0; i < 40; i++) {
      if (await _hasCouple(repo, coupleId)) return;
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
  }

  Future<bool> _hasCouple(FinanceRepository repo, String coupleId) async =>
      await repo.getCouple(coupleId) != null;

  @override
  Widget build(BuildContext context) {
    final cloud = CloudService.instance;
    final user = ref.watch(cloudUserProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settingsCloudSync)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            Text(
              context.l10n.cloudConnectIntro,
              style: context.text.bodyMedium?.copyWith(
                color: context.fin.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        cloud.isAvailable
                            ? AppIcons.cloudCheck
                            : AppIcons.cloudOff,
                        color: cloud.isAvailable
                            ? context.colors.primary
                            : context.fin.negative,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          context.l10n.cloudConnectStep1,
                          style: context.text.titleMedium,
                        ),
                      ),
                      if (cloud.isAvailable)
                        StatusPill(
                          context.l10n.cloudConnectLinked,
                          color: context.fin.positive,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    cloud.isAvailable
                        ? context.l10n.cloudConnectProject(cloud.projectId ?? '—')
                        : context.l10n.cloudConnectNotConfigured,
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AnimatedOpacity(
              opacity: cloud.isAvailable ? 1 : 0.4,
              duration: const Duration(milliseconds: 250),
              child: IgnorePointer(
                ignoring: !cloud.isAvailable,
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(AppIcons.user, color: context.colors.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              context.l10n.cloudConnectStep2,
                              style: context.text.titleMedium,
                            ),
                          ),
                          if (user != null)
                            StatusPill(
                              context.l10n.cloudConnected,
                              color: context.fin.positive,
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (user != null) ...[
                        Text(
                          context.l10n.cloudConnectSignedInAs(user.email ?? '—'),
                          style: context.text.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  await cloud.signOut(
                                    ref.read(sharedPreferencesProvider),
                                  );
                                  ref.invalidate(cloudUserProvider);
                                },
                                child: Text(context.l10n.cloudSignOutAction),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton(
                                onPressed: _busy
                                    ? null
                                    : () async {
                                        setState(() => _busy = true);
                                        final membership = await cloud
                                            .existingMembership()
                                            .catchError((Object _) => null);
                                        if (!context.mounted) return;
                                        setState(() => _busy = false);
                                        if (membership != null) {
                                          await _restoreExisting(membership);
                                        } else if (context.mounted) {
                                          await context.push<void>(
                                            '/onboarding/pair',
                                          );
                                        }
                                      },
                                child: Text(context.l10n.commonContinue),
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        SegmentedButton<bool>(
                          segments: [
                            ButtonSegment(
                              value: false,
                              label: Text(context.l10n.cloudConnectSignIn),
                            ),
                            ButtonSegment(
                              value: true,
                              label: Text(context.l10n.cloudConnectSignUp),
                            ),
                          ],
                          selected: {_signUp},
                          showSelectedIcon: false,
                          onSelectionChanged: (s) =>
                              setState(() => _signUp = s.first),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          decoration: InputDecoration(
                            labelText: context.l10n.cloudConnectEmail,
                            prefixIcon: const Icon(AppIcons.email),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _password,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          onSubmitted: (_) {
                            if (!_busy) _authenticate();
                          },
                          decoration: InputDecoration(
                            labelText: context.l10n.cloudConnectPassword,
                            prefixIcon: const Icon(AppIcons.key),
                            suffixIcon: IconButton(
                              tooltip: _obscurePassword
                                  ? context.l10n.cloudShowPassword
                                  : context.l10n.cloudHidePassword,
                              onPressed: () {
                                Haptics.selection();
                                setState(
                                  () => _obscurePassword = !_obscurePassword,
                                );
                              },
                              icon: Icon(
                                _obscurePassword
                                    ? AppIcons.eye
                                    : AppIcons.eyeSlash,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _busy ? null : _authenticate,
                            child: Text(
                              _signUp
                                  ? context.l10n.cloudConnectCreateAccount
                                  : context.l10n.cloudConnectSignIn,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (_busy)
              const Padding(
                padding: EdgeInsets.only(top: 20),
                child: LoadingView(),
              ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              MutedBox(
                color: context.colors.errorContainer,
                child: Row(
                  children: [
                    Icon(
                      AppIcons.error,
                      color: context.colors.onErrorContainer,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _error!,
                        style: TextStyle(
                          color: context.colors.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () => showSnack(
                context,
                context.l10n.cloudConnectDemoFirst,
              ),
              icon: const Icon(AppIcons.help),
              label: Text(context.l10n.cloudConnectNotYet),
            ),
          ],
        ),
      ),
    );
  }
}
