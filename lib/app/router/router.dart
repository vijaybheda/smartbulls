import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartbulls/app/app_dependencies.dart';
import 'package:smartbulls/app/router/routes.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/features/auth/presentation/cubit/session_cubit.dart';
import 'package:smartbulls/features/auth/presentation/screens/mobile_entry_screen.dart';
import 'package:smartbulls/features/auth/presentation/screens/otp_screen.dart';
import 'package:smartbulls/features/auth/presentation/screens/pin_unlock_screen.dart';
import 'package:smartbulls/features/auth/presentation/screens/profile_pin_screen.dart';
import 'package:smartbulls/features/home/presentation/screens/home_screen.dart';
import 'package:smartbulls/features/learn/data/learn_seed.dart';
import 'package:smartbulls/features/learn/presentation/screens/active_quiz_screen.dart';
import 'package:smartbulls/features/learn/presentation/screens/course_roadmap_screen.dart';
import 'package:smartbulls/features/learn/presentation/screens/learn_hub_screen.dart';
import 'package:smartbulls/features/practests/presentation/screens/contest_terminal_screen.dart';
import 'package:smartbulls/features/practests/presentation/screens/practests_hub_screen.dart';
import 'package:smartbulls/features/markets/presentation/screens/markets_screen.dart';
import 'package:smartbulls/features/onboarding/presentation/screens/welcome_carousel_screen.dart';
import 'package:smartbulls/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:smartbulls/features/markets/presentation/screens/basket_order_screen.dart';
import 'package:smartbulls/features/portfolio/presentation/screens/portfolio_screen.dart';
import 'package:smartbulls/features/profile/presentation/screens/about_screen.dart';
import 'package:smartbulls/features/profile/presentation/screens/account_details_screen.dart';
import 'package:smartbulls/features/profile/presentation/screens/faqs_screen.dart';
import 'package:smartbulls/features/profile/presentation/screens/profile_menu_screen.dart';
import 'package:smartbulls/features/profile/presentation/screens/refer_earn_screen.dart';
import 'package:smartbulls/features/profile/presentation/screens/support_screen.dart';
import 'package:smartbulls/features/wallet/presentation/screens/top_up_plans_screen.dart';
import 'package:smartbulls/features/wallet/presentation/screens/wallet_screen.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/shared/market/bloc/market_bloc.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/atoms/brand_mark.dart';
import 'package:smartbulls/shared/ui/organisms/floating_nav_bar.dart';

