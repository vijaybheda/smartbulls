import 'package:smartbulls/features/learn/data/learn_seed.dart';
import 'package:smartbulls/features/learn/domain/entities/learn_entities.dart';

/// Remote learn content with simulated latency.
class LearnRemoteDatasource {
  const LearnRemoteDatasource();

  // TODO(api-integration): replace seed + delay with HTTP client.
  Future<List<LearnCourseSummary>> fetchCourses() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    return LearnSeed.courses;
  }

  Future<List<CourseLesson>> fetchCourseLessons(String courseId) async {
    await Future<void>.delayed(const Duration(seconds: 2));
    return LearnSeed.lessonsForCourse(courseId);
  }

  Future<List<QuizCategory>> fetchQuizCategories() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    return LearnSeed.quizCategories;
  }

  Future<List<QuizQuestion>> fetchQuizQuestions(String categoryId) async {
    await Future<void>.delayed(const Duration(seconds: 2));
    return LearnSeed.questionsForCategory(categoryId);
  }
}
