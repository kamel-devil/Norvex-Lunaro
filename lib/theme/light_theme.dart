import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kk_thotix_norvex_lunaro/common/glass/glass_widgets.dart';
import 'package:kk_thotix_norvex_lunaro/theme/app_palette.dart';

const String _fontFamily = 'SF-Pro-Rounded-Regular';

ThemeData light({Color? primaryColor, Color? secondaryColor}) {
  final Color primary = primaryColor ?? AppPalette.primary;
  final Color secondary = secondaryColor ?? AppPalette.secondary;

  return ThemeData(
    fontFamily: _fontFamily,
    primaryColor: primary,
    brightness: Brightness.light,
    highlightColor: Colors.white,
    hintColor: AppPalette.lightHint, // Border / hint colour
    splashColor: Colors.transparent,
    disabledColor: const Color(0xFFC3D3CE),
    dividerColor: const Color(0x1A176B52),
    cardColor: AppPalette.lightGlass,
    canvasColor: const Color(0xFFF5F7F4),

    // Routes paint the pharmacy backdrop (see GlassPageTransitionsBuilder).
    scaffoldBackgroundColor: Colors.transparent,

    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: AppPalette.lightInk), // Text colour primary
      bodyMedium: TextStyle(color: AppPalette.lightInk), // Text colour secondary
      bodySmall: TextStyle(color: AppPalette.lightHint), // Light grey
      titleMedium: TextStyle(color: AppPalette.lightInkSoft),
    ),

    colorScheme: ColorScheme.light(
      primary: primary,
      secondary: secondary,
      tertiary: AppPalette.warning, // Warning colour
      tertiaryContainer: const Color(0xFFBFE6F5),
      onTertiaryContainer: AppPalette.success, // Success colour
      onPrimary: Colors.white,
      surface: const Color(0xFFF5F7F4),
      onSecondary: AppPalette.accent,
      error: AppPalette.error, // Danger colour
      onSecondaryContainer: const Color(0xFFEEF4F1),
      outline: AppPalette.info, // Info colour
      onTertiary: AppPalette.lightTint,
      shadow: AppPalette.lightInkSoft,
      primaryContainer: const Color(0xFFD4ECE3),
      secondaryContainer: const Color(0xFFE4ECE9),
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      foregroundColor: AppPalette.lightInk,
      iconTheme: IconThemeData(color: AppPalette.lightInk),
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    ),

    cardTheme: CardThemeData(
      color: AppPalette.lightGlass,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppPalette.lightGlassBorder),
      ),
    ),

    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Color(0xFFF5F7F4),
      surfaceTintColor: Colors.transparent,
      modalBarrierColor: Color(0x66102C3A),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: const Color(0xFFF5F7F4),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: .75),
      hintStyle: const TextStyle(color: AppPalette.lightHint),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0x1F176B52)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0x1F176B52)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: primary, width: 1.4),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),

    chipTheme: ChipThemeData(
      backgroundColor: AppPalette.lightGlass,
      selectedColor: primary.withValues(alpha: .15),
      side: const BorderSide(color: Color(0x1F176B52)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),

    progressIndicatorTheme: ProgressIndicatorThemeData(color: primary),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: primary,
      foregroundColor: Colors.white,
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: primary,
      indicatorColor: primary,
      unselectedLabelColor: AppPalette.lightInkSoft,
      dividerColor: Colors.transparent,
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
    ),

    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android:
          GlassPageTransitionsBuilder(CupertinoPageTransitionsBuilder()),
      TargetPlatform.iOS:
          GlassPageTransitionsBuilder(CupertinoPageTransitionsBuilder()),
      TargetPlatform.fuchsia:
          GlassPageTransitionsBuilder(FadeForwardsPageTransitionsBuilder()),
    }),
  );
}
