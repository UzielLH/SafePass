import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/trusted_contact.dart';
import '../../state/contacts_state.dart';
import '../../widgets/avatar.dart';
import '../../widgets/primary_button.dart';

/// Shown as a bottom-sheet style route. Lets the parent pick a trusted contact
/// and a sharing channel (WhatsApp, SMS, copy link, more).
class ShareQrScreen extends StatefulWidget {
  final Map<String, dynamic> args;
  const ShareQrScreen({super.key, required this.args});

  @override
  State<ShareQrScreen> createState() => _ShareQrScreenState();
}

class _ShareQrScreenState extends State<ShareQrScreen> {
  String? _contactId;

  String get _qrCode => widget.args['qrCode'] as String? ?? 'SP-XXXXXX';
  String get _childName => widget.args['childName'] as String? ?? 'Tu hijo/a';
  String? get _childEmoji => widget.args['childEmoji'] as String?;
  String get _pickupName => widget.args['pickupPersonName'] as String? ?? '';

  String get _shareMessage =>
      'Hola 👋 Te envío el código de recogida ($_qrCode) para $_childName. '
      'Presenta este QR en la escuela. — SafePass';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<ContactsState>().load();
    });
  }

  Future<void> _openUri(Uri uri, {String? errorMsg}) async {
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg ?? 'No pudimos abrir la app destino.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg ?? 'No pudimos abrir la app destino.')),
        );
      }
    }
  }

  Future<void> _whatsapp(TrustedContact c) async {
    final phone = c.phone.replaceAll(RegExp(r'\D'), '');
    final uri = Uri.parse('https://wa.me/$phone?text=${Uri.encodeComponent(_shareMessage)}');
    await _openUri(uri, errorMsg: 'WhatsApp no está disponible en este dispositivo.');
  }

  Future<void> _sms(TrustedContact c) async {
    final uri = Uri(scheme: 'sms', path: c.phone, queryParameters: {'body': _shareMessage});
    await _openUri(uri, errorMsg: 'No pudimos abrir la app de SMS.');
  }

  void _copyLink() async {
    await _openUri(Uri.parse('https://safepass.app/qr/$_qrCode'),
        errorMsg: 'No pudimos abrir el enlace.');
  }

  @override
  Widget build(BuildContext context) {
    final contactsState = context.watch<ContactsState>();
    final selected = _contactId == null
        ? null
        : contactsState.items.where((c) => c.id == _contactId).firstOrNull;
    final canSend = selected != null;

    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.4),
      body: Stack(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(color: Colors.transparent),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              heightFactor: 0.86,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
                  boxShadow: [
                    BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, -2)),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    children: [
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Compartir con contacto de confianza',
                                style: AppTextStyles.h4,
                              ),
                            ),
                            IconButton(
                              onPressed: () => context.pop(),
                              icon: const Icon(Icons.close),
                              tooltip: 'Cerrar',
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Center(
                                child: Container(
                                  padding: const EdgeInsets.all(AppSpacing.sm),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(AppRadius.card),
                                    border: Border.all(color: AppColors.primaryLight, width: 2),
                                  ),
                                  child: QrImageView(
                                    data: _qrCode,
                                    size: 140,
                                    backgroundColor: AppColors.white,
                                    foregroundColor: AppColors.textDark,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (_childEmoji != null) Text(_childEmoji!, style: const TextStyle(fontSize: 18)),
                                  if (_childEmoji != null) const SizedBox(width: 6),
                                  Text(_childName, style: AppTextStyles.labelMd),
                                ],
                              ),
                              if (_pickupName.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    'Para: $_pickupName',
                                    style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              const SizedBox(height: AppSpacing.lg),
                              Text('Selecciona un contacto', style: AppTextStyles.labelLg),
                              const SizedBox(height: AppSpacing.xs),
                              if (contactsState.items.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                                  child: Text(
                                    'Aún no has agregado contactos de confianza.',
                                    style: AppTextStyles.bodyMd.copyWith(color: AppColors.neutralGray2),
                                  ),
                                ),
                              ...contactsState.items.map((c) => _contactRow(c)),
                              const SizedBox(height: AppSpacing.lg),
                              Text('Compartir vía', style: AppTextStyles.labelLg),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                children: [
                                  Expanded(
                                    child: _ChannelButton(
                                      icon: Icons.chat,
                                      label: 'WhatsApp',
                                      color: AppColors.whatsapp,
                                      onTap: !canSend ? null : () => _whatsapp(selected),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: _ChannelButton(
                                      icon: Icons.sms_outlined,
                                      label: 'SMS',
                                      onTap: !canSend ? null : () => _sms(selected),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: _ChannelButton(
                                      icon: Icons.link_outlined,
                                      label: 'Copiar',
                                      onTap: _copyLink,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: _ChannelButton(
                                      icon: Icons.more_horiz_rounded,
                                      label: 'Más',
                                      onTap: () {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Más opciones próximamente.')),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              PrimaryButton(
                                label: 'Enviar por WhatsApp',
                                icon: Icons.chat,
                                onPressed: !canSend ? null : () => _whatsapp(selected),
                                variant: SPButtonVariant.primary,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'El contacto recibirá el QR como imagen con instrucciones.',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactRow(TrustedContact c) {
    final selected = c.id == _contactId;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Material(
        color: selected ? AppColors.primaryLight : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(
            color: selected ? AppColors.primaryDark : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.card),
          onTap: () => setState(() => _contactId = c.id),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                SPAvatar(
                  size: AppSizes.avatar40,
                  emoji: c.emojiAvatar,
                  initials: c.initials,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.fullName, style: AppTextStyles.labelMd),
                      Text(
                        '${c.relation.label} · ${c.phone}',
                        style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (selected) const Icon(Icons.check_circle, color: AppColors.primaryDark),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChannelButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback? onTap;
  const _ChannelButton({
    required this.icon,
    required this.label,
    this.color,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: Container(
          height: 76,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: disabled
                    ? AppColors.neutralGray2
                    : (color ?? AppColors.primaryDark),
                size: 22,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTextStyles.labelSm.copyWith(
                  color: disabled ? AppColors.neutralGray2 : AppColors.textDark,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension _IterableFirstOrNull<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}
