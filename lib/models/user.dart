import 'package:characters/characters.dart';
import 'user_role.dart';

class AppUser {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String? photoUrl;
  final UserRole role;
  final String? schoolId; // teacher only
  final List<String>? assignedGroups; // teacher only

  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    this.photoUrl,
    this.schoolId,
    this.assignedGroups,
  });

  String get firstName => fullName.split(' ').first;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return (parts.first.characters.first + parts.last.characters.first).toUpperCase();
  }

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String,
        role: UserRole.fromString(json['role'] as String?) ?? UserRole.parent,
        photoUrl: json['photoUrl'] as String?,
        schoolId: json['schoolId'] as String?,
        assignedGroups: (json['assignedGroups'] as List?)?.cast<String>(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'role': role.apiValue,
        if (photoUrl != null) 'photoUrl': photoUrl,
        if (schoolId != null) 'schoolId': schoolId,
        if (assignedGroups != null) 'assignedGroups': assignedGroups,
      };

  AppUser copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? photoUrl,
  }) =>
      AppUser(
        id: id,
        fullName: fullName ?? this.fullName,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        photoUrl: photoUrl ?? this.photoUrl,
        role: role,
        schoolId: schoolId,
        assignedGroups: assignedGroups,
      );
}
