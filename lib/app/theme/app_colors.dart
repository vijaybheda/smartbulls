import 'package:flutter/material.dart';

/// SmartBulls colour tokens. Widgets use [context.colors] only — no hex outside.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.groupedBackground,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.brandPrimary,
    required this.brandPrimaryDark,
    required this.brandPrimaryLight,
    required this.onBrand,
    required this.brandMuted,
    required this.gain,
    required this.loss,
    required this.flashGain,
    required this.flashLoss,
    required this.pending,
    required this.segmentFno,
    required this.segmentEquity,
    required this.segmentCrypto,
    required this.inverseSurface,
    required this.onInverseSurface,
    required this.onInverseSurfaceMuted,
    required this.live,
    required this.scrim,
    required this.navBackground,
    required this.navVeil,
    required this.logoTile,
    required this.shimmerBase,
    required this.shimmerHighlight,
    required this.gradientStart,
    required this.gradientEnd,
  });

  final Color background;
  final Color groupedBackground;
  final Color surface;
  final Color surfaceMuted;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color brandPrimary;
  final Color brandPrimaryDark;
  final Color brandPrimaryLight;
  final Color onBrand;
  final Color brandMuted;
  final Color gain;
  final Color loss;
  final Color flashGain;
  final Color flashLoss;
  final Color pending;
  final Color segmentFno;
  final Color segmentEquity;
  final Color segmentCrypto;
  final Color inverseSurface;
  final Color onInverseSurface;
  final Color onInverseSurfaceMuted;
  final Color live;
  final Color scrim;
  final Color navBackground;
  final Color navVeil;
  /// Always-white tile behind the dark bull brand mark.
  final Color logoTile;
  final Color shimmerBase;
  final Color shimmerHighlight;
  final Color gradientStart;
  final Color gradientEnd;

  static const AppColors light = AppColors(
    background: Color(0xFFF6F8FB),
    groupedBackground: Color(0xFFEEF2F6),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF0F7F3),
    border: Color(0xFFD7E5DC),
    textPrimary: Color(0xFF0B1F14),
    textSecondary: Color(0xFF5B6B62),
    textTertiary: Color(0xFF8A9A91),
    brandPrimary: Color(0xFF12B76A),
    brandPrimaryDark: Color(0xFF0B7A4B),
    brandPrimaryLight: Color(0xFF3DDC91),
    onBrand: Color(0xFFFFFFFF),
    brandMuted: Color(0x1F12B76A),
    gain: Color(0xFF16A34A),
    loss: Color(0xFFDC2626),
    flashGain: Color(0x2616A34A),
    flashLoss: Color(0x26DC2626),
    pending: Color(0xFFF59E0B),
    segmentFno: Color(0xFF4F46E5),
    segmentEquity: Color(0xFF0D9488),
    segmentCrypto: Color(0xFFD97706),
    inverseSurface: Color(0xFF0B1F14),
    onInverseSurface: Color(0xFFFAFAFA),
    onInverseSurfaceMuted: Color(0xFFA1A1AA),
    live: Color(0xFF16A34A),
    scrim: Color(0x66000000),
    navBackground: Color(0xE6FFFFFF),
    navVeil: Color(0x00F6F8FB),
    logoTile: Color(0xFFFFFFFF),
    shimmerBase: Color(0xFFC5D4CB),
    shimmerHighlight: Color(0xFFE8EEEA),
    gradientStart: Color(0xFF0B7A4B),
    gradientEnd: Color(0xFF12B76A),
  );

  static const AppColors dark = AppColors(
    background: Color(0xFF0A1210),
    groupedBackground: Color(0xFF0A1210),
    surface: Color(0xFF14201A),
    surfaceMuted: Color(0xFF1A2B22),
    border: Color(0xFF2A3F34),
    textPrimary: Color(0xFFF4FBF7),
    textSecondary: Color(0xFFA3B5AB),
    textTertiary: Color(0xFF6F8478),
    brandPrimary: Color(0xFF22C55E),
    brandPrimaryDark: Color(0xFF16A34A),
    brandPrimaryLight: Color(0xFF4ADE80),
    onBrand: Color(0xFF052E16),
    brandMuted: Color(0x3322C55E),
    gain: Color(0xFF4ADE80),
    loss: Color(0xFFF87171),
    flashGain: Color(0x264ADE80),
    flashLoss: Color(0x26F87171),
    pending: Color(0xFFFBBF24),
    segmentFno: Color(0xFF818CF8),
    segmentEquity: Color(0xFF2DD4BF),
    segmentCrypto: Color(0xFFFBBF24),
    inverseSurface: Color(0xFFF4FBF7),
    onInverseSurface: Color(0xFF0A1210),
    onInverseSurfaceMuted: Color(0xFF5B6B62),
    live: Color(0xFF4ADE80),
    scrim: Color(0x99000000),
    navBackground: Color(0xE614201A),
    navVeil: Color(0x000A1210),
    logoTile: Color(0xFFFFFFFF),
    shimmerBase: Color(0xFF24362C),
    shimmerHighlight: Color(0xFF3A5245),
    gradientStart: Color(0xFF166534),
    gradientEnd: Color(0xFF22C55E),
  );

  LinearGradient get brandGradient => LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? groupedBackground,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? brandPrimary,
    Color? brandPrimaryDark,
    Color? brandPrimaryLight,
    Color? onBrand,
    Color? brandMuted,
    Color? gain,
    Color? loss,
    Color? flashGain,
    Color? flashLoss,
    Color? pending,
    Color? segmentFno,
    Color? segmentEquity,
    Color? segmentCrypto,
    Color? inverseSurface,
    Color? onInverseSurface,
    Color? onInverseSurfaceMuted,
    Color? live,
    Color? scrim,
    Color? navBackground,
    Color? navVeil,
    Color? logoTile,
    Color? shimmerBase,
    Color? shimmerHighlight,
    Color? gradientStart,
    Color? gradientEnd,
  }) {
    return AppColors(
      background: background ?? this.background,
      groupedBackground: groupedBackground ?? this.groupedBackground,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      brandPrimary: brandPrimary ?? this.brandPrimary,
      brandPrimaryDark: brandPrimaryDark ?? this.brandPrimaryDark,
      brandPrimaryLight: brandPrimaryLight ?? this.brandPrimaryLight,
      onBrand: onBrand ?? this.onBrand,
      brandMuted: brandMuted ?? this.brandMuted,
      gain: gain ?? this.gain,
      loss: loss ?? this.loss,
      flashGain: flashGain ?? this.flashGain,
      flashLoss: flashLoss ?? this.flashLoss,
      pending: pending ?? this.pending,
      segmentFno: segmentFno ?? this.segmentFno,
      segmentEquity: segmentEquity ?? this.segmentEquity,
      segmentCrypto: segmentCrypto ?? this.segmentCrypto,
      inverseSurface: inverseSurface ?? this.inverseSurface,
      onInverseSurface: onInverseSurface ?? this.onInverseSurface,
      onInverseSurfaceMuted:
          onInverseSurfaceMuted ?? this.onInverseSurfaceMuted,
      live: live ?? this.live,
      scrim: scrim ?? this.scrim,
      navBackground: navBackground ?? this.navBackground,
      navVeil: navVeil ?? this.navVeil,
      logoTile: logoTile ?? this.logoTile,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
      gradientStart: gradientStart ?? this.gradientStart,
      gradientEnd: gradientEnd ?? this.gradientEnd,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: l(background, other.background),
      groupedBackground: l(groupedBackground, other.groupedBackground),
      surface: l(surface, other.surface),
      surfaceMuted: l(surfaceMuted, other.surfaceMuted),
      border: l(border, other.border),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textTertiary: l(textTertiary, other.textTertiary),
      brandPrimary: l(brandPrimary, other.brandPrimary),
      brandPrimaryDark: l(brandPrimaryDark, other.brandPrimaryDark),
      brandPrimaryLight: l(brandPrimaryLight, other.brandPrimaryLight),
      onBrand: l(onBrand, other.onBrand),
      brandMuted: l(brandMuted, other.brandMuted),
      gain: l(gain, other.gain),
      loss: l(loss, other.loss),
      flashGain: l(flashGain, other.flashGain),
      flashLoss: l(flashLoss, other.flashLoss),
      pending: l(pending, other.pending),
      segmentFno: l(segmentFno, other.segmentFno),
      segmentEquity: l(segmentEquity, other.segmentEquity),
      segmentCrypto: l(segmentCrypto, other.segmentCrypto),
      inverseSurface: l(inverseSurface, other.inverseSurface),
      onInverseSurface: l(onInverseSurface, other.onInverseSurface),
      onInverseSurfaceMuted: l(
        onInverseSurfaceMuted,
        other.onInverseSurfaceMuted,
      ),
      live: l(live, other.live),
      scrim: l(scrim, other.scrim),
      navBackground: l(navBackground, other.navBackground),
      navVeil: l(navVeil, other.navVeil),
      logoTile: l(logoTile, other.logoTile),
      shimmerBase: l(shimmerBase, other.shimmerBase),
      shimmerHighlight: l(shimmerHighlight, other.shimmerHighlight),
      gradientStart: l(gradientStart, other.gradientStart),
      gradientEnd: l(gradientEnd, other.gradientEnd),
    );
  }
}
