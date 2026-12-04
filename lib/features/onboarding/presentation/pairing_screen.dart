import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/domain/enums.dart';
import '../../../core/domain/ids.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/services/cloud_service.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/form_fields.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/sheets.dart';
import '../application/onboarding_draft.dart';

/// Pairing di coppia: il partner A crea lo spazio e mostra codice/QR, il
/// partner B si unisce digitando o scansionando il codice.
class PairingScreen extends ConsumerStatefulWidget {
  const PairingScreen({super.key});

  @override
  ConsumerState<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends ConsumerState<PairingScreen> {
  bool _join = false;
  bool _busy = false;
  String? _error;
  String? _inviteCode;
  final _code = TextEditingController();
  final _coupleName = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    _coupleName.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final draft = ref.read(onboardingDraftHolderProvider);
    if (!draft.me.isValid) {
      setState(() => _error = context.l10n.wizardNameRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = ref.read(financeRepositoryProvider);
      await repo.wipeAll();
      final result = await CloudService.instance.createCouple(
        coupleName: _coupleName.text.trim(),
        displayName: draft.me.name.trim(),
        iconKey: draft.me.iconKey,
        coupleId: draft.coupleId,
        partnerId: draft.me.id,
      );
      // Coppia e profilo esistono già su Firestore: subito disponibili al wizard.
      await repo.storeRemoteProfiles(result.couple!, result.partners);
      draft.coupleName = _coupleName.text.trim();
      await ref
          .read(sessionControllerProvider.notifier)
          .prepare(
            mode: DataMode.cloud,
            coupleId: result.coupleId,
            partnerId: result.partnerId,
          );
      await Haptics.success();
      setState(() => _inviteCode = result.inviteCode);
    } catch (e) {
      setState(() => _error = CloudService.describeError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _joinCouple(String code) async {
    final draft = ref.read(onboardingDraftHolderProvider);
    if (!draft.me.isValid) {
      setState(() => _error = context.l10n.wizardNameRequired);
      return;
    }
    if (code.trim().length < 6) {
      setState(() => _error = context.l10n.pairCodeLength);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = ref.read(financeRepositoryProvider);
      await repo.wipeAll();
      final partnerId = Ids.newId();
      final result = await CloudService.instance.joinCouple(
        inviteCode: code,
        displayName: draft.me.name.trim(),
        iconKey: draft.me.iconKey,
        partnerId: partnerId,
      );
      await repo.storeRemoteProfiles(result.couple!, result.partners);
      draft
        ..coupleId = result.coupleId
        ..me.id = result.partnerId;
      await ref
          .read(sessionControllerProvider.notifier)
          .prepare(
            mode: DataMode.cloud,
            coupleId: result.coupleId,
            partnerId: result.partnerId,
          );
      await Haptics.success();
      if (mounted) await context.push<void>('/onboarding/setup?role=joiner');
    } catch (e) {
      setState(() => _error = CloudService.describeError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _scan() async {
    final code = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const _QrScannerPage()));
    if (code == null) return;
    final parsed = Uri.tryParse(code)?.queryParameters['code'] ?? code;
    _code.text = parsed.toUpperCase();
    await _joinCouple(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(onboardingDraftHolderProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.profileCoupleSpace)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            if (_inviteCode == null) ...[
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(context.l10n.pairCreate),
                    icon: const Icon(AppIcons.homeAdd),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(context.l10n.pairJoin),
                    icon: const Icon(AppIcons.scan),
                  ),
                ],
                selected: {_join},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() {
                  _join = s.first;
                  _error = null;
                }),
              ),
              const SizedBox(height: 18),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.pairWho, style: context.text.titleMedium),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: draft.me.name,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: context.l10n.wizardYourName,
                        prefixIcon: const Icon(AppIcons.user),
                      ),
                      onChanged: (v) => draft.me.name = v,
                    ),
                    const SizedBox(height: 12),
                    IconChoicePicker.avatar(
                      selected: draft.me.iconKey,
                      onSelected: (key) {
                        draft.me.iconKey = key;
                        ref
                            .read(onboardingDraftHolderProvider.notifier)
                            .touch();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (!_join)
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _coupleName,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: context.l10n.pairSpaceName,
                          prefixIcon: const Padding(
                            padding: EdgeInsets.all(12),
                            child: AppIcon(AppIcons.duoHouse, size: 20),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _busy ? null : _create,
                          child: Text(context.l10n.pairCreateInvite),
                        ),
                      ),
                    ],
                  ),
                )
              else
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _code,
                        textCapitalization: TextCapitalization.characters,
                        maxLength: 6,
                        style: context.text.headlineSmall?.copyWith(
                          letterSpacing: 6,
                        ),
                        decoration: InputDecoration(
                          labelText: context.l10n.pairInviteCode,
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _busy ? null : _scan,
                              child: FittedIconLabel(
                                icon: AppIcons.scan,
                                label: context.l10n.pairScanQr,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: _busy
                                  ? null
                                  : () => _joinCouple(_code.text),
                              child: Text(
                                context.l10n.pairJoin,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ] else
              _InviteView(code: _inviteCode!),
            if (_busy)
              const Padding(
                padding: EdgeInsets.only(top: 20),
                child: LoadingView(),
              ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              MutedBox(
                color: context.colors.errorContainer,
                child: Text(
                  _error!,
                  style: TextStyle(color: context.colors.onErrorContainer),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Mostra il codice invito, il QR e attende in tempo reale il partner.
class _InviteView extends ConsumerWidget {
  const _InviteView({required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partners = ref.watch(partnersProvider).value ?? const [];
    final joined = partners.length >= 2;
    final partner = joined
        ? partners.firstWhere((p) => p.role.name == 'b')
        : null;
    return Column(
      children: [
        AppCard(
          child: Column(
            children: [
              Text(context.l10n.pairInviteTitle, style: context.text.titleLarge),
              const SizedBox(height: 6),
              Text(
                context.l10n.pairInviteHint,
                style: context.text.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              InviteQr(code: code),
              const SizedBox(height: 16),
              SelectableText(
                code,
                style: context.text.headlineMedium?.copyWith(
                  letterSpacing: 8,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  Haptics.selection();
                  Clipboard.setData(ClipboardData(text: code));
                  showSnack(context, context.l10n.inviteCopied);
                },
                icon: const Icon(AppIcons.copy),
                label: Text(context.l10n.inviteCopy),
              ),
            ],
          ),
        ).animate().fadeIn().scale(begin: const Offset(0.95, 0.95)),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: joined
              ? MutedBox(
                  key: const ValueKey('joined'),
                  color: context.colors.primaryContainer,
                  child: Row(
                    children: [
                      if (partner != null)
                        PartnerAvatar(partner: partner, size: 34)
                      else
                        const IconBadge(icon: AppIcons.duoConfetti, size: 34),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          context.l10n.pairJoined(
                            partner?.displayName ?? context.l10n.commonPartner,
                          ),
                          style: context.text.titleSmall?.copyWith(
                            color: context.colors.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : MutedBox(
                  key: const ValueKey('waiting'),
                  child: Row(
                    children: [
                      const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          context.l10n.pairWaiting,
                          style: context.text.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => context.push('/onboarding/setup?role=creator'),
            child: Text(context.l10n.pairContinueSetup),
          ),
        ),
      ],
    );
  }
}

/// QR code dell'invito (contiene un deep link `fincouple://join?code=…`).
class InviteQr extends StatelessWidget {
  const InviteQr({super.key, required this.code, this.size = 200});

  final String code;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: QrImageView(
        data: 'fincouple://join?code=$code',
        size: size,
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.circle,
          color: Color(0xFF2B2B2B),
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.circle,
          color: Color(0xFF2B2B2B),
        ),
      ),
    );
  }
}

class _QrScannerPage extends StatefulWidget {
  const _QrScannerPage();

  @override
  State<_QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<_QrScannerPage> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(context.l10n.pairScanTitle),
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: (capture) {
              if (_done) return;
              final value = capture.barcodes
                  .map((b) => b.rawValue)
                  .whereType<String>()
                  .firstOrNull;
              if (value == null) return;
              _done = true;
              Haptics.success();
              Navigator.of(context).pop(value);
            },
            errorBuilder: (context, error) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  context.l10n.pairCameraUnavailable(error.errorCode.name),
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          Center(
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(28),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
