import 'package:flutter/material.dart';

/// Norvex Lunaro design tokens: Deep Forest Emerald primary (#176B52),
/// Slate Navy-Teal secondary (#102C3A), and Warm Bronze accents (#B77741)
/// matched to https://nfl.thotix.net/.
class AppPalette {
  AppPalette._();

  // ── Brand (Deep Forest Emerald Primary & Warm Bronze Accent) ─────────────
  static const Color primary = Color(0xFF176B52); // Norvex Forest Emerald
  static const Color primaryDeep = Color(0xFF102C3A); // Norvex Slate Navy-Teal
  static const Color primaryLight = Color(0xFF248C6D); // Highlight Emerald
  static const Color secondary = Color(0xFFB77741); // Norvex Warm Bronze
  static const Color accent = Color(0xFFC7956D); // Light Bronze Accent

  // ── Status ───────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF1E8E68);
  static const Color warning = Color(0xFFED8936);
  static const Color error = Color(0xFFE53E3E);
  static const Color info = Color(0xFF2B6CB0);

  // ── Light surfaces ───────────────────────────────────────────────────────
  static const Color lightInk = Color(0xFF102C3A);
  static const Color lightInkSoft = Color(0xFF36535E);
  static const Color lightHint = Color(0xFF6B7F85);
  static const Color lightBgTop = Color(0xFFF5F7F4);
  static const Color lightBgMid = Color(0xFFEEF3EF);
  static const Color lightBgBottom = Color(0xFFE3ECE7);
  static const Color lightGlass = Color(0xFAFFFFFF); // 98% white
  static const Color lightGlassBorder = Color(0x26176B52); // Emerald border
  static const Color lightTint = Color(0xFFECF3EF); // Soft sage tint

  // ── Dark surfaces (Deep Slate Navy-Teal & Emerald) ───────────────────────
  static const Color darkInk = Color(0xFFF5F7F4);
  static const Color darkInkSoft = Color(0xFFC4D7CE);
  static const Color darkHint = Color(0xFF8FA8A0);
  static const Color darkBgTop = Color(0xFF102C3A); // Norvex Slate Navy top
  static const Color darkBgMid = Color(0xFF0C212C);
  static const Color darkBgBottom = Color(0xFF081720);
  static const Color darkGlass = Color(0xEB13313F); // Slate glass
  static const Color darkGlassBorder = Color(0x3398C8AC); // Mint subtle border
  static const Color darkTint = Color(0xFF0F2631);

  // ── Gradients ────────────────────────────────────────────────────────────
  static const LinearGradient brandGradient = LinearGradient(
    colors: [primaryLight, primary, primaryDeep],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient offerGradient = LinearGradient(
    colors: [Color(0xFFC7956D), Color(0xFFB77741), Color(0xFF8E592C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color glass(BuildContext context) =>
      isDark(context) ? darkGlass : lightGlass;

  static Color glassBorder(BuildContext context) =>
      isDark(context) ? darkGlassBorder : lightGlassBorder;

  /// Brand ink that stays readable on both themes (primaryDeep is invisible on dark backgrounds).
  static Color brandInk(BuildContext context) =>
      isDark(context) ? darkInk : primaryDeep;

  static Color tint(BuildContext context) =>
      isDark(context) ? darkTint : lightTint;

  static Color textHighlight(BuildContext context) =>
      isDark(context) ? secondary : primaryDeep;

  static List<BoxShadow> softShadow(BuildContext context) => [
        BoxShadow(
          color: isDark(context)
              ? Colors.black.withValues(alpha: .40)
              : primaryDeep.withValues(alpha: .15),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];
}
