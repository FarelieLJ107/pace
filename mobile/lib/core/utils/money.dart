/// Rupiah formatting. Amounts are whole rupiah as `int`; never `double`.
library;

const _currency = 'Rp';

/// `1541000` → `Rp 1.541.000`, `-25000` → `-Rp 25.000`.
String formatRupiah(int amount) {
  final sign = amount < 0 ? '-' : '';
  return '$sign$_currency ${_groupThousands(amount.abs())}';
}

/// Short form for tight spaces: `2170000` → `Rp 2,17jt`, `610000` → `Rp 610rb`.
///
/// Values are truncated (never rounded up) to two decimals, so a figure is
/// never shown larger than it is: `999999` → `Rp 999,99rb`.
/// Units: rb (ribu, 10³), jt (juta, 10⁶), M (miliar, 10⁹), T (triliun, 10¹²).
String formatRupiahCompact(int amount) {
  final sign = amount < 0 ? '-' : '';
  final abs = amount.abs();

  for (final (unit, suffix) in _compactUnits) {
    if (abs >= unit) {
      final whole = abs ~/ unit;
      final hundredths = (abs % unit) * 100 ~/ unit;
      return '$sign$_currency ${_groupThousands(whole)}'
          '${_decimals(hundredths)}$suffix';
    }
  }
  return '$sign$_currency $abs';
}

const _compactUnits = <(int, String)>[
  (1000000000000, 'T'),
  (1000000000, 'M'),
  (1000000, 'jt'),
  (1000, 'rb'),
];

String _decimals(int hundredths) {
  if (hundredths == 0) return '';
  final digits = hundredths.toString().padLeft(2, '0');
  return ',${digits.endsWith('0') ? digits[0] : digits}';
}

String _groupThousands(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
