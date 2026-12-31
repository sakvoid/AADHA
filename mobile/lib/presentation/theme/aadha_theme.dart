import 'package:flutter/material.dart';

/// AADHA semantic colour tokens implementing the warm editorial light theme
/// and near-black warm dark theme.
@immutable
class AadhaPalette extends ThemeExtension<AadhaPalette> {
  const AadhaPalette({
    required this.background,
    required this.surfaceElevated,
    required this.surfaceSubtle,
    required this.sageTint,
    required this.accentTint,
    required this.ink,
    required this.inkSecondary,
    required this.inkMuted,
    required this.border,
    required this.borderStrong,
    required this.accent,
    required this.accentHover,
    required this.accentInk,
    required this.sage,
    required this.sageInk,
    required this.warningBackground,
    required this.warningInk,
    required this.skeletonBase,
    required this.skeletonHighlight,
  });

  final Color background;
  final Color surfaceElevated;
  final Color surfaceSubtle;
  final Color sageTint;
  final Color accentTint;
  final Color ink;
  final Color inkSecondary;
  final Color inkMuted;
  final Color border;
  final Color borderStrong;
  final Color accent;
  final Color accentHover;
  final Color accentInk;
  final Color sage;
  final Color sageInk;
  final Color warningBackground;
  final Color warningInk;
  final Color skeletonBase;
  final Color skeletonHighlight;

