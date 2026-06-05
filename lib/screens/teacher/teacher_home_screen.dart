import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../services/teacher_service.dart';
import '../../state/auth_state.dart';
import '../../widgets/avatar.dart';
import '../../widgets/metric_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/sp_loader.dart';
import '../../widgets/status_pill.dart';

class TeacherHomeScreen extends StatefulWidget {
  const TeacherHomeScreen({super.key});

  @override
  State<TeacherHomeScreen> createState() => _TeacherHomeScreenState();
}

class _TeacherHomeScreenState extends State<TeacherHomeScreen> {
  String _selectedGroup = '2°A';
  Future<List<TeacherStudentDto>>? _future;

  @override
  void initState() {
    super.initState();
    _future = TeacherService.instance.studentsForGroup(_selectedGroup);
  }

  void _setGroup(String g) {
    setState(() {
      _selectedGroup = g;
      _future = TeacherService.instance.studentsForGroup(g);
    });
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sheet)),
        title: const Text('Cerrar sesión'),
        content: const Text('¿Cerrar sesión?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.dangerRed),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.read<AuthState>().logout();
    if (!mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final teacher = auth.user;
    final groups = teacher?.assignedGroups ?? const ['2°A', '2°B', '3°A'];
    final exitTime = '13:30';
    final today = Formatters.fullDate(DateTime.now());

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, AppSpacing.sm, AppSpacing.sm, AppSpacing.sm,
              ),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const SPAvatar(
                        size: 36,
                        emoji: '🏫',
                        background: AppColors.primaryLight,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              teacher == null ? 'Profra.' : 'Profra. ${teacher.firstName}',
                              style: AppTextStyles.labelLg,
                            ),
                            Text(
                              teacher?.schoolId == null ? 'Escuela' : 'Esc. Primaria',
                              style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.notifications_none_rounded),
                        tooltip: 'Notificaciones',
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('No tienes notificaciones nuevas.')),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.logout_outlined),
                        tooltip: 'Cerrar sesión',
                        onPressed: _logout,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md, vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.neutralGray1,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                    child: Text(
                      '$today · Hora de salida: $exitTime',
                      style: AppTextStyles.bodySm.copyWith(color: AppColors.textDark),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<TeacherStudentDto>>(
                future: _future,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const SPLoader();
                  }
                  if (snap.hasError) {
                    return SPErrorState(
                      message: 'No pudimos cargar los alumnos.',
                      onRetry: () => _setGroup(_selectedGroup),
                    );
                  }
                  final students = snap.data ?? const [];
                  final waiting = students.where((s) => s.status == 'waiting').length;
                  final picked = students.where((s) => s.status != 'waiting').length;
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xxxl + 80,
                    ),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: MetricCard(
                              number: '$waiting',
                              label: 'Por recoger',
                              background: AppColors.neutralGray1,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: MetricCard(
                              number: '$picked',
                              label: 'Recogidos hoy',
                              background: AppColors.surfaceGreen,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: MetricCard(
                              number: '0',
                              label: 'Con retraso',
                              background: const Color(0xFFFFF4E5),
                              numberColor: AppColors.accentOrange,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        height: 40,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: groups
                              .map((g) => Padding(
                                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                                    child: ChoiceChip(
                                      selected: g == _selectedGroup,
                                      label: Text(g),
                                      labelStyle: AppTextStyles.labelMd.copyWith(
                                        color: g == _selectedGroup
                                            ? AppColors.white
                                            : AppColors.textDark,
                                      ),
                                      selectedColor: AppColors.primaryDark,
                                      backgroundColor: AppColors.neutralGray1,
                                      side: BorderSide.none,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(AppRadius.pill),
                                      ),
                                      onSelected: (_) => _setGroup(g),
                                    ),
                                  ))
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (students.isEmpty)
                        SPEmptyState(
                          icon: Icons.celebration_outlined,
                          title: 'Sin alumnos en este grupo',
                        )
                      else
                        ...students.map(_studentRow),
                      const SizedBox(height: AppSpacing.md),
                      OutlinedButton.icon(
                        onPressed: () => context.push('/teacher/exit-control'),
                        icon: const Icon(Icons.list_alt_outlined),
                        label: const Text('Control de salidas'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: PrimaryButton(
            label: 'Escanear QR de recogida',
            icon: Icons.qr_code_scanner_outlined,
            onPressed: () => context.push('/teacher/scanner'),
          ),
        ),
      ),
    );
  }

  Widget _studentRow(TeacherStudentDto s) {
    final variant = switch (s.status) {
      'waiting' => PillVariant.pending,
      'picked' => PillVariant.success,
      'delegated' => PillVariant.delegated,
      _ => PillVariant.pending,
    };
    final label = switch (s.status) {
      'waiting' => 'En espera',
      'picked' => 'Recogido',
      'delegated' => 'Delegado',
      _ => s.status,
    };
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          SPAvatar(
            size: AppSizes.avatar40,
            emoji: s.emojiAvatar,
            photoUrl: s.photoUrl,
            initials: s.fullName.characters.firstOrNull?.toUpperCase() ?? '?',
            background: AppColors.neutralGray1,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.fullName, style: AppTextStyles.labelMd),
                if (s.pickedAt != null)
                  Text(
                    s.pickedAt!,
                    style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                  ),
              ],
            ),
          ),
          StatusPill(label: label, variant: variant, size: PillSize.sm),
        ],
      ),
    );
  }
}

extension _CharFirstOrNull on Characters {
  String? get firstOrNull => isEmpty ? null : first;
}
