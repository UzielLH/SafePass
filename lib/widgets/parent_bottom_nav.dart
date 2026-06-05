import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';

class ParentBottomNav extends StatelessWidget {
  /// 0:home, 1:children, 2:qr, 3:contacts, 4:profile
  final int activeIndex;
  const ParentBottomNav({super.key, required this.activeIndex});

  static const _items = <_NavItem>[
    _NavItem(Icons.home_outlined, Icons.home_rounded, 'Home', '/parent/home'),
    _NavItem(Icons.child_care_outlined, Icons.child_care_rounded, 'Hijos', '/parent/children'),
    _NavItem(Icons.qr_code_2_outlined, Icons.qr_code_2, 'QR', '/parent/generate-qr'),
    _NavItem(Icons.people_alt_outlined, Icons.people_alt_rounded, 'Contactos', '/parent/contacts'),
    _NavItem(Icons.person_outline, Icons.person_rounded, 'Perfil', '/parent/profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(_items.length, (i) {
              final item = _items[i];
              final active = i == activeIndex;
              return Expanded(
                child: InkWell(
                  onTap: () {
                    if (active) return;
                    context.go(item.route);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        active ? item.activeIcon : item.icon,
                        color: active ? AppColors.primaryDark : AppColors.neutralGray2,
                        size: 24,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        style: AppTextStyles.labelSm.copyWith(
                          color: active ? AppColors.primaryDark : AppColors.neutralGray2,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String route;
  const _NavItem(this.icon, this.activeIcon, this.label, this.route);
}
