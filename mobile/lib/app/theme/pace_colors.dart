import 'package:material_ui/material_ui.dart';

/// Neon HUD color tokens (see CLAUDE.md). Income/expense never use the
/// magenta/cyan accents so money meaning is not confused with decoration.
@immutable
class PaceColors extends ThemeExtension<PaceColors> {
  const new({
    required this.bgBase,
    required this.bgPanel,
    required this.bgRaised,
    required this.borderPanel,
    required this.neonMagenta,
    required this.neonCyan,
    required this.neonViolet,
    required this.textPrimary,
    required this.textSecondary,
    required this.income,
    required this.expense,
    required this.warning,
    required this.glow,
  });

  static const dark = PaceColors(
    bgBase: Color(0xFF07060F),
    bgPanel: Color(0xFF0E0B1F),
    bgRaised: Color(0xFF1A1433),
    borderPanel: Color(0xFF3B2A6B),
    neonMagenta: Color(0xFFE040FB),
    neonCyan: Color(0xFF22D3EE),
    neonViolet: Color(0xFF8B5CF6),
    textPrimary: Color(0xFFEDE9FE),
    textSecondary: Color(0xFFA1A1C2),
    income: Color(0xFF34F5C5),
    expense: Color(0xFFFF4D6D),
    warning: Color(0xFFFFB020),
    glow: true,
  );

  /// Light mode: background #F4F2FF, glow off. Accents are darkened so text
  /// keeps ≥ 4.5:1 contrast on light surfaces.
  static const light = PaceColors(
    bgBase: Color(0xFFF4F2FF),
    bgPanel: Color(0xFFFFFFFF),
    bgRaised: Color(0xFFEAE6FA),
    borderPanel: Color(0xFFC9BFEA),
    neonMagenta: Color(0xFFA21CAF),
    neonCyan: Color(0xFF0E7490),
    neonViolet: Color(0xFF6D28D9),
    textPrimary: Color(0xFF1E1537),
    textSecondary: Color(0xFF5B5675),
    income: Color(0xFF047857),
    expense: Color(0xFFBE123C),
    warning: Color(0xFFB45309),
    glow: false,
  );

  final Color bgBase;
  final Color bgPanel;
  final Color bgRaised;
  final Color borderPanel;
  final Color neonMagenta;
  final Color neonCyan;
  final Color neonViolet;
  final Color textPrimary;
  final Color textSecondary;
  final Color income;
  final Color expense;
  final Color warning;

  /// Whether glow effects are drawn (off in light mode and "reduce glow").
  final bool glow;

  @override
  PaceColors copyWith({
    Color? bgBase,
    Color? bgPanel,
    Color? bgRaised,
    Color? borderPanel,
    Color? neonMagenta,
    Color? neonCyan,
    Color? neonViolet,
    Color? textPrimary,
    Color? textSecondary,
    Color? income,
    Color? expense,
    Color? warning,
    bool? glow,
  }) => PaceColors(
    bgBase: bgBase ?? this.bgBase,
    bgPanel: bgPanel ?? this.bgPanel,
    bgRaised: bgRaised ?? this.bgRaised,
    borderPanel: borderPanel ?? this.borderPanel,
    neonMagenta: neonMagenta ?? this.neonMagenta,
    neonCyan: neonCyan ?? this.neonCyan,
    neonViolet: neonViolet ?? this.neonViolet,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    income: income ?? this.income,
    expense: expense ?? this.expense,
    warning: warning ?? this.warning,
    glow: glow ?? this.glow,
  );

  @override
  PaceColors lerp(PaceColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return PaceColors(
      bgBase: mix(bgBase, other.bgBase),
      bgPanel: mix(bgPanel, other.bgPanel),
      bgRaised: mix(bgRaised, other.bgRaised),
      borderPanel: mix(borderPanel, other.borderPanel),
      neonMagenta: mix(neonMagenta, other.neonMagenta),
      neonCyan: mix(neonCyan, other.neonCyan),
      neonViolet: mix(neonViolet, other.neonViolet),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      income: mix(income, other.income),
      expense: mix(expense, other.expense),
      warning: mix(warning, other.warning),
      glow: t < 0.5 ? glow : other.glow,
    );
  }
}

extension PaceColorsContext on BuildContext {
  PaceColors get paceColors => Theme.of(this).extension<PaceColors>()!;
}
