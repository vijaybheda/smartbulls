import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/features/auth/domain/entities/user_session.dart';
import 'package:smartbulls/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:smartbulls/features/auth/presentation/cubit/auth_state.dart';
import 'package:smartbulls/features/profile/presentation/widgets/profile_menu_tile.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';
import 'package:smartbulls/shared/ui/molecules/primary_button.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/atoms/brand_mark.dart';
import 'package:smartbulls/shared/ui/organisms/sb_scaffold.dart';

class AccountDetailsScreen extends StatelessWidget {
  const AccountDetailsScreen({super.key});

  UserSession? _session(AuthState state) => switch (state) {
    AuthAuthenticated(:final session) => session,
    AuthNeedsPinUnlock(:final session) => session,
    AuthNeedsProfile(:final session) => session,
    AuthGuest() => UserSession.guest(),
    _ => null,
  };

  String _username(UserSession? session) {
    if (session == null || session.isGuest) return AppStrings.guestUser;
    final name = session.name?.trim();
    if (name == null || name.isEmpty) {
      final digits = session.phone.replaceAll(RegExp(r'\D'), '');
      final suffix = digits.length >= 4
          ? digits.substring(digits.length - 4)
          : (digits.isEmpty ? '0000' : digits);
      return '@user$suffix';
    }
    final handle = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    return '@${handle.isEmpty ? 'smartbull' : handle}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final session = _session(state);
        final name = session?.isGuest == true
            ? AppStrings.guestUser
            : (session?.name?.trim().isNotEmpty == true
                  ? session!.name!
                  : AppStrings.notSet);
        final phone = session?.isGuest == true
            ? AppStrings.notSet
            : (session != null && session.phone != 'guest'
                  ? '+91 ${session.phone}'
                  : AppStrings.notSet);
        final city = session?.isGuest == true ? AppStrings.notSet : 'Mumbai';

        return SbScaffold(
          title: AppStrings.accountDetails,
          showBack: true,
          body: ListView(
            padding: AppSpacing.screenPadding,
            children: [
              Center(
                child: const BrandMark(size: AppSpacing.avatarSizeLarge * 2)
                    .animatedPop(context),
              ),
              const SizedBox(height: AppSpacing.xl),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _DetailRow(
                      label: AppStrings.nameHint,
                      value: name,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _DetailRow(
                      label: AppStrings.usernameLabel,
                      value: _username(session),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _DetailRow(
                      label: AppStrings.phoneLabel,
                      value: phone,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _DetailRow(
                      label: AppStrings.cityLabel,
                      value: city,
                    ),
                  ],
                ),
              ).animatedEntrance(context),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: AppStrings.editProfile,
                tone: ButtonTone.brand,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text(AppStrings.editProfileSoon)),
                  );
                },
              ).animatedEntrance(context, delayMs: AppMotion.stagger(2)),
              const SizedBox(height: AppSpacing.lg),
              SurfaceCard(
                padding: EdgeInsets.zero,
                child: ProfileMenuTile(
                  icon: AppIcons.key,
                  title: AppStrings.changePin,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text(AppStrings.changePinSoon)),
                    );
                  },
                ),
              ).animatedEntrance(context, delayMs: AppMotion.stagger(3)),
              const SizedBox(height: AppSpacing.xl),
              Text(
                session?.email ?? AppStrings.notSet,
                textAlign: TextAlign.center,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textTheme.labelSmall?.copyWith(
            color: colors.textTertiary,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          value,
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
