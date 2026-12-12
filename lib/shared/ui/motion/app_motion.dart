import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/shared/ui/adaptive/platform_style.dart';

/// Shared entrance / micro-interaction recipes — curves & durations follow
/// [PlatformStyle] (iOS spring / Android Material).
abstract final class AppMotion {
  static bool reduced(BuildContext context) => context.reduceMotion;

  static Curve get _enter => PlatformStyle.entranceCurve;
  static Curve get _pop => PlatformStyle.emphasizeCurve;
  static Duration get _enterDuration => PlatformStyle.entrance;
  static Duration get _microDuration => PlatformStyle.micro;

  /// Hero brand / title entrance.
  static List<Effect<dynamic>> fadeSlideDown({int delayMs = 0}) => [
        FadeEffect(
          delay: Duration(milliseconds: delayMs),
          duration: _enterDuration,
          curve: _enter,
        ),
        SlideEffect(
          delay: Duration(milliseconds: delayMs),
          duration: _enterDuration,
          begin: Offset(0, PlatformStyle.usesGlass ? -0.06 : -0.08),
          end: Offset.zero,
          curve: _enter,
        ),
      ];

  /// Card / form field staggered entrance.
  static List<Effect<dynamic>> fadeSlideUp({
    int delayMs = 0,
    double beginY = 0.12,
  }) =>
      [
        FadeEffect(
          delay: Duration(milliseconds: delayMs),
          duration: PlatformStyle.usesGlass ? AppDurations.slow : _enterDuration,
          curve: _enter,
        ),
        SlideEffect(
          delay: Duration(milliseconds: delayMs),
          duration: PlatformStyle.usesGlass ? AppDurations.slow : _enterDuration,
          begin: Offset(0, beginY),
          end: Offset.zero,
          curve: _enter,
        ),
      ];

  /// Soft scale-in for CTAs and empty states.
  static List<Effect<dynamic>> popIn({int delayMs = 0}) => [
        FadeEffect(
          delay: Duration(milliseconds: delayMs),
          duration: _microDuration,
        ),
        ScaleEffect(
          delay: Duration(milliseconds: delayMs),
          duration: _microDuration,
          begin: Offset(
            PlatformStyle.usesGlass ? 0.94 : 0.92,
            PlatformStyle.usesGlass ? 0.94 : 0.92,
          ),
          end: const Offset(1, 1),
          curve: _pop,
        ),
      ];

  /// Subtle continuous brand pulse (logo / live indicators).
  static List<Effect<dynamic>> brandPulse() => [
        ScaleEffect(
          duration: const Duration(milliseconds: 1600),
          begin: const Offset(1, 1),
          end: const Offset(1.04, 1.04),
          curve: Curves.easeInOut,
        ),
      ];

  /// List-row stagger index → delay ms.
  static int stagger(int index, {int stepMs = 45, int capMs = 360}) {
    final step = PlatformStyle.usesGlass ? stepMs : (stepMs * 0.85).round();
    final raw = index * step;
    return raw > capMs ? capMs : raw;
  }
}

extension AppMotionWidgetX on Widget {
  Widget animatedEntrance(
    BuildContext context, {
    int delayMs = 0,
    bool slideUp = true,
  }) {
    if (AppMotion.reduced(context)) return this;
    return animate(
      effects: slideUp
          ? AppMotion.fadeSlideUp(delayMs: delayMs)
          : AppMotion.fadeSlideDown(delayMs: delayMs),
    );
  }

  Widget animatedPop(BuildContext context, {int delayMs = 0}) {
    if (AppMotion.reduced(context)) return this;
    return animate(effects: AppMotion.popIn(delayMs: delayMs));
  }
}
