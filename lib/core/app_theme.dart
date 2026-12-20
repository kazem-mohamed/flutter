import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ألوان الهوية البصرية المشتركة بين كل الشاشات.
class AppColors {
  static const ink = Color(0xFF0B0809);
  static const charcoal = Color(0xFF151012);
  static const surface = Color(0xFF1C1517);
  static const elevated = Color(0xFF261C1F);
  static const border = Color(0xFF3A2A2E);
  static const wine = Color(0xFF5A0F1E);
  static const burgundy = Color(0xFF7A1428);
  static const red = Color(0xFFC8102E);
  static const redText = Color(0xFFE0334F);
  static const bone = Color(0xFFF2EBE3);
  static const sand = Color(0xFFB9ADA2);
  static const ash = Color(0xFF8A7E76);
  static const brass = Color(0xFFC9A66B);
  static const success = Color(0xFF3FA37A);
  static const warning = Color(0xFFD9A441);
  static const error = Color(0xFFE5484D);
  static const info = Color(0xFF5B8DB8);
  static const disabled = Color(0xFF5E544F);
}

/// مسافات ثابتة للحفاظ على إيقاع موحد في الواجهة.
class AppSpacing {
  static const xxs = 4.0, xs = 8.0, sm = 12.0, md = 16.0;
  static const lg = 20.0, xl = 24.0, xxl = 32.0, xxxl = 40.0, huge = 56.0;
}

/// أحجام تدوير زوايا العناصر.
class AppRadius {
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 20.0, full = 999.0;
}

/// ألوان الواجهة التي تتبدل بين الوضع الفاتح والداكن.
class CuePalette extends ThemeExtension<CuePalette> {
  final Color background,
      panel,
      card,
      raised,
      outline,
      primaryText,
      secondaryText,
      muted;
  const CuePalette(
    this.background,
    this.panel,
    this.card,
    this.raised,
    this.outline,
    this.primaryText,
    this.secondaryText,
    this.muted,
  );
  static const dark = CuePalette(
    AppColors.ink,
    AppColors.charcoal,
    AppColors.surface,
    AppColors.elevated,
    AppColors.border,
    AppColors.bone,
    AppColors.sand,
    AppColors.ash,
  );
  static const light = CuePalette(
    Color(0xFFF8F4F0),
    Color(0xFFFFFCF8),
    Color(0xFFFFFFFF),
    Color(0xFFF1E8E3),
    Color(0xFFD9C9C4),
    Color(0xFF201619),
    Color(0xFF55494B),
    Color(0xFF786B6C),
  );

  @override
  /// ينشئ لوحة جديدة مع تغيير الألوان المطلوبة فقط.
  CuePalette copyWith({
    Color? background,
    Color? panel,
    Color? card,
    Color? raised,
    Color? outline,
    Color? primaryText,
    Color? secondaryText,
    Color? muted,
  }) =>
      CuePalette(
        background ?? this.background,
        panel ?? this.panel,
        card ?? this.card,
        raised ?? this.raised,
        outline ?? this.outline,
        primaryText ?? this.primaryText,
        secondaryText ?? this.secondaryText,
        muted ?? this.muted,
      );

  @override
  /// يجعل الانتقال بين ثيمي الفاتح والداكن تدريجيًا.
  CuePalette lerp(ThemeExtension<CuePalette>? other, double t) {
    if (other is! CuePalette) return this;
    return CuePalette(
      Color.lerp(background, other.background, t)!,
      Color.lerp(panel, other.panel, t)!,
      Color.lerp(card, other.card, t)!,
      Color.lerp(raised, other.raised, t)!,
      Color.lerp(outline, other.outline, t)!,
      Color.lerp(primaryText, other.primaryText, t)!,
      Color.lerp(secondaryText, other.secondaryText, t)!,
      Color.lerp(muted, other.muted, t)!,
    );
  }
}

