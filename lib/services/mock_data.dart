import '../models/child.dart';
import '../models/pickup_event.dart';
import '../models/trusted_contact.dart';
import '../models/user.dart';
import '../models/user_role.dart';

/// Single source of mock data used by every repository while
/// the backend is not connected. Replace with real network calls
/// in production by switching Env.useMockData to false and providing
/// concrete implementations in the repositories.
class MockData {
  MockData._();

  static final parentUser = AppUser(
    id: 'u-parent-1',
    fullName: 'Carlos García',
    email: 'carlos.garcia@safepass.demo',
    phone: '+52 555 123 4567',
    role: UserRole.parent,
  );

  static final teacherUser = AppUser(
    id: 'u-teacher-1',
    fullName: 'Sofía González',
    email: 'sofia.gonzalez@safepass.demo',
    phone: '+52 555 789 0000',
    role: UserRole.teacher,
    schoolId: 'sch-1',
    assignedGroups: const ['2°A', '2°B', '3°A'],
  );

  static const _school = 'Esc. Primaria Benito Juárez';

  static final children = <Child>[
    Child(
      id: 'c-1',
      fullName: 'Sofía García',
      grade: '3° Primaria',
      group: 'Grupo A',
      school: _school,
      emojiAvatar: '👧',
      status: ChildStatus.inSchool,
    ),
    Child(
      id: 'c-2',
      fullName: 'Miguel García',
      grade: '1° Primaria',
      group: 'Grupo B',
      school: _school,
      emojiAvatar: '👦',
      status: ChildStatus.pickedUpToday,
      lastPickedUpAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
  ];

  static final contacts = <TrustedContact>[
    TrustedContact(
      id: 'tc-1',
      fullName: 'Abuela María',
      phone: '+52 555 234 5678',
      relation: ContactRelation.grandparent,
      emojiAvatar: '👵',
      isEmergencyContact: true,
    ),
    TrustedContact(
      id: 'tc-2',
      fullName: 'Tío Roberto',
      phone: '+52 555 345 6789',
      relation: ContactRelation.uncle,
      emojiAvatar: '👨',
      isEmergencyContact: true,
    ),
    TrustedContact(
      id: 'tc-3',
      fullName: 'Niñera Ana',
      phone: '+52 555 456 7890',
      relation: ContactRelation.nanny,
      emojiAvatar: '👩',
    ),
    TrustedContact(
      id: 'tc-4',
      fullName: 'Tía Laura',
      phone: '+52 555 567 8901',
      relation: ContactRelation.other,
      emojiAvatar: '👩',
    ),
  ];

  static final history = <PickupEvent>[
    PickupEvent(
      id: 'p-1',
      childId: 'c-1',
      childName: 'Sofía García',
      childEmoji: '👧',
      pickedByName: 'Carlos García',
      pickedByRelation: 'Padre',
      pickedByEmoji: '👨',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      outcome: PickupOutcome.success,
      school: _school,
      verifiedByTeacherName: 'Profra. González',
      qrCode: 'SP-3K7N2BV9',
    ),
    PickupEvent(
      id: 'p-2',
      childId: 'c-2',
      childName: 'Miguel García',
      childEmoji: '👦',
      pickedByName: 'Abuela María',
      pickedByRelation: 'Abuela',
      pickedByEmoji: '👵',
      timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 1)),
      outcome: PickupOutcome.delegated,
      school: _school,
      verifiedByTeacherName: 'Profra. González',
      qrCode: 'SP-9X4M1P0Q',
    ),
    PickupEvent(
      id: 'p-3',
      childId: 'c-1',
      childName: 'Sofía García',
      childEmoji: '👧',
      pickedByName: 'Carlos García',
      pickedByRelation: 'Padre',
      pickedByEmoji: '👨',
      timestamp: DateTime.now().subtract(const Duration(days: 3, hours: 2, minutes: 30)),
      outcome: PickupOutcome.success,
      school: _school,
      qrCode: 'SP-AB12CD34',
    ),
  ];

  static final teacherStudents = <MockStudent>[
    MockStudent('s-1', 'Sofía García', '👧', '2°A', 'waiting', null),
    MockStudent('s-2', 'Miguel López', '👦', '2°A', 'picked', '13:45'),
    MockStudent('s-3', 'Ana Martínez', '👧', '2°A', 'waiting', null),
    MockStudent('s-4', 'Carlos Rodríguez', '👦', '2°A', 'waiting', null),
    MockStudent('s-5', 'Laura Hernández', '👧', '2°A', 'delegated', '14:10'),
    MockStudent('s-6', 'Diego Pérez', '👦', '2°B', 'waiting', null),
    MockStudent('s-7', 'Valentina Ruiz', '👧', '2°B', 'picked', '13:30'),
    MockStudent('s-8', 'Mateo Silva', '👦', '3°A', 'waiting', null),
  ];

  static List<MockStudent> studentsByGroup(String group) =>
      teacherStudents.where((s) => s.group == group).toList();
}

class MockStudent {
  final String id;
  final String name;
  final String emoji;
  final String group;
  final String status; // waiting | picked | delegated
  final String? time;
  const MockStudent(this.id, this.name, this.emoji, this.group, this.status, this.time);
}
