import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartbulls/app/router/routes.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:smartbulls/features/profile/presentation/widgets/profile_menu_tile.dart';
import 'package:smartbulls/shared/settings/theme_cubit.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/molecules/segmented_toggle.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';
import 'package:smartbulls/shared/ui/organisms/sb_scaffold.dart';

class ProfileMenuScreen extends StatelessWidget {
  const ProfileMenuScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    var confirmed = false;
    await AdaptiveAlertDialog.show(
      context: context,
      title: AppStrings.logoutConfirmTitle,
      message: AppStrings.logoutConfirmBody,
      actions: [
        AlertAction(
          title: AppStrings.cancel,
          style: AlertActionStyle.cancel,
          onPressed: () {},
        ),
        AlertAction(
          title: AppStrings.logoutConfirmAction,
          style: AlertActionStyle.destructive,
          onPressed: () => confirmed = true,
        ),
      ],
    );
    if (!confirmed || !context.mounted) return;
    await context.read<AuthCubit>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    Widget groupCard(List<Widget> children, {int baseIndex = 0}) {
      return SurfaceCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  indent: AppSpacing.lg + AppIconSize.list + AppSpacing.md,
                  color: colors.border,
                ),
              children[i].animatedEntrance(
                context,
                delayMs: AppMotion.stagger(baseIndex + i),
              ),
            ],
          ],
        ),
      );
    }

    return SbScaffold(
      title: AppStrings.profileTitle,
      showBack: true,
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          groupCard(
            [
              ProfileMenuTile(
                icon: AppIcons.user,
                title: AppStrings.accountDetails,
                onTap: () => context.pushNamed(RouteNames.account),
              ),
              ProfileMenuTile(
                icon: AppIcons.wallet,
                title: AppStrings.walletRewards,
                onTap: () => context.pushNamed(RouteNames.wallet),
              ),
              ProfileMenuTile(
                icon: AppIcons.plus,
                title: AppStrings.topUpPlans,
                onTap: () => context.pushNamed(RouteNames.topUp),
              ),
            ],
          ).animatedEntrance(context),
          const SizedBox(height: AppSpacing.lg),
          groupCard(
            [
              ProfileMenuTile(
                icon: AppIcons.refer,
                title: AppStrings.referEarn,
                onTap: () => context.pushNamed(RouteNames.refer),
              ),
              ProfileMenuTile(
                icon: AppIcons.faq,
                title: AppStrings.faqs,
                onTap: () => context.pushNamed(RouteNames.faqs),
              ),
              ProfileMenuTile(
                icon: AppIcons.support,
                title: AppStrings.support,
                onTap: () => context.pushNamed(RouteNames.support),
              ),
              ProfileMenuTile(
                icon: AppIcons.about,
                title: AppStrings.aboutUs,
                onTap: () => context.pushNamed(RouteNames.about),
              ),
            ],
            baseIndex: 3,
          ).animatedEntrance(context, delayMs: AppMotion.stagger(3)),
          const SizedBox(height: AppSpacing.lg),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    AppIcon.list(
                      AppIcons.darkMode,
                      color: colors.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Text(
                      AppStrings.darkMode,
                      style: context.textTheme.titleSmall,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                BlocBuilder<ThemeCubit, ThemeMode>(
                  builder: (context, mode) {
                    return SegmentedToggle<ThemeMode>(
                      dense: true,
                      options: const [
                        SegmentOption(
                          value: ThemeMode.system,
                          label: AppStrings.themeSystem,
                        ),
                        SegmentOption(
                          value: ThemeMode.light,
                          label: AppStrings.themeLight,
                        ),
                        SegmentOption(
                          value: ThemeMode.dark,
                          label: AppStrings.themeDark,
                        ),
                      ],
                      selected: mode,
                      onChanged: (next) =>
                          context.read<ThemeCubit>().setMode(next),
                    );
                  },
                ),
              ],
            ),
          ).animatedEntrance(context, delayMs: AppMotion.stagger(7)),
          const SizedBox(height: AppSpacing.lg),
          groupCard(
            [
              ProfileMenuTile(
                icon: AppIcons.logout,
                title: AppStrings.logout,
                onTap: () => _confirmLogout(context),
                trailing: const SizedBox.shrink(),
              ),
            ],
            baseIndex: 8,
          ).animatedEntrance(context, delayMs: AppMotion.stagger(8)),
        ],
      ),
    );
  }
}
