import 'package:flutter/material.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/photo.dart';
import 'preferences.dart';

class Plan {
  const Plan(this.id, this.name, this.price, this.tagline, this.features);

  final String id;
  final String name;
  final String price;
  final String tagline;
  final List<String> features;
}

const plans = [
  Plan('free', 'Free', r'$0', 'Everything you need to meet someone.', [
    '8 likes a day',
    'Unlimited messages with matches',
    'Prompts, photos and voice notes',
    'Block and report',
  ]),
  Plan('plus', 'Plus', r'$14.99', 'For people who know what they want.', [
    'Unlimited likes',
    'Set age, height and distance dealbreakers',
    'Rewind your last pass',
    'Two profile boosts a month',
  ]),
  Plan('premium', 'Premium', r'$29.99', 'Skip the line. Meet people faster.', [
    'Everything in Plus',
    'See everyone who likes you',
    'Priority placement in Discover',
    'Send a note with every like',
    'Weekly standouts picked for you',
  ]),
];

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  String? busyPlan;

  Future<void> choose(String plan) async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => busyPlan = plan);
    try {
      state.updateMe(await state.api.choosePlan(plan));
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            plan == 'free'
                ? "You're on the free plan."
                : "You're on ${plan == 'plus' ? 'Plus' : 'Premium'}. Sample only: nothing was charged.",
          ),
        ),
      );
      if (plan != 'free') state.go(Section.likes);
    } finally {
      if (mounted) setState(() => busyPlan = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final me = state.me!;
    final wide = MediaQuery.sizeOf(context).width >= 1100;
    final padding = wide ? 48.0 : 20.0;
    return ListView(
      padding: EdgeInsets.fromLTRB(padding, wide ? 34 : 18, padding, 48),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: SizedBox(
            height: wide ? 300 : 360,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const Photo(
                  'images/photos/campaign-premium.jpg',
                  alignment: Alignment(0, -0.2),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xD9000000), Color(0x00000000)],
                      stops: [0.05, 0.75],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Palette.accent,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          'DUMBDATE PREMIUM',
                          style: body(
                            11.5,
                            weight: FontWeight.w800,
                            color: Colors.white,
                          ).copyWith(letterSpacing: 1),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Less waiting.\nMore first dates.',
                        style: display(
                          wide ? 48 : 34,
                          weight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.02,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${state.likes.length} people already like you. Premium shows you who.',
                        style: body(
                          16,
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        Flex(
          direction: wide ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final plan in plans) ...[
              if (plan != plans.first) const SizedBox(width: 16, height: 16),
              wide
                  ? Expanded(child: _planCard(plan, me.plan))
                  : _planCard(plan, me.plan),
            ],
          ],
        ),
        const SizedBox(height: 18),
        Text(
          'Prices are per month, billed monthly. Cancel any time in Settings. This is a sample: choosing a plan never charges anything.',
          style: body(13, color: Palette.muted),
        ),
        const SizedBox(height: 30),
        Align(
 alignment: Alignment.topLeft,
 child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: SettingsCard(
            title: 'Questions',
            children: [
              for (final (question, answer) in [
                (
                  'Can I cancel any time?',
                  'Yes. Your plan stays on until the end of the month you paid for.',
                ),
                (
                  'Do my matches know I upgraded?',
                  'No. Nobody sees which plan you are on.',
                ),
                (
                  'What happens to my likes if I cancel?',
                  'Your matches and conversations stay. The Likes you grid blurs again.',
                ),
              ])
                Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: const EdgeInsets.only(bottom: 14),
                    expandedAlignment: Alignment.centerLeft,
                    title: Text(
                      question,
                      style: body(15, weight: FontWeight.w600),
                    ),
                    children: [
                      Text(
                        answer,
                        style: body(14.5, color: Palette.inkSoft, height: 1.5),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
),
      ],
    );
  }

  Widget _planCard(Plan plan, String currentPlan) {
    final featured = plan.id == 'premium';
    final current = plan.id == currentPlan;
    final foreground = featured ? Colors.white : Palette.ink;
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: featured ? Palette.ink : Palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: featured ? Palette.ink : Palette.line),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(plan.name, style: display(24, weight: FontWeight.w800, color: foreground)),
          const Spacer(),
          if (featured)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: Palette.accentOnDark, borderRadius: BorderRadius.circular(99)),
              child: Text('Most popular', style: body(12, weight: FontWeight.w700)),
            ),
        ]),
        const SizedBox(height: 6),
        Text(plan.tagline, style: body(14, color: featured ? Colors.white70 : Palette.muted)),
        const SizedBox(height: 20),
        Text.rich(TextSpan(children: [
          TextSpan(text: plan.price, style: display(40, weight: FontWeight.w800, color: foreground)),
          TextSpan(text: plan.id == 'free' ? '' : ' / month', style: body(14, color: featured ? Colors.white70 : Palette.muted)),
        ])),
        const SizedBox(height: 20),
        for (final feature in plan.features)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.check_rounded, size: 19, color: featured ? Palette.accentOnDark : Palette.ink),
              const SizedBox(width: 10),
              Expanded(child: Text(feature, style: body(14.5, color: foreground, height: 1.35))),
            ]),
          ),
        const SizedBox(height: 14),
        PillButton(
          label: current ? 'Your plan' : (plan.id == 'free' ? 'Switch to Free' : 'Get ${plan.name}'),
          expand: true,
          busy: busyPlan == plan.id,
          background: featured ? Colors.white : (current ? Palette.paper : Palette.ink),
          foreground: featured ? Palette.ink : (current ? Palette.muted : Colors.white),
          onPressed: current ? null : () => choose(plan.id),
        ),
      ]),
    );
  }
}
