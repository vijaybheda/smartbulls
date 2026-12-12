import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/money/money_formatter.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/shared/portfolio/models/top_up_plan.dart';
import 'package:smartbulls/shared/portfolio/repositories/portfolio_repository.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';
import 'package:smartbulls/shared/ui/molecules/primary_button.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';
import 'package:smartbulls/shared/ui/organisms/sb_scaffold.dart';

class TopUpPlansScreen extends StatefulWidget {
  const TopUpPlansScreen({super.key});

  @override
  State<TopUpPlansScreen> createState() => _TopUpPlansScreenState();
}

class _TopUpPlansScreenState extends State<TopUpPlansScreen> {
  TopUpPlan? _selected = TopUpPlan.starter;
  var _busy = false;

  Future<void> _proceed() async {
    final plan = _selected;
    if (plan == null || _busy) return;
    setState(() => _busy = true);
    try {
      await context.read<PortfolioRepository>().applyTopUp(plan);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.topUpSuccess)),
      );
      context.pop();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SbScaffold(
      title: AppStrings.topUpPlans,
      showBack: true,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: AppSpacing.screenPadding,
              children: [
                for (var i = 0; i < TopUpPlan.all.length; i++) ...[
                  _PlanCard(
                    plan: TopUpPlan.all[i],
                    selected: _selected?.id == TopUpPlan.all[i].id,
                    onTap: () => setState(() => _selected = TopUpPlan.all[i]),
                  ).animatedEntrance(
                    context,
                    delayMs: AppMotion.stagger(i),
                  ),
                  if (i < TopUpPlan.all.length - 1)
                    const SizedBox(height: AppSpacing.md),
                ],
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: PrimaryButton(
                label: AppStrings.proceedToPay,
                tone: ButtonTone.brand,
                isBusy: _busy,
                onPressed: _selected == null ? null : _proceed,
              ).animatedPop(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  final TopUpPlan plan;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SurfaceCard(
      onTap: onTap,
      child: Row(
        children: [
          AppIcon.list(
            selected ? AppIcons.check : AppIcons.wallet,
            color: selected ? colors.brandPrimary : colors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.label,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Pay ${MoneyFormatter.format(plan.payAmount)} · '
                  '${AppStrings.virtualBalanceLabel} '
                  '${MoneyFormatter.compact(plan.virtualCredit)}',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (selected)
            AppIcon.list(AppIcons.chevron, color: colors.brandPrimary),
        ],
      ),
    );
  }
}
