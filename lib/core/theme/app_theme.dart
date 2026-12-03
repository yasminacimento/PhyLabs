import 'package:flutter/material.dart';

abstract final class AppColors {
  static const navy = Color(0xFF071A2B);
  static const deepBlue = Color(0xFF09446E);
  static const blue = Color(0xFF3F7BAB);
  static const gold = Color(0xFFE3AD39);
  static const text = Color(0xFFF5F7FA);
  static const muted = Color(0xFFD9D9D9);
  static const field = Color(0xFF0B2235);
  static const lightBackground = Color(0xFFF3F6FA);
  static const lightRaised = Color(0xFFE6EDF4);
  static const darkRaised = Color(0xFF123653);
}

abstract final class AppTheme {
  static ThemeData get dark => _build(dark: true);
  static ThemeData get light => _build(dark: false);

  static ThemeData _build({required bool dark}) {
    final background = dark ? AppColors.navy : AppColors.lightBackground;
    final surface = dark ? AppColors.deepBlue : Colors.white;
    final field = dark ? AppColors.field : const Color(0xFFF9FBFD);
    final text = dark ? AppColors.text : const Color(0xFF10283A);
    final muted = dark ? AppColors.muted : const Color(0xFF536777);
    final primary = dark ? AppColors.gold : AppColors.deepBlue;
    final error = dark ? const Color(0xFFFF8A80) : const Color(0xFFB3261E);
    final colorScheme =
        (dark
                ? ColorScheme.dark(
                    primary: primary,
                    secondary: AppColors.blue,
                    surface: surface,
                    error: error,
                  )
                : ColorScheme.light(
                    primary: primary,
                    secondary: AppColors.blue,
                    surface: surface,
                    error: error,
                  ))
            .copyWith(
              onPrimary: dark ? AppColors.navy : Colors.white,
              onSecondary: Colors.white,
              onSurface: text,
              onSurfaceVariant: muted,
              surfaceContainerHighest: dark
                  ? AppColors.field
                  : AppColors.lightRaised,
              outline: dark
                  ? AppColors.blue.withValues(alpha: 0.5)
                  : const Color(0xFFB8C7D5),
            );
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: AppColors.blue.withValues(alpha: 0.35)),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: background,
      colorScheme: colorScheme,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: dark ? 0 : 1,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.35)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outline.withValues(alpha: 0.35),
        thickness: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: dark
            ? AppColors.gold.withValues(alpha: 0.2)
            : AppColors.blue.withValues(alpha: 0.14),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(color: text, fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
      drawerTheme: DrawerThemeData(backgroundColor: surface),
      listTileTheme: ListTileThemeData(
        iconColor: primary,
        selectedColor: primary,
        selectedTileColor: primary.withValues(alpha: dark ? 0.16 : 0.09),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        showDragHandle: true,
        surfaceTintColor: Colors.transparent,
      ),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          color: text,
          fontSize: 30,
          fontWeight: FontWeight.w700,
        ),
        bodyMedium: TextStyle(color: muted, fontSize: 15),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: field,
        hintStyle: TextStyle(color: muted),
        labelStyle: TextStyle(color: muted),
        prefixIconColor: AppColors.blue,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 17,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: error, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: dark ? AppColors.deepBlue : AppColors.navy,
        contentTextStyle: const TextStyle(color: AppColors.text),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

extension AppThemeContext on BuildContext {
  bool get isDarkTheme => Theme.of(this).brightness == Brightness.dark;

  Color get appPanelColor =>
      isDarkTheme ? AppColors.field : Theme.of(this).colorScheme.surface;

  Color get appRaisedColor =>
      isDarkTheme ? AppColors.darkRaised : AppColors.lightRaised;

  Color get appPrimaryText => Theme.of(this).colorScheme.onSurface;

  Color get appMutedText => Theme.of(this).colorScheme.onSurfaceVariant;

  Color get appAccentColor => Theme.of(this).colorScheme.primary;

  Color get appProgressTrack =>
      isDarkTheme ? AppColors.navy : const Color(0xFFD5E0EA);
}
