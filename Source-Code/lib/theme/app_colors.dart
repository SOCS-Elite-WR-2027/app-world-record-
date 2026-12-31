import 'package:material_ui/material_ui.dart';

/// Core blue, white, and purple color palette and shadow tokens for RemindMeThere.
abstract final class AppColors {
  // Brand core
  static const Color primaryBlue = Color(0xFF2563EB); // Electric Royal Blue
  static const Color primaryBlueLight = Color(0xFF60A5FA); // Soft Sky Blue
  static const Color primaryBlueDark = Color(0xFF1D4ED8); // Deep Cobalt

  static const Color secondaryPurple = Color(0xFF7C3AED); // Modern Violet
  static const Color secondaryPurpleLight = Color(0xFFA78BFA); // Lavender Glow
  static const Color secondaryPurpleDark = Color(0xFF5B21B6); // Deep Plum

  static const Color pureWhite = Color(0xFFFFFFFF);

  // Light surfaces
  static const Color lightBackground = Color(0xFFF4F6FC); // Soft blue-white tint
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEDF1FB);
  static const Color lightBorder = Color(0xFFE2E8F6);
  static const Color lightTextPrimary = Color(0xFF111827);
  static const Color lightTextSecondary = Color(0xFF5B6478);

  // Dark surfaces
  static const Color darkBackground = Color(0xFF0D1020); // Deep midnight navy
  static const Color darkSurface = Color(0xFF151930); // Elevated indigo card
  static const Color darkSurfaceVariant = Color(0xFF1E2442);
  static const Color darkBorder = Color(0xFF2B3359);
  static const Color darkTextPrimary = Color(0xFFF3F5FC);
  static const Color darkTextSecondary = Color(0xFFA8B1CE);

  // Semantic & priority colors
  static const Color priorityLow = Color(0xFF16A34A);
  static const Color priorityMedium = Color(0xFFF59E0B);
  static const Color priorityHigh = Color(0xFFEF4444);
  static const Color success = Color(0xFF10B981);
  static const Color info = Color(0xFF3B82F6);

  // Legacy aliases kept for backwards compatibility
  static const Color seed = primaryBlue;
  static const Color accent = secondaryPurple;

  // Brand gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBlue, secondaryPurple],
  );

  static const LinearGradient softLightHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3B82F6), Color(0xFF7C3AED)],
  );

  static const LinearGradient softDarkHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1D4ED8), Color(0xFF6D28D9)],
  );

  // Smooth tinted shadows
  static List<BoxShadow> lightCardShadow = [
    BoxShadow(
      color: primaryBlue.withValues(alpha: 0.06),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: secondaryPurple.withValues(alpha: 0.04),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> darkCardShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.35),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> primaryGlowShadow = [
    BoxShadow(
      color: primaryBlue.withValues(alpha: 0.24),
      blurRadius: 18,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: secondaryPurple.withValues(alpha: 0.16),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
  ];
}
