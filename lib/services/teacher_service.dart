import '../core/config/env.dart';
import 'api_client.dart';
import 'mock_data.dart';

class TeacherStudentDto {
  final String id;
  final String fullName;
  final String? emojiAvatar;
  final String? photoUrl;
  final String group;
  final String status; // waiting | picked | delegated
  final String? pickedAt; // HH:mm or null
  final String? pickedByName;
  final String? pickedByRelation;

  const TeacherStudentDto({
    required this.id,
    required this.fullName,
    required this.group,
    required this.status,
    this.emojiAvatar,
    this.photoUrl,
    this.pickedAt,
    this.pickedByName,
    this.pickedByRelation,
  });

  factory TeacherStudentDto.fromJson(Map<String, dynamic> json) => TeacherStudentDto(
        id: json['id'] as String,
        fullName: json['fullName'] as String,
        group: json['group'] as String,
        status: json['status'] as String? ?? 'waiting',
        emojiAvatar: json['emojiAvatar'] as String?,
        photoUrl: json['photoUrl'] as String?,
        pickedAt: json['pickedAt'] as String?,
        pickedByName: json['pickedByName'] as String?,
        pickedByRelation: json['pickedByRelation'] as String?,
      );
}

class TeacherService {
  TeacherService._();
  static final TeacherService instance = TeacherService._();

  Future<List<TeacherStudentDto>> studentsForGroup(String group) async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 200));
      return MockData.studentsByGroup(group)
          .map((s) => TeacherStudentDto(
                id: s.id,
                fullName: s.name,
                group: s.group,
                status: s.status,
                emojiAvatar: s.emoji,
                pickedAt: s.time,
              ))
          .toList();
    }
    return ApiClient.instance.get(
      '/teacher/groups/$group/students',
      parser: (data) => (data as List)
          .map((e) => TeacherStudentDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