GoRouter createRouter(AppDependencies deps) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: Routes.welcome,
    refreshListenable: deps.authRefresh,
    redirect: (context, state) {
      final status = deps.sessionCubit.state.status;
      if (status == AuthStatus.unknown) return null;

      final loc = state.matchedLocation;
      final welcomeSeen = deps.welcomeSeen;
      final onWelcome = loc == Routes.welcome;
      final onAuth = loc.startsWith('/auth');

      if (!welcomeSeen && !onWelcome) return Routes.welcome;

      switch (status) {
        case AuthStatus.needsPin:
          if (loc != Routes.pinUnlock) return Routes.pinUnlock;
        case AuthStatus.guest:
        case AuthStatus.authenticated:
          if (onWelcome || onAuth) return Routes.home;
        case AuthStatus.unauthenticated:
          if (!onWelcome && !onAuth) return Routes.mobileEntry;
        case AuthStatus.unknown:
          break;
      }
      return null;
    },
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text(
          '${AppStrings.errorGeneric}\n${state.error}',
          textAlign: TextAlign.center,
        ),
      ),
    ),
    routes: [
      GoRoute(
        path: Routes.welcome,
        name: RouteNames.welcome,
        builder: (context, state) => WelcomeCarouselScreen(deps: deps),
      ),
      GoRoute(
        path: Routes.mobileEntry,
        name: RouteNames.mobileEntry,
        builder: (context, state) => const MobileEntryScreen(),
      ),
      GoRoute(
        path: Routes.otp,
        name: RouteNames.otp,
        builder: (context, state) {
          final extra = state.extra as OtpRouteArgs?;
          return OtpScreen(
            phone: extra?.phone ?? '',
            referralCode: extra?.referralCode,
          );
        },
      ),
      GoRoute(
        path: Routes.profilePin,
        name: RouteNames.profilePin,
        builder: (context, state) => const ProfilePinScreen(),
      ),
      GoRoute(
        path: Routes.pinUnlock,
        name: RouteNames.pinUnlock,
        builder: (context, state) => const PinUnlockScreen(),
      ),
      GoRoute(
        path: Routes.profile,
        name: RouteNames.profile,
        builder: (context, state) => const ProfileMenuScreen(),
      ),
      GoRoute(
        path: Routes.account,
        name: RouteNames.account,
        builder: (context, state) => const AccountDetailsScreen(),
      ),
      GoRoute(
        path: Routes.wallet,
        name: RouteNames.wallet,
        builder: (context, state) => const WalletScreen(),
      ),
      GoRoute(
        path: Routes.topUp,
        name: RouteNames.topUp,
        builder: (context, state) => const TopUpPlansScreen(),
      ),
      GoRoute(
        path: Routes.refer,
        name: RouteNames.refer,
        builder: (context, state) => const ReferEarnScreen(),
      ),
      GoRoute(
        path: Routes.faqs,
        name: RouteNames.faqs,
        builder: (context, state) => const FaqsScreen(),
      ),
      GoRoute(
        path: Routes.support,
        name: RouteNames.support,
        builder: (context, state) => const SupportScreen(),
      ),
      GoRoute(
        path: Routes.about,
        name: RouteNames.about,
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: Routes.notifications,
        name: RouteNames.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: Routes.basket,
        name: RouteNames.basket,
        builder: (context, state) => const BasketOrderScreen(),
      ),
      GoRoute(
        path: Routes.course,
        name: RouteNames.course,
        builder: (context, state) {
          final courseId =
              state.uri.queryParameters['id'] ?? LearnSeed.basicCourseId;
          return CourseRoadmapScreen(courseId: courseId);
        },
      ),
      GoRoute(
        path: Routes.quiz,
        name: RouteNames.quiz,
        builder: (context, state) {
          final categoryId = state.uri.queryParameters['id'] ?? 'psychology';
          return ActiveQuizScreen(categoryId: categoryId);
        },
      ),
      GoRoute(
        path: Routes.practests,
        name: RouteNames.practests,
        builder: (context, state) => const PractestsHubScreen(),
      ),
      GoRoute(
        path: '${Routes.contest}/:id',
        name: RouteNames.contest,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return ContestTerminalScreen(contestId: id);
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                name: RouteNames.home,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: HomeScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.markets,
                name: RouteNames.markets,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: MarketsScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.portfolio,
                name: RouteNames.portfolio,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: PortfolioScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.learn,
                name: RouteNames.learn,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: LearnHubScreen(),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class OtpRouteArgs {
  const OtpRouteArgs({required this.phone, this.referralCode});

  final String phone;
  final String? referralCode;
}

class _MainShell extends StatefulWidget {
  const _MainShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> with WidgetsBindingObserver {
  StatefulNavigationShell get _shell => widget.navigationShell;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final market = context.read<MarketBloc>();
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        market.add(const MarketPaused());
      case AppLifecycleState.resumed:
        market.add(const MarketResumed());
      case AppLifecycleState.inactive:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    // Plain Scaffold + Stack overlay — never Scaffold.bottomNavigationBar
    // (that slot paints an opaque white strip that clips list rows).
    return Scaffold(
      backgroundColor: colors.background,
      extendBody: true,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrandMark(size: 28),
            const SizedBox(width: AppSpacing.sm),
            Text(
              AppStrings.appName,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.onBrand,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => context.pushNamed(RouteNames.notifications),
            tooltip: AppStrings.notifications,
            icon: AppIcon.appBar(
              AppIcons.bell,
              color: colors.onBrand,
            ),
          ),
          IconButton(
            onPressed: () => context.pushNamed(RouteNames.profile),
            tooltip: AppStrings.accountDetails,
            icon: AppIcon.appBar(
              AppIcons.user,
              color: colors.onBrand,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          _shell,
          Align(
            alignment: Alignment.bottomCenter,
            child: FloatingNavBar(
              selectedIndex: _shell.currentIndex,
              onTap: _shell.goBranch,
            ),
          ),
        ],
      ),
    );
  }
}
