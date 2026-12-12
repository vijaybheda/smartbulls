import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartbulls/app/router/routes.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:smartbulls/features/auth/presentation/cubit/auth_state.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/atoms/brand_mark.dart';
import 'package:smartbulls/shared/ui/molecules/primary_button.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';

class PinUnlockScreen extends StatefulWidget {
  const PinUnlockScreen({super.key});

  @override
  State<PinUnlockScreen> createState() => _PinUnlockScreenState();
}

class _PinUnlockScreenState extends State<PinUnlockScreen> {
  final _pinController = TextEditingController();

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _unlock() {
    if (_pinController.text.length != 4) return;
    context.read<AuthCubit>().unlockWithPin(_pinController.text);
  }

  Future<void> _biometric() async {
    final ok = await context.read<AuthCubit>().unlockBiometric();
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.errorGeneric)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          context.go(Routes.home);
        } else if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
          _pinController.clear();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: AppSpacing.screenPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                const BrandMark(size: 72, pulse: true).animatedPop(context),
                const SizedBox(height: AppSpacing.xl),
                SurfaceCard(
                  tone: SurfaceTone.brandGradient,
                  child: Column(
                    children: [
                      AppIcon.hero(
                        AppIcons.lock,
                        color: colors.onBrand,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        AppStrings.unlockTitle,
                        style: context.textTheme.titleLarge?.copyWith(
                          color: colors.onBrand,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        AppStrings.unlockSubtitle,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: colors.onBrand.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn().scale(begin: const Offset(0.96, 0.96)),
                const SizedBox(height: AppSpacing.xxl),
                TextField(
                  controller: _pinController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  textAlign: TextAlign.center,
                  style: context.textTheme.headlineSmall?.copyWith(
                    letterSpacing: 12,
                    fontWeight: FontWeight.w700,
                  ),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (v) {
                    if (v.length == 4) _unlock();
                  },
                  decoration: const InputDecoration(
                    counterText: '',
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    final busy = state is AuthLoading;
                    return PrimaryButton(
                      label: AppStrings.continueLabel,
                      tone: ButtonTone.brand,
                      isBusy: busy,
                      onPressed: busy ? null : _unlock,
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextButton.icon(
                  onPressed: _biometric,
                  icon: const AppIcon.list(AppIcons.key),
                  label: const Text(AppStrings.useBiometric),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
