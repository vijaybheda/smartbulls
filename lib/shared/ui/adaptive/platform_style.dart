import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';

/// Platform chrome + motion tokens for SmartBulls.
///
/// iOS → frosted glass / Cupertino springs.
/// Android → Material elevation / emphasized decelerate.
abstract final class PlatformStyle {
  static bool get isCupertino =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  static bool get isMaterial => !isCupertino;

  /// Prefer liquid-glass / BackdropFilter chrome on Apple platforms.
  static bool get usesGlass => isCupertino || PlatformInfo.isIOS;

  /// Native iOS 26 liquid glass path when available.
  static bool get usesNativeGlass => PlatformInfo.isIOS26OrHigher();

  static Curve get entranceCurve =>
      usesGlass ? const IOSSpringCurve() : Curves.easeOutCubic;

  static Curve get emphasizeCurve =>
      usesGlass ? Curves.easeOutBack : Curves.easeOutCubic;

  static Curve get microCurve =>
      usesGlass ? Curves.easeOutCubic : Curves.fastOutSlowIn;

  static Duration get entrance =>
      usesGlass ? AppDurations.pageEntrance : AppDurations.slow;

  static Duration get micro =>
      usesGlass ? AppDurations.medium : AppDurations.fast;

  static double get surfaceElevation => usesGlass ? 0 : 1.5;

  static double get navBlurSigma => usesGlass ? AppSpacing.floatingNavBlur : 0;

  /// SF Symbol names for AdaptiveAppBar / native tab destinations.
  static const sfHome = 'house.fill';
  static const sfMarkets = 'chart.line.uptrend.xyaxis';
  static const sfPortfolio = 'briefcase.fill';
  static const sfLearn = 'book.fill';
  static const sfBell = 'bell.fill';
  static const sfUser = 'person.fill';
  static const sfBack = 'chevron.left';
}
