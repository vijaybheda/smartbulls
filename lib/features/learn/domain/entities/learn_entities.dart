import 'package:smartbulls/shared/ui/atoms/app_icon.dart';

enum LessonStepStatus { active, locked, completed }

class LearnCourseSummary {
  const LearnCourseSummary({
    required this.id,
    required this.title,
    required this.body,
    required this.lessonCount,
    required this.completedLessons,
    required this.locked,
    required this.comingSoonLabel,
  });

  final String id;
  final String title;
  final String body;
  final int lessonCount;
  final int completedLessons;
  final bool locked;
  final String? comingSoonLabel;
}

class CourseLesson {
  const CourseLesson({
    required this.id,
    required this.title,
    required this.status,
  });

  final String id;
  final String title;
  final LessonStepStatus status;
}

class QuizCategory {
  const QuizCategory({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String id;
  final String title;
  final String description;
  final AppIconData icon;
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}
