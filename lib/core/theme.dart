import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Дизайн-система приложения AKTAUVEND (Material 3).
class AppColors {
  AppColors._();

  // Фон-градиент
  static const Color bgGradientTop = Color(0xFFBFE9FF);
  static const Color bgGradientBottom = Color(0xFF7FD1FF);

  // Основные цвета бренда
  static const Color primaryBlue = Color(0xFF0B5ED7);
  static const Color secondaryBlue = Color(0xFF1E88E5);
  static const Color turquoise = Color(0xFF19B5C9);
  static const Color coinYellow = Color(0xFFFFC83D);
  static const Color coinOrange = Color(0xFFF59E0B);

  // Текст и поверхности
  static const Color darkText = Color(0xFF0D2B5C);
  static const Color mutedText = Color(0xFF526D91);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color softSurface = Color(0xFFEAF6FF);

  // Семантические цвета
  static const Color success = Color(0xFF2ECC71);
  static const Color error = Color(0xFFE74C3C);
  static const Color warning = Color(0xFFF39C12);
  static const Color disabledGrey = Color(0xFFB0BEC5);
}

class AppTheme {
  AppTheme._();

  /// Основной градиент фона экранов приложения.
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.bgGradientTop,
      AppColors.bgGradientBottom,
    ],
  );

  /// Градиент для карточки баланса и промо-блоков.
  static const LinearGradient primaryCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.primaryBlue,
      AppColors.turquoise,
    ],
  );

  /// Мягкая тень для карточек.
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: AppColors.darkText.withOpacity(0.10),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ];

  /// Построение текстовой темы Nunito с безопасным fallback на системный шрифт.
  static TextTheme _buildTextTheme(TextTheme base) {
    try {
      return GoogleFonts.nunitoTextTheme(base).apply(
        bodyColor: AppColors.darkText,
        displayColor: AppColors.darkText,
      );
    } catch (_) {
      return base.apply(
        bodyColor: AppColors.darkText,
        displayColor: AppColors.darkText,
      );
    }
  }

  /// Светлая тема Material 3 для AKTAUVEND.
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryBlue,
      primary: AppColors.primaryBlue,
      secondary: AppColors.turquoise,
      tertiary: AppColors.coinYellow,
      surface: AppColors.cardSurface,
      error: AppColors.error,
      brightness: Brightness.light,
    );

    final baseTextTheme = ThemeData.light(useMaterial3: true).textTheme;
    final textTheme = _buildTextTheme(baseTextTheme).copyWith(
      headlineLarge: _buildTextTheme(baseTextTheme).headlineLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppColors.darkText,
          ),
      headlineMedium: _buildTextTheme(baseTextTheme).headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppColors.darkText,
          ),
      titleLarge: _buildTextTheme(baseTextTheme).titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppColors.darkText,
          ),
      titleMedium: _buildTextTheme(baseTextTheme).titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.darkText,
          ),
      bodyLarge: _buildTextTheme(baseTextTheme).bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.darkText,
          ),
      bodyMedium: _buildTextTheme(baseTextTheme).bodyMedium?.copyWith(
            color: AppColors.mutedText,
          ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColors.bgGradientTop,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: AppColors.darkText,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: AppColors.darkText,
        ),
      ),
      cardTheme: CardTheme(
        color: AppColors.cardSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: AppColors.primaryBlue.withOpacity(0.12),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: AppColors.primaryBlue,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: 1.5,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 52),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.cardSurface,
        selectedItemColor: AppColors.primaryBlue,
        unselectedItemColor: AppColors.mutedText,
        type: BottomNavigationBarType.fixed,
        elevation: 12,
        selectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
        unselectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }
}
