import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/validators.dart';
import '../../state/auth_state.dart';
import '../../widgets/avatar.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/sp_text_field.dart';
import '../../widgets/sp_top_bar.dart';

class ParentRegisterScreen extends StatefulWidget {
  const ParentRegisterScreen({super.key});

  @override
  State<ParentRegisterScreen> createState() => _ParentRegisterScreenState();
}

class _ParentRegisterScreenState extends State<ParentRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _childName = TextEditingController();
  final _childGrade = TextEditingController();
  final _childGroup = TextEditingController();
  final _childSchool = TextEditingController();
  bool _addChild = true;
  bool _submitting = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    _childName.dispose();
    _childGrade.dispose();
    _childGroup.dispose();
    _childSchool.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final ok = await context.read<AuthState>().registerParent(
          fullName: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          password: _password.text,
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(context.read<AuthState>().error ?? 'No pudimos crear la cuenta.'),
      ));
      return;
    }
    context.go('/parent/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const SPTopBar(title: 'Crear cuenta'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xxxl,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Subida de foto disponible próximamente')),
                      );
                    },
                    child: Stack(
                      children: [
                        const SPAvatar(
                          size: AppSizes.avatar80,
                          emoji: '👤',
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
                            child: const Icon(Icons.camera_alt_outlined, color: AppColors.white, size: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Foto de perfil (opcional)',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                ),
                const SizedBox(height: AppSpacing.xl),
                SPTextField(
                  controller: _name,
                  label: 'Nombre completo',
                  hint: 'Ej. Carlos García',
                  prefixIcon: Icons.person_outline,
                  validator: Validators.fullName,
                ),
                const SizedBox(height: AppSpacing.md),
                SPTextField(
                  controller: _email,
                  label: 'Correo electrónico',
                  hint: 'tu@email.com',
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                const SizedBox(height: AppSpacing.md),
                SPTextField(
                  controller: _phone,
                  label: 'Teléfono',
                  hint: '+52 555 123 4567',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone,
                ),
                const SizedBox(height: AppSpacing.md),
                SPTextField(
                  controller: _password,
                  label: 'Contraseña',
                  hint: 'Mínimo 8 caracteres',
                  prefixIcon: Icons.lock_outline,
                  obscureText: true,
                  validator: Validators.password,
                ),
                const SizedBox(height: AppSpacing.md),
                SPTextField(
                  controller: _confirm,
                  label: 'Confirmar contraseña',
                  hint: 'Repite tu contraseña',
                  prefixIcon: Icons.lock_outline,
                  obscureText: true,
                  validator: (v) => Validators.confirmPassword(v, _password.text),
                ),
                const SizedBox(height: AppSpacing.xl),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.neutralGray1,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text('Agregar hijo/a', style: AppTextStyles.h4),
                          ),
                          Switch.adaptive(
                            value: _addChild,
                            onChanged: (v) => setState(() => _addChild = v),
                          ),
                        ],
                      ),
                      if (_addChild) ...[
                        const SizedBox(height: AppSpacing.sm),
                        SPTextField(
                          controller: _childName,
                          label: 'Nombre del hijo/a',
                          hint: 'Ej. Sofía García',
                          validator: _addChild ? Validators.fullName : null,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Expanded(
                              child: SPTextField(
                                controller: _childGrade,
                                label: 'Grado',
                                hint: '3° Primaria',
                                validator: _addChild ? Validators.requiredField : null,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: SPTextField(
                                controller: _childGroup,
                                label: 'Grupo',
                                hint: 'A',
                                validator: _addChild ? Validators.requiredField : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SPTextField(
                          controller: _childSchool,
                          label: 'Escuela',
                          hint: 'Esc. Primaria Benito Juárez',
                          validator: _addChild ? Validators.requiredField : null,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: 'Crear cuenta',
                  onPressed: _submitting ? null : _submit,
                  loading: _submitting,
                ),
                const SizedBox(height: AppSpacing.sm),
                Center(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '¿Ya tienes cuenta? ',
                        style: AppTextStyles.bodyMd.copyWith(color: AppColors.neutralGray2),
                      ),
                      TextButton(
                        onPressed: () => context.go('/login/parent'),
                        child: const Text('Inicia sesión'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
