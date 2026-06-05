import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/user_role.dart';
import '../../state/auth_state.dart';
import '../../widgets/primary_button.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  void _selectRole(BuildContext context, UserRole role) {
    context.read<AuthState>().selectRole(role);
    context.go('/login/${role.apiValue}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.neutralGray1,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.primaryDark,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const _ShieldCheckIcon(),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'SafePass',
                style: AppTextStyles.h1.copyWith(color: AppColors.primaryDark),
                semanticsLabel: 'SafePass',
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Recogidas seguras, tranquilidad garantizada',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMd.copyWith(color: AppColors.neutralGray2),
              ),
              const Spacer(flex: 3),
              PrimaryButton(
                label: 'Soy Padre/Madre',
                onPressed: () => _selectRole(context, UserRole.parent),
                variant: SPButtonVariant.primary,
              ),
              const SizedBox(height: AppSpacing.sm),
              PrimaryButton(
                label: 'Soy Maestro/a',
                onPressed: () => _selectRole(context, UserRole.teacher),
                variant: SPButtonVariant.outlined,
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShieldCheckIcon extends StatelessWidget {
  const _ShieldCheckIcon();
  @override
  Widget build(BuildContext context) {
    return const Icon(Icons.verified_user_outlined, color: AppColors.white, size: 52);
  }
}
