enum UserRole {
  parent,
  teacher;

  String get apiValue => switch (this) {
        UserRole.parent => 'parent',
        UserRole.teacher => 'teacher',
      };

  String get label => switch (this) {
        UserRole.parent => 'Padre · Madre',
        UserRole.teacher => 'Maestro · Maestra',
      };

  static UserRole? fromString(String? value) => switch (value) {
        'parent' => UserRole.parent,
        'teacher' => UserRole.teacher,
        _ => null,
      };
}
