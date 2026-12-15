import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pace/app/theme/pace_colors.dart';
import 'package:pace/app/theme/pace_theme.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  for (final (name, theme, colors) in [
    ('dark', PaceTheme.dark(), PaceColors.dark),
    ('light', PaceTheme.light(), PaceColors.light),
  ]) {
    group('$name theme', () {
      test('exposes PaceColors', () {
        expect(theme.extension<PaceColors>(), colors);
      });

      test('text and money colors reach 4.5:1 on base and panel', () {
        for (final bg in [colors.bgBase, colors.bgPanel]) {
          for (final fg in [
            colors.textPrimary,
            colors.textSecondary,
            colors.income,
            colors.expense,
            colors.warning,
            colors.neonCyan,
          ]) {
            expect(
              _contrast(fg, bg),
              greaterThanOrEqualTo(4.5),
              reason: '$fg on $bg',
            );
          }
        }
      });
    });
  }

  test('glow is off in light mode', () {
    expect(PaceColors.light.glow, isFalse);
    expect(PaceColors.dark.glow, isTrue);
  });
}
