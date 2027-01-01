import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The "Horizon" look: a clear daytime palette and a night palette taken from
/// the same sky. Every colour a screen uses comes from here, through
/// `context.colors`, so light and dark always change together.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  /// Page background, and the colour of the nearest roofline in the sky.
  final Color ground;

  /// Cards and sheets that sit on [ground].
  final Color surface;

  /// Quiet fills: inputs, chips, empty tracks.
  final Color soft;

  /// Dividers and hairlines.
  final Color line;

  /// Main text, secondary text and placeholder text. All pass 4.5:1.
  final Color ink;
  final Color muted;
  final Color hint;

  /// Main action, and what is written on it.
  final Color primary;
  final Color onPrimary;

  /// The sun. Use it for shapes; use [accentText] for words and icons.
  final Color accent;
  final Color onAccent;
  final Color accentText;

  /// Calm data colour for bars and streaks.
  final Color sky;

  /// Header grounds: pale sky for habits, late sun for insights.
  final Color skyTint;
  final Color sunTint;

  /// The dark "now" panel and its text. Dark in both themes.
  final Color panel;
  final Color onPanel;
  final Color onPanelMuted;

  final Color success;
  final Color error;
  final Color warning;

  final Color fajr;
  final Color dhuhr;
  final Color asr;
  final Color maghrib;
  final Color isha;

  const AppPalette({
    required this.ground,
    required this.surface,
    required this.soft,
    required this.line,
    required this.ink,
    required this.muted,
    required this.hint,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.onAccent,
    required this.accentText,
    required this.sky,
    required this.skyTint,
    required this.sunTint,
    required this.panel,
    required this.onPanel,
    required this.onPanelMuted,
    required this.success,
    required this.error,
    required this.warning,
    required this.fajr,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  static const light = AppPalette(
    ground: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    soft: Color(0xFFEEF3F6),
    line: Color(0xFFDDE4E9),
    ink: Color(0xFF14263A),
    muted: Color(0xFF4F6173),
    hint: Color(0xFF5F7081),
    primary: Color(0xFF14263A),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFFFB21A),
    onAccent: Color(0xFF14263A),
    accentText: Color(0xFF8A5300),
    sky: Color(0xFF5E93B8),
    skyTint: Color(0xFFCFE6F0),
    sunTint: Color(0xFFFBE3B8),
    panel: Color(0xFF14263A),
    onPanel: Color(0xFFFFFFFF),
    onPanelMuted: Color(0xFFC7D5E2),
    success: Color(0xFF1F6F4A),
    error: Color(0xFFB23A1E),
    warning: Color(0xFF8A5300),
    fajr: Color(0xFF4B4A94),
    dhuhr: Color(0xFF2C6E9B),
    asr: Color(0xFF8A5300),
    maghrib: Color(0xFFA8452F),
    isha: Color(0xFF2B2F63),
  );

  static const dark = AppPalette(
    ground: Color(0xFF12162F),
    surface: Color(0xFF1C2246),
    soft: Color(0xFF232A52),
    line: Color(0xFF343C6B),
    ink: Color(0xFFFFFFFF),
    muted: Color(0xFFC9CDEB),
    hint: Color(0xFFAEB4DA),
    primary: Color(0xFFFFC857),
    onPrimary: Color(0xFF12162F),
    accent: Color(0xFFFFC857),
    onAccent: Color(0xFF12162F),
    accentText: Color(0xFFFFC857),
    sky: Color(0xFF8CB8DA),
    skyTint: Color(0xFF1F2F5F),
    sunTint: Color(0xFF41304F),
    panel: Color(0xFF2A3261),
    onPanel: Color(0xFFFFFFFF),
    onPanelMuted: Color(0xFFC9CDEB),
    success: Color(0xFF7FD3A6),
    error: Color(0xFFFF9C82),
    warning: Color(0xFFFFC857),
    fajr: Color(0xFFB9B7F5),
    dhuhr: Color(0xFF8CC4E8),
    asr: Color(0xFFFFC857),
    maghrib: Color(0xFFFFA58C),
    isha: Color(0xFFAEB4DA),
  );

  /// Keeps the theme system happy; the two palettes swap, they do not blend.
  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

/// Type styles in the current palette. Alexandria covers Latin and Arabic, so
/// both languages share one voice.
class AppText {
  final AppPalette _c;
  const AppText._(this._c);

  static const family = 'Alexandria';

  TextStyle _style(double size, FontWeight weight, double height,
          {Color? color, double spacing = 0}) =>
      TextStyle(
        fontFamily: family,
        fontSize: size,
        fontWeight: weight,
        fontVariations: [FontVariation.weight(weight.value.toDouble())],
        height: height,
        letterSpacing: spacing,
        color: color ?? _c.ink,
      );

  TextStyle get displayLarge => _style(44, FontWeight.w600, 1.15);
  TextStyle get displayMedium => _style(30, FontWeight.w600, 1.2);
  TextStyle get headlineMedium => _style(20, FontWeight.w600, 1.3);
  TextStyle get titleMedium => _style(16, FontWeight.w600, 1.35);
  TextStyle get bodyLarge => _style(16, FontWeight.w400, 1.5);
  TextStyle get bodyMedium =>
      _style(14, FontWeight.w400, 1.45, color: _c.muted);
  TextStyle get labelLarge => _style(14, FontWeight.w600, 1.35);
  TextStyle get labelSmall =>
      _style(12, FontWeight.w500, 1.35, color: _c.muted);
  TextStyle get dataLarge => _style(28, FontWeight.w600, 1.2);
}

extension AppThemeContext on BuildContext {
  AppPalette get colors {
    final theme = Theme.of(this);
    return theme.extension<AppPalette>() ??
        (theme.brightness == Brightness.dark
            ? AppPalette.dark
            : AppPalette.light);
  }

  AppText get text => AppText._(colors);
}

/// Sets the weight on both axes; a variable font ignores [fontWeight] alone.
extension AppTextWeight on TextStyle {
  TextStyle weight(FontWeight value) => copyWith(
        fontWeight: value,
        fontVariations: [FontVariation.weight(value.value.toDouble())],
      );
}

class AppTheme {
  AppTheme._();

  static final ThemeData light = _build(AppPalette.light, Brightness.light);
  static final ThemeData dark = _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette c, Brightness brightness) {
    final text = AppText._(c);
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );
    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: AppText.family,
      extensions: [c],
      colorScheme: ColorScheme.fromSeed(
        seedColor: c.primary,
        brightness: brightness,
      ).copyWith(
        primary: c.primary,
        onPrimary: c.onPrimary,
        secondary: c.accent,
        onSecondary: c.onAccent,
        surface: c.surface,
        onSurface: c.ink,
        onSurfaceVariant: c.muted,
        outline: c.hint,
        outlineVariant: c.line,
        error: c.error,
        surfaceContainerHighest: c.soft,
        surfaceTint: Colors.transparent,
      ),
      scaffoldBackgroundColor: c.ground,
      dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
      textTheme: TextTheme(
        displayLarge: text.displayLarge,
        displayMedium: text.displayMedium,
        headlineMedium: text.headlineMedium,
        titleLarge: text.headlineMedium,
        titleMedium: text.titleMedium,
        bodyLarge: text.bodyLarge,
        bodyMedium: text.bodyMedium,
        labelLarge: text.labelLarge,
        labelSmall: text.labelSmall,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.ground,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.headlineMedium,
        systemOverlayStyle: brightness == Brightness.light
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          disabledBackgroundColor: c.soft,
          disabledForegroundColor: c.hint,
          minimumSize: const Size(double.infinity, 54),
          shape: buttonShape,
          textStyle: text.titleMedium,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.ink,
          minimumSize: const Size(double.infinity, 54),
          shape: buttonShape,
          side: BorderSide(color: c.ink, width: 1.5),
          textStyle: text.titleMedium,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.ink,
          minimumSize: const Size(48, 48),
          textStyle: text.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.soft,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: inputBorder(Colors.transparent),
        enabledBorder: inputBorder(Colors.transparent),
        focusedBorder: inputBorder(c.primary, 2),
        errorBorder: inputBorder(c.error, 1.5),
        focusedErrorBorder: inputBorder(c.error, 2),
        hintStyle: text.bodyLarge.copyWith(color: c.hint),
        labelStyle: text.bodyMedium,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.soft,
        selectedColor: c.primary,
        labelStyle: text.bodyMedium,
        shape: buttonShape,
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      cardColor: c.surface,
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.ground,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: text.headlineMedium,
        contentTextStyle: text.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.panel,
        contentTextStyle: text.labelLarge.copyWith(color: c.onPanel),
        behavior: SnackBarBehavior.floating,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        textStyle: text.bodyLarge,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? c.onPrimary : c.hint),
        trackColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? c.primary : c.soft),
        trackOutlineColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? Colors.transparent : c.hint),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: c.primary,
        inactiveTrackColor: c.line,
        thumbColor: c.primary,
        overlayColor: c.primary.withValues(alpha: 0.12),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.primary,
        linearTrackColor: c.line,
      ),
    );
  }
}

// ─── SPACING & RADII ─────────────────────────────────────────────────────────
class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  static const EdgeInsets screenPadding =
      EdgeInsets.symmetric(horizontal: 24.0);
  static const EdgeInsets cardPadding = EdgeInsets.all(20.0);
}

class AppRadius {
  AppRadius._();

  static const double sm = 8.0;
  static const double md = 14.0;
  static const double lg = 20.0;
  static const double xl = 28.0;
  static const double full = 999.0;
}
