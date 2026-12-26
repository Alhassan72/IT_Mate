import 'package:flutter_test/flutter_test.dart';
import 'package:itmate/core/utils/date_formatter.dart';
import 'package:itmate/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('required catches empty and whitespace', () {
      expect(Validators.required(''), isNotNull);
      expect(Validators.required('   '), isNotNull);
      expect(Validators.required('hello'), isNull);
    });

    test('optionalIpAddress validates IPv4 properly', () {
      expect(Validators.optionalIpAddress(null), isNull);
      expect(Validators.optionalIpAddress(''), isNull);
      expect(Validators.optionalIpAddress('192.168.10.112'), isNull);
      expect(Validators.optionalIpAddress('10.0.0.1'), isNull);
      expect(Validators.optionalIpAddress('999.1.1.1'), isNotNull);
      expect(Validators.optionalIpAddress('192.168.1'), isNotNull);
      expect(Validators.optionalIpAddress('192.168.01.1'), isNotNull);
      expect(Validators.optionalIpAddress('abc.def.ghi.jkl'), isNotNull);
    });

    test('masterPassword and confirmPassword', () {
      expect(Validators.masterPassword('12'), isNotNull);
      expect(Validators.masterPassword('1234'), isNull);
      expect(Validators.confirmPassword('1234', '5678'), isNotNull);
      expect(Validators.confirmPassword('1234', '1234'), isNull);
    });
  });

  group('DateFormatter', () {
    test('formatFull outputs Arabic month name', () {
      final d = DateTime(2026, 12, 24);
      expect(DateFormatter.formatFull(d), '24 ديسمبر 2026');
    });

    test('formatRelative handles recent dates', () {
      final now = DateTime.now();
      expect(DateFormatter.formatRelative(now), 'الآن');
      expect(DateFormatter.formatRelative(now.subtract(const Duration(days: 1))), 'أمس');
    });
  });
}
