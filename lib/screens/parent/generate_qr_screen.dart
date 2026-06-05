import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/child.dart';
import '../../models/pickup_qr.dart';
import '../../models/trusted_contact.dart';
import '../../state/auth_state.dart';
import '../../state/children_state.dart';
import '../../state/contacts_state.dart';
import '../../widgets/avatar.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/sp_loader.dart';
import '../../widgets/sp_top_bar.dart';

enum _PickupKind { self, delegate }

class GenerateQrScreen extends StatefulWidget {
  const GenerateQrScreen({super.key});

  @override
  State<GenerateQrScreen> createState() => _GenerateQrScreenState();
}

class _GenerateQrScreenState extends State<GenerateQrScreen> {
  int _step = 1;
  String? _selectedChildId;
  _PickupKind _kind = _PickupKind.self;
  String? _selectedContactId;
  QrExpiryPreset _expiry = QrExpiryPreset.oneHour;
  DateTime? _customExpiry;
  bool _oneTimeUse = true;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<ChildrenState>().load();
      context.read<ContactsState>().load();
    });
  }

  bool get _canContinueStep1 {
    if (_selectedChildId == null) return false;
    if (_kind == _PickupKind.delegate && _selectedContactId == null) return false;
    return true;
  }

  bool get _canGenerate {
    if (_expiry == QrExpiryPreset.custom && _customExpiry == null) return false;
    return _canContinueStep1;
  }

  Future<void> _onContinue() async {
    if (_step == 1) {
      if (!_canContinueStep1) return;
      setState(() => _step = 2);
    } else {
      if (!_canGenerate) return;
      await _generate();
    }
  }

  Future<void> _generate() async {
    setState(() => _loading = true);
    try {
      final children = context.read<ChildrenState>().items;
      final contacts = context.read<ContactsState>().items;
      final user = context.read<AuthState>().user;
      final child = children.firstWhere((c) => c.id == _selectedChildId);
      String pickupName;
      String? pickupRelation;
      String? pickupEmoji;
      String? pickupPhotoUrl;
      bool delegated;
      if (_kind == _PickupKind.self) {
        pickupName = user?.fullName ?? 'Yo';
        pickupRelation = 'Padre/Madre';
        pickupEmoji = '👤';
        pickupPhotoUrl = user?.photoUrl;
        delegated = false;
      } else {
        final tc = contacts.firstWhere((c) => c.id == _selectedContactId);
        pickupName = tc.fullName;
        pickupRelation = tc.relation.label;
        pickupEmoji = tc.emojiAvatar;
        pickupPhotoUrl = tc.photoUrl;
        delegated = true;
      }

      if (!mounted) return;
      context.push('/parent/qr-display', extra: {
        'childId': child.id,
        'childName': child.fullName,
        'childPhotoUrl': child.photoUrl,
        'childEmoji': child.emojiAvatar,
        'pickupPersonName': pickupName,
        'pickupPersonRelation': pickupRelation,
        'pickupPersonPhotoUrl': pickupPhotoUrl,
        'pickupPersonEmoji': pickupEmoji,
        'delegated': delegated,
        'expiryPreset': _expiry.name,
        'customExpiryIso': _customExpiry?.toIso8601String(),
        'oneTimeUse': _oneTimeUse,
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final children = context.watch<ChildrenState>();
    final contacts = context.watch<ContactsState>();

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: SPTopBar(
        title: 'Nuevo código QR',
        showBack: true,
        onBack: () {
          if (_step == 2) {
            setState(() => _step = 1);
          } else if (context.canPop()) {
            context.pop();
          } else {
            context.go('/parent/home');
          }
        },
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xs,
              ),
              child: Row(
                children: [
                  Expanded(child: _StepBar(active: true)),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: _StepBar(active: _step == 2)),
                ],
              ),
            ),
            Expanded(
              child: _step == 1
                  ? _buildStep1(children, contacts)
                  : _buildStep2(children, contacts),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md,
              ),
              child: PrimaryButton(
                label: _step == 1 ? 'Continuar' : 'Generar código QR',
                variant: _step == 1 ? SPButtonVariant.primary : SPButtonVariant.accent,
                onPressed: _loading
                    ? null
                    : (_step == 1 ? (_canContinueStep1 ? _onContinue : null) : (_canGenerate ? _onContinue : null)),
                loading: _loading,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1(ChildrenState children, ContactsState contacts) {
    if (children.isLoading && children.items.isEmpty) return const SPLoader();
    if (children.items.isEmpty) {
      return SPEmptyState(
        icon: Icons.child_care_outlined,
        title: 'Agrega un hijo primero',
        subtitle: 'Necesitas al menos un hijo para generar un código QR.',
      );
    }
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text('Seleccionar hijo/a', style: AppTextStyles.h4),
        const SizedBox(height: AppSpacing.sm),
        ...children.items.map(_childTile),
        const SizedBox(height: AppSpacing.xl),
        Text('¿Para quién es la recogida?', style: AppTextStyles.h4),
        const SizedBox(height: AppSpacing.sm),
        _kindTile(
          kind: _PickupKind.self,
          label: 'Recogeré yo mismo',
          icon: '👤',
        ),
        const SizedBox(height: AppSpacing.sm),
        _kindTile(
          kind: _PickupKind.delegate,
          label: 'Delegar a contacto de confianza',
          icon: '🤝',
        ),
        if (_kind == _PickupKind.delegate) ...[
          const SizedBox(height: AppSpacing.lg),
          Text('Seleccionar contacto', style: AppTextStyles.labelLg),
          const SizedBox(height: AppSpacing.xs),
          if (contacts.items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Text(
                'Aún no has agregado contactos de confianza.',
                style: AppTextStyles.bodyMd.copyWith(color: AppColors.neutralGray2),
              ),
            )
          else
            ...contacts.items.map(_contactTile),
        ],
      ],
    );
  }

  Widget _childTile(Child c) {
    final selected = c.id == _selectedChildId;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      side: BorderSide(
        color: selected ? AppColors.primaryDark : AppColors.border,
        width: selected ? 2 : 1,
      ),
    );
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: selected ? AppColors.primaryLight : AppColors.white,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: () => setState(() => _selectedChildId = c.id),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                SPAvatar(
                  size: AppSizes.avatar48,
                  emoji: c.emojiAvatar,
                  photoUrl: c.photoUrl,
                  initials: c.initials,
                  background: AppColors.neutralGray1,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.firstName, style: AppTextStyles.labelMd),
                      Text(
                        c.grade,
                        style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const Icon(Icons.check_circle, color: AppColors.primaryDark, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _kindTile({required _PickupKind kind, required String label, required String icon}) {
    final selected = kind == _kind;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      side: BorderSide(
        color: selected ? AppColors.primaryDark : AppColors.border,
        width: selected ? 2 : 1,
      ),
    );
    return Material(
      color: selected ? AppColors.primaryLight : AppColors.white,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: () => setState(() {
          _kind = kind;
          if (kind == _PickupKind.self) _selectedContactId = null;
        }),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              SPAvatar(size: AppSizes.avatar40, emoji: icon, background: AppColors.neutralGray1),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(label, style: AppTextStyles.labelMd)),
              if (selected)
                const Icon(Icons.check_circle, color: AppColors.primaryDark, size: 22),
            ],
          ),
        ),
      ),
    );
  }

  Widget _contactTile(TrustedContact c) {
    final selected = c.id == _selectedContactId;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      side: BorderSide(
        color: selected ? AppColors.primaryDark : AppColors.border,
        width: selected ? 2 : 1,
      ),
    );
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Material(
        color: selected ? AppColors.primaryLight : AppColors.white,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: () => setState(() => _selectedContactId = c.id),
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
                        c.relation.label,
                        style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const Icon(Icons.check_circle, color: AppColors.primaryDark, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep2(ChildrenState children, ContactsState contacts) {
    final selectedChild = children.byId(_selectedChildId ?? '');
    final selectedContact = _selectedContactId == null
        ? null
        : contacts.items.firstWhere(
            (c) => c.id == _selectedContactId,
            orElse: () => contacts.items.first,
          );

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text('Configurar vencimiento', style: AppTextStyles.h4),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: QrExpiryPreset.values
              .map((p) => Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                          right: p == QrExpiryPreset.values.last ? 0 : AppSpacing.xs),
                      child: _PresetChip(
                        label: p == QrExpiryPreset.custom ? 'Personalizado' : p.label,
                        selected: _expiry == p,
                        onTap: () async {
                          setState(() => _expiry = p);
                          if (p == QrExpiryPreset.custom) {
                            await _pickCustomDateTime();
                          }
                        },
                      ),
                    ),
                  ))
              .toList(),
        ),
        if (_expiry == QrExpiryPreset.custom)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: OutlinedButton.icon(
              onPressed: _pickCustomDateTime,
              icon: const Icon(Icons.event_outlined),
              label: Text(
                _customExpiry == null
                    ? 'Elegir fecha y hora'
                    : 'Vence ${_customExpiry!.day}/${_customExpiry!.month} ${_hhmm(_customExpiry!)}',
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Row(
            children: [
              Checkbox(
                value: _oneTimeUse,
                onChanged: (v) => setState(() => _oneTimeUse = v ?? true),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Uso único', style: AppTextStyles.labelMd),
                    Text(
                      'El QR se invalida después de escanearse.',
                      style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Resumen', style: AppTextStyles.labelLg),
              const SizedBox(height: AppSpacing.sm),
              _summaryRow('Hijo/a', selectedChild?.fullName ?? '—'),
              _summaryRow(
                'Recoge',
                _kind == _PickupKind.self ? 'Yo mismo' : (selectedContact?.fullName ?? '—'),
              ),
              _summaryRow('Vencimiento', _expiryLabel()),
              _summaryRow('Uso único', _oneTimeUse ? 'Sí' : 'No'),
            ],
          ),
        ),
      ],
    );
  }

  String _expiryLabel() {
    return switch (_expiry) {
      QrExpiryPreset.oneHour => 'En 1 hora',
      QrExpiryPreset.threeHours => 'En 3 horas',
      QrExpiryPreset.today => 'Al final del día',
      QrExpiryPreset.custom =>
        _customExpiry == null ? '—' : '${_customExpiry!.day}/${_customExpiry!.month} ${_hhmm(_customExpiry!)}',
    };
  }

  Future<void> _pickCustomDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
      initialDate: _customExpiry ?? now,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_customExpiry ?? now.add(const Duration(hours: 1))),
    );
    if (time == null || !mounted) return;
    setState(() {
      _customExpiry = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  String _hhmm(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  Widget _summaryRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(key, style: AppTextStyles.bodyMd.copyWith(color: AppColors.neutralGray2)),
          ),
          Flexible(
            child: Text(value, style: AppTextStyles.labelMd, textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }
}

class _StepBar extends StatelessWidget {
  final bool active;
  const _StepBar({required this.active});
  @override
  Widget build(BuildContext context) => Container(
        height: 4,
        decoration: BoxDecoration(
          color: active ? AppColors.primaryDark : AppColors.neutralGray1,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      );
}

class _PresetChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _PresetChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primaryDark : AppColors.neutralGray1,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Text(
            label,
            style: AppTextStyles.labelMd.copyWith(
              color: selected ? AppColors.white : AppColors.textDark,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