  /// Light mode: warm ivory #F8F7F2, charcoal #191919, burnt orange #F2643D,
  /// muted sage #B8C9B4.
  static const AadhaPalette light = AadhaPalette(
    background: Color(0xFFF8F7F2),
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFEFEDE5),
    sageTint: Color(0xFFE9EFE7),
    accentTint: Color(0x17F2643D),
    ink: Color(0xFF191919),
    inkSecondary: Color(0xFF56544E),
    inkMuted: Color(0xFF76736B),
    border: Color(0x17191919),
    borderStrong: Color(0x29191919),
    accent: Color(0xFFF2643D),
    accentHover: Color(0xFFDC5430),
    accentInk: Color(0xFFFFFFFF),
    sage: Color(0xFFB8C9B4),
    sageInk: Color(0xFF273725),
    warningBackground: Color(0x14F2643D),
    warningInk: Color(0xFF9E3317),
    skeletonBase: Color(0xFFE7E4DA),
    skeletonHighlight: Color(0xFFF3F1E9),
  );

  /// Dark mode: near-black #111210, warm white #F5F3EC, coral #FF7954.
  static const AadhaPalette dark = AadhaPalette(
    background: Color(0xFF111210),
    surfaceElevated: Color(0xFF191A17),
    surfaceSubtle: Color(0xFF20221E),
    sageTint: Color(0x1CB8C9B4),
    accentTint: Color(0x21FF7954),
    ink: Color(0xFFF5F3EC),
    inkSecondary: Color(0xFFB9B5AA),
    inkMuted: Color(0xFF8E8A80),
    border: Color(0x1AF5F3EC),
    borderStrong: Color(0x2EF5F3EC),
    accent: Color(0xFFFF7954),
    accentHover: Color(0xFFFF8E6F),
    accentInk: Color(0xFF111210),
    sage: Color(0xFF7E9679),
    sageInk: Color(0xFFDCE7D9),
    warningBackground: Color(0x1FFF7954),
    warningInk: Color(0xFFFFA187),
    skeletonBase: Color(0xFF20221E),
    skeletonHighlight: Color(0xFF2A2D27),
  );

  /// Resolves the active [AadhaPalette] from the ambient theme, falling back
  /// gracefully to [light] or [dark] by brightness so widgets work standalone.
  static AadhaPalette of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<AadhaPalette>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  AadhaPalette copyWith({
    Color? background,
    Color? surfaceElevated,
    Color? surfaceSubtle,
    Color? sageTint,
    Color? accentTint,
    Color? ink,
    Color? inkSecondary,
    Color? inkMuted,
    Color? border,
    Color? borderStrong,
    Color? accent,
    Color? accentHover,
    Color? accentInk,
    Color? sage,
    Color? sageInk,
    Color? warningBackground,
    Color? warningInk,
    Color? skeletonBase,
    Color? skeletonHighlight,
  }) {
    return AadhaPalette(
      background: background ?? this.background,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      sageTint: sageTint ?? this.sageTint,
      accentTint: accentTint ?? this.accentTint,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkMuted: inkMuted ?? this.inkMuted,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      accent: accent ?? this.accent,
      accentHover: accentHover ?? this.accentHover,
      accentInk: accentInk ?? this.accentInk,
      sage: sage ?? this.sage,
      sageInk: sageInk ?? this.sageInk,
      warningBackground: warningBackground ?? this.warningBackground,
      warningInk: warningInk ?? this.warningInk,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
    );
  }

  @override
  AadhaPalette lerp(ThemeExtension<AadhaPalette>? other, double t) {
    if (other is! AadhaPalette) return this;
    return AadhaPalette(
      background: Color.lerp(background, other.background, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      sageTint: Color.lerp(sageTint, other.sageTint, t)!,
      accentTint: Color.lerp(accentTint, other.accentTint, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentHover: Color.lerp(accentHover, other.accentHover, t)!,
      accentInk: Color.lerp(accentInk, other.accentInk, t)!,
      sage: Color.lerp(sage, other.sage, t)!,
      sageInk: Color.lerp(sageInk, other.sageInk, t)!,
      warningBackground:
          Color.lerp(warningBackground, other.warningBackground, t)!,
      warningInk: Color.lerp(warningInk, other.warningInk, t)!,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
      skeletonHighlight:
          Color.lerp(skeletonHighlight, other.skeletonHighlight, t)!,
    );
  }
}

/// Editorial spacing and radius tokens shared across AADHA screens.
abstract final class AadhaTokens {
  static const double pagePadding = 20;
  static const double sectionGap = 24;
  static const double radiusCard = 22;
  static const double radiusSheet = 26;
  static const double radiusControl = 16;
  static const double radiusPill = 999;
  static const double minTouchTarget = 48;
  static const double buttonHeight = 50;

  static const Duration fastDuration = Duration(milliseconds: 180);
  static const Duration standardDuration = Duration(milliseconds: 280);
  static const Duration slowDuration = Duration(milliseconds: 420);
  static const Curve easeOutEditorial = Cubic(0.22, 1.0, 0.36, 1.0);
}

/// Reusable typographic scale using system font fallbacks so no external font
/// package is required. Uses [FontFeature.tabularFigures] for all currency values.
abstract final class AadhaTypography {
  static const List<String> _serifFallbacks = ['Georgia', 'Times New Roman', 'serif'];
  static const List<String> _monoFallbacks = ['ui-monospace', 'SFMono-Regular', 'Menlo', 'monospace'];

  static TextStyle displaySerif(AadhaPalette palette, {double size = 30}) {
    return TextStyle(
      fontFamily: 'Instrument Serif',
      fontFamilyFallback: _serifFallbacks,
      fontSize: size,
      height: 1.08,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.6,
      color: palette.ink,
    );
  }

  static TextStyle eyebrow(AadhaPalette palette, {Color? color}) {
    return TextStyle(
      fontFamily: 'JetBrains Mono',
      fontFamilyFallback: _monoFallbacks,
      fontSize: 11,
      height: 1.25,
      fontWeight: FontWeight.w500,
      letterSpacing: 1.2,
      color: color ?? palette.inkMuted,
    );
  }

  static TextStyle monoMeta(AadhaPalette palette, {double size = 10.5, Color? color}) {
    return TextStyle(
      fontFamily: 'JetBrains Mono',
      fontFamilyFallback: _monoFallbacks,
      fontSize: size,
      height: 1.2,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.7,
      color: color ?? palette.inkMuted,
    );
  }

  static TextStyle sectionTitle(AadhaPalette palette) {
    return TextStyle(
      fontSize: 16,
      height: 1.3,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.25,
      color: palette.ink,
    );
  }

  static TextStyle body(AadhaPalette palette, {Color? color, FontWeight weight = FontWeight.w400}) {
    return TextStyle(
      fontSize: 14.5,
      height: 1.5,
      fontWeight: weight,
      letterSpacing: -0.05,
      color: color ?? palette.inkSecondary,
    );
  }

  static TextStyle caption(AadhaPalette palette, {Color? color}) {
    return TextStyle(
      fontSize: 12.5,
      height: 1.45,
      fontWeight: FontWeight.w400,
      color: color ?? palette.inkMuted,
    );
  }

  static TextStyle amount(
    AadhaPalette palette, {
    double size = 24,
    bool isUnknown = false,
    FontWeight weight = FontWeight.w600,
    Color? color,
  }) {
    return TextStyle(
      fontSize: isUnknown ? (size * 0.82).clamp(15, 22) : size,
      height: 1.2,
      fontWeight: isUnknown ? FontWeight.w500 : weight,
      fontStyle: isUnknown ? FontStyle.italic : FontStyle.normal,
      letterSpacing: isUnknown ? -0.1 : -0.6,
      fontFeatures: const [FontFeature.tabularFigures()],
      color: color ?? (isUnknown ? palette.inkMuted : palette.ink),
    );
  }

  static TextStyle buttonLabel(Color color) {
    return TextStyle(
      fontSize: 15,
      height: 1.2,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.15,
      color: color,
    );
  }
}

/// Optional root [ThemeData] builders Codex can wire into MaterialApp.
abstract final class AadhaTheme {
  static ThemeData light() => _build(Brightness.light, AadhaPalette.light);

  static ThemeData dark() => _build(Brightness.dark, AadhaPalette.dark);

  static ThemeData _build(Brightness brightness, AadhaPalette palette) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: palette.accent,
      onPrimary: palette.accentInk,
      secondary: palette.sage,
      onSecondary: palette.sageInk,
      error: palette.warningInk,
      onError: palette.accentInk,
      surface: palette.background,
      onSurface: palette.ink,
      surfaceContainerHighest: palette.surfaceSubtle,
      onSurfaceVariant: palette.inkSecondary,
      outline: palette.borderStrong,
      outlineVariant: palette.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.background,
      dividerColor: palette.border,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      textTheme: TextTheme(
        headlineMedium: AadhaTypography.displaySerif(palette, size: 30),
        headlineSmall: AadhaTypography.displaySerif(palette, size: 26),
        titleMedium: AadhaTypography.sectionTitle(palette),
        bodyMedium: AadhaTypography.body(palette),
        bodySmall: AadhaTypography.caption(palette),
      ),
    );
  }
}

