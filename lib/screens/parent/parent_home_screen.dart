import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../state/auth_state.dart';
import '../../state/children_state.dart';
import '../../state/contacts_state.dart';
import '../../widgets/action_quick_card.dart';
import '../../widgets/avatar.dart';
import '../../widgets/child_card.dart';
import '../../widgets/metric_card.dart';
import '../../widgets/parent_bottom_nav.dart';
import '../../widgets/section_header.dart';
import '../../widgets/sp_loader.dart';

class ParentHomeScreen extends StatefulWidget {
  const ParentHomeScreen({super.key});

  @override
  State<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends State<ParentHomeScreen> {
  bool _hasUnread = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<ChildrenState>().load();
      context.read<ContactsState>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final user = auth.user;
    final children = context.watch<ChildrenState>();
    final contacts = context.watch<ContactsState>();

    final pickedToday = children.items
        .where((c) =>
            c.lastPickedUpAt != null &&
            _isToday(c.lastPickedUpAt!))
        .length;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xs,
              ),
              child: Row(
                children: [
                  SPAvatar(
                    size: AppSizes.avatar48,
                    initials: user?.initials,
                    emoji: '👨',
                    background: AppColors.primaryLight,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      user?.firstName ?? 'Invitado',
                      style: AppTextStyles.labelLg,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() => _hasUnread = false);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('No tienes notificaciones nuevas.')),
                      );
                    },
                    tooltip: 'Notificaciones',
                    icon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(Icons.notifications_none_rounded),
                        if (_hasUnread)
                          Positioned(
                            right: -1,
                            top: -1,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: AppColors.accentOrange,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.white, width: 1.5),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primaryDark,
                onRefresh: () async {
                  await Future.wait([
                    context.read<ChildrenState>().load(force: true),
                    context.read<ContactsState>().load(force: true),
                  ]);
                },
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.xxxl,
                  ),
                  children: [
                    Text(
                      'Hola, ${user?.firstName ?? 'Hola'} 👋',
                      style: AppTextStyles.h2,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: MetricCard(
                            number: '${children.items.length}',
                            label: 'Hijos registrados',
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: MetricCard(
                            number: '$pickedToday',
                            label: 'Recogidas hoy',
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: MetricCard(
                            number: '${contacts.items.length}',
                            label: 'Contactos',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    const SectionHeader(title: 'Mis hijos'),
                    SizedBox(
                      height: 132,
                      child: children.isLoading && children.items.isEmpty
                          ? const SPLoader()
                          : children.items.isEmpty
                              ? Center(
                                  child: Text(
                                    'Agrega a tus hijos desde tu perfil',
                                    style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                                  ),
                                )
                              : ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: children.items.length,
                                  separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
                                  itemBuilder: (_, i) {
                                    final c = children.items[i];
                                    return ChildCard(
                                      child: c,
                                      onTap: () => context.push('/parent/child/${c.id}'),
                                    );
                                  },
                                ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    const SectionHeader(title: 'Acciones rápidas'),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: AppSpacing.sm,
                      crossAxisSpacing: AppSpacing.sm,
                      childAspectRatio: 1.45,
                      children: [
                        ActionQuickCard(
                          icon: Icons.qr_code_2,
                          label: 'Generar QR',
                          onTap: () => context.push('/parent/generate-qr'),
                        ),
                        ActionQuickCard(
                          icon: Icons.send_outlined,
                          label: 'Delegar recogida',
                          onTap: () => context.push('/parent/generate-qr'),
                        ),
                        ActionQuickCard(
                          icon: Icons.people_alt_outlined,
                          label: 'Mis contactos',
                          onTap: () => context.push('/parent/contacts'),
                        ),
                        ActionQuickCard(
                          icon: Icons.history_outlined,
                          label: 'Ver historial',
                          onTap: () => context.push('/parent/history'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Material(
                      color: AppColors.primaryDark,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        onTap: () => context.push('/parent/emergency'),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: AppColors.dangerRed,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.emergency_outlined, color: AppColors.white, size: 20),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Panel de emergencia',
                                      style: AppTextStyles.labelLg.copyWith(color: AppColors.white),
                                    ),
                                    Text(
                                      'Acceso rápido a contactos y 911',
                                      style: AppTextStyles.bodySm.copyWith(color: Colors.white70),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right, color: AppColors.white),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const ParentBottomNav(activeIndex: 0),
    );
  }

  bool _isToday(DateTime dt) {
    final now = DateTime.now();
    return dt.year == now.year && dt.month == now.month && dt.day == now.day;
  }
}
