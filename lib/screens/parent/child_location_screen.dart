import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../state/children_state.dart';
import '../../widgets/sp_top_bar.dart';

class ChildLocationScreen extends StatefulWidget {
  final String childId;
  const ChildLocationScreen({super.key, required this.childId});

  @override
  State<ChildLocationScreen> createState() => _ChildLocationScreenState();
}

class _ChildLocationScreenState extends State<ChildLocationScreen> {
  bool _alertOnLeave = true;
  double _safetyRadius = 200;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<ChildrenState>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ChildrenState>();
    final child = state.byId(widget.childId);
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: SPTopBar(title: child?.firstName == null ? 'Ubicación' : 'Ubicación de ${child!.firstName}'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xxxl,
          ),
          children: [
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Stack(
                children: [
                  const Center(
                    child: Icon(Icons.map_outlined, size: 64, color: AppColors.primaryDark),
                  ),
                  Positioned(
                    bottom: AppSpacing.sm,
                    left: AppSpacing.sm,
                    right: AppSpacing.sm,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: AppColors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(AppRadius.card),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on, color: AppColors.accentOrange, size: 18),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'Última ubicación: hace 3 min · Cerca de Esc. Primaria Benito Juárez',
                              style: AppTextStyles.bodySm,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Eventos de hoy', style: AppTextStyles.h4),
            const SizedBox(height: AppSpacing.sm),
            _timelineEvent('07:50', 'Entró a la zona escolar', Icons.login),
            _timelineEvent('13:30', 'Salió a la hora habitual', Icons.logout),
            _timelineEvent('Ahora', 'Cerca de la escuela', Icons.my_location),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Alertarme si sale de la zona escolar',
                        style: AppTextStyles.labelMd),
                  ),
                  Switch.adaptive(
                    value: _alertOnLeave,
                    onChanged: (v) => setState(() => _alertOnLeave = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('Radio de seguridad', style: AppTextStyles.labelMd)),
                      Text('${_safetyRadius.round()} m', style: AppTextStyles.labelMd),
                    ],
                  ),
                  Slider(
                    value: _safetyRadius,
                    min: 50,
                    max: 500,
                    divisions: 9,
                    activeColor: AppColors.primaryDark,
                    inactiveColor: AppColors.primaryLight,
                    onChanged: (v) => setState(() => _safetyRadius = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.primaryDark, size: 18),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'La ubicación requiere que tu hijo tenga SafePass instalado.',
                      style: AppTextStyles.bodySm.copyWith(color: AppColors.primaryDark),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextButton.icon(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Volver'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _timelineEvent(String time, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: AppColors.surfaceGreen,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primaryDark, size: 18),
          ),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(
            width: 60,
            child: Text(time, style: AppTextStyles.labelSm),
          ),
          Expanded(child: Text(label, style: AppTextStyles.bodyMd)),
        ],
      ),
    );
  }
}
