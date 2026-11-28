import 'package:flutter_test/flutter_test.dart';
import 'package:whatbytes_task_manager/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('accepts a valid email', () {
      expect(Validators.email('worker@example.com'), isNull);
      expect(Validators.email('  first.last+gig@mail.co.in '), isNull);
    });

    test('rejects empty and malformed emails', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email(null), isNotNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('a@b'), isNotNull);
    });
  });

  group('Validators.password', () {
    test('requires at least 6 characters', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });

    test('confirmPassword must match', () {
      expect(Validators.confirmPassword('abcdef', 'abcdef'), isNull);
      expect(Validators.confirmPassword('abcdeg', 'abcdef'), isNotNull);
      expect(Validators.confirmPassword('', 'abcdef'), isNotNull);
    });
  });

  group('Task validators', () {
    test('title is required and limited to 100 chars', () {
      expect(Validators.taskTitle('   '), isNotNull);
      expect(Validators.taskTitle('Deliver parcels'), isNull);
      expect(Validators.taskTitle('a' * 101), isNotNull);
    });

    test('description is optional but limited to 500 chars', () {
      expect(Validators.taskDescription(''), isNull);
      expect(Validators.taskDescription('a' * 501), isNotNull);
    });
  });
}
