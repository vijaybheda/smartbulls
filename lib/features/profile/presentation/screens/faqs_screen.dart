import 'package:flutter/material.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/core/constants/app_strings.dart';
import 'package:smartbulls/core/extensions/theme_context.dart';
import 'package:smartbulls/shared/ui/motion/app_motion.dart';
import 'package:smartbulls/shared/ui/molecules/surface_card.dart';
import 'package:smartbulls/shared/ui/molecules/search_field.dart';
import 'package:smartbulls/shared/ui/organisms/sb_scaffold.dart';

class FaqsScreen extends StatefulWidget {
  const FaqsScreen({super.key});

  @override
  State<FaqsScreen> createState() => _FaqsScreenState();
}

class _FaqEntry {
  const _FaqEntry({required this.question, required this.answer});
  final String question;
  final String answer;
}

class _FaqCategory {
  const _FaqCategory({required this.title, required this.entries});
  final String title;
  final List<_FaqEntry> entries;
}

class _FaqsScreenState extends State<FaqsScreen> {
  String _query = '';

  static const _categories = <_FaqCategory>[
    _FaqCategory(
      title: AppStrings.faqAbout,
      entries: [
        _FaqEntry(
          question: 'What is SmartBulls?',
          answer: 'SmartBulls is a learning and paper-trading app for Indian markets.',
        ),
        _FaqEntry(
          question: 'Is real money used?',
          answer: 'No. All trading uses virtual capital for practice only.',
        ),
      ],
    ),
    _FaqCategory(
      title: AppStrings.faqLogin,
      entries: [
        _FaqEntry(
          question: 'How do I sign up?',
          answer:
              'Enter your mobile number, verify OTP, and set a 4-digit PIN.',
        ),
        _FaqEntry(
          question: 'Can I use a referral code?',
          answer:
              'Yes. Enter an optional refer code on the mobile entry screen.',
        ),
      ],
    ),
    _FaqCategory(
      title: AppStrings.faqTrading,
      entries: [
        _FaqEntry(
          question: 'Which segments can I trade?',
          answer:
              'Equity, F&O, and Crypto watchlists are available in Markets.',
        ),
      ],
    ),
    _FaqCategory(
      title: AppStrings.faqTerminal,
      entries: [
        _FaqEntry(
          question: 'What is the contest terminal?',
          answer: 'PracTests use isolated virtual balance so contest trades do not affect your main wallet.',
        ),
        _FaqEntry(
          question: 'Can I pause live quotes?',
          answer:
              'Quotes pause when the app is backgrounded and resume on return.',
        ),
      ],
    ),
    _FaqCategory(
      title: AppStrings.faqTopUp,
      entries: [
        _FaqEntry(
          question: 'How do top-ups work?',
          answer: 'Choose a plan, pay the listed amount, and virtual balance is credited instantly.',
        ),
      ],
    ),
    _FaqCategory(
      title: AppStrings.faqAccount,
      entries: [
        _FaqEntry(
          question: 'How do I change my PIN?',
          answer: 'Open Account Details and tap Change 4-Digit PIN.',
        ),
        _FaqEntry(
          question: 'How do I contact support?',
          answer: 'Use the Support screen from your profile menu.',
        ),
      ],
    ),
  ];

  bool _matches(_FaqCategory category) {
    if (_query.isEmpty) return true;
    final q = _query.toLowerCase();
    if (category.title.toLowerCase().contains(q)) return true;
    for (final entry in category.entries) {
      if (entry.question.toLowerCase().contains(q) ||
          entry.answer.toLowerCase().contains(q)) {
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final visible = _categories.where(_matches).toList();

    return SbScaffold(
      title: AppStrings.faqs,
      showBack: true,
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          SearchField(
            hint: AppStrings.searchFaqs,
            onChanged: (value) => setState(() => _query = value.trim()),
          ).animatedEntrance(context),
          const SizedBox(height: AppSpacing.lg),
          for (var i = 0; i < visible.length; i++) ...[
            SurfaceCard(
              padding: EdgeInsets.zero,
              child: Theme(
                data: context.theme.copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: AppSpacing.page,
                  title: Text(
                    visible[i].title,
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  children: [
                    for (final entry in visible[i].entries)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          0,
                          AppSpacing.lg,
                          AppSpacing.md,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.question,
                              style: context.textTheme.titleSmall,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              entry.answer,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ).animatedEntrance(context, delayMs: AppMotion.stagger(i)),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}
