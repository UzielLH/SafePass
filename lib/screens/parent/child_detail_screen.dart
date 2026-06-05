import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/child.dart';
import '../../models/pickup_event.dart';
import '../../services/pickups_service.dart';
import '../../state/children_state.dart';
import '../../widgets/avatar.dart';
import '../../widgets/sp_loader.dart';
import '../../widgets/sp_top_bar.dart';
import '../../widgets/status_pill.dart';

class ChildDetailScreen extends StatefulWidget {
  final String childId;
  const ChildDetailScreen({super.key, required this.childId});

  @override
  State<ChildDetailScreen> createState() => _ChildDetailScreenState();
}

class _ChildDetailScreenState extends State<ChildDetailScreen> with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 3, vsync: this);
  Future<List<PickupEvent>>? _pickupsFuture;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<ChildrenState>().load();
    });
    _pickupsFuture = PickupsService.instance.forChild(widget.childId);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ChildrenState>();
    final child = state.byId(widget.childId);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const SPTopBar(),
      body: child == null
          ? state.isLoading
              ? const SPLoader()
              : SPEmptyState(
                  icon: Icons.error_outline,
                  title: 'No encontramos a este niño',
                  subtitle: 'Vuelve a tu lista de hijos.',
                )
          : Column(
              children: [
                _profileBlock(child),
                _tabs(),
                Expanded(
                  child: TabBarView(
                    controller: _tab,
                    children: [
                      _pickupsTab(),
                      _delegationsTab(),
                      _infoTab(child),
                    ],
                  ),
                ),
              ],
            ),
      floatingActionButton: child == null
          ? null
          : FloatingActionButton.extended(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.white,
              icon: const Icon(Icons.qr_code_2),
              label: const Text('Generar QR'),
              onPressed: () => context.push('/parent/generate-qr'),
            ),
    );
  }

  Widget _profileBlock(Child child) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          SPAvatar(
            size: AppSizes.avatar100,
            emoji: child.emojiAvatar,
            photoUrl: child.photoUrl,
            initials: child.initials,
            background: AppColors.neutralGray1,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(child.fullName, style: AppTextStyles.h3),
          const SizedBox(height: 2),
          Text(
            '${child.grade} · ${child.group}',
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.neutralGray2),
          ),
        ],
      ),
    );
  }

  Widget _tabs() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: TabBar(
        controller: _tab,
        labelColor: AppColors.primaryDark,
        unselectedLabelColor: AppColors.neutralGray2,
        indicatorColor: AppColors.primaryDark,
        indicatorWeight: 2.5,
        labelStyle: AppTextStyles.labelLg,
        unselectedLabelStyle: AppTextStyles.labelLg,
        tabs: const [
          Tab(text: 'Recogidas'),
          Tab(text: 'Delegaciones'),
          Tab(text: 'Info'),
        ],
      ),
    );
  }

  Widget _pickupsTab() {
    return FutureBuilder<List<PickupEvent>>(
      future: _pickupsFuture,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const SPLoader();
        }
        if (snap.hasError) {
          return SPErrorState(
            message: 'No pudimos cargar el historial.',
            onRetry: () => setState(() {
              _pickupsFuture = PickupsService.instance.forChild(widget.childId);
            }),
          );
        }
        final items = snap.data ?? const [];
        if (items.isEmpty) {
          return SPEmptyState(
            icon: Icons.history_outlined,
            title: 'Aún no hay recogidas registradas',
            subtitle: 'Cuando generes y uses tu primer código QR, aparecerá aquí.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (_, i) => _pickupTile(items[i]),
        );
      },
    );
  }

  Widget _pickupTile(PickupEvent e) {
    final variant = switch (e.outcome) {
      PickupOutcome.success => PillVariant.success,
      PickupOutcome.delegated => PillVariant.delegated,
      PickupOutcome.expired => PillVariant.expired,
      PickupOutcome.invalid => PillVariant.invalid,
    };
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  Formatters.relativeGroup(e.timestamp),
                  style: AppTextStyles.labelMd,
                ),
              ),
              Text(
                Formatters.hourMinute(e.timestamp),
                style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Recogido por ${e.pickedByName}',
            style: AppTextStyles.bodyMd,
          ),
          if (e.pickedByRelation != null)
            Text(
              e.pickedByRelation!,
              style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
            ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              StatusPill(label: e.outcome.label, variant: variant, size: PillSize.sm),
              const SizedBox(width: AppSpacing.xs),
              if (e.qrCode != null)
                Text(
                  e.qrCode!,
                  style: AppTextStyles.mono,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _delegationsTab() {
    return FutureBuilder<List<PickupEvent>>(
      future: _pickupsFuture,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return const SPLoader();
        final items = (snap.data ?? const [])
            .where((e) => e.outcome == PickupOutcome.delegated)
            .toList();
        if (items.isEmpty) {
          return SPEmptyState(
            icon: Icons.share_outlined,
            title: 'Sin delegaciones aún',
            subtitle: 'Las recogidas hechas por tus contactos aparecerán aquí.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (_, i) => _pickupTile(items[i]),
        );
      },
    );
  }

  Widget _infoTab(Child child) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        _infoRow('Nombre completo', child.fullName),
        _infoRow('Grado', child.grade),
        _infoRow('Grupo', child.group),
        _infoRow('Escuela', child.school),
        _infoRow('Estado actual', child.status.label),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
            ),
          ),
          Expanded(child: Text(value, style: AppTextStyles.labelMd)),
        ],
      ),
    );
  }
}
