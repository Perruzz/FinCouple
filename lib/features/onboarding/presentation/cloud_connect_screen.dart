import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/repositories/finance_repository.dart';
import '../../../core/domain/enums.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/services/cloud_service.dart';
import '../../../core/sync/sync_providers.dart';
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
      setState(() => _error = 'Email valida e password di almeno 6 caratteri.');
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
          () => _error = 'Impossibile scaricare i dati: controlla la connessione e riprova.',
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
      appBar: AppBar(title: const Text('Sincronizzazione cloud')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            Text(
              'Ogni partner accede con il proprio account. Firebase tiene i dati in sincronia in tempo reale (anche offline) e le regole di sicurezza di Firestore garantiscono la privacy di ciascun conto.',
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
                            ? Icons.cloud_done_rounded
                            : Icons.cloud_off_rounded,
                        color: cloud.isAvailable
                            ? context.colors.primary
                            : context.fin.negative,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '1 · Progetto Firebase',
                          style: context.text.titleMedium,
                        ),
                      ),
                      if (cloud.isAvailable)
                        StatusPill('Collegato', color: context.fin.positive),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    cloud.isAvailable
                        ? 'Progetto ${cloud.projectId}: autenticazione, database Firestore e Storage sono configurati dai file google-services.json (Android) e GoogleService-Info.plist (iOS).'
                        : 'Firebase non è configurato in questa build: aggiungi android/app/google-services.json e ios/Runner/GoogleService-Info.plist del tuo progetto e ricompila (vedi README). Nel frattempo puoi usare la demo o la modalità locale.',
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
                          Icon(
                            Icons.person_rounded,
                            color: context.colors.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '2 · Il tuo account',
                              style: context.text.titleMedium,
                            ),
                          ),
                          if (user != null)
                            StatusPill('Connesso', color: context.fin.positive),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (user != null) ...[
                        Text(
                          'Accesso effettuato come ${user.email}',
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
                                child: const Text('Esci'),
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
                                child: const Text('Continua'),
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(value: false, label: Text('Accedi')),
                            ButtonSegment(
                              value: true,
                              label: Text('Registrati'),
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
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.alternate_email_rounded),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _password,
                          obscureText: true,
                          autofillHints: const [AutofillHints.password],
                          decoration: const InputDecoration(
                            labelText: 'Password',
                            prefixIcon: Icon(Icons.key_rounded),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _busy ? null : _authenticate,
                            child: Text(_signUp ? 'Crea account' : 'Accedi'),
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
                      Icons.error_outline_rounded,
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
                'Puoi sempre iniziare con la demo e passare al cloud in seguito.',
              ),
              icon: const Icon(Icons.help_outline_rounded),
              label: const Text('Firebase non ancora configurato?'),
            ),
          ],
        ),
      ),
    );
  }
}
