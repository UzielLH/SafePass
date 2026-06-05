import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/pickup_qr.dart';
import '../../services/qr_service.dart';
import '../../state/auth_state.dart';
import '../../widgets/avatar.dart';
import '../../widgets/primary_button.dart';

class QrValidationScreen extends StatefulWidget {
  final Map<String, dynamic> args;
  const QrValidationScreen({super.key, required this.args});

  @override
  State<QrValidationScreen> createState() => _QrValidationScreenState();
}

class _QrValidationScreenState extends State<QrValidationScreen> {
  bool _confirming = false;
  bool _confirmed = false;
  String? _confirmedAt;

  QrStatus get _status =>
      QrStatus.values.firstWhere(
        (s) => s.name == widget.args['status'],
        orElse: () => QrStatus.invalid,
      );

  Future<void> _confirm() async {
    setState(() => _confirming = true);
    try {
      await QrService.instance.confirmExit(
        qrCode: widget.args['qrCode'] as String? ?? '',
        teacherId: context.read<AuthState>().user?.id ?? '',
      );
      if (!mounted) return;
      final now = DateTime.now();
      setState(() {
        _confirmed = true;
        _confirmedAt =
            '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      });
      await Future.delayed(const Duration(milliseconds: 1500));
      if (!mounted) return;
      context.go('/teacher/home');
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No pudimos registrar la salida.')),
      );
      setState(() => _confirming = false);
    }
  }

  Future<void> _callParent() async {
    final phone = widget.args['parentPhone'] as String? ?? '+525550000000';
    final uri = Uri(scheme: 'tel', path: phone);
    try {
      final ok = await launchUrl(uri);
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No pudimos iniciar la llamada.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No pudimos iniciar la llamada.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _status == QrStatus.active ? _validUi() : _invalidUi();
  }

  Widget _validUi() {
    final childName = widget.args['childName'] as String? ?? 'Alumno';
    final childGrade = widget.args['childGrade'] as String?;
    final childEmoji = widget.args['childEmoji'] as String?;
    final parentName = widget.args['parentName'] as String? ?? 'Tutor';
    final parentRelation = widget.args['parentRelation'] as String? ?? 'Padre/Madre';
    final parentEmoji = widget.args['parentEmoji'] as String?;
    final expiry = widget.args['expiry'] as String?;

    return Scaffold(
      backgroundColor: AppColors.surfaceGreen,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
                  tooltip: 'Volver',
                ),
              ),
              const Spacer(),
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: AppColors.primaryMid,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: AppColors.white, size: 48),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'CÓDIGO VÁLIDO',
                style: AppTextStyles.h2.copyWith(color: AppColors.primaryDark),
                semanticsLabel: 'Código QR válido',
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadius.sheet),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SPAvatar(
                          size: AppSizes.avatar64,
                          emoji: childEmoji,
                          initials: childName.characters.firstOrNull?.toUpperCase() ?? '?',
                          background: AppColors.neutralGray1,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(childName, style: AppTextStyles.h3),
                              if (childGrade != null)
                                Text(
                                  childGrade,
                                  style: AppTextStyles.bodyMd.copyWith(color: AppColors.neutralGray2),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: AppSpacing.lg),
                    Text(
                      'Autorizado para ser recogido por:',
                      style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        SPAvatar(
                          size: AppSizes.avatar40,
                          emoji: parentEmoji,
                          initials: parentName.characters.firstOrNull?.toUpperCase() ?? '?',
                          background: AppColors.neutralGray1,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(parentName, style: AppTextStyles.labelMd),
                              Text(
                                parentRelation,
                                style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (expiry != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Válido hasta las $expiry hrs',
                        style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                      ),
                    ],
                  ],
                ),
              ),
              const Spacer(),
              if (_confirmed)
                Column(
                  children: [
                    const Icon(Icons.check_circle, color: AppColors.primaryDark, size: 36),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Salida registrada${_confirmedAt != null ? ' a las $_confirmedAt' : ''}',
                      style: AppTextStyles.labelLg.copyWith(color: AppColors.primaryDark),
                    ),
                  ],
                )
              else ...[
                PrimaryButton(
                  label: 'Confirmar salida',
                  onPressed: _confirming ? null : _confirm,
                  loading: _confirming,
                ),
                TextButton(
                  onPressed: () => context.pop(),
                  child: const Text('Cancelar'),
                ),
              ],
              const SizedBox(height: AppSpacing.xs),
            ],
          ),
        ),
      ),
    );
  }

  Widget _invalidUi() {
    final reason = widget.args['reason'] as String? ??
        (_status == QrStatus.expired
            ? 'Este código ya venció.'
            : 'Este código no es válido o ya fue utilizado.');
    final childName = widget.args['childName'] as String?;
    final isExpired = _status == QrStatus.expired;

    return Scaffold(
      backgroundColor: AppColors.dangerSurface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
                  tooltip: 'Volver',
                ),
              ),
              const Spacer(),
              _ShakeIcon(child: _xCircle()),
              const SizedBox(height: AppSpacing.lg),
              Text(
                isExpired ? 'CÓDIGO EXPIRADO' : 'CÓDIGO INVÁLIDO',
                style: AppTextStyles.h2.copyWith(color: AppColors.dangerRed),
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadius.sheet),
                ),
                child: Column(
                  children: [
                    Text(reason, style: AppTextStyles.bodyMd, textAlign: TextAlign.center),
                    if (childName != null && childName.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Alumno: $childName',
                        style: AppTextStyles.labelMd,
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Solicita al padre/tutor que genere un nuevo código.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Escanear otro código',
                onPressed: () {
                  context.pop();
                },
              ),
              const SizedBox(height: AppSpacing.xs),
              PrimaryButton(
                label: 'Contactar al padre',
                icon: Icons.phone_outlined,
                variant: SPButtonVariant.outlined,
                onPressed: _callParent,
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
          ),
        ),
      ),
    );
  }

  Widget _xCircle() {
    return Container(
      width: 80,
      height: 80,
      decoration: const BoxDecoration(
        color: AppColors.dangerRed,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.close, color: AppColors.white, size: 48),
    );
  }
}

class _ShakeIcon extends StatefulWidget {
  final Widget child;
  const _ShakeIcon({required this.child});
  @override
  State<_ShakeIcon> createState() => _ShakeIconState();
}

class _ShakeIconState extends State<_ShakeIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  )..forward();
  late final Animation<double> _anim = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: -10.0), weight: 1),
    TweenSequenceItem(tween: Tween(begin: -10.0, end: 10.0), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 10.0, end: -8.0), weight: 1),
    TweenSequenceItem(tween: Tween(begin: -8.0, end: 0.0), weight: 1),
  ]).animate(_ctrl);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, child) => Transform.translate(offset: Offset(_anim.value, 0), child: child),
      child: widget.child,
    );
  }
}

extension _CharFirstOrNull on Characters {
  String? get firstOrNull => isEmpty ? null : first;
}
