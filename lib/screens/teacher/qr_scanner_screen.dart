import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/pickup_qr.dart';
import '../../services/qr_service.dart';
import '../../widgets/scanner_overlay.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
    torchEnabled: false,
  );
  bool _processing = false;
  bool _torch = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleDetection(BarcodeCapture capture) async {
    if (_processing) return;
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null || code.isEmpty) return;
    setState(() => _processing = true);
    try {
      await _controller.stop();
    } catch (_) {/* ignore */}
    await _navigateTo(code);
  }

  Future<void> _navigateTo(String payload) async {
    try {
      final qr = await QrService.instance.validate(payload);
      if (!mounted) return;
      context.push('/teacher/validation', extra: {
        'status': qr.status.name,
        'childName': qr.childName,
        'childGrade': null,
        'childEmoji': qr.childEmoji,
        'parentName': qr.pickupPersonName,
        'parentRelation': qr.pickupPersonRelation,
        'parentEmoji': qr.pickupPersonEmoji,
        'expiry': '${qr.expiresAt.hour.toString().padLeft(2, '0')}:${qr.expiresAt.minute.toString().padLeft(2, '0')}',
        'reason': qr.status == QrStatus.expired
            ? 'Este código venció.'
            : qr.status == QrStatus.invalid
                ? 'Este código no es válido o ya fue utilizado.'
                : null,
        'qrCode': qr.code,
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No pudimos validar el código. Intenta de nuevo.')),
      );
      try {
        await _controller.start();
      } catch (_) {}
      setState(() => _processing = false);
    }
  }

  void _simulate(QrStatus status) {
    if (_processing) return;
    setState(() => _processing = true);
    Future.delayed(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      context.push('/teacher/validation', extra: {
        'status': status.name,
        'childName': 'Sofía García',
        'childGrade': '3° Primaria · Grupo A',
        'childEmoji': '👧',
        'parentName': 'Carlos García',
        'parentRelation': 'Padre',
        'parentEmoji': '👨',
        'expiry': '15:00',
        'reason': switch (status) {
          QrStatus.expired => 'Este código venció a las 13:00 hrs',
          QrStatus.invalid => 'Este código no es válido o ya fue utilizado',
          _ => null,
        },
        'qrCode': 'SP-DEMO0001',
      }).then((_) {
        if (mounted) setState(() => _processing = false);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _handleDetection,
            errorBuilder: (context, error, child) => Container(
              color: Colors.black,
              alignment: Alignment.center,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.no_photography_outlined, color: AppColors.white, size: 48),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'No pudimos abrir la cámara.',
                      style: AppTextStyles.labelLg.copyWith(color: AppColors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Verifica los permisos en Ajustes.',
                      style: AppTextStyles.bodySm.copyWith(color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Dark veil
          Container(color: Colors.black.withOpacity(0.45)),
          // Frame
          const Center(child: ScannerOverlay()),
          // Header
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back, color: AppColors.white),
                    tooltip: 'Volver',
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () async {
                      try {
                        await _controller.toggleTorch();
                        setState(() => _torch = !_torch);
                      } catch (_) {}
                    },
                    icon: Icon(
                      _torch ? Icons.flash_on : Icons.flash_off,
                      color: AppColors.white,
                    ),
                    tooltip: 'Linterna',
                  ),
                ],
              ),
            ),
          ),
          // Instructions
          Positioned(
            left: AppSpacing.md,
            right: AppSpacing.md,
            bottom: 160,
            child: Text(
              'Apunta al código QR del padre o tutor',
              textAlign: TextAlign.center,
              style: AppTextStyles.labelLg.copyWith(color: AppColors.white),
            ),
          ),
          // Demo simulation buttons (only available in mock mode)
          SafeArea(
            top: false,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: [
                        _simBtn('Válido', QrStatus.active, AppColors.surfaceGreen, AppColors.primaryDark),
                        _simBtn('Expirado', QrStatus.expired, AppColors.dangerSurface, AppColors.dangerRed),
                        _simBtn('Inválido', QrStatus.invalid, AppColors.dangerSurface, AppColors.dangerRed),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _simBtn(String label, QrStatus status, Color bg, Color fg) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppRadius.button),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.button),
        onTap: () => _simulate(status),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
          child: Text('Simular $label', style: AppTextStyles.labelMd.copyWith(color: fg)),
        ),
      ),
    );
  }
}

extension _ListFirstOrNull<E> on List<E> {
  E? get firstOrNull => isEmpty ? null : first;
}
