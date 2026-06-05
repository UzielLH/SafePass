import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/pickup_event.dart';
import '../../services/pickups_service.dart';
import '../../widgets/avatar.dart';
import '../../widgets/parent_bottom_nav.dart';
import '../../widgets/sp_loader.dart';
import '../../widgets/sp_top_bar.dart';
import '../../widgets/status_pill.dart';

class PickupHistoryScreen extends StatefulWidget {
  const PickupHistoryScreen({super.key});

  @override
  State<PickupHistoryScreen> createState() => _PickupHistoryScreenState();
}

class _PickupHistoryScreenState extends State<PickupHistoryScreen> {
  HistoryFilter _filter = HistoryFilter.all;
  Future<List<PickupEvent>>? _future;

  @override
  void initState() {
    super.initState();
    _future = PickupsService.instance.history(filter: _filter);
  }

  void _setFilter(HistoryFilter f) {
    setState(() {
      _filter = f;
      _future = PickupsService.instance.history(filter: f);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: SPTopBar(
        title: 'Historial de recogidas',
        showBack: true,
        onBack: () => context.go('/parent/home'),
        actions: [
          IconButton(
            onPressed: () => _showFilterSheet(),
            icon: const Icon(Icons.tune, color: AppColors.primaryDark),
            tooltip: 'Filtros',
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              scrollDirection: Axis.horizontal,
              children: HistoryFilter.values.map(_chip).toList(),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<PickupEvent>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const SPLoader();
                }
                if (snap.hasError) {
                  return SPErrorState(
                    message: 'No pudimos cargar el historial.',
                    onRetry: () => _setFilter(_filter),
                  );
                }
                final items = snap.data ?? const [];
                if (items.isEmpty) {
                  return SPEmptyState(
                    icon: Icons.history_outlined,
                    title: 'Aún no hay recogidas',
                    subtitle: 'Cuando registres una, aparecerá en este historial.',
                  );
                }
                final grouped = _groupByDay(items);
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xxxl,
                  ),
                  itemCount: grouped.length,
                  itemBuilder: (_, i) {
                    final group = grouped[i];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                          child: Text(group.label, style: AppTextStyles.h4.copyWith(fontSize: 16)),
                        ),
                        ...group.events.map((e) => _itemTile(e)),
                        const Divider(),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: const ParentBottomNav(activeIndex: 0),
    );
  }

  Widget _chip(HistoryFilter f) {
    final selected = f == _filter;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.xs),
      child: ChoiceChip(
        selected: selected,
        label: Text(f.label),
        selectedColor: AppColors.primaryDark,
        backgroundColor: AppColors.neutralGray1,
        labelStyle: AppTextStyles.labelMd.copyWith(
          color: selected ? AppColors.white : AppColors.textDark,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        onSelected: (_) => _setFilter(f),
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Filtrar por', style: AppTextStyles.h4),
              const SizedBox(height: AppSpacing.sm),
              ...HistoryFilter.values.map(
                (f) => RadioListTile<HistoryFilter>(
                  contentPadding: EdgeInsets.zero,
                  value: f,
                  groupValue: _filter,
                  onChanged: (v) {
                    if (v != null) {
                      _setFilter(v);
                      Navigator.pop(ctx);
                    }
                  },
                  title: Text(f.label, style: AppTextStyles.labelMd),
                  activeColor: AppColors.primaryDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _itemTile(PickupEvent e) {
    final variant = switch (e.outcome) {
      PickupOutcome.success => PillVariant.success,
      PickupOutcome.delegated => PillVariant.delegated,
      PickupOutcome.expired => PillVariant.expired,
      PickupOutcome.invalid => PillVariant.invalid,
    };
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.card),
      onTap: () => _showDetailSheet(e),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 48,
              child: Text(
                Formatters.hourMinute(e.timestamp),
                style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
              ),
            ),
            SPAvatar(
              size: AppSizes.avatar32,
              emoji: e.childEmoji,
              photoUrl: e.childPhotoUrl,
              initials: e.childName.characters.firstOrNull?.toUpperCase() ?? '?',
              background: AppColors.neutralGray1,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.childName, style: AppTextStyles.labelMd),
                  Text(
                    'Recogido por ${e.pickedByName}',
                    style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      StatusPill(label: e.outcome.label, variant: variant, size: PillSize.sm),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          e.school,
                          style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetailSheet(PickupEvent e) {
    final variant = switch (e.outcome) {
      PickupOutcome.success => PillVariant.success,
      PickupOutcome.delegated => PillVariant.delegated,
      PickupOutcome.expired => PillVariant.expired,
      PickupOutcome.invalid => PillVariant.invalid,
    };
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Center(child: StatusPill(label: e.outcome.label, variant: variant)),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  SPAvatar(
                    size: AppSizes.avatar64,
                    emoji: e.childEmoji,
                    photoUrl: e.childPhotoUrl,
                    initials: e.childName.characters.firstOrNull?.toUpperCase() ?? '?',
                    background: AppColors.neutralGray1,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.childName, style: AppTextStyles.h4),
                        Text(
                          e.school,
                          style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _detailRow('Recogido por', '${e.pickedByName}${e.pickedByRelation != null ? ' · ${e.pickedByRelation}' : ''}'),
              _detailRow('Verificado', Formatters.dateTimeLog(e.timestamp)),
              if (e.verifiedByTeacherName != null)
                _detailRow('Maestro/a', e.verifiedByTeacherName!),
              if (e.qrCode != null) _detailRow('Código QR', e.qrCode!),
              if (e.geo != null) ...[
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Mapa disponible próximamente.')),
                    );
                  },
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('Ver en mapa'),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              key,
              style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
            ),
          ),
          Expanded(child: Text(value, style: AppTextStyles.labelMd)),
        ],
      ),
    );
  }

  List<_Group> _groupByDay(List<PickupEvent> items) {
    final map = <String, List<PickupEvent>>{};
    for (final e in items) {
      final key = Formatters.relativeGroup(e.timestamp);
      map.putIfAbsent(key, () => []).add(e);
    }
    return map.entries.map((e) => _Group(e.key, e.value)).toList();
  }
}

class _Group {
  final String label;
  final List<PickupEvent> events;
  _Group(this.label, this.events);
}

extension _CharFirstOrNull on Characters {
  String? get firstOrNull => isEmpty ? null : first;
}
