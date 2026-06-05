import 'package:characters/characters.dart';

enum ChildStatus {
  inSchool,
  pickedUpToday,
  waitingPickup,
  delegated;

  String get label => switch (this) {
        ChildStatus.inSchool => 'En escuela',
        ChildStatus.pickedUpToday => 'Recogido hoy',
        ChildStatus.waitingPickup => 'En espera',
        ChildStatus.delegated => 'Delegado',
      };
}

class Child {
  final String id;
  final String fullName;
  final String grade; // ej. "3° Primaria"
  final String group; // ej. "Grupo A"
  final String school;
  final String? photoUrl;
  final String? emojiAvatar; // fallback decorative (👧 / 👦)
  final ChildStatus status;
  final DateTime? lastPickedUpAt;

  const Child({
    required this.id,
    required this.fullName,
    required this.grade,
    required this.group,
    required this.school,
    this.photoUrl,
    this.emojiAvatar,
    this.status = ChildStatus.inSchool,
    this.lastPickedUpAt,
  });

  String get firstName => fullName.split(' ').first;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return (parts.first.characters.first + parts.last.characters.first).toUpperCase();
  }

  factory Child.fromJson(Map<String, dynamic> json) => Child(
        id: json['id'] as String,
        fullName: json['fullName'] as String,
        grade: json['grade'] as String,
        group: json['group'] as String,
        school: json['school'] as String,
        photoUrl: json['photoUrl'] as String?,
        emojiAvatar: json['emojiAvatar'] as String?,
        status: _statusFromString(json['status'] as String?),
        lastPickedUpAt: json['lastPickedUpAt'] != null
            ? DateTime.tryParse(json['lastPickedUpAt'] as String)
            : null,
      );

  static ChildStatus _statusFromString(String? v) => switch (v) {
        'inSchool' => ChildStatus.inSchool,
        'pickedUpToday' => ChildStatus.pickedUpToday,
        'waitingPickup' => ChildStatus.waitingPickup,
        'delegated' => ChildStatus.delegated,
        _ => ChildStatus.inSchool,
      };
}
