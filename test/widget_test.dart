import 'package:flutter_test/flutter_test.dart';

import 'package:safepass/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('email rejects empty/invalid', () {
      expect(Validators.email(null), isNotNull);
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('hola'), isNotNull);
      expect(Validators.email('a@b.co'), isNull);
    });

    test('password requires letter+digit and 8 chars', () {
      expect(Validators.password('short1'), isNotNull);
      expect(Validators.password('alllettersnodigit'), isNotNull);
      expect(Validators.password('12345678'), isNotNull);
      expect(Validators.password('abcd1234'), isNull);
    });

    test('confirmPassword matches original', () {
      expect(Validators.confirmPassword('abc', 'xyz'), isNotNull);
      expect(Validators.confirmPassword('abc', 'abc'), isNull);
    });

    test('phone requires 10+ digits', () {
      expect(Validators.phone('123'), isNotNull);
      expect(Validators.phone('+52 555 123 4567'), isNull);
    });

    test('fullName rejects garbage and accepts accents', () {
      expect(Validators.fullName('!!'), isNotNull);
      expect(Validators.fullName('Sofía García'), isNull);
    });
  });
}
