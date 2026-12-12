import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/features/learn/data/datasources/learn_remote_datasource.dart';
import 'package:smartbulls/features/learn/data/learn_seed.dart';
import 'package:smartbulls/features/learn/domain/entities/learn_entities.dart';
import 'package:smartbulls/shared/ui/molecules/primary_button.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';
import 'package:smartbulls/shared/ui/organisms/sb_scaffold.dart';
import 'package:smartbulls/shared/ui/organisms/state_view.dart';

class ActiveQuizScreen extends StatefulWidget {
  const ActiveQuizScreen({required this.categoryId, super.key});

  final String categoryId;

  @override
  State<ActiveQuizScreen> createState() => _ActiveQuizScreenState();
}

class _ActiveQuizScreenState extends State<ActiveQuizScreen> {
  static const _datasource = LearnRemoteDatasource();

  List<QuizQuestion> _questions = [];
  bool _loading = true;
  Object? _error;

  int _index = 0;
  int? _selected;
  bool _submitted = false;
  int _secondsLeft = AppStrings.quizTimerSeconds;

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final questions = await _datasource.fetchQuizQuestions(widget.categoryId);
      if (!mounted) return;
      setState(() {
        _questions = questions;
        _loading = false;
      });
      _startTimer();
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = AppStrings.quizTimerSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft <= 0) {
        t.cancel();
        return;
      }
      setState(() => _secondsLeft--);
    });
  }

  QuizQuestion? get _current => _questions.isEmpty ? null : _questions[_index];

  void _submit() {
    if (_selected == null || _submitted) return;
    setState(() => _submitted = true);
    _timer?.cancel();
  }

  void _next() {
    if (_index >= _questions.length - 1) {
      context.pop();
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _submitted = false;
    });
    _startTimer();
  }

  String get _categoryTitle {
    final match = LearnSeed.quizCategories
        .where((c) => c.id == widget.categoryId)
        .firstOrNull;
    return match?.title ?? AppStrings.quizzes;
  }

  @override
  Widget build(BuildContext context) {
    return SbScaffold(
      showBack: true,
      title: _categoryTitle,
      body: _loading
          ? const StateView.loading()
          : _error != null
          ? StateView.error(title: AppStrings.errorGeneric, onAction: _load)
          : _QuizBody(
              questionIndex: _index,
              total: _questions.length,
              secondsLeft: _secondsLeft,
              question: _current!,
              selected: _selected,
              submitted: _submitted,
              onSelect: (i) {
                if (_submitted) return;
                setState(() => _selected = i);
              },
              onSubmit: _submit,
              onNext: _next,
            ),
    );
  }
}

class _QuizBody extends StatelessWidget {
  const _QuizBody({
    required this.questionIndex,
    required this.total,
    required this.secondsLeft,
    required this.question,
    required this.selected,
    required this.submitted,
    required this.onSelect,
    required this.onSubmit,
    required this.onNext,
  });

  final int questionIndex;
  final int total;
  final int secondsLeft;
  final QuizQuestion question;
  final int? selected;
  final bool submitted;
  final ValueChanged<int> onSelect;
  final VoidCallback onSubmit;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textTheme;

    return ColoredBox(
      color: colors.groupedBackground,
      child: SingleChildScrollView(
        padding: AppSpacing.screenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  '${questionIndex + 1}/$total',
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                _TimerRing(seconds: secondsLeft),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.questionLabel,
                    style: text.labelLarge?.copyWith(
                      color: colors.brandPrimary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    question.prompt,
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            for (var i = 0; i < question.options.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _OptionPill(
                  label: question.options[i],
                  selected: selected == i,
                  submitted: submitted,
                  correct: question.correctIndex == i,
                  wrongSelected:
                      submitted && selected == i && i != question.correctIndex,
                  onTap: () => onSelect(i),
                ),
              ),
            if (submitted) ...[
              const SizedBox(height: AppSpacing.md),
              SurfaceCard(
                tone: SurfaceTone.muted,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.explanation,
                      style: text.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      question.explanation,
                      style: text.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: questionIndex + 1 >= total
                    ? AppStrings.quizResult
                    : AppStrings.nextQuestion,
                onPressed: onNext,
                tone: ButtonTone.brand,
              ),
            ] else
              PrimaryButton(
                label: AppStrings.submitAnswer,
                onPressed: selected == null ? null : onSubmit,
                tone: ButtonTone.brand,
              ),
          ],
        ),
      ),
    );
  }
}

class _TimerRing extends StatelessWidget {
  const _TimerRing({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textTheme;
    final progress = seconds / AppStrings.quizTimerSeconds;

    return SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress.clamp(0, 1),
            strokeWidth: 3,
            backgroundColor: colors.surfaceMuted,
            color: seconds <= 10 ? colors.loss : colors.brandPrimary,
          ),
          Text(
            '$seconds',
            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _OptionPill extends StatelessWidget {
  const _OptionPill({
    required this.label,
    required this.selected,
    required this.submitted,
    required this.correct,
    required this.wrongSelected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool submitted;
  final bool correct;
  final bool wrongSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textTheme;

    Color border = colors.border;
    Color background = colors.surface;
    Color foreground = colors.textPrimary;

    if (submitted && correct) {
      border = colors.gain;
      background = colors.flashGain;
    } else if (wrongSelected) {
      border = colors.loss;
      background = colors.flashLoss;
    } else if (selected) {
      border = colors.brandPrimary;
      background = colors.brandMuted;
    }

    return Material(
      color: background,
      shape: StadiumBorder(side: BorderSide(color: border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: submitted ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Text(
            label,
            style: text.bodyMedium?.copyWith(
              color: foreground,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
