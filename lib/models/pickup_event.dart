enum PickupOutcome {
  success,
  delegated,
  expired,
  invalid;

  String get label => switch (this) {
        PickupOutcome.success => 'Exitoso',
        PickupOutcome.delegated => 'Delegado',
        PickupOutcome.expired => 'Expirado',
        PickupOutcome.invalid => 'Inválido',
      };
}

class PickupEvent {
  final String id;
  final String childId;
  final String childName;
  final String? childPhotoUrl;
  final String? childEmoji;
  final String pickedByName;
  final String? pickedByRelation;
  final String? pickedByPhotoUrl;
  final String? pickedByEmoji;
  final DateTime timestamp;
  final PickupOutcome outcome;
  final String school;
  final String? verifiedByTeacherName;
  final String? qrCode;
  final ({double lat, double lng})? geo;

  const PickupEvent({
    required this.id,
    required this.childId,
    required this.childName,
    required this.pickedByName,
    required this.timestamp,
    required this.outcome,
    required this.school,
    this.childPhotoUrl,
    this.childEmoji,
    this.pickedByRelation,
    this.pickedByPhotoUrl,
    this.pickedByEmoji,
    this.verifiedByTeacherName,
    this.qrCode,
    this.geo,
  });

  factory PickupEvent.fromJson(Map<String, dynamic> json) => PickupEvent(
        id: json['id'] as String,
        childId: json['childId'] as String,
        childName: json['childName'] as String,
        childPhotoUrl: json['childPhotoUrl'] as String?,
        childEmoji: json['childEmoji'] as String?,
        pickedByName: json['pickedByName'] as String,
        pickedByRelation: json['pickedByRelation'] as String?,
        pickedByPhotoUrl: json['pickedByPhotoUrl'] as String?,
        pickedByEmoji: json['pickedByEmoji'] as String?,
        timestamp: DateTime.parse(json['timestamp'] as String),
        outcome: _outcomeFromString(json['outcome'] as String?),
        school: json['school'] as String? ?? '',
        verifiedByTeacherName: json['verifiedByTeacherName'] as String?,
        qrCode: json['qrCode'] as String?,
        geo: json['geo'] != null
            ? (lat: (json['geo']['lat'] as num).toDouble(), lng: (json['geo']['lng'] as num).toDouble())
            : null,
      );

  static PickupOutcome _outcomeFromString(String? v) => switch (v) {
        'success' => PickupOutcome.success,
        'delegated' => PickupOutcome.delegated,
        'expired' => PickupOutcome.expired,
        'invalid' => PickupOutcome.invalid,
        _ => PickupOutcome.success,
      };
}
