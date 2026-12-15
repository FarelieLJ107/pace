import 'package:flutter_test/flutter_test.dart';
import 'package:pace/core/utils/dates.dart';

void main() {
  group('startOfWeek (Monday)', () {
    test('Monday maps to itself', () {
      expect(startOfWeek(DateTime(2026, 12, 14, 18)), DateTime(2026, 12, 14));
    });

    test('Sunday belongs to the week that started the previous Monday', () {
      expect(
        startOfWeek(DateTime(2026, 12, 20, 23, 59)),
        DateTime(2026, 12, 14),
      );
    });

    test('crosses month and year boundaries', () {
      expect(startOfWeek(DateTime(2027)), DateTime(2026, 12, 28));
    });

    test('keeps UTC values in UTC', () {
      final result = startOfWeek(DateTime.utc(2026, 12, 17));
      expect(result, DateTime.utc(2026, 12, 14));
      expect(result.isUtc, isTrue);
    });
  });

  group('daysLeftInMonthInclusive', () {
    test('counts today', () {
      expect(daysLeftInMonthInclusive(DateTime(2026, 12, 31)), 1);
      expect(daysLeftInMonthInclusive(DateTime(2026, 12)), 31);
    });

    test('handles February in leap and non-leap years', () {
      expect(daysLeftInMonthInclusive(DateTime(2028, 2)), 29);
      expect(daysLeftInMonthInclusive(DateTime(2027, 2)), 28);
    });
  });

  test('storage round-trip preserves the instant', () {
    final local = DateTime(2026, 12, 15, 9, 30);
    final stored = toStorage(local);
    expect(stored.isUtc, isTrue);
    expect(fromStorage(stored), local);
  });
}
