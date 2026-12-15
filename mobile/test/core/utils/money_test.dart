import 'package:flutter_test/flutter_test.dart';
import 'package:pace/core/utils/money.dart';

void main() {
  group('formatRupiah', () {
    test('groups thousands with dots, no decimals', () {
      expect(formatRupiah(1541000), 'Rp 1.541.000');
      expect(formatRupiah(100), 'Rp 100');
      expect(formatRupiah(1000), 'Rp 1.000');
      expect(formatRupiah(0), 'Rp 0');
      expect(formatRupiah(1234567890123), 'Rp 1.234.567.890.123');
    });

    test('negative amounts put the sign before Rp', () {
      expect(formatRupiah(-25000), '-Rp 25.000');
    });
  });

  group('formatRupiahCompact', () {
    test('examples from CLAUDE.md', () {
      expect(formatRupiahCompact(2170000), 'Rp 2,17jt');
      expect(formatRupiahCompact(610000), 'Rp 610rb');
    });

    test('below one thousand is shown in full', () {
      expect(formatRupiahCompact(0), 'Rp 0');
      expect(formatRupiahCompact(999), 'Rp 999');
    });

    test('drops trailing zero decimals', () {
      expect(formatRupiahCompact(1500000), 'Rp 1,5jt');
      expect(formatRupiahCompact(1000000), 'Rp 1jt');
      expect(formatRupiahCompact(12500), 'Rp 12,5rb');
      expect(formatRupiahCompact(1050000), 'Rp 1,05jt');
    });

    test('truncates instead of rounding up', () {
      expect(formatRupiahCompact(999999), 'Rp 999,99rb');
      expect(formatRupiahCompact(1999999), 'Rp 1,99jt');
    });

    test('miliar and triliun', () {
      expect(formatRupiahCompact(2500000000), 'Rp 2,5M');
      expect(formatRupiahCompact(3000000000000), 'Rp 3T');
      expect(formatRupiahCompact(1500000000000000), 'Rp 1.500T');
    });

    test('negative amounts', () {
      expect(formatRupiahCompact(-610000), '-Rp 610rb');
    });
  });
}
