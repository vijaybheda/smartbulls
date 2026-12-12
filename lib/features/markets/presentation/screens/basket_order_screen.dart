import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartbulls/app/router/routes.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/shared/market/models/segment.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/molecules/primary_button.dart';
import 'package:smartbulls/shared/ui/organisms/sb_scaffold.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';

class BasketOrderScreen extends StatelessWidget {
  const BasketOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SbScaffold(
      showBack: true,
      title: AppStrings.basketOrder,
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon.empty(
              AppIcons.basket,
              color: context.colors.textTertiary,
            ).animatedPop(context),
            const SizedBox(height: AppSpacing.lg),
            Text(
              AppStrings.basketEmpty,
              style: context.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppStrings.basketEmptyBody,
              style: context.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: AppStrings.goToWatchlist,
              tone: ButtonTone.brand,
              onPressed: () {
                context.goNamed(
                  RouteNames.markets,
                  queryParameters: {'segment': MarketSegment.fno.name},
                );
              },
            ).animatedEntrance(context, delayMs: AppMotion.stagger(2)),
          ],
        ),
      ),
    );
  }
}
