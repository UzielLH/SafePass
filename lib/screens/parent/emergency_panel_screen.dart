import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../state/contacts_state.dart';
import '../../widgets/avatar.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/sp_loader.dart';

class EmergencyPanelScreen extends StatefulWidget {
  const EmergencyPanelScreen({super.key});

  @override
  State<EmergencyPanelScreen> createState() => _EmergencyPanelScreenState();
}

class _EmergencyPanelScreenState extends State<EmergencyPanelScreen> {
  bool _liveLocation = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<ContactsState>().load();
    });
  }

  Future<void> _call(String number) async {
    final uri = Uri(scheme: 'tel', path: number);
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

  Future<void> _shareLocation() async {
    final uri = Uri.parse('https://wa.me/?text=${Uri.encodeComponent('Mi ubicación: https://safepass.app/loc/me')}');
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('WhatsApp no está disponible.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No pudimos abrir WhatsApp.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final emergencyContacts = context.watch<ContactsState>().emergencyItems;
    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.white24)),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back, color: AppColors.white),
                    tooltip: 'Volver',
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Panel de emergencia',
                    style: AppTextStyles.h3.copyWith(color: AppColors.white, fontSize: 20),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PrimaryButton(
                      label: 'LLAMAR A EMERGENCIAS 911',
                      variant: SPButtonVariant.danger,
                      icon: Icons.phone_outlined,
                      onPressed: () => _call('911'),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Contactos de emergencia guardados',
                      style: AppTextStyles.labelLg.copyWith(color: AppColors.white),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _serviceTile(
                      title: 'Policía Municipal',
                      phone: '089',
                      icon: Icons.local_police_outlined,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _serviceTile(
                      title: 'Dirección escolar',
                      phone: '+52 555 123 4567',
                      icon: Icons.school_outlined,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Contactos de confianza',
                      style: AppTextStyles.labelLg.copyWith(color: AppColors.white),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (context.watch<ContactsState>().isLoading && emergencyContacts.isEmpty)
                      const Center(child: SPLoader(color: AppColors.white)),
                    if (emergencyContacts.isEmpty &&
                        !context.watch<ContactsState>().isLoading)
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(AppRadius.card),
                        ),
                        child: Text(
                          'Marca algún contacto como "de emergencia" desde su ficha.',
                          style: AppTextStyles.bodySm.copyWith(color: Colors.white70),
                        ),
                      )
                    else
                      ...emergencyContacts.map((c) => Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                            child: _trustedTile(
                              name: c.fullName,
                              phone: c.phone,
                              emoji: c.emojiAvatar,
                              initials: c.initials,
                              onCall: () => _call(c.phone),
                            ),
                          )),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Compartir mi ubicación',
                      style: AppTextStyles.labelLg.copyWith(color: AppColors.white),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(AppRadius.card),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(Icons.location_on_outlined, size: 44, color: Colors.white54),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(AppRadius.card),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Compartir ubicación en tiempo real',
                              style: AppTextStyles.labelMd.copyWith(color: AppColors.white),
                            ),
                          ),
                          Switch.adaptive(
                            value: _liveLocation,
                            onChanged: (v) => setState(() => _liveLocation = v),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    PrimaryButton(
                      label: 'Enviar mi ubicación por WhatsApp',
                      icon: Icons.share_outlined,
                      variant: SPButtonVariant.white,
                      onPressed: _shareLocation,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _serviceTile({
    required String title,
    required String phone,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.white, size: 20),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelMd.copyWith(color: AppColors.white)),
                Text(phone, style: AppTextStyles.bodySm.copyWith(color: Colors.white70)),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _call(phone),
            tooltip: 'Llamar',
            icon: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.surfaceGreen,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.phone, color: AppColors.primaryDark, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _trustedTile({
    required String name,
    required String phone,
    String? emoji,
    String? initials,
    required VoidCallback onCall,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          SPAvatar(
            size: AppSizes.avatar40,
            emoji: emoji,
            initials: initials,
            background: Colors.white.withOpacity(0.18),
            textColor: AppColors.white,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTextStyles.labelMd.copyWith(color: AppColors.white)),
                Text(phone, style: AppTextStyles.bodySm.copyWith(color: Colors.white70)),
              ],
            ),
          ),
          IconButton(
            onPressed: onCall,
            tooltip: 'Llamar',
            icon: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.surfaceGreen,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.phone, color: AppColors.primaryDark, size: 16),
            ),
          ),
        ],
      ),
    );
  }
}
