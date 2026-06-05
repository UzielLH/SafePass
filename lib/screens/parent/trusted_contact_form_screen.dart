import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/validators.dart';
import '../../models/child.dart';
import '../../models/trusted_contact.dart';
import '../../state/children_state.dart';
import '../../state/contacts_state.dart';
import '../../widgets/avatar.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/sp_text_field.dart';
import '../../widgets/sp_top_bar.dart';

class TrustedContactFormScreen extends StatefulWidget {
  final String? contactId;
  const TrustedContactFormScreen({super.key, this.contactId});

  bool get isEdit => contactId != null;

  @override
  State<TrustedContactFormScreen> createState() => _TrustedContactFormScreenState();
}

class _TrustedContactFormScreenState extends State<TrustedContactFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  ContactRelation _relation = ContactRelation.grandparent;
  bool _canPickAll = true;
  bool _notifyOnUse = true;
  bool _isEmergency = false;
  bool _submitting = false;
  final Set<String> _allowedChildIds = {};
  TrustedContact? _editing;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<ChildrenState>().load();
      context.read<ContactsState>().load();
    });
    Future.microtask(() {
      if (!widget.isEdit || !mounted) return;
      final c = context.read<ContactsState>().items.firstWhere(
            (x) => x.id == widget.contactId,
            orElse: () => MockEmpty.contact,
          );
      if (c.id.isEmpty) return;
      setState(() {
        _editing = c;
        _name.text = c.fullName;
        _phone.text = c.phone;
        _email.text = c.email ?? '';
        _relation = c.relation;
        _canPickAll = c.canPickUpAll;
        _notifyOnUse = c.notifyOnUse;
        _isEmergency = c.isEmergencyContact;
        _allowedChildIds.addAll(c.allowedChildIds);
      });
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final state = context.read<ContactsState>();
    final contact = TrustedContact(
      id: _editing?.id ?? '',
      fullName: _name.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text.trim().isEmpty ? null : _email.text.trim(),
      relation: _relation,
      canPickUpAll: _canPickAll,
      allowedChildIds: _canPickAll ? const [] : _allowedChildIds.toList(),
      notifyOnUse: _notifyOnUse,
      isEmergencyContact: _isEmergency,
    );
    final ok = widget.isEdit
        ? await state.update(contact)
        : await state.create(contact);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(state.error ?? 'No pudimos guardar el contacto.'),
      ));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(widget.isEdit ? 'Contacto actualizado.' : 'Contacto agregado.')),
    );
    context.pop();
  }

  Future<void> _delete() async {
    if (!widget.isEdit) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sheet)),
        title: const Text('Eliminar contacto'),
        content: Text('¿Eliminar a ${_name.text} de tus contactos de confianza?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.dangerRed),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final state = context.read<ContactsState>();
    final success = await state.delete(_editing!.id);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contacto eliminado.')),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(state.error ?? 'No pudimos eliminar el contacto.'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final children = context.watch<ChildrenState>().items;
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: SPTopBar(
        title: widget.isEdit ? 'Editar contacto' : 'Nuevo contacto',
        actions: widget.isEdit
            ? [
                IconButton(
                  onPressed: _delete,
                  icon: const Icon(Icons.delete_outline, color: AppColors.dangerRed),
                  tooltip: 'Eliminar',
                ),
              ]
            : const [],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xxxl,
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
                    child: SPAvatar(
                      size: AppSizes.avatar80,
                      emoji: '🙋',
                      background: AppColors.primaryLight,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                SPTextField(
                  controller: _name,
                  label: 'Nombre',
                  hint: 'Ej. Abuela María',
                  prefixIcon: Icons.person_outline,
                  validator: Validators.fullName,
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
                  controller: _email,
                  label: 'Correo (opcional)',
                  hint: 'contacto@email.com',
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? null : Validators.email(v),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Relación', style: AppTextStyles.labelMd),
                const SizedBox(height: AppSpacing.xs),
                DropdownButtonFormField<ContactRelation>(
                  initialValue: _relation,
                  onChanged: (v) => setState(() => _relation = v ?? ContactRelation.other),
                  items: ContactRelation.values
                      .map((r) => DropdownMenuItem(
                            value: r,
                            child: Text(r.label),
                          ))
                      .toList(),
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.family_restroom_outlined)),
                ),
                const SizedBox(height: AppSpacing.lg),
                _toggleTile(
                  title: 'Puede recoger a todos mis hijos',
                  subtitle: 'Si lo desactivas, podrás elegir hijos específicos.',
                  value: _canPickAll,
                  onChanged: (v) => setState(() => _canPickAll = v),
                ),
                if (!_canPickAll) ...[
                  const SizedBox(height: AppSpacing.sm),
                  if (children.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      child: Text(
                        'Agrega al menos un hijo primero.',
                        style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                      ),
                    )
                  else
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: children
                          .map((c) => _childChip(c, _allowedChildIds.contains(c.id)))
                          .toList(),
                    ),
                ],
                const SizedBox(height: AppSpacing.sm),
                _toggleTile(
                  title: 'Notificarme cuando use un QR delegado',
                  value: _notifyOnUse,
                  onChanged: (v) => setState(() => _notifyOnUse = v),
                ),
                const SizedBox(height: AppSpacing.sm),
                _toggleTile(
                  title: 'Marcar como contacto de emergencia',
                  subtitle: 'Aparecerá en tu panel de emergencia.',
                  value: _isEmergency,
                  onChanged: (v) => setState(() => _isEmergency = v),
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: widget.isEdit ? 'Guardar cambios' : 'Guardar contacto',
                  onPressed: _submitting ? null : _save,
                  loading: _submitting,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _toggleTile({
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: AppTextStyles.labelMd),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                  ),
                ],
              ],
            ),
          ),
          Switch.adaptive(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _childChip(Child c, bool selected) {
    return GestureDetector(
      onTap: () => setState(() {
        if (selected) {
          _allowedChildIds.remove(c.id);
        } else {
          _allowedChildIds.add(c.id);
        }
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryDark : AppColors.neutralGray1,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          c.firstName,
          style: AppTextStyles.labelSm.copyWith(
            color: selected ? AppColors.white : AppColors.textDark,
          ),
        ),
      ),
    );
  }
}

class MockEmpty {
  static const TrustedContact contact = TrustedContact(
    id: '',
    fullName: '',
    phone: '',
    relation: ContactRelation.other,
  );
}
