import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartbulls/app/app_dependencies.dart';
import 'package:smartbulls/app/router/router.dart';
import 'package:smartbulls/app/theme/app_theme.dart';
import 'package:smartbulls/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:smartbulls/features/auth/presentation/cubit/session_cubit.dart';
import 'package:smartbulls/shared/market/bloc/market_bloc.dart';
import 'package:smartbulls/shared/market/repositories/market_data_repository.dart';
import 'package:smartbulls/shared/portfolio/repositories/portfolio_repository.dart';
import 'package:smartbulls/debug/screenshot_tour.dart';
import 'package:smartbulls/shared/settings/theme_cubit.dart';
import 'package:smartbulls/shared/ui/adaptive/platform_style.dart';

class SmartBullsApp extends StatefulWidget {
  const SmartBullsApp({required this.deps, super.key});

  final AppDependencies deps;

  @override
  State<SmartBullsApp> createState() => _SmartBullsAppState();
}

class _SmartBullsAppState extends State<SmartBullsApp> {
  late final GoRouter _router = createRouter(widget.deps);
  var _tourStarted = false;

  @override
  Widget build(BuildContext context) {
    final deps = widget.deps;
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<MarketDataRepository>.value(
          value: deps.marketDataRepository,
        ),
        RepositoryProvider<PortfolioRepository>.value(
          value: deps.portfolioRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<SessionCubit>.value(value: deps.sessionCubit),
          BlocProvider<AuthCubit>.value(value: deps.authCubit),
          BlocProvider<ThemeCubit>.value(value: deps.themeCubit),
          BlocProvider<MarketBloc>(
            create: (_) =>
                MarketBloc(deps.marketDataRepository)..add(const MarketStarted()),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            // MaterialApp keeps ThemeExtension + ScaffoldMessenger; Adaptive*
            // widgets still pick Cupertino/Material chrome per platform.
            return MaterialApp.router(
              title: 'SmartBulls',
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              debugShowCheckedModeBanner: false,
              themeMode: themeMode,
              routerConfig: _router,
              scrollBehavior: PlatformStyle.usesGlass
                  ? const CupertinoScrollBehavior()
                  : const MaterialScrollBehavior(),
              localizationsDelegates: const [
                DefaultMaterialLocalizations.delegate,
                DefaultCupertinoLocalizations.delegate,
                DefaultWidgetsLocalizations.delegate,
              ],
              builder: (context, child) {
                if (kScreenshotTour && !_tourStarted) {
                  _tourStarted = true;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    runScreenshotTour(
                      context: context,
                      deps: deps,
                      router: _router,
                    );
                  });
                }
                return child ?? const SizedBox.shrink();
              },
            );
          },
        ),
      ),
    );
  }
}
