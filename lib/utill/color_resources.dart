import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/theme/app_palette.dart';

class ColorResources {
  // ── Brand ──────────────────────────────────────────────────────────────────
  static const Color accentPurple = AppPalette.primary; // legacy name

  // ── Bottom-nav ─────────────────────────────────────────────────────────────
  /// Pill background for the selected nav item.
  static const Color navPillBackground = Color(0xFFD6ECE4);

  // ── Cart badge ─────────────────────────────────────────────────────────────
  static const Color cartBadge = AppPalette.accent;

  // ── Product card ───────────────────────────────────────────────────────────
  static const Color starRating = AppPalette.warning;

  // ── Bottom-nav bar ─────────────────────────────────────────────────────────
  /// Subtle border around the floating bottom nav container.
  static const Color navBarBorder = AppPalette.lightGlassBorder;

  /// Drop-shadow for the floating bottom nav container.
  static const Color navBarShadow = Color(0x22176B52);

  // ── Search bar ─────────────────────────────────────────────────────────────
  /// Drop-shadow for the sticky search bar.
  static const Color searchBarShadow = Color(0x18176B52);

  /// Inner search-field background.
  static const Color searchFieldBackground = Color(0xB3FFFFFF);

  /// Placeholder / icon colour inside the search field.
  static const Color searchHint = AppPalette.lightInkSoft;

  // ── Section cards ──────────────────────────────────────────────────────────
  /// Drop-shadow for home section cards.
  static const Color sectionCardShadow = Color(0x14176B52);

  // ── Banner overlay ─────────────────────────────────────────────────────────
  static const Color bannerOverlayTop    = Color(0x05000000);
  static const Color bannerOverlayBottom = Color(0xA0102C3A);

  static Color getHeaderGradientStart(BuildContext context) {
	return AppPalette.primaryLight;
  }

  static Color getHeaderGradientMid(BuildContext context) {
	return AppPalette.primary;
  }

  static Color getHeaderGradientEnd(BuildContext context) {
	return AppPalette.primaryDeep;
  }

  static Color getHeaderBorder(BuildContext context) {
	return Colors.white.withValues(alpha: .42);
  }

  static Color getHeaderShadow(BuildContext context) {
	return AppPalette.primaryDeep.withValues(alpha: .25);
  }

  static Color getHeaderIconSurface(BuildContext context) {
	return Colors.white.withValues(alpha: .18);
  }

  static Color getHeaderIconBorder(BuildContext context) {
	return Colors.white.withValues(alpha: .30);
  }

  static Color getNotificationDot(BuildContext context) {
	return AppPalette.accent;
  }
}
