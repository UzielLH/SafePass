import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/pickup_qr.dart';
import '../../services/qr_service.dart';
import '../../widgets/avatar.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/sp_loader.dart';
import '../../widgets/sp_top_bar.dart';
import '../../widgets/status_pill.dart';

class QrDisplayScreen extends StatefulWidget {
  final Map<String, dynamic>? initialArgs;
  const QrDisplayScreen({super.key, this.initialArgs});

  @override
  State<QrDisplayScreen> createState() => _QrDisplayScreenState();
}

class _QrDisplayScreenState extends State<QrDisplayScreen> {
  PickupQr? _qr;
  Timer? _tick;
  Duration _remaining = Duration.zero;
  bool _shaking = false;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  Future<void> _generate() async {
    final args = widget.initialArgs;
    if (args == null) {
      setState(() {
        _error = 'No se recibieron datos para generar el QR.';
        _loading = false;
      });
      return;
    }
    try {
      final preset = QrExpiryPreset.values.firstWhere(
        (p) => p.name == args['expiryPreset'],
        orElse: () => QrExpiryPreset.oneHour,
      );
      final customIso = args['customExpiryIso'] as String?;
      final qr = await QrService.instance.generate(
        childId: args['childId'] as String,
        childName: args['childName'] as String? ?? '',
        childPhotoUrl: args['childPhotoUrl'] as String?,
        childEmoji: args['childEmoji'] as String?,
        pickupPersonName: args['pickupPersonName'] as String? ?? '',
        pickupPersonRelation: args['pickupPersonRelation'] as String?,
        pickupPersonPhotoUrl: args['pickupPersonPhotoUrl'] as String?,
        pickupPersonEmoji: args['pickupPersonEmoji'] as String?,
        delegated: args['delegated'] as bool? ?? false,
        expiry: preset,
        customExpiry: customIso != null ? DateTime.tryParse(customIso) : null,
        oneTimeUse: args['oneTimeUse'] as bool? ?? true,
      );
      if (!mounted) return;
      setState(() {
        _qr = qr;
        _remaining = qr.timeRemaining();
        _loading = false;
      });
      _startTicking();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'No pudimos generar el QR. Intenta de nuevo.';
        _loading = false;
      });
    }
  }

  void _startTicking() {
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _qr == null) return;
      final remaining = _qr!.timeRemaining();
      if (remaining == Duration.zero && !_shaking) {
        _shaking = true;
      }
      setState(() => _remaining = remaining);
      if (remaining == Duration.zero) {
        _tick?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.white,
        appBar: const SPTopBar(title: 'Código QR'),
        body: const SPLoader(),
      );
    }
    if (_error != null) {
      return Scaffold(
        backgroundColor: AppColors.white,
        appBar: const SPTopBar(title: 'Código QR'),
        body: SPErrorState(message: _error!, onRetry: _generate),
      );
    }

    final qr = _qr!;
    final expired = _remaining == Duration.zero;

    return Scaffold(
      backgroundColor: expired ? AppColors.dangerSurface : AppColors.white,
      appBar: SPTopBar(
        title: 'Código QR',
        showBack: true,
        background: expired ? AppColors.dangerSurface : AppColors.white,
        divider: false,
        onBack: () => context.go('/parent/home'),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
          child: Column(
            children: [
              StatusPill(
                label: expired ? 'Expirado' : 'Activo',
                variant: expired ? PillVariant.expired : PillVariant.active,
                showDot: true,
                pulse: !expired,
              ),
              const SizedBox(height: AppSpacing.xl),
              AnimatedScale(
                scale: expired ? 0.96 : 1,
                duration: const Duration(milliseconds: 250),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 250),
                  opacity: expired ? 0.45 : 1,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadius.sheet),
                      border: Border.all(
                        color: expired ? AppColors.dangerRed : AppColors.primaryLight,
                        width: 2,
                      ),
                    ),
                    child: QrImageView(
                      data: qr.toPayload(),
                      version: QrVersions.auto,
                      size: 240,
                      backgroundColor: AppColors.white,
                      foregroundColor: AppColors.textDark,
                      errorStateBuilder: (_, __) => const SPLoader(),
                    ),
                  ),
                ),
              ),
              if (expired) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Este código ya no es válido',
                  style: AppTextStyles.labelLg.copyWith(color: AppColors.dangerRed),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SPAvatar(
                    size: AppSizes.avatar48,
                    emoji: qr.childEmoji,
                    photoUrl: qr.childPhotoUrl,
                    initials: qr.childName.isNotEmpty
                        ? qr.childName.characters.first.toUpperCase()
                        : '?',
                    background: AppColors.neutralGray1,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(qr.childName, style: AppTextStyles.labelLg),
                      Text(
                        'Recoge: ${qr.pickupPersonName}',
                        style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (!expired)
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Vence en ',
                        style: AppTextStyles.bodyMd.copyWith(color: AppColors.neutralGray2),
                      ),
                      TextSpan(
                        text: Formatters.countdown(_remaining),
                        style: AppTextStyles.labelLg.copyWith(color: AppColors.accentOrange),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.xs),
              Text(qr.code, style: AppTextStyles.mono),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: qr.delegated ? 'Compartir con contacto' : 'Compartir como imagen',
                icon: Icons.share_outlined,
                variant: SPButtonVariant.outlined,
                onPressed: expired
                    ? null
                    : () => context.push('/parent/share-qr', extra: {
                          'qrCode': qr.code,
                          'childName': qr.childName,
                          'childEmoji': qr.childEmoji,
                          'pickupPersonName': qr.pickupPersonName,
                        }),
              ),
              const SizedBox(height: AppSpacing.sm),
              PrimaryButton(
                label: 'Regenerar',
                icon: Icons.refresh_rounded,
                variant: SPButtonVariant.outlined,
                onPressed: () => context.pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
