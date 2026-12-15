import 'package:material_ui/material_ui.dart';
import 'package:pace/app/theme/pace_colors.dart';

/// Typography roles from CLAUDE.md. Fonts are bundled in assets/fonts.
abstract final class PaceText {
  static const panelFont = 'Orbitron';
  static const numberFont = 'Rajdhani';
  static const bodyFont = 'Inter';

  /// Panel label: Orbitron 11, bold, uppercase (caller uppercases text).
  static const panelLabel = TextStyle(
    fontFamily: panelFont,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.5,
  );

  /// Financial figures: Rajdhani with tabular digits so columns line up.
  static TextStyle amount({
    double size = 20,
    FontWeight weight = FontWeight.w700,
  }) => TextStyle(
    fontFamily: numberFont,
    fontSize: size,
    fontWeight: weight,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

abstract final class PaceTheme {
  static ThemeData dark() => _build(PaceColors.dark, Brightness.dark);

  static ThemeData light() => _build(PaceColors.light, Brightness.light);

  static ThemeData _build(PaceColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.neonMagenta,
      onPrimary: brightness == Brightness.dark ? c.bgBase : Colors.white,
      secondary: c.neonCyan,
      onSecondary: brightness == Brightness.dark ? c.bgBase : Colors.white,
      tertiary: c.neonViolet,
      onTertiary: Colors.white,
      error: c.expense,
      onError: Colors.white,
      surface: c.bgPanel,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerHighest: c.bgRaised,
      outline: c.borderPanel,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: PaceText.bodyFont,
      scaffoldBackgroundColor: c.bgBase,
      extensions: [c],
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: c.textPrimary,
        displayColor: c.textPrimary,
      ),
      // Touch targets ≥ 44 px (CLAUDE.md accessibility rule).
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
