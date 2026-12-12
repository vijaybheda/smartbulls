import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartbulls/app/app_dependencies.dart';
import 'package:smartbulls/app/router/routes.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/atoms/brand_mark.dart';
import 'package:smartbulls/shared/ui/molecules/primary_button.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';

class WelcomeCarouselScreen extends StatefulWidget {
  const WelcomeCarouselScreen({required this.deps, super.key});

  final AppDependencies deps;

  @override
  State<WelcomeCarouselScreen> createState() => _WelcomeCarouselScreenState();
}

class _WelcomeCarouselScreenState extends State<WelcomeCarouselScreen> {
  final _pageController = PageController();
  int _index = 0;

  static const _slides = [
    (
      AppStrings.slideLearnTitle,
      AppStrings.slideLearnBody,
      AppIcons.book,
    ),
    (
      AppStrings.slidePracticeTitle,
      AppStrings.slidePracticeBody,
      AppIcons.markets,
    ),
    (
      AppStrings.slideCompeteTitle,
      AppStrings.slideCompeteBody,
      AppIcons.trophy,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _continueFlow() async {
    await context.read<AuthCubit>().markWelcomeSeen();
    widget.deps.welcomeSeen = true;
    if (!mounted) return;
    context.go(Routes.mobileEntry);
  }

  Future<void> _guest() async {
    await context.read<AuthCubit>().exploreGuest();
    widget.deps.welcomeSeen = true;
    if (!mounted) return;
    context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduce = AppMotion.reduced(context);
    final shortest = MediaQuery.sizeOf(context).shortestSide;
    final brandSize = (shortest * 0.18).clamp(56.0, 72.0);
    final iconWell = (shortest * 0.28).clamp(96.0, 128.0);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colors.background,
              colors.surfaceMuted,
              colors.background,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: AppSpacing.page,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: BrandMark(
                    size: brandSize,
                    pulse: true,
                    circular: true,
                  ),
                ).animatedPop(context),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppStrings.appName,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.brandPrimaryDark,
                  ),
                  textAlign: TextAlign.center,
                ).animatedEntrance(context, slideUp: false, delayMs: 80),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppStrings.tagline,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ).animatedEntrance(context, delayMs: 140),
                const SizedBox(height: AppSpacing.lg),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _slides.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (context, i) {
                      final (title, body, icon) = _slides[i];
                      Widget slide = LayoutBuilder(
                        builder: (context, constraints) {
                          final well = iconWell
                              .clamp(80.0, constraints.maxHeight * 0.42)
                              .toDouble();
                          return SingleChildScrollView(
                            physics: const NeverScrollableScrollPhysics(),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    height: well,
                                    width: well,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: colors.brandGradient,
                                        boxShadow: [
                                          BoxShadow(
                                            color: colors.brandPrimary
                                                .withValues(alpha: 0.28),
                                            blurRadius: 20,
                                            offset: const Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: Center(
                                        child: AppIcon.onboarding(
                                          icon,
                                          color: colors.onBrand,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xl),
                                  Text(
                                    title,
                                    style: context.textTheme.titleLarge
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                    ),
                                    child: Text(
                                      body,
                                      style: context.textTheme.bodyLarge
                                          ?.copyWith(
                                        color: colors.textSecondary,
                                        height: 1.45,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );

                      if (!reduce) {
                        slide = slide
                            .animate(key: ValueKey('slide_$i'))
                            .fadeIn(duration: AppDurations.slow)
                            .slideX(
                              begin: 0.06,
                              end: 0,
                              curve: Curves.easeOutCubic,
                              duration: AppDurations.slow,
                            )
                            .scale(
                              begin: const Offset(0.96, 0.96),
                              end: const Offset(1, 1),
                              curve: Curves.easeOutBack,
                              duration: AppDurations.medium,
                            );
                      }
                      return slide;
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _slides.length,
                    (i) => AnimatedContainer(
                      duration: AppDurations.medium,
                      curve: Curves.easeOutCubic,
                      margin: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                      width: _index == i ? 28 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _index == i
                            ? colors.brandPrimary
                            : colors.border,
                        borderRadius: AppRadius.pillRadius,
                      ),
                    ),
                  ),
                ).animatedEntrance(context, delayMs: 200),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: AppStrings.welcomeContinue,
                  tone: ButtonTone.brand,
                  onPressed: _continueFlow,
                ).animatedPop(context, delayMs: 240),
                const SizedBox(height: AppSpacing.md),
                TextButton(
                  onPressed: _guest,
                  child: const Text(AppStrings.exploreGuest),
                ).animatedEntrance(context, delayMs: 300),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
