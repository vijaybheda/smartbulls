import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/features/learn/data/datasources/learn_remote_datasource.dart';
import 'package:smartbulls/features/learn/domain/entities/learn_entities.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';
import 'package:smartbulls/shared/ui/molecules/primary_button.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';
import 'package:smartbulls/shared/ui/organisms/sb_scaffold.dart';
import 'package:smartbulls/shared/ui/organisms/state_view.dart';

class CourseRoadmapScreen extends StatefulWidget {
  const CourseRoadmapScreen({required this.courseId, super.key});

  final String courseId;

  @override
  State<CourseRoadmapScreen> createState() => _CourseRoadmapScreenState();
}

class _CourseRoadmapScreenState extends State<CourseRoadmapScreen> {
  static const _datasource = LearnRemoteDatasource();

  List<CourseLesson>? _lessons;
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final lessons = await _datasource.fetchCourseLessons(widget.courseId);
      if (!mounted) return;
      setState(() {
        _lessons = lessons;
        _loading = false;
      });
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SbScaffold(
      showBack: true,
      title: AppStrings.basicCourse,
      body: _loading
          ? const StateView.loading()
          : _error != null
          ? StateView.error(title: AppStrings.errorGeneric, onAction: _load)
          : _RoadmapBody(lessons: _lessons ?? const []),
    );
  }
}

class _RoadmapBody extends StatelessWidget {
  const _RoadmapBody({required this.lessons});

  final List<CourseLesson> lessons;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ColoredBox(
      color: colors.groupedBackground,
      child: ListView.builder(
        padding: AppSpacing.screenPadding,
        itemCount: lessons.length,
        itemBuilder: (context, index) {
          final lesson = lessons[index];
          final isLast = index == lessons.length - 1;
          return _LessonStep(
            lesson: lesson,
            index: index,
            showConnector: !isLast,
          ).animatedEntrance(
            context,
            delayMs: AppMotion.stagger(index),
          );
        },
      ),
    );
  }
}

class _LessonStep extends StatelessWidget {
  const _LessonStep({
    required this.lesson,
    required this.index,
    required this.showConnector,
  });

  final CourseLesson lesson;
  final int index;
  final bool showConnector;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textTheme;
    final active = lesson.status == LessonStepStatus.active;
    final locked = lesson.status == LessonStepStatus.locked;

    final dotColor = switch (lesson.status) {
      LessonStepStatus.active => colors.brandPrimary,
      LessonStepStatus.completed => colors.gain,
      LessonStepStatus.locked => colors.border,
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                    border: locked
                        ? Border.all(color: colors.textTertiary, width: 2)
                        : null,
                  ),
                ),
                if (showConnector)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      color: colors.border,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            lesson.title,
                            style: text.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (active)
                          _StatusChip(
                            label: AppStrings.activeLesson,
                            color: colors.brandPrimary,
                          )
                        else if (locked)
                          AppIcon.list(
                            AppIcons.lock,
                            color: colors.textTertiary,
                          ),
                      ],
                    ),
                    if (locked) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        AppStrings.completePreviousLesson,
                        style: text.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                    if (active) ...[
                      const SizedBox(height: AppSpacing.md),
                      PrimaryButton(
                        label: AppStrings.startLesson,
                        onPressed: () {},
                        tone: ButtonTone.brand,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = context.textTheme;
    return Container(
      padding: AppSpacing.chipPadding,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: AppRadius.pillRadius,
      ),
      child: Text(
        label,
        style: text.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
