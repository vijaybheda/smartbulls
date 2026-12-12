import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/shared/ui/adaptive/platform_style.dart';

enum SurfaceTone { plain, muted, inverse, brandGradient }

/// Platform-adaptive surface: frosted glass on iOS, Material elevation on Android.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    required this.child,
    this.tone = SurfaceTone.plain,
    this.padding = AppSpacing.card,
    this.onTap,
    this.semanticLabel,
    this.glass = true,
    super.key,
  });

  final Widget child;
  final SurfaceTone tone;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;

  /// When true (default), iOS uses blur glass for plain/muted tones.
  final bool glass;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDark;
    final body = Padding(padding: padding, child: child);

    if (tone == SurfaceTone.brandGradient) {
      return Semantics(
        label: semanticLabel,
        button: onTap != null,
        container: true,
        child: Material(
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.large),
          child: Ink(
            decoration: BoxDecoration(gradient: colors.brandGradient),
            child: onTap == null ? body : InkWell(onTap: onTap, child: body),
          ),
        ),
      );
    }

    final (background, border) = switch (tone) {
      SurfaceTone.plain => (colors.surface, colors.border),
      SurfaceTone.muted => (colors.surfaceMuted, colors.border),
      SurfaceTone.inverse => (
          colors.inverseSurface,
          isDark
              ? colors.brandPrimary.withValues(alpha: 0.35)
              : colors.inverseSurface,
        ),
      SurfaceTone.brandGradient => (colors.surface, colors.border),
    };

    final useGlass =
        glass && PlatformStyle.usesGlass && tone != SurfaceTone.inverse;

    Widget surface;
    if (useGlass) {
      final fill = background.withValues(alpha: isDark ? 0.72 : 0.78);
      surface = ClipRRect(
        borderRadius: AppRadius.large,
        child: AdaptiveBlurView(
          borderRadius: AppRadius.large,
          child: ColoredBox(
            color: fill,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: AppRadius.large,
                border: Border.all(color: border.withValues(alpha: 0.55)),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: onTap == null
                    ? body
                    : InkWell(onTap: onTap, child: body),
              ),
            ),
          ),
        ),
      );
    } else if (PlatformStyle.isMaterial) {
      surface = AdaptiveCard(
        color: background,
        elevation: PlatformStyle.surfaceElevation,
        borderRadius: AppRadius.large,
        borderColor: border,
        borderWidth: 1,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: onTap == null ? body : InkWell(onTap: onTap, child: body),
        ),
      );
    } else {
      surface = Material(
        color: background,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.large,
          side: BorderSide(color: border),
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? body : InkWell(onTap: onTap, child: body),
      );
    }

    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      container: true,
      child: surface,
    );
  }
}
