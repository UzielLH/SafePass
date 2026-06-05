import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../state/children_state.dart';
import '../../widgets/avatar.dart';
import '../../widgets/parent_bottom_nav.dart';
import '../../widgets/sp_card.dart';
import '../../widgets/sp_loader.dart';
import '../../widgets/sp_top_bar.dart';

class ChildrenListScreen extends StatefulWidget {
  const ChildrenListScreen({super.key});

  @override
  State<ChildrenListScreen> createState() => _ChildrenListScreenState();
}

class _ChildrenListScreenState extends State<ChildrenListScreen> {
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
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: SPTopBar(
        title: 'Mis hijos',
        showBack: true,
        onBack: () => context.go('/parent/home'),
      ),
      body: state.isLoading && state.items.isEmpty
          ? const SPLoader()
          : state.items.isEmpty
              ? SPEmptyState(
                  icon: Icons.child_care_outlined,
                  title: 'Aún no has registrado hijos',
                  subtitle: 'Agrega a tus hijos para generar códigos QR de recogida.',
                )
              : RefreshIndicator(
                  color: AppColors.primaryDark,
                  onRefresh: () => context.read<ChildrenState>().load(force: true),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: state.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (_, i) {
                      final c = state.items[i];
                      return SPCard(
                        onTap: () => context.push('/parent/child/${c.id}'),
                        child: Row(
                          children: [
                            SPAvatar(
                              size: AppSizes.avatar48,
                              emoji: c.emojiAvatar,
                              photoUrl: c.photoUrl,
                              initials: c.initials,
                              background: AppColors.neutralGray1,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(c.fullName, style: AppTextStyles.labelLg),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${c.grade} · ${c.group}',
                                    style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    c.school,
                                    style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: AppColors.neutralGray2),
                          ],
                        ),
                      );
                    },
                  ),
                ),
      bottomNavigationBar: const ParentBottomNav(activeIndex: 1),
    );
  }
}
