enum QrStatus {
  active,
  expired,
  used,
  invalid;

  String get label => switch (this) {
        QrStatus.active => 'Activo',
        QrStatus.expired => 'Expirado',
        QrStatus.used => 'Utilizado',
        QrStatus.invalid => 'Inválido',
      };
}

enum QrExpiryPreset { oneHour, threeHours, today, custom }

extension QrExpiryPresetX on QrExpiryPreset {
  String get label => switch (this) {
        QrExpiryPreset.oneHour => '1 hora',
        QrExpiryPreset.threeHours => '3 horas',
        QrExpiryPreset.today => 'Hoy',
        QrExpiryPreset.custom => 'Personalizado',
      };

  Duration? get duration => switch (this) {
        QrExpiryPreset.oneHour => const Duration(hours: 1),
        QrExpiryPreset.threeHours => const Duration(hours: 3),
        QrExpiryPreset.today => null, // computed: end of today
        QrExpiryPreset.custom => null, // user-defined
      };
}

class PickupQr {
  final String id;
  final String code; // SP-XXXXXXXX
  final String childId;
  final String childName;
  final String? childPhotoUrl;
  final String? childEmoji;
  final String pickupPersonName;
  final String? pickupPersonRelation;
  final String? pickupPersonPhotoUrl;
  final String? pickupPersonEmoji;
  final bool delegated;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final bool oneTimeUse;
  final QrStatus status;

  const PickupQr({
    required this.id,
    required this.code,
    required this.childId,
    required this.childName,
    required this.pickupPersonName,
    required this.issuedAt,
    required this.expiresAt,
    required this.oneTimeUse,
    required this.status,
    this.childPhotoUrl,
    this.childEmoji,
    this.pickupPersonRelation,
    this.pickupPersonPhotoUrl,
    this.pickupPersonEmoji,
    this.delegated = false,
  });

  Duration timeRemaining() {
    final diff = expiresAt.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  bool get isExpired => status == QrStatus.expired || DateTime.now().isAfter(expiresAt);

  factory PickupQr.fromJson(Map<String, dynamic> json) => PickupQr(
        id: json['id'] as String,
        code: json['code'] as String,
        childId: json['childId'] as String,
        childName: json['childName'] as String,
        childPhotoUrl: json['childPhotoUrl'] as String?,
        childEmoji: json['childEmoji'] as String?,
        pickupPersonName: json['pickupPersonName'] as String,
        pickupPersonRelation: json['pickupPersonRelation'] as String?,
        pickupPersonPhotoUrl: json['pickupPersonPhotoUrl'] as String?,
        pickupPersonEmoji: json['pickupPersonEmoji'] as String?,
        delegated: json['delegated'] as bool? ?? false,
        issuedAt: DateTime.parse(json['issuedAt'] as String),
        expiresAt: DateTime.parse(json['expiresAt'] as String),
        oneTimeUse: json['oneTimeUse'] as bool? ?? true,
        status: _statusFromString(json['status'] as String?),
      );

  static QrStatus _statusFromString(String? v) => switch (v) {
        'active' => QrStatus.active,
        'expired' => QrStatus.expired,
        'used' => QrStatus.used,
        'invalid' => QrStatus.invalid,
        _ => QrStatus.invalid,
      };

  /// Compact payload that gets encoded inside the actual QR image.
  String toPayload() {
    return [
      'SP1', // version
      code,
      childId,
      issuedAt.toUtc().toIso8601String(),
      expiresAt.toUtc().toIso8601String(),
      oneTimeUse ? '1' : '0',
    ].join('|');
  }

  static PickupQr? tryDecode(String raw) {
    final parts = raw.split('|');
    if (parts.length < 6 || parts[0] != 'SP1') return null;
    final issued = DateTime.tryParse(parts[3]);
    final exp = DateTime.tryParse(parts[4]);
    if (issued == null || exp == null) return null;
    return PickupQr(
      id: parts[1],
      code: parts[1],
      childId: parts[2],
      childName: '',
      pickupPersonName: '',
      issuedAt: issued.toLocal(),
      expiresAt: exp.toLocal(),
      oneTimeUse: parts[5] == '1',
      status: DateTime.now().isAfter(exp) ? QrStatus.expired : QrStatus.active,
    );
  }
}
