import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';

/// SmartBulls logo on a white tile so the dark bull mark stays visible.
class BrandMark extends StatelessWidget {
  const BrandMark({
    this.size = 96,
    this.pulse = false,
    this.semanticLabel = AppStrings.appName,
    this.circular = false,
    super.key,
  });

  final double size;
  final bool pulse;
  final String semanticLabel;

  /// Circular badge (onboarding / auth hero). Square tile otherwise.
  final bool circular;

  static const assetPath = 'assets/branding/app_icon_white.png';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = circular
        ? BorderRadius.circular(size / 2)
        : AppRadius.large;
    final inset = size * 0.1;

    Widget child = Semantics(
      label: semanticLabel,
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.logoTile,
            borderRadius: radius,
            border: Border.all(color: colors.border),
            boxShadow: [
              BoxShadow(
                color: colors.scrim.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: ColoredBox(
              color: colors.logoTile,
              child: Padding(
                padding: EdgeInsets.all(inset),
                child: Image.asset(
                  assetPath,
                  width: size - inset * 2,
                  height: size - inset * 2,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (pulse && !AppMotion.reduced(context)) {
      child = child
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scale(
            duration: const Duration(milliseconds: 1600),
            begin: const Offset(1, 1),
            end: const Offset(1.04, 1.04),
            curve: Curves.easeInOut,
          );
    }

    return child;
  }
}
