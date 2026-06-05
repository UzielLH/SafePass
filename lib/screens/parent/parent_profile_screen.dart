import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/notification_prefs.dart';
import '../../state/auth_state.dart';
import '../../state/children_state.dart';
import '../../widgets/avatar.dart';
import '../../widgets/parent_bottom_nav.dart';
import '../../widgets/section_header.dart';
import '../../widgets/sp_top_bar.dart';

class ParentProfileScreen extends StatefulWidget {
  const ParentProfileScreen({super.key});

  @override
  State<ParentProfileScreen> createState() => _ParentProfileScreenState();
}

class _ParentProfileScreenState extends State<ParentProfileScreen> {
  NotificationPrefs _prefs = const NotificationPrefs();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<ChildrenState>().load();
    });
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sheet)),
        title: const Text('Cerrar sesión'),
        content: const Text('¿Seguro que quieres cerrar tu sesión?'),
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
    final user = context.watch<AuthState>().user;
    final children = context.watch<ChildrenState>().items;
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: SPTopBar(
        title: 'Perfil',
        showBack: true,
        onBack: () => context.go('/parent/home'),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xxxl,
          ),
          children: [
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      SPAvatar(
                        size: AppSizes.avatar80,
                        emoji: '👨',
                        initials: user?.initials,
                        background: AppColors.primaryLight,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryDark,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.edit, color: AppColors.white, size: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(user?.fullName ?? '—', style: AppTextStyles.h3),
                  const SizedBox(height: 2),
                  Text(
                    user?.email ?? '—',
                    style: AppTextStyles.bodyMd.copyWith(color: AppColors.neutralGray2),
                  ),
                  Text(
                    user?.phone ?? '—',
                    style: AppTextStyles.bodyMd.copyWith(color: AppColors.neutralGray2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader(title: 'MIS HIJOS', uppercase: true),
            ...children.map((c) => _arrowTile(
                  leading: SPAvatar(
                    size: AppSizes.avatar40,
                    emoji: c.emojiAvatar,
                    photoUrl: c.photoUrl,
                    initials: c.initials,
                    background: AppColors.neutralGray1,
                  ),
                  title: c.fullName,
                  subtitle: c.grade,
                  onTap: () => context.push('/parent/child/${c.id}'),
                )),
            const SizedBox(height: AppSpacing.xs),
            DottedAddButton(
              label: '+ Agregar hijo/a',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Disponible próximamente.')),
                );
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader(title: 'SEGURIDAD', uppercase: true),
            _arrowTile(
              leading: const Icon(Icons.lock_outline),
              title: 'Cambiar contraseña',
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Disponible próximamente.')),
              ),
            ),
            _arrowTile(
              leading: const Icon(Icons.fingerprint),
              title: 'Activar inicio biométrico',
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Disponible próximamente.')),
              ),
            ),
            _arrowTile(
              leading: const Icon(Icons.devices_other_outlined),
              title: 'Sesiones activas',
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Disponible próximamente.')),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader(title: 'NOTIFICACIONES', uppercase: true),
            _switchTile(
              icon: Icons.qr_code_scanner_outlined,
              title: 'QR usado',
              value: _prefs.qrUsed,
              onChanged: (v) => setState(() => _prefs = _prefs.copyWith(qrUsed: v)),
            ),
            _switchTile(
              icon: Icons.send_outlined,
              title: 'Delegación usada',
              value: _prefs.delegationUsed,
              onChanged: (v) => setState(() => _prefs = _prefs.copyWith(delegationUsed: v)),
            ),
            _switchTile(
              icon: Icons.alarm_outlined,
              title: 'QR por expirar',
              value: _prefs.qrAboutToExpire,
              onChanged: (v) => setState(() => _prefs = _prefs.copyWith(qrAboutToExpire: v)),
            ),
            _switchTile(
              icon: Icons.emergency_outlined,
              title: 'Alertas de emergencia',
              value: _prefs.emergencyAlerts,
              onChanged: (v) => setState(() => _prefs = _prefs.copyWith(emergencyAlerts: v)),
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader(title: 'PERMISOS', uppercase: true),
            _arrowTile(
              leading: const Icon(Icons.location_on_outlined),
              title: 'Permisos de ubicación',
              subtitle: 'Necesario para alertas de zona escolar.',
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Abre Ajustes para gestionar permisos.')),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Center(
              child: TextButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout, color: AppColors.dangerRed),
                label: Text(
                  'Cerrar sesión',
                  style: AppTextStyles.labelLg.copyWith(color: AppColors.dangerRed),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const ParentBottomNav(activeIndex: 4),
    );
  }

  Widget _arrowTile({
    required Widget leading,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.card),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                leading,
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTextStyles.labelMd),
                      if (subtitle != null)
                        Text(
                          subtitle,
                          style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                        ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.neutralGray2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _switchTile({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textDark),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(title, style: AppTextStyles.labelMd)),
          Switch.adaptive(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class DottedAddButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const DottedAddButton({super.key, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: DottedBorderBox(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: Text(
                label,
                style: AppTextStyles.labelMd.copyWith(color: AppColors.primaryMid),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DottedBorderBox extends StatelessWidget {
  final Widget child;
  const DottedBorderBox({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: AppColors.border,
          width: 1.5,
          style: BorderStyle.solid,
        ),
      ),
      child: child,
    );
  }
}
