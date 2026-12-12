import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/features/profile/presentation/widgets/profile_menu_tile.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/atoms/brand_mark.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';
import 'package:smartbulls/shared/ui/organisms/sb_scaffold.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  void _legalTap(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.legalSoon)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SbScaffold(
      title: AppStrings.aboutUs,
      showBack: true,
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          Center(
            child: const BrandMark(size: 88).animatedPop(context),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            AppStrings.appName,
            textAlign: TextAlign.center,
            style: context.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppStrings.aboutBody,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium?.copyWith(
              color: colors.textSecondary,
            ),
          ).animatedEntrance(context),
          const SizedBox(height: AppSpacing.xl),
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ProfileMenuTile(
                  icon: AppIcons.info,
                  title: AppStrings.privacyPolicy,
                  onTap: () => _legalTap(context),
                ),
                Divider(
                  height: 1,
                  indent: AppSpacing.lg + AppSpacing.iconSize + AppSpacing.md,
                  color: colors.border,
                ),
                ProfileMenuTile(
                  icon: AppIcons.book,
                  title: AppStrings.termsConditions,
                  onTap: () => _legalTap(context),
                ),
              ],
            ),
          ).animatedEntrance(context, delayMs: AppMotion.stagger(1)),
        ],
      ),
    );
  }
}
