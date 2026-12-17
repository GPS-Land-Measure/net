import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppTheme {
  // ValueNotifier so any widget, screen, or bottom navigation bar can reactively re-render
  static final ValueNotifier<Color> primaryColor = ValueNotifier<Color>(const Color(0xFF2563EB));
  static final ValueNotifier<Color> primaryDarkColor = ValueNotifier<Color>(const Color(0xFF1D4ED8));
  static final ValueNotifier<String> colorThemeName = ValueNotifier<String>('ខៀវរាជ (Cobalt Blue)');

  static Color get currentPrimary => primaryColor.value;
  static Color get currentPrimaryDark => primaryDarkColor.value;
  static String get currentThemeName => colorThemeName.value;

  static Color getColor(String name) {
    if (name.contains('បៃតង')) return const Color(0xFF10B981); // Emerald Green
    if (name.contains('ទឹកក្រូច') || name.contains('មាស')) return const Color(0xFFF59E0B); // Golden Amber
    if (name.contains('ផ្កាឈូក')) return const Color(0xFFEC4899); // Rose Pink
    if (name.contains('ក្រហម')) return const Color(0xFFEF4444); // Ruby Red
    if (name.contains('ស្វាយ')) return const Color(0xFF8B5CF6); // Royal Purple
    if (name.contains('ផ្ទៃមេឃ') || name.contains('Cyan')) return const Color(0xFF0EA5E9); // Cyan Sky
    if (name.contains('លឿង')) return const Color(0xFFEAB308); // Electric Yellow
    return const Color(0xFF2563EB); // Modern Obsidian Blue (Default)
  }

  static Color getDarkColor(String name) {
    if (name.contains('បៃតង')) return const Color(0xFF059669);
    if (name.contains('ទឹកក្រូច') || name.contains('មាស')) return const Color(0xFFD97706);
    if (name.contains('ផ្កាឈូក')) return const Color(0xFFBE185D);
    if (name.contains('ក្រហម')) return const Color(0xFFDC2626);
    if (name.contains('ស្វាយ')) return const Color(0xFF7C3AED);
    if (name.contains('ផ្ទៃមេឃ') || name.contains('Cyan')) return const Color(0xFF0284C7);
    if (name.contains('លឿង')) return const Color(0xFFCA8A04);
    return const Color(0xFF1D4ED8);
  }

  static Future<void> setTheme(String name) async {
    colorThemeName.value = name;
    primaryColor.value = getColor(name);
    primaryDarkColor.value = getDarkColor(name);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('pref_color', name);
    } catch (_) {}
  }

  static Future<void> loadSavedTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('pref_color') ?? 'ខៀវរាជ (Cobalt Blue)';
      colorThemeName.value = saved;
      primaryColor.value = getColor(saved);
      primaryDarkColor.value = getDarkColor(saved);
    } catch (_) {}
  }
}

/// Obsidian Slate Dark Palette (Matching user's dark UI reference)
class AppColors {
  // Deep Obsidian & Slate Card Surfaces
  static const Color bgDark = Color(0xFF0E1217);
  static const Color surfaceCard = Color(0xFF181E27);
  static const Color surfaceSubtle = Color(0xFF212834);
  static const Color borderDark = Color(0xFF2A3342);
  static const Color borderStrong = Color(0xFF384457);

  // Typography
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFFCBD5E1);
  static const Color textMuted = Color(0xFF94A3B8);

  // Brand & Accents
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color primaryBlueDark = Color(0xFF1D4ED8);
  static const Color emerald = Color(0xFF22C55E);
  static const Color emeraldDark = Color(0xFF16A34A);
  static const Color emeraldSoft = Color(0xFF132A20);
  static const Color gold = Color(0xFFF59E0B);
  static const Color goldSoft = Color(0xFF2B2212);

  // Semantic
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerSoft = Color(0xFF2D1619);
  static const Color info = Color(0xFF38BDF8);
  static const Color infoSoft = Color(0xFF132536);

  // Subtle Dark Elevation
  static List<BoxShadow> get flatShadow => const [
        BoxShadow(
          color: Color(0x40000000),
          offset: Offset(0, 2),
          blurRadius: 8,
        ),
      ];

  static BoxDecoration flatCard({
    Color? color,
    Color? borderColor,
    double radius = 16,
    double borderWidth = 1,
    bool withShadow = false,
  }) {
    return BoxDecoration(
      color: color ?? surfaceCard,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? borderDark,
        width: borderWidth,
      ),
      boxShadow: withShadow ? flatShadow : const [],
    );
  }

  static BoxDecoration flatSubtleBox({
    Color? color,
    Color? borderColor,
    double radius = 12,
  }) {
    return BoxDecoration(
      color: color ?? surfaceSubtle,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? borderDark,
        width: 1,
      ),
    );
  }
}

