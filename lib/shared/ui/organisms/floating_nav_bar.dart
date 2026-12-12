import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/shared/ui/adaptive/platform_style.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';

/// Floating pill dock only — no full-width white/gray slab behind it.
///
/// Place in a [Stack] over full-bleed body content. Lists should pad with
/// [clearance] so the last row can scroll above the pill.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    required this.selectedIndex,
    required this.onTap,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;

  static const _tabs = <(AppIconData, String)>[
    (AppIcons.home, AppStrings.tabHome),
    (AppIcons.markets, AppStrings.tabMarkets),
    (AppIcons.portfolio, AppStrings.tabPortfolio),
    (AppIcons.learn, AppStrings.tabLearn),
  ];

  /// Slim scroll tail — last rows tuck under the frosted pill (no white slab).
  static double clearance(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return AppSpacing.floatingNavMargin + bottomInset + AppSpacing.lg;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final useGlass = PlatformStyle.usesGlass;

    // Sized only to the pill — margins stay see-through to body content.
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.floatingNavMargin,
        0,
        AppSpacing.floatingNavMargin,
        AppSpacing.floatingNavMargin + bottomInset,
      ),
      child: SizedBox(
        height: AppSpacing.floatingNavHeight,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadius.xLarge,
            boxShadow: [
              BoxShadow(
                color: colors.scrim.withValues(alpha: 0.16),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: AppRadius.xLarge,
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: useGlass ? AppSpacing.floatingNavBlur : 16,
                sigmaY: useGlass ? AppSpacing.floatingNavBlur : 16,
              ),
              child: ColoredBox(
                color: colors.navBackground,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.xLarge,
                    border: Border.all(
                      color: colors.border.withValues(alpha: 0.65),
                    ),
                  ),
                  child: Row(
                    children: [
                      for (var i = 0; i < _tabs.length; i++)
                        _NavTab(
                          icon: _tabs[i].$1,
                          label: _tabs[i].$2,
                          selected: selectedIndex == i,
                          onTap: () => onTap(i),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AppIconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final labelColor = selected ? colors.brandPrimary : colors.textTertiary;

    return Expanded(
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.xLarge,
          splashFactory: PlatformStyle.isMaterial
              ? InkSparkle.splashFactory
              : NoSplash.splashFactory,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.08 : 1,
                duration: PlatformStyle.micro,
                curve: PlatformStyle.microCurve,
                child: AppIcon.nav(
                  icon,
                  selected: selected,
                  color: labelColor,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              AnimatedDefaultTextStyle(
                duration: PlatformStyle.micro,
                curve: PlatformStyle.microCurve,
                style: (context.textTheme.labelSmall ?? const TextStyle())
                    .copyWith(
                  color: labelColor,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
