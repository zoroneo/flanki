import 'package:material_ui/material_ui.dart';

/// Extension chứa toàn bộ Semantic Color Tokens của Flanki,
/// hỗ trợ cấu hình động riêng biệt cho Light Theme & Dark Theme
/// với hiệu ứng lerp chuyển đổi mượt mà.
@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  // Review Ratings (FSRS & SM-2)
  final Color ratingAgain;
  final Color ratingHard;
  final Color ratingGood;
  final Color ratingEasy;

  // Status & Highlights
  final Color streakFlame;
  final Color success;
  final Color successDark;
  final Color warning;
  final Color error;
  final Color info;

  // Custom Study & Cram
  final Color cramAmber;
  final Color cramAmberBg;

  // Accents & Domain Colors
  final Color accentCyan;
  final Color accentPurple;
  final Color accentBlue;
  final Color accentOrange;

  // Card Flags (Anki Compatible)
  final Color flagRed;
  final Color flagOrange;
  final Color flagGreen;
  final Color flagBlue;
  final Color flagPink;
  final Color flagTurquoise;
  final Color flagPurple;

  // Scratchpad Drawing Palette
  final Color scratchAmber;
  final Color scratchCyan;
  final Color scratchWhite;
  final Color scratchRed;
  final Color scratchBorder;

  // Stats Heatmap Levels
  final Color heatmapL1;
  final Color heatmapL2;
  final Color heatmapL3;

  // Semantic Soft / Ink pairs & Surfaces (Stitch DESIGN.md)
  final Color ratingAgainSoft;
  final Color ratingAgainInk;
  final Color ratingHardSoft;
  final Color ratingHardInk;
  final Color ratingGoodSoft;
  final Color ratingGoodInk;
  final Color ratingEasySoft;
  final Color ratingEasyInk;
  final Color brandSoft;
  final Color surfaceSubtle;
  final Color borderHairline;

  // Underlying static const tokens for Light Theme (Studio Paper / Tailwind Zinc)
  static const Color lightRatingAgain = Color(0xFFDC2626);
  static const Color lightRatingHard = Color(0xFFD97706);
  static const Color lightRatingGood = Color(0xFF2563EB);
  static const Color lightRatingEasy = Color(0xFF16A34A);
  static const Color lightStreakFlame = Color(0xFFEA580C);
  static const Color lightSuccess = Color(0xFF16A34A);
  static const Color lightSuccessDark = Color(0xFF166534);
  static const Color lightWarning = Color(0xFFD97706);
  static const Color lightError = Color(0xFFDC2626);
  static const Color lightInfo = Color(0xFF2563EB);
  static const Color lightCramAmber = Color(0xFFD97706);
  static const Color lightCramAmberBg = Color(0xFFFFFBEB);
  static const Color lightAccentCyan = Color(0xFF0891B2);
  static const Color lightAccentPurple = Color(0xFF7C3AED);
  static const Color lightAccentBlue = Color(0xFF2563EB);
  static const Color lightAccentOrange = Color(0xFFEA580C);
  static const Color lightFlagRed = Color(0xFFDC2626);
  static const Color lightFlagOrange = Color(0xFFEA580C);
  static const Color lightFlagGreen = Color(0xFF16A34A);
  static const Color lightFlagBlue = Color(0xFF2563EB);
  static const Color lightFlagPink = Color(0xFFDB2777);
  static const Color lightFlagTurquoise = Color(0xFF0891B2);
  static const Color lightFlagPurple = Color(0xFF7C3AED);
  static const Color lightScratchAmber = Color(0xFFFFE082);
  static const Color lightScratchCyan = Color(0xFF80DEEA);
  static const Color lightScratchWhite = Color(0xFFF8F9FB);
  static const Color lightScratchRed = Color(0xFFEF5350);
  static const Color lightScratchBorder = Color(0x4214151B);
  static const Color lightHeatmapL1 = Color(0xFFDCFCE7);
  static const Color lightHeatmapL2 = Color(0xFF4ADE80);
  static const Color lightHeatmapL3 = Color(0xFF16A34A);
  static const Color lightRatingAgainSoft = Color(0xFFFEF2F2);
  static const Color lightRatingAgainInk = Color(0xFF991B1B);
  static const Color lightRatingHardSoft = Color(0xFFFFFBEB);
  static const Color lightRatingHardInk = Color(0xFF92400E);
  static const Color lightRatingGoodSoft = Color(0xFFEFF6FF);
  static const Color lightRatingGoodInk = Color(0xFF1E40AF);
  static const Color lightRatingEasySoft = Color(0xFFF0FDF4);
  static const Color lightRatingEasyInk = Color(0xFF166534);
  static const Color lightBrandSoft = Color(0xFFECEEF2);
  static const Color lightSurfaceSubtle = Color(0xFFF3F4F7);
  static const Color lightBorderHairline = Color(0xFFE2E4EA);

  // Underlying static const tokens for Dark Theme (Night Carbon)
  static const Color darkRatingAgain = Color(0xFFF87171);
  static const Color darkRatingHard = Color(0xFFFB923C);
  static const Color darkRatingGood = Color(0xFF60A5FA);
  static const Color darkRatingEasy = Color(0xFF34D399);
  static const Color darkStreakFlame = Color(0xFFFB923C);
  static const Color darkSuccess = Color(0xFF34D399);
  static const Color darkSuccessDark = Color(0xFF6EE7B7);
  static const Color darkWarning = Color(0xFFFB923C);
  static const Color darkError = Color(0xFFF87171);
  static const Color darkInfo = Color(0xFF60A5FA);
  static const Color darkCramAmber = Color(0xFFFBBF24);
  static const Color darkCramAmberBg = Color(0xFF2A1D12);
  static const Color darkAccentCyan = Color(0xFF22D3EE);
  static const Color darkAccentPurple = Color(0xFFC084FC);
  static const Color darkAccentBlue = Color(0xFF60A5FA);
  static const Color darkAccentOrange = Color(0xFFFB923C);
  static const Color darkFlagRed = Color(0xFFF87171);
  static const Color darkFlagOrange = Color(0xFFFB923C);
  static const Color darkFlagGreen = Color(0xFF34D399);
  static const Color darkFlagBlue = Color(0xFF60A5FA);
  static const Color darkFlagPink = Color(0xFFF472B6);
  static const Color darkFlagTurquoise = Color(0xFF22D3EE);
  static const Color darkFlagPurple = Color(0xFFC084FC);
  static const Color darkScratchAmber = Color(0xFFFFE082);
  static const Color darkScratchCyan = Color(0xFF80DEEA);
  static const Color darkScratchWhite = Color(0xFFF5F6FA);
  static const Color darkScratchRed = Color(0xFFEF5350);
  static const Color darkScratchBorder = Color(0x33F5F6FA);
  static const Color darkHeatmapL1 = Color(0xFF14532D);
  static const Color darkHeatmapL2 = Color(0xFF15803D);
  static const Color darkHeatmapL3 = Color(0xFF4ADE80);
  static const Color darkRatingAgainSoft = Color(0xFF2B1418);
  static const Color darkRatingAgainInk = Color(0xFFFCA5A5);
  static const Color darkRatingHardSoft = Color(0xFF2A1D12);
  static const Color darkRatingHardInk = Color(0xFFFDBA74);
  static const Color darkRatingGoodSoft = Color(0xFF132036);
  static const Color darkRatingGoodInk = Color(0xFF93C5FD);
  static const Color darkRatingEasySoft = Color(0xFF112920);
  static const Color darkRatingEasyInk = Color(0xFF6EE7B7);
  static const Color darkBrandSoft = Color(0xFF232631);
  static const Color darkSurfaceSubtle = Color(0xFF1E2028);
  static const Color darkBorderHairline = Color(0xFF272A34);

  const AppColorsExtension({
    required this.ratingAgain,
    required this.ratingHard,
    required this.ratingGood,
    required this.ratingEasy,
    required this.streakFlame,
    required this.success,
    required this.successDark,
    required this.warning,
    required this.error,
    required this.info,
    required this.cramAmber,
    required this.cramAmberBg,
    required this.accentCyan,
    required this.accentPurple,
    required this.accentBlue,
    required this.accentOrange,
    required this.flagRed,
    required this.flagOrange,
    required this.flagGreen,
    required this.flagBlue,
    required this.flagPink,
    required this.flagTurquoise,
    required this.flagPurple,
    required this.scratchAmber,
    required this.scratchCyan,
    required this.scratchWhite,
    required this.scratchRed,
    required this.scratchBorder,
    required this.heatmapL1,
    required this.heatmapL2,
    required this.heatmapL3,
    required this.ratingAgainSoft,
    required this.ratingAgainInk,
    required this.ratingHardSoft,
    required this.ratingHardInk,
    required this.ratingGoodSoft,
    required this.ratingGoodInk,
    required this.ratingEasySoft,
    required this.ratingEasyInk,
    required this.brandSoft,
    required this.surfaceSubtle,
    required this.borderHairline,
  });

  /// Preset màu chuẩn cho Light Theme
  static const light = AppColorsExtension(
    ratingAgain: lightRatingAgain,
    ratingHard: lightRatingHard,
    ratingGood: lightRatingGood,
    ratingEasy: lightRatingEasy,
    streakFlame: lightStreakFlame,
    success: lightSuccess,
    successDark: lightSuccessDark,
    warning: lightWarning,
    error: lightError,
    info: lightInfo,
    cramAmber: lightCramAmber,
    cramAmberBg: lightCramAmberBg,
    accentCyan: lightAccentCyan,
    accentPurple: lightAccentPurple,
    accentBlue: lightAccentBlue,
    accentOrange: lightAccentOrange,
    flagRed: lightFlagRed,
    flagOrange: lightFlagOrange,
    flagGreen: lightFlagGreen,
    flagBlue: lightFlagBlue,
    flagPink: lightFlagPink,
    flagTurquoise: lightFlagTurquoise,
    flagPurple: lightFlagPurple,
    scratchAmber: lightScratchAmber,
    scratchCyan: lightScratchCyan,
    scratchWhite: lightScratchWhite,
    scratchRed: lightScratchRed,
    scratchBorder: lightScratchBorder,
    heatmapL1: lightHeatmapL1,
    heatmapL2: lightHeatmapL2,
    heatmapL3: lightHeatmapL3,
    ratingAgainSoft: lightRatingAgainSoft,
    ratingAgainInk: lightRatingAgainInk,
    ratingHardSoft: lightRatingHardSoft,
    ratingHardInk: lightRatingHardInk,
    ratingGoodSoft: lightRatingGoodSoft,
    ratingGoodInk: lightRatingGoodInk,
    ratingEasySoft: lightRatingEasySoft,
    ratingEasyInk: lightRatingEasyInk,
    brandSoft: lightBrandSoft,
    surfaceSubtle: lightSurfaceSubtle,
    borderHairline: lightBorderHairline,
  );

  /// Preset màu chuẩn cho Dark Theme
  static const dark = AppColorsExtension(
    ratingAgain: darkRatingAgain,
    ratingHard: darkRatingHard,
    ratingGood: darkRatingGood,
    ratingEasy: darkRatingEasy,
    streakFlame: darkStreakFlame,
    success: darkSuccess,
    successDark: darkSuccessDark,
    warning: darkWarning,
    error: darkError,
    info: darkInfo,
    cramAmber: darkCramAmber,
    cramAmberBg: darkCramAmberBg,
    accentCyan: darkAccentCyan,
    accentPurple: darkAccentPurple,
    accentBlue: darkAccentBlue,
    accentOrange: darkAccentOrange,
    flagRed: darkFlagRed,
    flagOrange: darkFlagOrange,
    flagGreen: darkFlagGreen,
    flagBlue: darkFlagBlue,
    flagPink: darkFlagPink,
    flagTurquoise: darkFlagTurquoise,
    flagPurple: darkFlagPurple,
    scratchAmber: darkScratchAmber,
    scratchCyan: darkScratchCyan,
    scratchWhite: darkScratchWhite,
    scratchRed: darkScratchRed,
    scratchBorder: darkScratchBorder,
    heatmapL1: darkHeatmapL1,
    heatmapL2: darkHeatmapL2,
    heatmapL3: darkHeatmapL3,
    ratingAgainSoft: darkRatingAgainSoft,
    ratingAgainInk: darkRatingAgainInk,
    ratingHardSoft: darkRatingHardSoft,
    ratingHardInk: darkRatingHardInk,
    ratingGoodSoft: darkRatingGoodSoft,
    ratingGoodInk: darkRatingGoodInk,
    ratingEasySoft: darkRatingEasySoft,
    ratingEasyInk: darkRatingEasyInk,
    brandSoft: darkBrandSoft,
    surfaceSubtle: darkSurfaceSubtle,
    borderHairline: darkBorderHairline,
  );

  @override
  AppColorsExtension copyWith({
    Color? ratingAgain,
    Color? ratingHard,
    Color? ratingGood,
    Color? ratingEasy,
    Color? streakFlame,
    Color? success,
    Color? successDark,
    Color? warning,
    Color? error,
    Color? info,
    Color? cramAmber,
    Color? cramAmberBg,
    Color? accentCyan,
    Color? accentPurple,
    Color? accentBlue,
    Color? accentOrange,
    Color? flagRed,
    Color? flagOrange,
    Color? flagGreen,
    Color? flagBlue,
    Color? flagPink,
    Color? flagTurquoise,
    Color? flagPurple,
    Color? scratchAmber,
    Color? scratchCyan,
    Color? scratchWhite,
    Color? scratchRed,
    Color? scratchBorder,
    Color? heatmapL1,
    Color? heatmapL2,
    Color? heatmapL3,
    Color? ratingAgainSoft,
    Color? ratingAgainInk,
    Color? ratingHardSoft,
    Color? ratingHardInk,
    Color? ratingGoodSoft,
    Color? ratingGoodInk,
    Color? ratingEasySoft,
    Color? ratingEasyInk,
    Color? brandSoft,
    Color? surfaceSubtle,
    Color? borderHairline,
  }) {
    return AppColorsExtension(
      ratingAgain: ratingAgain ?? this.ratingAgain,
      ratingHard: ratingHard ?? this.ratingHard,
      ratingGood: ratingGood ?? this.ratingGood,
      ratingEasy: ratingEasy ?? this.ratingEasy,
      streakFlame: streakFlame ?? this.streakFlame,
      success: success ?? this.success,
      successDark: successDark ?? this.successDark,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      info: info ?? this.info,
      cramAmber: cramAmber ?? this.cramAmber,
      cramAmberBg: cramAmberBg ?? this.cramAmberBg,
      accentCyan: accentCyan ?? this.accentCyan,
      accentPurple: accentPurple ?? this.accentPurple,
      accentBlue: accentBlue ?? this.accentBlue,
      accentOrange: accentOrange ?? this.accentOrange,
      flagRed: flagRed ?? this.flagRed,
      flagOrange: flagOrange ?? this.flagOrange,
      flagGreen: flagGreen ?? this.flagGreen,
      flagBlue: flagBlue ?? this.flagBlue,
      flagPink: flagPink ?? this.flagPink,
      flagTurquoise: flagTurquoise ?? this.flagTurquoise,
      flagPurple: flagPurple ?? this.flagPurple,
      scratchAmber: scratchAmber ?? this.scratchAmber,
      scratchCyan: scratchCyan ?? this.scratchCyan,
      scratchWhite: scratchWhite ?? this.scratchWhite,
      scratchRed: scratchRed ?? this.scratchRed,
      scratchBorder: scratchBorder ?? this.scratchBorder,
      heatmapL1: heatmapL1 ?? this.heatmapL1,
      heatmapL2: heatmapL2 ?? this.heatmapL2,
      heatmapL3: heatmapL3 ?? this.heatmapL3,
      ratingAgainSoft: ratingAgainSoft ?? this.ratingAgainSoft,
      ratingAgainInk: ratingAgainInk ?? this.ratingAgainInk,
      ratingHardSoft: ratingHardSoft ?? this.ratingHardSoft,
      ratingHardInk: ratingHardInk ?? this.ratingHardInk,
      ratingGoodSoft: ratingGoodSoft ?? this.ratingGoodSoft,
      ratingGoodInk: ratingGoodInk ?? this.ratingGoodInk,
      ratingEasySoft: ratingEasySoft ?? this.ratingEasySoft,
      ratingEasyInk: ratingEasyInk ?? this.ratingEasyInk,
      brandSoft: brandSoft ?? this.brandSoft,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      borderHairline: borderHairline ?? this.borderHairline,
    );
  }

  @override
  AppColorsExtension lerp(
    covariant ThemeExtension<AppColorsExtension>? other,
    double t,
  ) {
    if (other is! AppColorsExtension) return this;
    return AppColorsExtension(
      ratingAgain: Color.lerp(ratingAgain, other.ratingAgain, t)!,
      ratingHard: Color.lerp(ratingHard, other.ratingHard, t)!,
      ratingGood: Color.lerp(ratingGood, other.ratingGood, t)!,
      ratingEasy: Color.lerp(ratingEasy, other.ratingEasy, t)!,
      streakFlame: Color.lerp(streakFlame, other.streakFlame, t)!,
      success: Color.lerp(success, other.success, t)!,
      successDark: Color.lerp(successDark, other.successDark, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      info: Color.lerp(info, other.info, t)!,
      cramAmber: Color.lerp(cramAmber, other.cramAmber, t)!,
      cramAmberBg: Color.lerp(cramAmberBg, other.cramAmberBg, t)!,
      accentCyan: Color.lerp(accentCyan, other.accentCyan, t)!,
      accentPurple: Color.lerp(accentPurple, other.accentPurple, t)!,
      accentBlue: Color.lerp(accentBlue, other.accentBlue, t)!,
      accentOrange: Color.lerp(accentOrange, other.accentOrange, t)!,
      flagRed: Color.lerp(flagRed, other.flagRed, t)!,
      flagOrange: Color.lerp(flagOrange, other.flagOrange, t)!,
      flagGreen: Color.lerp(flagGreen, other.flagGreen, t)!,
      flagBlue: Color.lerp(flagBlue, other.flagBlue, t)!,
      flagPink: Color.lerp(flagPink, other.flagPink, t)!,
      flagTurquoise: Color.lerp(flagTurquoise, other.flagTurquoise, t)!,
      flagPurple: Color.lerp(flagPurple, other.flagPurple, t)!,
      scratchAmber: Color.lerp(scratchAmber, other.scratchAmber, t)!,
      scratchCyan: Color.lerp(scratchCyan, other.scratchCyan, t)!,
      scratchWhite: Color.lerp(scratchWhite, other.scratchWhite, t)!,
      scratchRed: Color.lerp(scratchRed, other.scratchRed, t)!,
      scratchBorder: Color.lerp(scratchBorder, other.scratchBorder, t)!,
      heatmapL1: Color.lerp(heatmapL1, other.heatmapL1, t)!,
      heatmapL2: Color.lerp(heatmapL2, other.heatmapL2, t)!,
      heatmapL3: Color.lerp(heatmapL3, other.heatmapL3, t)!,
      ratingAgainSoft: Color.lerp(ratingAgainSoft, other.ratingAgainSoft, t)!,
      ratingAgainInk: Color.lerp(ratingAgainInk, other.ratingAgainInk, t)!,
      ratingHardSoft: Color.lerp(ratingHardSoft, other.ratingHardSoft, t)!,
      ratingHardInk: Color.lerp(ratingHardInk, other.ratingHardInk, t)!,
      ratingGoodSoft: Color.lerp(ratingGoodSoft, other.ratingGoodSoft, t)!,
      ratingGoodInk: Color.lerp(ratingGoodInk, other.ratingGoodInk, t)!,
      ratingEasySoft: Color.lerp(ratingEasySoft, other.ratingEasySoft, t)!,
      ratingEasyInk: Color.lerp(ratingEasyInk, other.ratingEasyInk, t)!,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      borderHairline: Color.lerp(borderHairline, other.borderHairline, t)!,
    );
  }
}

/// Tiện ích lấy màu nhanh từ [BuildContext]
extension AppThemeColorsExtension on BuildContext {
  /// Lấy semantic colors tương ứng với theme hiện tại.
  /// Tự động fallback sang [AppColorsExtension.light] nếu chưa được gắn vào Theme tree.
  AppColorsExtension get colors =>
      Theme.of(this).extension<AppColorsExtension>() ??
      AppColorsExtension.light;
}
