import 'package:flutter/material.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets/brand.dart';

class SettingsCard extends StatelessWidget {
  const SettingsCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 14),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: display(19, weight: FontWeight.w700)),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, style: body(14, color: Palette.muted)),
          ],
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 1000;
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: display(wide ? 40 : 30, weight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(subtitle, style: body(15, color: Palette.muted)),
      ],
    );
    if (width < 700) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            titleBlock,
            if (trailing != null) ...[const SizedBox(height: 16), trailing!],
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [Expanded(child: titleBlock), ?trailing],
      ),
    );
  }
}

class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({super.key});

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  late RangeValues ages;
  late double distance;
  late String interestedIn;
  late bool paused;
  bool saving = false;
  bool dirty = false;

  @override
  void initState() {
    super.initState();
    final preferences = AppScope.read(context).me!.preferences;
    ages = RangeValues(
      (preferences['minimumAge'] as num? ?? 24).toDouble(),
      (preferences['maximumAge'] as num? ?? 40).toDouble(),
    );
    distance = (preferences['maximumDistanceKilometers'] as num? ?? 10)
        .toDouble();
    interestedIn = preferences['interestedIn'] as String? ?? 'everyone';
    paused = preferences['paused'] as bool? ?? false;
  }

  void change(VoidCallback update) => setState(() {
    update();
    dirty = true;
  });

  Future<void> save() async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => saving = true);
    try {
      state.updateMe(
        await state.api.updatePreferences({
          'minimumAge': ages.start.round(),
          'maximumAge': ages.end.round(),
          'maximumDistanceKilometers': distance.round(),
          'interestedIn': interestedIn,
          'paused': paused,
        }),
      );
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Preferences saved. Discover will update right away.'),
        ),
      );
      setState(() => dirty = false);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final padding = wide ? 48.0 : 20.0;
    final sliderTheme = SliderThemeData(
      activeTrackColor: Palette.ink,
      inactiveTrackColor: Palette.line,
      thumbColor: Palette.ink,
      overlayColor: Palette.ink.withValues(alpha: 0.08),
      trackHeight: 3,
      rangeThumbShape: const RoundRangeSliderThumbShape(enabledThumbRadius: 11),
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 11),
      showValueIndicator: ShowValueIndicator.never,
    );
    return ListView(
      padding: EdgeInsets.fromLTRB(padding, wide ? 34 : 18, padding, 48),
      children: [
        PageHeader(
          title: 'Preferences',
          subtitle: 'Who you see in Discover. Only you can see these.',
          trailing: PillButton(
            label: 'Save changes',
            busy: saving,
            onPressed: dirty ? save : null,
          ),
        ),
        Align(
 alignment: Alignment.topLeft,
 child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              SettingsCard(
                title: "I'm interested in",
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (value, label) in [('women', 'Women'), ('men', 'Men'), ('everyone', 'Everyone')])
                        ChoiceChip(
                          label: Text(label),
                          selected: interestedIn == value,
                          showCheckmark: false,
                          selectedColor: Palette.ink,
                          backgroundColor: Palette.surface,
                          side: const BorderSide(color: Palette.line),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          labelStyle: body(
                            14.5,
                            weight: FontWeight.w600,
                            color: interestedIn == value ? Colors.white : Palette.ink,
                          ),
                          onSelected: (_) => change(() => interestedIn = value),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
              SettingsCard(
                title: 'Age range',
                children: [
                  Text(
                    '${ages.start.round()} to ${ages.end.round()}',
                    style: display(28, weight: FontWeight.w700),
                  ),
                  SliderTheme(
                    data: sliderTheme,
                    child: RangeSlider(
                      values: ages,
                      min: 18,
                      max: 70,
                      onChanged: (values) => change(() => ages = values),
                    ),
                  ),
                ],
              ),
              SettingsCard(
                title: 'Maximum distance',
                children: [
                  Text(
                    '${distance.round()} km',
                    style: display(28, weight: FontWeight.w700),
                  ),
                  SliderTheme(
                    data: sliderTheme,
                    child: Slider(
                      value: distance,
                      min: 1,
                      max: 160,
                      onChanged: (value) => change(() => distance = value),
                    ),
                  ),
                ],
              ),
              SettingsCard(
                title: 'Dealbreakers',
                subtitle: 'Only show people who match these exactly. Premium.',
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final label in [
                        'Height',
                        'Has kids',
                        'Wants kids',
                        'Drinking',
                        'Smoking',
                        'Religion',
                        'Politics',
                      ])
                        Chip(
                          label: Text(
                            label,
                            style: body(13.5, weight: FontWeight.w500),
                          ),
                          avatar: const Icon(
                            Icons.lock_outline_rounded,
                            size: 15,
                          ),
                          backgroundColor: Palette.paper,
                          side: const BorderSide(color: Palette.line),
                          shape: const StadiumBorder(),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
              SettingsCard(
                title: 'Pause my profile',
                children: [
                  SwitchListTile(
                    value: paused,
                    onChanged: (value) => change(() => paused = value),
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: Palette.accent,
                    activeTrackColor: Palette.ink,
                    title: Text(
                      'Hide me from Discover',
                      style: body(15, weight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      "You can still chat with your matches. New people won't see you.",
                      style: body(13.5, color: Palette.muted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
),
      ],
    );
  }
}
