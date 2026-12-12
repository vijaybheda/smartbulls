import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartbulls/app/router/routes.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/features/learn/data/datasources/learn_remote_datasource.dart';
import 'package:smartbulls/features/learn/domain/entities/learn_entities.dart';
import 'package:smartbulls/features/learn/presentation/widgets/course_summary_card.dart';
import 'package:smartbulls/features/learn/presentation/widgets/quiz_category_card.dart';
import 'package:smartbulls/features/practests/presentation/screens/practests_hub_screen.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';
import 'package:smartbulls/shared/ui/molecules/underline_tabs.dart';
import 'package:smartbulls/shared/ui/organisms/state_view.dart';

class LearnHubScreen extends StatefulWidget {
  const LearnHubScreen({super.key});

  @override
  State<LearnHubScreen> createState() => _LearnHubScreenState();
}

class _LearnHubScreenState extends State<LearnHubScreen> {
  static const _datasource = LearnRemoteDatasource();

  int _tabIndex = 0;
  List<LearnCourseSummary>? _courses;
  List<QuizCategory>? _categories;
  Object? _error;
  bool _loading = true;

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
      final results = await Future.wait([
        _datasource.fetchCourses(),
        _datasource.fetchQuizCategories(),
      ]);
      if (!mounted) return;
      setState(() {
        _courses = results[0] as List<LearnCourseSummary>;
        _categories = results[1] as List<QuizCategory>;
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

  void _openCourse(String courseId) {
    context.pushNamed(
      RouteNames.course,
      queryParameters: {'id': courseId},
    );
  }

  void _openQuiz(String categoryId) {
    context.pushNamed(
      RouteNames.quiz,
      queryParameters: {'id': categoryId},
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            0,
          ),
          child: Text(
            AppStrings.learnHubTitle,
            style: context.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ).animatedEntrance(context, slideUp: false),
        ),
        UnderlineTabs(
          labels: const [
            AppStrings.courses,
            AppStrings.quizzes,
            AppStrings.pracTests,
          ],
          selectedIndex: _tabIndex,
          onSelected: (i) => setState(() => _tabIndex = i),
        ),
        const Divider(height: 1),
        Expanded(
          child: ColoredBox(
            color: colors.groupedBackground,
            child: _buildBody(),
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    if (_tabIndex == 2) {
      return const PractestsHubScreen(embedded: true);
    }

    if (_loading) {
      return const StateView.loading();
    }
    if (_error != null) {
      return StateView.error(
        title: AppStrings.errorGeneric,
        onAction: _load,
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: switch (_tabIndex) {
        0 => _CoursesTab(
          courses: _courses ?? const [],
          onStart: _openCourse,
        ),
        _ => _QuizzesTab(
          categories: _categories ?? const [],
          onTap: _openQuiz,
        ),
      },
    );
  }
}

class _CoursesTab extends StatelessWidget {
  const _CoursesTab({
    required this.courses,
    required this.onStart,
  });

  final List<LearnCourseSummary> courses;
  final void Function(String courseId) onStart;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.screenPadding,
      itemCount: courses.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.lg),
      itemBuilder: (context, index) {
        final course = courses[index];
        return CourseSummaryCard(
          course: course,
          index: index,
          onStart: course.locked ? null : () => onStart(course.id),
        ).animatedEntrance(
          context,
          delayMs: AppMotion.stagger(index),
        );
      },
    );
  }
}

class _QuizzesTab extends StatelessWidget {
  const _QuizzesTab({
    required this.categories,
    required this.onTap,
  });

  final List<QuizCategory> categories;
  final void Function(String categoryId) onTap;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.screenPadding,
      itemCount: categories.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final cat = categories[index];
        return QuizCategoryCard(
          category: cat,
          index: index,
          onTap: () => onTap(cat.id),
        );
      },
    );
  }
}
