import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/features/learn/domain/entities/learn_entities.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';

class QuizCategoryCard extends StatelessWidget {
  const QuizCategoryCard({
    required this.category,
    required this.index,
    required this.onTap,
    super.key,
  });

  final QuizCategory category;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textTheme;

    return SurfaceCard(
      onTap: onTap,
      semanticLabel: category.title,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.brandMuted,
              borderRadius: AppRadius.medium,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: AppIcon.hero(category.icon, color: colors.brandPrimary),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.title,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  category.description,
                  style: text.bodySmall?.copyWith(color: colors.textSecondary),
                ),
              ],
            ),
          ),
          AppIcon.list(AppIcons.chevron, color: colors.textTertiary),
        ],
      ),
    ).animatedEntrance(
      context,
      delayMs: AppMotion.stagger(index),
    );
  }
}