/// يسهّل الوصول لألوان الثيم من أي Widget.
extension CueTheme on BuildContext {
  CuePalette get colors => Theme.of(this).extension<CuePalette>()!;
}

/// يبني ثيم التطبيق من ألوان البراند والخطوط والمكونات المشتركة.
class AppTheme {
  static ThemeData dark() => _build(CuePalette.dark, Brightness.dark);
  static ThemeData light() => _build(CuePalette.light, Brightness.light);

  /// يستخدم خطًا مناسبًا للعناوين الإنجليزية مع إبقاء العربية بخطها.
  static TextStyle? movieTitleStyle(String title, TextStyle? base) =>
      RegExp(r'[\u0600-\u06FF]').hasMatch(title)
          ? base
          : GoogleFonts.cormorantGaramond(textStyle: base);

  /// يضبط شكل النصوص والحقول والأزرار وفق لوحة الألوان المختارة.
  static ThemeData _build(CuePalette p, Brightness brightness) {
    final base = ThemeData(brightness: brightness, useMaterial3: true);
    final arabic = GoogleFonts.ibmPlexSansArabicTextTheme(base.textTheme);
    final display = GoogleFonts.amiriTextTheme(arabic);
    final textTheme = arabic
        .copyWith(
          displayLarge: display.displayLarge?.copyWith(
            fontSize: 44,
            height: 48 / 44,
            fontWeight: FontWeight.w600,
          ),
          displayMedium: display.displayMedium?.copyWith(
            fontSize: 36,
            height: 40 / 36,
            fontWeight: FontWeight.w600,
          ),
          headlineLarge: display.headlineLarge?.copyWith(
            fontSize: 28,
            height: 34 / 28,
            fontWeight: FontWeight.w600,
          ),
          headlineMedium: display.headlineMedium?.copyWith(
            fontSize: 24,
            height: 30 / 24,
            fontWeight: FontWeight.w600,
          ),
          titleLarge: arabic.titleLarge?.copyWith(
            fontSize: 20,
            height: 26 / 20,
            fontWeight: FontWeight.w600,
          ),
          titleMedium: arabic.titleMedium?.copyWith(
            fontSize: 16,
            height: 22 / 16,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: arabic.bodyLarge?.copyWith(fontSize: 16, height: 1.5),
          bodyMedium: arabic.bodyMedium?.copyWith(
            fontSize: 14,
            height: 20 / 14,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          bodySmall: arabic.bodySmall?.copyWith(fontSize: 12, height: 16 / 12),
          labelLarge: arabic.labelLarge?.copyWith(
            fontSize: 14,
            height: 20 / 14,
            fontWeight: FontWeight.w600,
          ),
        )
        .apply(bodyColor: p.primaryText, displayColor: p.primaryText);
    return base.copyWith(
      scaffoldBackgroundColor: p.background,
      canvasColor: p.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.red,
        brightness: brightness,
        surface: p.background,
        primary: AppColors.red,
        onPrimary: Colors.white,
        onSurface: p.primaryText,
        error: AppColors.error,
      ),
      textTheme: textTheme,
      extensions: [p],
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.primaryText,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: p.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: p.outline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        constraints: const BoxConstraints(minHeight: 52),
        fillColor: p.panel,
        hintStyle: TextStyle(color: p.muted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: p.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: p.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.redText, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.card,
        selectedColor: AppColors.bone,
        disabledColor: p.panel,
        labelStyle: TextStyle(color: p.primaryText),
        secondaryLabelStyle: const TextStyle(color: AppColors.ink),
        side: BorderSide(color: p.outline, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        showCheckmark: true,
        checkmarkColor: AppColors.ink,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.raised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: p.outline),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.red,
          foregroundColor: Colors.white,
          minimumSize: const Size(96, 48),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.primaryText,
          minimumSize: const Size(96, 48),
          side: BorderSide(color: p.secondaryText),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.primaryText,
        contentTextStyle: TextStyle(color: p.background),
      ),
      dividerColor: p.outline,
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.red,
      ),
    );
  }
}
