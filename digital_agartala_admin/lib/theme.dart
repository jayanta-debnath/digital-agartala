import 'package:flutter/material.dart';

class DigitalAgartalaAdminTheme {
  DigitalAgartalaAdminTheme._();

  static const Color harvestRed = Color(0xFFC43E2F);
  static const Color deepRed = Color(0xFF8E2D25);
  static const Color leafyGreen = Color(0xFF2E7D32);
  static const Color warmBlush = Color(0xFFFFF3F0);
  static const Color citrus = Color(0xFFFFB300);
  static const Color ink = Color(0xFF2F211E);
  static const Color softBackground = Color(0xFFFFFBF8);

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: harvestRed,
      brightness: Brightness.light,
      primary: harvestRed,
      onPrimary: Colors.white,
      secondary: leafyGreen,
      onSecondary: Colors.white,
      tertiary: citrus,
      onTertiary: ink,
      surface: Colors.white,
      onSurface: ink,
      error: const Color(0xFFB3261E),
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: softBackground,
      visualDensity: VisualDensity.standard,
    );

    final textTheme = base.textTheme.apply(bodyColor: ink, displayColor: ink);

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: deepRed,
        foregroundColor: Colors.white,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actionsIconTheme: const IconThemeData(color: Colors.white),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: harvestRed,
        unselectedItemColor: ink.withValues(alpha: 0.55),
        type: BottomNavigationBarType.fixed,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: harvestRed.withValues(alpha: 0.12)),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: warmBlush,
        selectedColor: harvestRed,
        checkmarkColor: Colors.white,
        labelStyle: textTheme.labelLarge?.copyWith(color: ink),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: Colors.white,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: harvestRed.withValues(alpha: 0.18)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: harvestRed.withValues(alpha: 0.18)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: harvestRed, width: 1.6),
        ),
        prefixIconColor: harvestRed,
        suffixIconColor: ink.withValues(alpha: 0.65),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: harvestRed,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: harvestRed,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: harvestRed,
          side: const BorderSide(color: harvestRed),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: citrus,
        foregroundColor: ink,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: harvestRed.withValues(alpha: 0.12),
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: harvestRed,
        textColor: ink,
        selectedColor: harvestRed,
        selectedTileColor: warmBlush,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: harvestRed,
        linearTrackColor: warmBlush,
        circularTrackColor: warmBlush,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected) ? harvestRed : null;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? harvestRed.withValues(alpha: 0.35)
              : null;
        }),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: harvestRed,
        unselectedLabelColor: ink.withValues(alpha: 0.62),
        indicatorColor: citrus,
        indicatorSize: TabBarIndicatorSize.tab,
      ),
    );
  }
}
