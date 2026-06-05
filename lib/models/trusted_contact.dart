import 'package:characters/characters.dart';

enum ContactRelation {
  grandparent,
  uncle,
  nanny,
  parent,
  sibling,
  other;

  String get label => switch (this) {
        ContactRelation.grandparent => 'Abuelo/a',
        ContactRelation.uncle => 'Tío/a',
        ContactRelation.nanny => 'Niñera',
        ContactRelation.parent => 'Padre/Madre',
        ContactRelation.sibling => 'Hermano/a',
        ContactRelation.other => 'Otro',
      };

  String get apiValue => name;

  static ContactRelation fromString(String? v) => switch (v) {
        'grandparent' => ContactRelation.grandparent,
        'uncle' => ContactRelation.uncle,
        'nanny' => ContactRelation.nanny,
        'parent' => ContactRelation.parent,
        'sibling' => ContactRelation.sibling,
        _ => ContactRelation.other,
      };
}

class TrustedContact {
  final String id;
  final String fullName;
  final String phone;
  final String? email;
  final ContactRelation relation;
  final String? photoUrl;
  final String? emojiAvatar;
  final bool canPickUpAll;
  final List<String> allowedChildIds;
  final bool notifyOnUse;
  final bool isEmergencyContact;

  const TrustedContact({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.relation,
    this.email,
    this.photoUrl,
    this.emojiAvatar,
    this.canPickUpAll = true,
    this.allowedChildIds = const [],
    this.notifyOnUse = true,
    this.isEmergencyContact = false,
  });

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return (parts.first.characters.first + parts.last.characters.first).toUpperCase();
  }

  factory TrustedContact.fromJson(Map<String, dynamic> json) => TrustedContact(
        id: json['id'] as String,
        fullName: json['fullName'] as String,
        phone: json['phone'] as String,
        email: json['email'] as String?,
        relation: ContactRelation.fromString(json['relation'] as String?),
        photoUrl: json['photoUrl'] as String?,
        emojiAvatar: json['emojiAvatar'] as String?,
        canPickUpAll: json['canPickUpAll'] as bool? ?? true,
        allowedChildIds: (json['allowedChildIds'] as List?)?.cast<String>() ?? const [],
        notifyOnUse: json['notifyOnUse'] as bool? ?? true,
        isEmergencyContact: json['isEmergencyContact'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'phone': phone,
        if (email != null) 'email': email,
        'relation': relation.apiValue,
        if (photoUrl != null) 'photoUrl': photoUrl,
        if (emojiAvatar != null) 'emojiAvatar': emojiAvatar,
        'canPickUpAll': canPickUpAll,
        'allowedChildIds': allowedChildIds,
        'notifyOnUse': notifyOnUse,
        'isEmergencyContact': isEmergencyContact,
      };

  TrustedContact copyWith({
    String? fullName,
    String? phone,
    String? email,
    ContactRelation? relation,
    String? photoUrl,
    bool? canPickUpAll,
    List<String>? allowedChildIds,
    bool? notifyOnUse,
    bool? isEmergencyContact,
  }) =>
      TrustedContact(
        id: id,
        fullName: fullName ?? this.fullName,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        relation: relation ?? this.relation,
        photoUrl: photoUrl ?? this.photoUrl,
        emojiAvatar: emojiAvatar,
        canPickUpAll: canPickUpAll ?? this.canPickUpAll,
        allowedChildIds: allowedChildIds ?? this.allowedChildIds,
        notifyOnUse: notifyOnUse ?? this.notifyOnUse,
        isEmergencyContact: isEmergencyContact ?? this.isEmergencyContact,
      );
}
