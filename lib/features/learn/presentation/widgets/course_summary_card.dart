import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/features/learn/domain/entities/learn_entities.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/molecules/primary_button.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';

class CourseSummaryCard extends StatelessWidget {
  const CourseSummaryCard({
    required this.course,
    required this.onStart,
    this.index = 0,
    super.key,
  });

  final LearnCourseSummary course;
  final VoidCallback? onStart;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textTheme;

    if (course.locked) {
      return SurfaceCard(
        tone: SurfaceTone.muted,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    course.title,
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                AppIcon.list(AppIcons.lock, color: colors.textTertiary),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              course.body,
              style: text.bodyMedium?.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Container(
                  padding: AppSpacing.chipPadding,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: AppRadius.pillRadius,
                    border: Border.all(color: colors.border),
                  ),
                  child: Text(
                    AppStrings.locked,
                    style: text.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textTertiary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  course.comingSoonLabel ?? AppStrings.comingSoon,
                  style: text.labelLarge?.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: AppStrings.notifyMe,
              onPressed: () {},
              tone: ButtonTone.neutral,
            ),
          ],
        ),
      );
    }

    final progressLabel = '${course.completedLessons}/${course.lessonCount}';

    return SurfaceCard(
      tone: SurfaceTone.brandGradient,
      onTap: onStart,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            course.title,
            style: text.titleLarge?.copyWith(
              color: colors.onBrand,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            course.body,
            style: text.bodyMedium?.copyWith(
              color: colors.onBrand.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Text(
                '${AppStrings.lessons}: ${course.lessonCount}',
                style: text.labelLarge?.copyWith(
                  color: colors.onBrand,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '${AppStrings.progressFormat}: $progressLabel',
                style: text.labelMedium?.copyWith(
                  color: colors.onBrand.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: AppStrings.startCourse,
            onPressed: onStart,
            tone: ButtonTone.neutral,
          ),
        ],
      ),
    );
  }
}
