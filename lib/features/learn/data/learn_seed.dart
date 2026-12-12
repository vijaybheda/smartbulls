import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/features/learn/domain/entities/learn_entities.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';

/// Local seed until API integration ships.
abstract final class LearnSeed {
  static const basicCourseId = 'basic';
  static const advancedCourseId = 'advanced';

  static const courses = <LearnCourseSummary>[
    LearnCourseSummary(
      id: basicCourseId,
      title: AppStrings.basicCourse,
      body: AppStrings.basicCourseBody,
      lessonCount: 25,
      completedLessons: 0,
      locked: false,
      comingSoonLabel: null,
    ),
    LearnCourseSummary(
      id: advancedCourseId,
      title: AppStrings.advancedCourse,
      body: AppStrings.advancedCourseBody,
      lessonCount: 30,
      completedLessons: 0,
      locked: true,
      comingSoonLabel: AppStrings.comingSoon,
    ),
  ];

  static const basicRoadmapLessons = <CourseLesson>[
    CourseLesson(
      id: 'l1',
      title: 'Stock Market Basics',
      status: LessonStepStatus.active,
    ),
    CourseLesson(
      id: 'l2',
      title: 'How Stock Exchanges Work',
      status: LessonStepStatus.locked,
    ),
    CourseLesson(
      id: 'l3',
      title: 'Reading Stock Quotes',
      status: LessonStepStatus.locked,
    ),
    CourseLesson(
      id: 'l4',
      title: 'Order Types Explained',
      status: LessonStepStatus.locked,
    ),
    CourseLesson(
      id: 'l5',
      title: 'Bulls, Bears & Market Cycles',
      status: LessonStepStatus.locked,
    ),
    CourseLesson(
      id: 'l6',
      title: 'Building a Watchlist',
      status: LessonStepStatus.locked,
    ),
    CourseLesson(
      id: 'l7',
      title: 'Paper Trading Workflow',
      status: LessonStepStatus.locked,
    ),
    CourseLesson(
      id: 'l8',
      title: 'Portfolio Basics',
      status: LessonStepStatus.locked,
    ),
    CourseLesson(
      id: 'l9',
      title: 'Taxes & Settlement (Intro)',
      status: LessonStepStatus.locked,
    ),
    CourseLesson(
      id: 'l10',
      title: 'Course Review & Quiz',
      status: LessonStepStatus.locked,
    ),
  ];

  static const quizCategories = <QuizCategory>[
    QuizCategory(
      id: 'basics',
      title: 'Stock Market Basics',
      description: 'Fundamentals of stock market investing',
      icon: AppIcons.book,
    ),
    QuizCategory(
      id: 'technical',
      title: 'Technical Analysis',
      description: 'Chart patterns and indicators',
      icon: AppIcons.markets,
    ),
    QuizCategory(
      id: 'fundamental',
      title: 'Fundamental Analysis',
      description: 'Company valuation and ratios',
      icon: AppIcons.info,
    ),
    QuizCategory(
      id: 'psychology',
      title: 'Trading Psychology',
      description: 'Mindset and risk management',
      icon: AppIcons.help,
    ),
    QuizCategory(
      id: 'risk',
      title: 'Risk Management',
      description:
          'Learn practical methods to protect capital and size positions',
      icon: AppIcons.lock,
    ),
    QuizCategory(
      id: 'derivatives',
      title: 'Derivatives & Futures',
      description: 'Understand futures, options and hedging basics',
      icon: AppIcons.basket,
    ),
  ];

