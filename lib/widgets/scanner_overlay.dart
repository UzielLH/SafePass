import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// Camera frame overlay used by QR Scanner screen.
/// 220x220 frame, primary-light corner accents, animated scan line in primary-mid.
class ScannerOverlay extends StatefulWidget {
  final double size;
  const ScannerOverlay({super.key, this.size = 220});

  @override
  State<ScannerOverlay> createState() => _ScannerOverlayState();
}

class _ScannerOverlayState extends State<ScannerOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        children: [
          // White semitransparent frame
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          // Corner accents
          ..._corners(),
          // Scan line
          AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) {
              return Positioned(
                top: _ctrl.value * (widget.size - 2),
                left: 12,
                right: 12,
                child: Container(
                  height: 2,
                  decoration: BoxDecoration(
                    color: AppColors.primaryMid,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryMid.withOpacity(0.7),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  List<Widget> _corners() {
    const accent = AppColors.primaryLight;
    Widget corner({required Alignment a, required bool top, required bool left}) {
      return Positioned(
        left: left ? 0 : null,
        right: left ? null : 0,
        top: top ? 0 : null,
        bottom: top ? null : 0,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            border: Border(
              top: top ? const BorderSide(color: accent, width: 4) : BorderSide.none,
              bottom: top ? BorderSide.none : const BorderSide(color: accent, width: 4),
              left: left ? const BorderSide(color: accent, width: 4) : BorderSide.none,
              right: left ? BorderSide.none : const BorderSide(color: accent, width: 4),
            ),
            borderRadius: BorderRadius.only(
              topLeft: top && left ? const Radius.circular(20) : Radius.zero,
              topRight: top && !left ? const Radius.circular(20) : Radius.zero,
              bottomLeft: !top && left ? const Radius.circular(20) : Radius.zero,
              bottomRight: !top && !left ? const Radius.circular(20) : Radius.zero,
            ),
          ),
        ),
      );
    }

    return [
      corner(a: Alignment.topLeft, top: true, left: true),
      corner(a: Alignment.topRight, top: true, left: false),
      corner(a: Alignment.bottomLeft, top: false, left: true),
      corner(a: Alignment.bottomRight, top: false, left: false),
    ];
  }
}
