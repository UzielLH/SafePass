import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../services/teacher_service.dart';
import '../../widgets/avatar.dart';
import '../../widgets/sp_loader.dart';
import '../../widgets/sp_top_bar.dart';
import '../../widgets/status_pill.dart';

enum _ExitFilter { all, picked, waiting, delegated }

extension _ExitFilterX on _ExitFilter {
  String get label => switch (this) {
        _ExitFilter.all => 'Todos',
        _ExitFilter.picked => 'Recogidos',
        _ExitFilter.waiting => 'En espera',
        _ExitFilter.delegated => 'Delegados',
      };
}

class DailyExitControlScreen extends StatefulWidget {
  const DailyExitControlScreen({super.key});

  @override
  State<DailyExitControlScreen> createState() => _DailyExitControlScreenState();
}

class _DailyExitControlScreenState extends State<DailyExitControlScreen> {
  Future<List<TeacherStudentDto>>? _future;
  _ExitFilter _filter = _ExitFilter.all;

  @override
  void initState() {
    super.initState();
    _future = _loadAllGroups();
  }

  Future<List<TeacherStudentDto>> _loadAllGroups() async {
    final groups = ['2°A', '2°B', '3°A'];
    final results = await Future.wait(
      groups.map((g) => TeacherService.instance.studentsForGroup(g)),
    );
    return results.expand((e) => e).toList();
  }

  @override
  Widget build(BuildContext context) {
    final today = Formatters.shortDate(DateTime.now());
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: SPTopBar(
        title: 'Control de salidas',
        actions: [
          IconButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Reporte exportado (demo).')),
            ),
            icon: const Icon(Icons.description_outlined, color: AppColors.primaryDark),
            tooltip: 'Exportar reporte del día',
          ),
        ],
      ),
      body: FutureBuilder<List<TeacherStudentDto>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const SPLoader();
          if (snap.hasError) {
            return SPErrorState(
              message: 'No pudimos cargar el reporte.',
              onRetry: () => setState(() => _future = _loadAllGroups()),
            );
          }
          final all = snap.data ?? const [];
          final pickedCount = all.where((s) => s.status != 'waiting').length;
          final filtered = switch (_filter) {
            _ExitFilter.all => all,
            _ExitFilter.picked => all.where((s) => s.status == 'picked').toList(),
            _ExitFilter.waiting => all.where((s) => s.status == 'waiting').toList(),
            _ExitFilter.delegated => all.where((s) => s.status == 'delegated').toList(),
          };
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xs),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: AppColors.neutralGray1,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                  ),
                  child: Text(
                    'Hoy $today',
                    style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$pickedCount de ${all.length} alumnos recogidos',
                      style: AppTextStyles.labelMd,
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: LinearProgressIndicator(
                        value: all.isEmpty ? 0 : pickedCount / all.length,
                        minHeight: 8,
                        backgroundColor: AppColors.primaryLight,
                        color: AppColors.primaryMid,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  children: _ExitFilter.values
                      .map((f) => Padding(
                            padding: const EdgeInsets.only(right: AppSpacing.xs),
                            child: ChoiceChip(
                              selected: _filter == f,
                              label: Text(f.label),
                              selectedColor: AppColors.primaryDark,
                              backgroundColor: AppColors.neutralGray1,
                              labelStyle: AppTextStyles.labelMd.copyWith(
                                color: _filter == f ? AppColors.white : AppColors.textDark,
                              ),
                              side: BorderSide.none,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppRadius.pill),
                              ),
                              onSelected: (_) => setState(() => _filter = f),
                            ),
                          ))
                      .toList(),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? SPEmptyState(
                        icon: Icons.celebration_outlined,
                        title: _filter == _ExitFilter.waiting
                            ? '¡Todos los alumnos han sido recogidos!'
                            : 'Sin registros para este filtro',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xxxl,
                        ),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, i) => _denseRow(filtered[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _denseRow(TeacherStudentDto s) {
    final variant = switch (s.status) {
      'picked' => PillVariant.success,
      'delegated' => PillVariant.delegated,
      _ => PillVariant.pending,
    };
    final label = switch (s.status) {
      'picked' => 'Recogido',
      'delegated' => 'Delegado',
      _ => 'En espera',
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          SPAvatar(
            size: AppSizes.avatar32,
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
                Text(
                  '${s.group}${s.pickedByName != null ? ' · ${s.pickedByName}' : ''}',
                  style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          SizedBox(
            width: 50,
            child: Text(
              s.pickedAt ?? '—',
              textAlign: TextAlign.right,
              style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          StatusPill(label: label, variant: variant, size: PillSize.sm),
        ],
      ),
    );
  }
}

extension _CharFirstOrNull on Characters {
  String? get firstOrNull => isEmpty ? null : first;
}
