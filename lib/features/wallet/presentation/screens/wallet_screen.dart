import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartbulls/app/router/routes.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/core/money/money_formatter.dart';
import 'package:smartbulls/features/profile/presentation/widgets/profile_menu_tile.dart';
import 'package:smartbulls/shared/portfolio/models/portfolio.dart';
import 'package:smartbulls/shared/portfolio/repositories/portfolio_repository.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';
import 'package:smartbulls/shared/ui/molecules/primary_button.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';
import 'package:smartbulls/shared/ui/organisms/sb_scaffold.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final portfolio = context.read<PortfolioRepository>();

    return SbScaffold(
      title: AppStrings.walletRewards,
      showBack: true,
      body: StreamBuilder<Portfolio>(
        stream: portfolio.stream,
        initialData: portfolio.current,
        builder: (context, snapshot) {
          final data = snapshot.data ?? portfolio.current;
          return ListView(
            padding: AppSpacing.screenPadding,
            children: [
              SurfaceCard(
                tone: SurfaceTone.brandGradient,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.virtualBalanceLabel.toUpperCase(),
                      style: context.textTheme.labelSmall?.copyWith(
                        color: colors.onBrand.withValues(alpha: 0.85),
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      MoneyFormatter.format(data.wallet),
                      style: context.textTheme.headlineMedium?.copyWith(
                        color: colors.onBrand,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ).animatedEntrance(context),
              const SizedBox(height: AppSpacing.md),
              SurfaceCard(
                child: Row(
                  children: [
                    AppIcon.hero(AppIcons.gift, color: colors.brandPrimary),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.smartBonus,
                            style: context.textTheme.titleSmall,
                          ),
                          Text(
                            '${data.sbCoins} SB',
                            style: context.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animatedEntrance(context, delayMs: AppMotion.stagger(1)),
              const SizedBox(height: AppSpacing.lg),
              SurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ProfileMenuTile(
                      icon: AppIcons.quiz,
                      title: AppStrings.transactions,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text(AppStrings.comingSoon)),
                        );
                      },
                    ),
                    Divider(
                      height: 1,
                      indent:
                          AppSpacing.lg + AppSpacing.iconSize + AppSpacing.md,
                      color: colors.border,
                    ),
                    ProfileMenuTile(
                      icon: AppIcons.refer,
                      title: AppStrings.referTitle,
                      onTap: () => context.pushNamed(RouteNames.refer),
                    ),
                  ],
                ),
              ).animatedEntrance(context, delayMs: AppMotion.stagger(2)),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: AppStrings.topUp,
                tone: ButtonTone.brand,
                onPressed: () => context.pushNamed(RouteNames.topUp),
              ).animatedEntrance(context, delayMs: AppMotion.stagger(3)),
            ],
          );
        },
      ),
    );
  }
}
