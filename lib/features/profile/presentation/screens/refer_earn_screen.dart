import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:smartbulls/features/auth/presentation/cubit/auth_state.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';
import 'package:smartbulls/shared/ui/molecules/primary_button.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';
import 'package:smartbulls/shared/ui/organisms/sb_scaffold.dart';

class ReferEarnScreen extends StatelessWidget {
  const ReferEarnScreen({super.key});

  String _referralCode(AuthState state) {
    final fromSession = switch (state) {
      AuthAuthenticated(:final session) => session.referralCode,
      AuthNeedsPinUnlock(:final session) => session.referralCode,
      AuthNeedsProfile(:final session) => session.referralCode,
      _ => null,
    };
    if (fromSession != null && fromSession.isNotEmpty) return fromSession;
    return 'NhD0TCA2';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final state = context.watch<AuthCubit>().state;
    final code = _referralCode(state);

    return SbScaffold(
      title: AppStrings.referTitle,
      showBack: true,
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          Center(
            child: AppIcon.hero(
              AppIcons.refer,
              color: colors.brandPrimary,
            ).animatedPop(context),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            AppStrings.referHeadline,
            textAlign: TextAlign.center,
            style: context.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ).animatedEntrance(context),
          const SizedBox(height: AppSpacing.md),
          Text(
            AppStrings.referBody,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium?.copyWith(
              color: colors.textSecondary,
            ),
          ).animatedEntrance(context, delayMs: AppMotion.stagger(1)),
          const SizedBox(height: AppSpacing.xl),
          SurfaceCard(
            child: Column(
              children: [
                Text(
                  AppStrings.yourReferralCode,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  code,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: AppStrings.copyCode,
                        tone: ButtonTone.neutral,
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: code));
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text(AppStrings.copied)),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: PrimaryButton(
                        label: AppStrings.referToFriends,
                        tone: ButtonTone.brand,
                        onPressed: () {
                          SharePlus.instance.share(
                            ShareParams(
                              text:
                                  '${AppStrings.shareReferralMessage} Code: $code',
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ).animatedEntrance(context, delayMs: AppMotion.stagger(2)),
        ],
      ),
    );
  }
}