  /// Ten MCQs focused on psychology & risk (reused for related categories).
  static const psychologyRiskQuestions = <QuizQuestion>[
    QuizQuestion(
      id: 'q1',
      prompt: 'What is loss aversion in trading?',
      options: [
        'Preferring small gains over avoiding losses',
        'Feeling losses more strongly than equivalent gains',
        'Ignoring stop-loss orders',
        'Trading only in profit segments',
      ],
      correctIndex: 1,
      explanation: 'Loss aversion makes traders hold losers too long and cut winners too early.',
    ),
    QuizQuestion(
      id: 'q2',
      prompt: 'A proper risk-per-trade rule for beginners is typically:',
      options: ['25% of capital', '10% of capital', '1–2% of capital', '0%'],
      correctIndex: 2,
      explanation:
          'Capping risk at 1–2% per trade helps survive losing streaks.',
    ),
    QuizQuestion(
      id: 'q3',
      prompt: 'Revenge trading usually leads to:',
      options: [
        'Consistent recovery',
        'Over-sizing after a loss to “win it back”',
        'Better discipline',
        'Lower volatility',
      ],
      correctIndex: 1,
      explanation: 'Revenge trading increases size and ignores plan—often worsening drawdowns.',
    ),
    QuizQuestion(
      id: 'q4',
      prompt: 'FOMO (fear of missing out) often causes traders to:',
      options: [
        'Enter late after a big move',
        'Wait for pullbacks patiently',
        'Skip trading plans',
        'Both A and C',
      ],
      correctIndex: 3,
      explanation:
          'Chasing extended moves without a plan is a common FOMO trap.',
    ),
    QuizQuestion(
      id: 'q5',
      prompt: 'Position sizing should be based on:',
      options: [
        'How sure you “feel”',
        'Stop distance and account risk %',
        'Yesterday’s P&L only',
        'Margin available only',
      ],
      correctIndex: 1,
      explanation: 'Size = (account risk %) ÷ (stop distance)—not gut feeling.',
    ),
    QuizQuestion(
      id: 'q6',
      prompt: 'A trading journal primarily helps with:',
      options: [
        'Tax filing only',
        'Pattern recognition and discipline',
        'Beating the index daily',
        'Avoiding all losses',
      ],
      correctIndex: 1,
      explanation: 'Journals surface recurring mistakes and reinforce process.',
    ),
    QuizQuestion(
      id: 'q7',
      prompt: 'Maximum drawdown refers to:',
      options: [
        'Largest peak-to-trough decline in equity',
        'Daily loss limit only',
        'Brokerage charges',
        'Number of trades per day',
      ],
      correctIndex: 0,
      explanation: 'Drawdown measures how far equity fell from a prior high.',
    ),
    QuizQuestion(
      id: 'q8',
      prompt: 'Overconfidence after a winning streak can cause:',
      options: [
        'Smaller positions',
        'Ignoring risk rules and over-trading',
        'Better stop placement',
        'Lower leverage use',
      ],
      correctIndex: 1,
      explanation:
          'Winning streaks can inflate ego—stick to your risk framework.',
    ),
    QuizQuestion(
      id: 'q9',
      prompt: 'A stop-loss is best described as:',
      options: [
        'A guarantee against loss',
        'A predefined exit when price hits your invalidation',
        'A broker penalty',
        'A profit target',
      ],
      correctIndex: 1,
      explanation:
          'Stops define where your thesis is wrong—not a magic loss cap.',
    ),
    QuizQuestion(
      id: 'q10',
      prompt: 'Emotional discipline improves when you:',
      options: [
        'Trade without rules to stay flexible',
        'Follow a written plan with defined risk',
        'Check P&L every tick',
        'Double size after two losses',
      ],
      correctIndex: 1,
      explanation:
          'A written plan reduces impulsive decisions during volatility.',
    ),
  ];

  static List<QuizQuestion> questionsForCategory(String categoryId) {
    if (categoryId == 'psychology' || categoryId == 'risk') {
      return psychologyRiskQuestions;
    }
    return psychologyRiskQuestions;
  }

  static List<CourseLesson> lessonsForCourse(String courseId) {
    if (courseId == basicCourseId) return basicRoadmapLessons;
    return basicRoadmapLessons;
  }
}
