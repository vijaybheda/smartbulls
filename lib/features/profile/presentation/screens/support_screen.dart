import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/shared/ui/atoms/app_icon.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';
import 'package:smartbulls/shared/ui/molecules/primary_button.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';
import 'package:smartbulls/shared/ui/organisms/sb_scaffold.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _subject = TextEditingController();
  final _detail = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    _subject.dispose();
    _detail.dispose();
    super.dispose();
  }

  void _submit() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.ticketSubmitted)),
    );
    _name.clear();
    _mobile.clear();
    _subject.clear();
    _detail.clear();
  }

  void _launchEmail() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${AppStrings.launchEmail}: ${AppStrings.supportEmail}'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SbScaffold(
      title: AppStrings.support,
      showBack: true,
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          SurfaceCard(
            child: Column(
              children: [
                _field(_name, AppStrings.nameHintSupport, AppIcons.user),
                const SizedBox(height: AppSpacing.md),
                _field(_mobile, AppStrings.mobileHintSupport, AppIcons.phone),
                const SizedBox(height: AppSpacing.md),
                _field(_subject, AppStrings.subjectHint, AppIcons.mail),
                const SizedBox(height: AppSpacing.md),
                _field(
                  _detail,
                  AppStrings.detailHint,
                  AppIcons.support,
                  maxLines: 4,
                ),
              ],
            ),
          ).animatedEntrance(context),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: AppStrings.submitTicket,
            tone: ButtonTone.brand,
            onPressed: _submit,
          ).animatedEntrance(context, delayMs: AppMotion.stagger(1)),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: AppStrings.launchEmail,
            onPressed: _launchEmail,
          ).animatedEntrance(context, delayMs: AppMotion.stagger(2)),
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String hint,
    AppIconData icon, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: AppIcon.field(icon),
      ),
    );
  }
}
