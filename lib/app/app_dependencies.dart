import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartbulls/app/router/auth_refresh.dart';
import 'package:smartbulls/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:smartbulls/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:smartbulls/features/auth/domain/repositories/auth_repository.dart';
import 'package:smartbulls/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:smartbulls/features/auth/presentation/cubit/session_cubit.dart';
import 'package:smartbulls/shared/market/repositories/market_data_repository.dart';
import 'package:smartbulls/shared/portfolio/repositories/portfolio_repository.dart';
import 'package:smartbulls/shared/settings/theme_cubit.dart';

class AppDependencies {
  AppDependencies({
    required this.prefs,
    required this.marketDataRepository,
    required this.portfolioRepository,
    required this.authRepository,
    required this.sessionCubit,
    required this.authCubit,
    required this.themeCubit,
    required this.authRefresh,
    required this.welcomeSeen,
  });

  final SharedPreferences prefs;
  final MarketDataRepository marketDataRepository;
  final PortfolioRepository portfolioRepository;
  final AuthRepository authRepository;
  final SessionCubit sessionCubit;
  final AuthCubit authCubit;
  final ThemeCubit themeCubit;
  final AuthRefresh authRefresh;
  bool welcomeSeen;

  static Future<AppDependencies> create() async {
    final prefs = await SharedPreferences.getInstance();
    final market = MarketDataRepository();
    await market.start();

    final portfolio = PortfolioRepository(
      prefs: prefs,
      prices: market,
    );
    await portfolio.load();

    final authRepository = AuthRepositoryImpl(
      prefs: prefs,
      remote: const AuthRemoteDatasource(),
    );

    final sessionCubit = SessionCubit();
    final authCubit = AuthCubit(
      repository: authRepository,
      sessionCubit: sessionCubit,
    );
    final themeCubit = ThemeCubit(prefs);
    final authRefresh = AuthRefresh(sessionCubit);
    final welcomeSeen = await authRepository.hasSeenWelcome();
    await authCubit.checkSession();

    return AppDependencies(
      prefs: prefs,
      marketDataRepository: market,
      portfolioRepository: portfolio,
      authRepository: authRepository,
      sessionCubit: sessionCubit,
      authCubit: authCubit,
      themeCubit: themeCubit,
      authRefresh: authRefresh,
      welcomeSeen: welcomeSeen,
    );
  }

  Future<void> dispose() async {
    authRefresh.dispose();
    await marketDataRepository.dispose();
    await portfolioRepository.dispose();
    await authCubit.close();
    await sessionCubit.close();
    await themeCubit.close();
  }
}