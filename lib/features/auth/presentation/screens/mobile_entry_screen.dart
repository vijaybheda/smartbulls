import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartbulls/app/router/router.dart';
import 'package:smartbulls/app/router/routes.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:smartbulls/features/auth/presentation/cubit/auth_state.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/atoms/brand_mark.dart';
import 'package:smartbulls/shared/ui/molecules/primary_button.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';
import 'package:smartbulls/shared/ui/organisms/sb_scaffold.dart';

class MobileEntryScreen extends StatefulWidget {
  const MobileEntryScreen({super.key});

  @override
  State<MobileEntryScreen> createState() => _MobileEntryScreenState();
}

class _MobileEntryScreenState extends State<MobileEntryScreen> {
  final _phoneController = TextEditingController();
  final _referralController = TextEditingController();
  bool _agree = true;
  bool _isLogin = true;

  @override
  void dispose() {
    _phoneController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  void _sendOtp() {
    final phone = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (phone.length < 10) return;
    context.read<AuthCubit>().sendOtp(
          phone: phone,
          referralCode: !_isLogin && _referralController.text.trim().isNotEmpty
              ? _referralController.text.trim()
              : null,
        );
  }

  Future<void> _guest() async {
    await context.read<AuthCubit>().exploreGuest();
    if (!mounted) return;
    context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final title =
        _isLogin ? AppStrings.loginTitle : AppStrings.joinSmartBulls;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthOtpSent) {
          context.push(
            Routes.otp,
            extra: OtpRouteArgs(
              phone: state.phone,
              referralCode: state.referralCode,
            ),
          );
        } else if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: SbScaffold(
        title: title,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: AppSpacing.screenPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: BrandMark(size: 72, pulse: true),
                ).animatedPop(context),
                const SizedBox(height: AppSpacing.xl),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.enterMobile,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        decoration: InputDecoration(
                          hintText: AppStrings.mobileHint,
                          prefixIcon: AppIcon.inputPrefix(
                            AppIcons.phone,
                            color: colors.textSecondary,
                          ),
                          prefixIconConstraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 40,
                          ),
                        ),
                      ),
                      if (!_isLogin) ...[
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          controller: _referralController,
                          decoration: InputDecoration(
                            hintText: AppStrings.referHint,
                            prefixIcon: AppIcon.inputPrefix(
                              AppIcons.refer,
                              color: colors.textSecondary,
                            ),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: 40,
                              minHeight: 40,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        CheckboxListTile(
                          value: _agree,
                          onChanged: (v) =>
                              setState(() => _agree = v ?? false),
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            AppStrings.agreeTerms,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 450.ms)
                    .slideY(begin: 0.08, end: 0),
                const SizedBox(height: AppSpacing.xl),
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    final busy = state is AuthLoading;
                    final canSubmit = _isLogin || _agree;
                    return PrimaryButton(
                      label: AppStrings.sendOtp,
                      tone: ButtonTone.brand,
                      isBusy: busy,
                      onPressed: canSubmit && !busy ? _sendOtp : null,
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                Center(
                  child: Text.rich(
                    TextSpan(
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                      ),
                      children: [
                        TextSpan(
                          text: _isLogin
                              ? '${AppStrings.newUser} '
                              : '${AppStrings.alreadyUser} ',
                        ),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.baseline,
                          baseline: TextBaseline.alphabetic,
                          child: GestureDetector(
                            onTap: () => setState(() => _isLogin = !_isLogin),
                            child: Text(
                              _isLogin
                                  ? AppStrings.createAccount
                                  : AppStrings.logIn,
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: colors.brandPrimary,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.underline,
                                decorationColor: colors.brandPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextButton(
                  onPressed: _guest,
                  child: Text(AppStrings.exploreGuest),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
