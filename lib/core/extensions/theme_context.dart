import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_colors.dart';

/// Ambient theme access — prefer these over static [AppTheme] / hardcoded styles.
///
/// Widgets should read visual config from the tree so light/dark and
/// `ThemeCubit` changes propagate automatically.
extension ThemeContextX on BuildContext {
  /// Full [ThemeData] from the nearest [Theme].
  ThemeData get theme => Theme.of(this);

  /// Shorthand for [ThemeData.textTheme].
  TextTheme get textTheme => theme.textTheme;

  /// Shorthand for [ThemeData.colorScheme].
  ColorScheme get colorScheme => theme.colorScheme;

  /// SmartBulls token extension (brand, gain/loss, segments, …).
  AppColors get colors => theme.extension<AppColors>()!;

  /// Whether the ambient theme is dark.
  bool get isDark => theme.brightness == Brightness.dark;

  /// MediaQuery with zero boilerplate.
  MediaQueryData get mediaQuery => MediaQuery.of(this);

  /// Respects OS “reduce motion” / disable animations.
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);
}
