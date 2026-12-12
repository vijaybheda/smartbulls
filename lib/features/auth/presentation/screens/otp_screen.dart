import 'dart:async';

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
import 'package:smartbulls/shared/ui/atoms/brand_mark.dart';
import 'package:smartbulls/shared/ui/molecules/primary_button.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';
import 'package:smartbulls/shared/ui/organisms/sb_scaffold.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({
    required this.phone,
    this.referralCode,
    super.key,
  });

  final String phone;
  final String? referralCode;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _hiddenController = TextEditingController();
  Timer? _timer;
  int _secondsLeft = AppDurations.otpResend.inSeconds;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = AppDurations.otpResend.inSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 0) {
        t.cancel();
        setState(() {});
        return;
      }
      setState(() => _secondsLeft--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _hiddenController.dispose();
    super.dispose();
  }

  void _submit(String code) {
    if (code.length != 6) return;
    context.read<AuthCubit>().verifyOtp(
      phone: widget.phone,
      otp: code,
      referralCode: widget.referralCode,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          context.go(Routes.home);
        } else if (state is AuthNeedsProfile) {
          context.go(Routes.profilePin);
        } else if (state is AuthNeedsPinUnlock) {
          context.go(Routes.pinUnlock);
        } else if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: SbScaffold(
        title: AppStrings.enterOtp,
        showBack: true,
        body: SafeArea(
          child: Padding(
            padding: AppSpacing.screenPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: BrandMark(size: 64),
                ).animatedPop(context),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  '${AppStrings.otpSentPrefix} +91 ${widget.phone}',
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: colors.textSecondary,
                  ),
                ).animate().fadeIn(),
                const SizedBox(height: AppSpacing.xxl),
                Opacity(
                  opacity: 0.01,
                  child: TextField(
                    controller: _hiddenController,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (v) {
                      setState(() {});
                      if (v.length == 6) _submit(v);
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(6, (i) {
                    final char = i < _hiddenController.text.length
                        ? _hiddenController.text[i]
                        : '';
                    return AnimatedContainer(
                          duration: AppDurations.fast,
                          width: AppSpacing.otpBox,
                          height: AppSpacing.otpBox,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: AppRadius.medium,
                            border: Border.all(
                              color: char.isNotEmpty
                                  ? colors.brandPrimary
                                  : colors.border,
                              width: char.isNotEmpty ? 1.5 : 1,
                            ),
                          ),
                          child: Text(
                            char,
                            style: context.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                        .animate(delay: (40 * i).ms)
                        .fadeIn()
                        .scale(begin: const Offset(0.92, 0.92));
                  }),
                ),
                const SizedBox(height: AppSpacing.xl),
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    final busy = state is AuthLoading;
                    return PrimaryButton(
                      label: AppStrings.continueLabel,
                      tone: ButtonTone.brand,
                      isBusy: busy,
                      onPressed: busy
                          ? null
                          : () => _submit(_hiddenController.text),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  _secondsLeft > 0
                      ? '${AppStrings.resendOtp} in $_secondsLeft s'
                      : AppStrings.resendOtp,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colors.textTertiary,
                  ),
                ),
                TextButton(
                  onPressed: _secondsLeft == 0
                      ? () {
                          context.read<AuthCubit>().sendOtp(
                            phone: widget.phone,
                            referralCode: widget.referralCode,
                          );
                          _startTimer();
                        }
                      : null,
                  child: Text(AppStrings.changeNumber),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
