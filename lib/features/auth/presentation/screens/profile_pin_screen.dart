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
import 'package:smartbulls/shared/ui/organisms/sb_scaffold.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';

class ProfilePinScreen extends StatefulWidget {
  const ProfilePinScreen({super.key});

  @override
  State<ProfilePinScreen> createState() => _ProfilePinScreenState();
}

class _ProfilePinScreenState extends State<ProfilePinScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pin = TextEditingController();
  final _confirmPin = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pin.dispose();
    _confirmPin.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<AuthCubit>().completeProfile(
      name: _name.text,
      email: _email.text,
      pin: _pin.text,
      confirmPin: _confirmPin.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          context.go(Routes.home);
        } else if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: SbScaffold(
        title: AppStrings.knowMore,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: AppSpacing.screenPadding,
            child: Column(
              children: [
                const BrandMark(size: 72).animatedPop(context),
                const SizedBox(height: AppSpacing.xl),
                SurfaceCard(
                      child: Column(
                        children: [
                          const AppIcon.hero(AppIcons.user),
                          const SizedBox(height: AppSpacing.lg),
                          TextField(
                            controller: _name,
                            textCapitalization: TextCapitalization.words,
                            decoration: InputDecoration(
                              hintText: AppStrings.nameHint,
                              prefixIcon: AppIcon.inputPrefix(
                                AppIcons.user,
                                color: context.colors.textSecondary,
                              ),
                              prefixIconConstraints: const BoxConstraints(
                                minWidth: 40,
                                minHeight: 40,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              hintText: AppStrings.emailHint,
                              prefixIcon: AppIcon.inputPrefix(
                                AppIcons.mail,
                                color: context.colors.textSecondary,
                              ),
                              prefixIconConstraints: const BoxConstraints(
                                minWidth: 40,
                                minHeight: 40,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextField(
                            controller: _pin,
                            obscureText: true,
                            keyboardType: TextInputType.number,
                            maxLength: 4,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: InputDecoration(
                              hintText: AppStrings.pinHint,
                              prefixIcon: AppIcon.inputPrefix(
                                AppIcons.lock,
                                color: context.colors.textSecondary,
                              ),
                              prefixIconConstraints: const BoxConstraints(
                                minWidth: 40,
                                minHeight: 40,
                              ),
                              counterText: '',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextField(
                            controller: _confirmPin,
                            obscureText: true,
                            keyboardType: TextInputType.number,
                            maxLength: 4,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: InputDecoration(
                              hintText: AppStrings.confirmPinHint,
                              prefixIcon: AppIcon.inputPrefix(
                                AppIcons.key,
                                color: context.colors.textSecondary,
                              ),
                              prefixIconConstraints: const BoxConstraints(
                                minWidth: 40,
                                minHeight: 40,
                              ),
                              counterText: '',
                            ),
                          ),
                        ],
                      ),
                    )
                    .animate()
                    .fadeIn(duration: 500.ms)
                    .slideY(begin: 0.06, end: 0),
                const SizedBox(height: AppSpacing.xl),
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    final busy = state is AuthLoading;
                    return PrimaryButton(
                      label: AppStrings.getStarted,
                      tone: ButtonTone.brand,
                      isBusy: busy,
                      onPressed: busy ? null : _submit,
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppStrings.tagline,
                  style: context.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
