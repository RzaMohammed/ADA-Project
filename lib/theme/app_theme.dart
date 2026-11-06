import 'package:flutter/material.dart';

/// Centralized warm, premium, store-like design tokens for ShopEasy.
class AppColors {
  // Base Palette
  static const Color background = Color(0xFFFBF8F4); // Warm store background
  static const Color surface = Color(0xFFFFFFFF);    // Pure white cards & sheets
  static const Color imageTile = Color(0xFFF4EEE7);  // Warm beige image container
  static const Color inputFill = Color(0xFFF1EFEC);  // Soft input background
  static const Color divider = Color(0xFFECE6DF);    // Subtle warm border/divider

  // Typography Palette
  static const Color ink = Color(0xFF1A1A1F);        // High contrast primary text
  static const Color textSecondary = Color(0xFF6B6B6B); // Secondary grey text
  static const Color textPrimary = ink;             // Alias for consistency

  // Accent & Brand Palette
  static const Color accent = Color(0xFFD4552E);     // Terracotta for CTAs, badges
  static const Color darkAccent = Color(0xFFB8431F); // Dark terracotta for pressed
  static const Color primary = accent;               // Brand primary color
  static const Color badgeRed = Color(0xFFE8452C);   // Bright notification badge red
  static const Color starAmber = Color(0xFFF5A623);  // Warm star rating amber
  static const Color success = Color(0xFF16A34A);    // Verified green for savings
  static const Color error = Color(0xFFE8452C);      // Validation error red
  static const Color border = divider;               // 1px warm border

  // Gradients
  static const LinearGradient darkBannerGradient = LinearGradient(
    colors: [Color(0xFF1B1B1B), Color(0xFF3A2E25)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warmBeigeBannerGradient = LinearGradient(
    colors: [Color(0xFFD9C7B0), Color(0xFFEFE3D3)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient terracottaPromoGradient = LinearGradient(
    colors: [Color(0xFFD4552E), Color(0xFFB8431F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
}

class AppRadius {
  static const double card = 16.0;   // Tile/card radius: 16
  static const double tile = 16.0;   // Tile radius: 16
  static const double input = 12.0;  // Input field radius
  static const double banner = 22.0; // Banner radius: 20-24
  static const double pill = 999.0;  // Fully rounded search/buttons
}

class AppShadows {
  static const List<BoxShadow> soft = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 10,
      offset: Offset(0, 3),
    ),
  ];
}

class AppTheme {
  static ThemeData get lightTheme {
    final colorScheme = const ColorScheme.light(
      primary: AppColors.accent,
      secondary: AppColors.darkAccent,
      surface: AppColors.surface,
      error: AppColors.error,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: AppColors.ink,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.ink,
        ),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.card)),
          side: BorderSide(color: AppColors.divider, width: 1.0),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.inputFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(color: AppColors.error, width: 1.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          minimumSize: const Size(double.infinity, 48),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          side: const BorderSide(color: AppColors.divider, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          minimumSize: const Size(double.infinity, 44),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.accent.withValues(alpha: 0.15),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.accent);
          }
          return const IconThemeData(color: AppColors.textSecondary);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.accent,
            );
          }
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          );
        }),
      ),
    );
  }
}
