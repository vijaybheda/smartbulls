import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartbulls/app/app_dependencies.dart';
import 'package:smartbulls/app/router/routes.dart';
import 'package:smartbulls/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:smartbulls/features/markets/presentation/widgets/instant_order_sheet.dart';
import 'package:smartbulls/shared/market/bloc/market_bloc.dart';
import 'package:smartbulls/shared/market/models/segment.dart';
import 'package:smartbulls/shared/settings/theme_cubit.dart';

/// Enable with `--dart-define=SCREENSHOT_TOUR=true`.
/// Prints `###SHOT### <name>` then pauses so the host can run
/// `flutter screenshot`.
const bool kScreenshotTour =
    bool.fromEnvironment('SCREENSHOT_TOUR', defaultValue: false);

void markShot(String name) {
  // ignore: avoid_print
  print('###SHOT### $name');
  developer.log('###SHOT### $name', name: 'screenshot_tour');
}

Future<void> _pause() => Future<void>.delayed(const Duration(milliseconds: 2200));

/// Walks major routes for light then dark. Call once after first frame.
Future<void> runScreenshotTour({
  required BuildContext context,
  required AppDependencies deps,
  required GoRouter router,
}) async {
  if (!kScreenshotTour) return;

  final theme = context.read<ThemeCubit>();
  final auth = context.read<AuthCubit>();
  final market = context.read<MarketBloc>();

  /// Navigator lives under the router — MaterialApp.builder context does not.
  BuildContext? navContext() =>
      router.routerDelegate.navigatorKey.currentContext;

  Future<void> shot(String name) async {
    await WidgetsBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 400));
    markShot(name);
    await _pause();
  }

  Future<void> go(String location) async {
    router.go(location);
    await _pause();
  }

  Future<void> push(String location) async {
    router.push(location);
    await _pause();
  }

  Future<void> suite(String themeName) async {
    // Clear session so welcome / mobile-entry are not redirected away.
    await auth.logout();
    deps.welcomeSeen = false;
    await go(Routes.welcome);
    await shot('welcome-$themeName');

    deps.welcomeSeen = true;
    await go(Routes.mobileEntry);
    await shot('mobile-entry-$themeName');

    await auth.exploreGuest();
    await go(Routes.home);
    await shot('home-$themeName');

    await go('${Routes.markets}?segment=equity');
    await shot('markets-equity-$themeName');

    // Instant order sheet over equity watchlist (needs navigator context).
    final state = market.state;
    if (state is MarketLive) {
      final equity = state.instruments
          .where((i) => i.segment == MarketSegment.equity)
          .toList();
      final sheetContext = navContext();
      if (equity.isNotEmpty && sheetContext != null && sheetContext.mounted) {
        try {
          unawaited(
            showInstantOrderSheet(sheetContext, instrument: equity.first),
          );
          await _pause();
          await shot('order-sheet-$themeName');
          final popContext = navContext();
          if (popContext != null && popContext.mounted) {
            Navigator.of(popContext, rootNavigator: true).maybePop();
          }
          await Future<void>.delayed(const Duration(milliseconds: 600));
        } on Object catch (e, st) {
          developer.log(
            'order sheet shot skipped: $e',
            name: 'screenshot_tour',
            stackTrace: st,
          );
        }
      }
    }

    await go('${Routes.markets}?segment=fno');
    await shot('markets-fno-$themeName');

    await go('${Routes.markets}?segment=crypto');
    await shot('markets-crypto-$themeName');

    await go(Routes.portfolio);
    await shot('portfolio-$themeName');

    await go(Routes.learn);
    await shot('learn-$themeName');

    await push('${Routes.quiz}?id=psychology');
    await shot('quiz-$themeName');
    router.pop();
    await Future<void>.delayed(const Duration(milliseconds: 500));

    await push('${Routes.course}?id=basic');
    await shot('course-$themeName');
    router.pop();
    await Future<void>.delayed(const Duration(milliseconds: 500));

    await push(Routes.practests);
    await shot('practests-$themeName');
    router.pop();
    await Future<void>.delayed(const Duration(milliseconds: 500));

    await push(Routes.notifications);
    await shot('notifications-$themeName');
    router.pop();
    await Future<void>.delayed(const Duration(milliseconds: 400));

    await push(Routes.profile);
    await shot('profile-$themeName');

    await push(Routes.account);
    await shot('account-$themeName');
    router.pop();
    await Future<void>.delayed(const Duration(milliseconds: 400));

    await push(Routes.wallet);
    await shot('wallet-$themeName');
    router.pop();
    await Future<void>.delayed(const Duration(milliseconds: 400));

    await push(Routes.topUp);
    await shot('top-up-$themeName');
    router.pop();
    await Future<void>.delayed(const Duration(milliseconds: 400));

    await push(Routes.refer);
    await shot('refer-$themeName');
    router.pop();
    await Future<void>.delayed(const Duration(milliseconds: 400));

    await push(Routes.faqs);
    await shot('faqs-$themeName');
    router.pop();
    await Future<void>.delayed(const Duration(milliseconds: 400));

    await push(Routes.support);
    await shot('support-$themeName');
    router.pop();
    await Future<void>.delayed(const Duration(milliseconds: 400));

    await push(Routes.about);
    await shot('about-$themeName');
    router.pop();
    await Future<void>.delayed(const Duration(milliseconds: 400));

    if (router.canPop()) router.pop(); // leave profile
    await go(Routes.home);
  }

  // Warm up
  await Future<void>.delayed(const Duration(seconds: 2));
  // ignore: avoid_print
  print('###SHOT_TOUR_START###');

  await theme.setMode(ThemeMode.light);
  await Future<void>.delayed(const Duration(milliseconds: 800));
  await suite('light');

  await theme.setMode(ThemeMode.dark);
  await Future<void>.delayed(const Duration(milliseconds: 800));
  await suite('dark');

  // ignore: avoid_print
  print('###SHOT_TOUR_DONE###');
}
