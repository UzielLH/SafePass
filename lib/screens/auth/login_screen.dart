import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/validators.dart';
import '../../models/user_role.dart';
import '../../state/auth_state.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/sp_text_field.dart';

class LoginScreen extends StatefulWidget {
  final UserRole role;
  const LoginScreen({super.key, required this.role});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController(text: 'demo@safepass.com');
  final _passwordCtrl = TextEditingController(text: 'demo1234');
  bool _submitting = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final ok = await context.read<AuthState>().login(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
          role: widget.role,
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.read<AuthState>().error ?? 'Credenciales inválidas')),
      );
      return;
    }
    if (widget.role == UserRole.parent) {
      context.go('/parent/home');
    } else {
      context.go('/teacher/home');
    }
  }

  Future<void> _forgot() async {
    final email = _emailCtrl.text.trim();
    final emailErr = Validators.email(email);
    if (emailErr != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa un correo válido para enviar el enlace.')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Te enviamos instrucciones a $email')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isParent = widget.role == UserRole.parent;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.xs),
                IconButton(
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                  visualDensity: VisualDensity.compact,
                  onPressed: () => context.go('/'),
                  icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
                  tooltip: 'Volver',
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    widget.role.label,
                    style: AppTextStyles.labelMd.copyWith(color: AppColors.primaryDark),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Bienvenido', style: AppTextStyles.h2),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  isParent
                      ? 'Ingresa para coordinar las recogidas de tus hijos.'
                      : 'Ingresa para validar recogidas en tu grupo.',
                  style: AppTextStyles.bodyMd.copyWith(color: AppColors.neutralGray2),
                ),
                const SizedBox(height: AppSpacing.xl),
                SPTextField(
                  controller: _emailCtrl,
                  label: 'Correo electrónico',
                  hint: 'tu@email.com',
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                const SizedBox(height: AppSpacing.md),
                SPTextField(
                  controller: _passwordCtrl,
                  label: 'Contraseña',
                  hint: '••••••••',
                  prefixIcon: Icons.lock_outline,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Este campo es obligatorio' : null,
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: 'Iniciar sesión',
                  onPressed: _submitting ? null : _submit,
                  loading: _submitting,
                ),
                const SizedBox(height: AppSpacing.sm),
                Center(
                  child: TextButton(
                    onPressed: _forgot,
                    child: const Text('¿Olvidaste tu contraseña?'),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: const [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                      child: Text('o continúa con'),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Inicio con Google disponible próximamente')),
                    );
                  },
                  icon: const Icon(Icons.g_mobiledata, size: 24, color: AppColors.textDark),
                  label: const Text('Continuar con Google'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textDark,
                    side: const BorderSide(color: AppColors.border, width: 1.5),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (isParent)
                  Center(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '¿No tienes cuenta? ',
                          style: AppTextStyles.bodyMd.copyWith(color: AppColors.neutralGray2),
                        ),
                        TextButton(
                          onPressed: () => context.push('/register/parent'),
                          child: const Text('Regístrate'),
                        ),
                      ],
                    ),
                  )
                else
                  Center(
                    child: Text(
                      'Solicita tu acceso a la dirección escolar',
                      style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                    ),
                  ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
