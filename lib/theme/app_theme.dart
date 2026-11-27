import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Accent colours that stay the same in light and dark mode.
class AppColors {
  static const Color blue = Color(0xFF2563EB);
  static const Color red = Color(0xFFEF4462);
  static const Color amber = Color(0xFFF59E0B);
  static const Color green = Color(0xFF10B981);

  static const Color gradientStart = Color(0xFF2F6BF2);
  static const Color gradientEnd = Color(0xFF1C47C9);
}

/// Surface, text and tint colours that change with the theme.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.border,
    required this.outline,
    required this.text,
    required this.textMuted,
    required this.track,
    required this.navPill,
    required this.blueTint,
    required this.blueText,
    required this.redTint,
    required this.redText,
    required this.amberTint,
    required this.amberText,
    required this.greenTint,
    required this.greenText,
  });

  final Color background;
  final Color surface;
  final Color border;
  final Color outline;
  final Color text;
  final Color textMuted;
  final Color track;
  final Color navPill;
  final Color blueTint;
  final Color blueText;
  final Color redTint;
  final Color redText;
  final Color amberTint;
  final Color amberText;
  final Color greenTint;
  final Color greenText;

  static const light = AppPalette(
    background: Color(0xFFF5F7FB),
    surface: Colors.white,
    border: Color(0xFFE4E8EF),
    outline: Color(0xFFCBD5E1),
    text: Color(0xFF0F172A),
    textMuted: Color(0xFF64748B),
    track: Color(0xFFE2E8F0),
    navPill: Color(0xFFDCE7FF),
    blueTint: Color(0xFFEAF1FF),
    blueText: Color(0xFF2563EB),
    redTint: Color(0xFFFDE4E8),
    redText: Color(0xFFD92D4B),
    amberTint: Color(0xFFFEF3C7),
    amberText: Color(0xFFB45309),
    greenTint: Color(0xFFDCFCE7),
    greenText: Color(0xFF15803D),
  );

  static const dark = AppPalette(
    background: Color(0xFF0B1120),
    surface: Color(0xFF151C2C),
    border: Color(0xFF242E42),
    outline: Color(0xFF475569),
    text: Color(0xFFF1F5F9),
    textMuted: Color(0xFF94A3B8),
    track: Color(0xFF2A3447),
    navPill: Color(0xFF1E3260),
    blueTint: Color(0xFF1B2A4D),
    blueText: Color(0xFF7AA2FF),
    redTint: Color(0xFF3B1A24),
    redText: Color(0xFFFB7185),
    amberTint: Color(0xFF3A2C12),
    amberText: Color(0xFFFBBF24),
    greenTint: Color(0xFF123323),
    greenText: Color(0xFF4ADE80),
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return t < 0.5 ? this : other;
  }
}

extension PaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}

ThemeData buildTheme(Brightness brightness) {
  final palette =
      brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      brightness: brightness,
      primary: AppColors.blue,
      surface: palette.surface,
    ),
    scaffoldBackgroundColor: palette.background,
    extensions: [palette],
  );
  return base.copyWith(
    textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme)
        .apply(bodyColor: palette.text, displayColor: palette.text),
  );
}
