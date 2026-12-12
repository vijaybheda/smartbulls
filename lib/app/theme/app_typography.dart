import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_colors.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';

/// Two families, each with one job (same as assesment_021):
///
/// * [sans] (`AppSans` / Manrope) for UI copy — titles, body, labels, buttons.
/// * [mono] (`TickerMono` / DejaVu Sans Mono) for live numbers only — LTP,
///   P&L, quantities, ROI. Tabular digits keep ticking prices from jittering.
abstract final class AppTypography {
  static const String sans = 'AppSans';
  static const String mono = 'TickerMono';

  static TextTheme textTheme(AppColors colors) {
    TextStyle style(
      double size,
      FontWeight weight,
      Color color,
      double height,
    ) =>
        TextStyle(
          fontFamily: sans,
          fontSize: size,
          fontWeight: weight,
          color: color,
          height: height,
          letterSpacing: 0,
        );

    return TextTheme(
      displayLarge: style(40, FontWeight.w700, colors.textPrimary, 1.1),
      displayMedium: style(36, FontWeight.w700, colors.textPrimary, 1.12),
      displaySmall: style(32, FontWeight.w700, colors.textPrimary, 1.15),
      headlineLarge: style(28, FontWeight.w700, colors.textPrimary, 1.2),
      headlineMedium: style(26, FontWeight.w700, colors.textPrimary, 1.2),
      headlineSmall: style(22, FontWeight.w700, colors.textPrimary, 1.25),
      titleLarge: style(18, FontWeight.w600, colors.textPrimary, 1.3),
      titleMedium: style(16, FontWeight.w600, colors.textPrimary, 1.35),
      titleSmall: style(14, FontWeight.w600, colors.textPrimary, 1.35),
      bodyLarge: style(16, FontWeight.w400, colors.textPrimary, 1.45),
      bodyMedium: style(14, FontWeight.w400, colors.textSecondary, 1.45),
      bodySmall: style(12, FontWeight.w400, colors.textTertiary, 1.4),
      labelLarge: style(14, FontWeight.w600, colors.textPrimary, 1.2),
      labelMedium: style(12, FontWeight.w500, colors.textSecondary, 1.2),
      labelSmall: style(11, FontWeight.w500, colors.textTertiary, 1.2),
    );
  }

  /// Uppercase eyebrow / section label (`MARKETS`, `VIRTUAL BALANCE`).
  static TextStyle eyebrow({
    required Color color,
    double size = 12,
    FontWeight weight = FontWeight.w500,
  }) =>
      TextStyle(
        fontFamily: sans,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: 1.1,
        color: color,
        height: 1.2,
      );

  /// Convenience for [eyebrow] using theme colors.
  static TextStyle eyebrowOf(BuildContext context, {Color? color}) =>
      eyebrow(color: color ?? context.colors.textSecondary);

  /// Live numeric text: prices, quantities, P&L, ROI.
  static TextStyle ticker({
    required double size,
    required Color color,
    FontWeight weight = FontWeight.w400,
  }) =>
      TextStyle(
        fontFamily: mono,
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: 1.2,
        letterSpacing: -0.2,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Convenience for [ticker] with theme defaults.
  static TextStyle tickerOf(
    BuildContext context, {
    double size = 14,
    FontWeight weight = FontWeight.w600,
    Color? color,
  }) =>
      ticker(
        size: size,
        weight: weight,
        color: color ?? context.colors.textPrimary,
      );

  /// Large hero balance / ROI figures (mono + bold).
  static TextStyle heroFigure({
    required Color color,
    double size = 28,
  }) =>
      ticker(size: size, color: color, weight: FontWeight.w700);

  /// Compact button / chip label on brand surfaces.
  static TextStyle buttonLabel({
    required Color color,
    double size = 14,
  }) =>
      TextStyle(
        fontFamily: sans,
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color,
        height: 1.2,
        letterSpacing: 0.4,
      );
}
