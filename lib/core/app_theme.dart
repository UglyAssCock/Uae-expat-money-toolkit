import 'package:material_ui/material_ui.dart';

/// Brand palette.
class AppColors {
  AppColors._();
  static const emerald = Color(0xFF0E6B4F);
  static const emeraldDeep = Color(0xFF0A3B2D);
  static const emeraldBright = Color(0xFF3CC48D);
  static const lime = Color(0xFFC6EB8C);
  static const gold = Color(0xFFC9A54E);
  static const goldSoft = Color(0xFFE9D7A6);
  static const positive = Color(0xFF1F9D63);
  static const negative = Color(0xFFD64545);
  static const warning = Color(0xFFC98A12);

  static const lightBg = Color(0xFFF3F5F4);
  static const darkBg = Color(0xFF0E1412);
  static const darkSurface = Color(0xFF161E1B);
  static const darkSurfaceHigh = Color(0xFF1E2925);

  /// Chart palette (distinguishable in light and dark).
  static const chart = <Color>[
    Color(0xFF0E6B4F),
    Color(0xFFC9A54E),
    Color(0xFF3F7FD9),
    Color(0xFF8E5CD9),
    Color(0xFFE0714F),
    Color(0xFF3CC48D),
    Color(0xFF7A8A85),
  ];
}

/// Semantic extra colors that Material's ColorScheme does not cover.
@immutable
class FinanceColors extends ThemeExtension<FinanceColors> {
  const FinanceColors({
    required this.positive,
    required this.negative,
    required this.warning,
    required this.heroBg,
    required this.heroFg,
    required this.accent,
    required this.muted,
  });

  final Color positive;
  final Color negative;
  final Color warning;
  final Color heroBg;
  final Color heroFg;
  final Color accent;
  final Color muted;

  static FinanceColors of(BuildContext context) =>
      Theme.of(context).extension<FinanceColors>()!;

  @override
  FinanceColors copyWith({
    Color? positive,
    Color? negative,
    Color? warning,
    Color? heroBg,
    Color? heroFg,
    Color? accent,
    Color? muted,
  }) =>
      FinanceColors(
        positive: positive ?? this.positive,
        negative: negative ?? this.negative,
        warning: warning ?? this.warning,
        heroBg: heroBg ?? this.heroBg,
        heroFg: heroFg ?? this.heroFg,
        accent: accent ?? this.accent,
        muted: muted ?? this.muted,
      );

  @override
  FinanceColors lerp(ThemeExtension<FinanceColors>? other, double t) {
    if (other is! FinanceColors) return this;
    return FinanceColors(
      positive: Color.lerp(positive, other.positive, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      heroBg: Color.lerp(heroBg, other.heroBg, t)!,
      heroFg: Color.lerp(heroFg, other.heroFg, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
    );
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData light(String languageCode) => _build(
        Brightness.light,
        languageCode,
      );

  static ThemeData dark(String languageCode) => _build(
        Brightness.dark,
        languageCode,
      );

  static ThemeData _build(Brightness b, String languageCode) {
    final isDark = b == Brightness.dark;
    final base = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      brightness: b,
    );
    final scheme = base.copyWith(
      primary: isDark ? AppColors.emeraldBright : AppColors.emerald,
      onPrimary: isDark ? AppColors.emeraldDeep : Colors.white,
      primaryContainer: isDark ? const Color(0xFF123F31) : const Color(0xFFDCEFE6),
      onPrimaryContainer: isDark ? const Color(0xFFBDEBD5) : AppColors.emeraldDeep,
      secondary: AppColors.gold,
      onSecondary: const Color(0xFF2B2108),
      secondaryContainer: isDark ? const Color(0xFF3A3018) : const Color(0xFFF5EBCF),
      onSecondaryContainer: isDark ? AppColors.goldSoft : const Color(0xFF4A3A10),
      tertiary: isDark ? AppColors.lime : const Color(0xFF4C7A1E),
      error: AppColors.negative,
      surface: isDark ? AppColors.darkSurface : Colors.white,
      onSurface: isDark ? const Color(0xFFE7ECEA) : const Color(0xFF15201C),
      onSurfaceVariant: isDark ? const Color(0xFF9DAAA5) : const Color(0xFF5E6B66),
      surfaceContainerLowest: isDark ? AppColors.darkBg : Colors.white,
      surfaceContainerLow: isDark ? const Color(0xFF131A18) : const Color(0xFFF8FAF9),
      surfaceContainer: isDark ? AppColors.darkSurface : const Color(0xFFF1F4F2),
      surfaceContainerHigh: isDark ? AppColors.darkSurfaceHigh : const Color(0xFFEAEFEC),
      surfaceContainerHighest: isDark ? const Color(0xFF26332E) : const Color(0xFFE2E8E5),
      outline: isDark ? const Color(0xFF3A4843) : const Color(0xFFCAD3CF),
      outlineVariant: isDark ? const Color(0xFF26332E) : const Color(0xFFE3E9E6),
    );

    final family = languageCode == 'ar' ? 'IBMPlexSansArabic' : 'Manrope';
    final fallback = languageCode == 'ar' ? ['Manrope'] : ['IBMPlexSansArabic'];

    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

    final textTheme = (isDark ? Typography.material2021().white : Typography.material2021().black)
        .apply(
          fontFamily: family,
          fontFamilyFallback: fallback,
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      fontFamily: family,
      fontFamilyFallback: fallback,
      textTheme: textTheme.copyWith(
        headlineLarge: textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
        headlineMedium: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
        headlineSmall: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        titleLarge: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        titleMedium: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        titleSmall: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        labelLarge: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      scaffoldBackgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: family,
          fontFamilyFallback: fallback,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.darkSurfaceHigh : const Color(0xFFF3F6F4),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.negative),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: const StadiumBorder(),
          textStyle: TextStyle(fontFamily: family, fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: const StadiumBorder(),
          side: BorderSide(color: scheme.outline),
          textStyle: TextStyle(fontFamily: family, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: TextStyle(fontFamily: family, fontWeight: FontWeight.w700),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(shape),
          visualDensity: VisualDensity.standard,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: TextStyle(fontFamily: family, fontWeight: FontWeight.w600, color: scheme.onSurface),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontFamily: family,
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      listTileTheme: ListTileThemeData(
        shape: shape,
        iconColor: scheme.primary,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      extensions: [
        FinanceColors(
          positive: isDark ? const Color(0xFF4CD39A) : AppColors.positive,
          negative: isDark ? const Color(0xFFFF7A7A) : AppColors.negative,
          warning: AppColors.warning,
          heroBg: isDark ? const Color(0xFF0F3328) : AppColors.emeraldDeep,
          heroFg: Colors.white,
          accent: AppColors.gold,
          muted: scheme.onSurfaceVariant,
        ),
      ],
    );
  }
}
