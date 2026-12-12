import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';
import 'package:smartbulls/shared/ui/organisms/sb_scaffold.dart';

class _AppNotification {
  const _AppNotification({
    required this.title,
    required this.body,
    required this.timeLabel,
  });

  final String title;
  final String body;
  final String timeLabel;
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const _samples = <_AppNotification>[
    _AppNotification(
      title: 'Order executed',
      body: 'Your market buy for RELIANCE was filled successfully.',
      timeLabel: '2h ago',
    ),
    _AppNotification(
      title: 'Referral bonus',
      body: 'You earned 100 SB coins from a friend joining SmartBulls.',
      timeLabel: 'Yesterday',
    ),
  ];

  static const _showSamples = true;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final items = _showSamples ? _samples : const <_AppNotification>[];

    return SbScaffold(
      title: AppStrings.notifications,
      showBack: true,
      body: items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIcon.empty(
                    AppIcons.bell,
                    color: colors.textTertiary,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    AppStrings.noNewNotification,
                    style: context.textTheme.titleMedium,
                  ),
                ],
              ).animatedPop(context),
            )
          : ListView.separated(
              padding: AppSpacing.screenPadding,
              itemCount: items.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final item = items[index];
                return SurfaceCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppIcon.list(AppIcons.bell, color: colors.brandPrimary),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: context.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              item.body,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        item.timeLabel,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: colors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ).animatedEntrance(
                  context,
                  delayMs: AppMotion.stagger(index),
                );
              },
            ),
    );
  }
}
