import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import 'preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const notificationLabels = {
    'newMatches': ('New matches', 'When someone likes you back'),
    'messages': ('Messages', 'When a match sends you a message'),
    'likes': ('Likes', 'When someone new likes your profile'),
    'productNews': (
      'Tips and news',
      'Occasional dating tips and product updates',
    ),
  };

  Future<void> toggle(String name, bool value) async {
    final state = AppScope.read(context);
    state.updateMe(
      await state.api.updatePreferences({
        'notifications': {name: value},
      }),
    );
  }

  void notInSample(String what) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$what is turned off in this sample.')),
    );
  }

  Future<void> openSitePage(String path) =>
      launchUrl(Uri.base.resolve(path), webOnlyWindowName: '_self');

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final me = state.me!;
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final padding = wide ? 48.0 : 20.0;
    return ListView(
      padding: EdgeInsets.fromLTRB(padding, wide ? 34 : 18, padding, 48),
      children: [
        const PageHeader(
          title: 'Settings',
          subtitle: 'Your account, notifications and privacy.',
        ),
        Align(
 alignment: Alignment.topLeft,
 child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              SettingsCard(
                title: 'Account',
                children: [
                  _row(
                    Icons.mail_outline_rounded,
                    'Email',
                    me.email ?? '',
                    onTap: () => notInSample('Changing your email'),
                  ),
                  _row(
                    Icons.phone_iphone_rounded,
                    'Phone',
                    'Not added',
                    onTap: () => notInSample('Adding a phone number'),
                  ),
                  _row(
                    Icons.key_outlined,
                    'Password',
                    'Last changed 3 months ago',
                    onTap: () => notInSample('Changing your password'),
                  ),
                  _row(
                    Icons.workspace_premium_outlined,
                    'Plan',
                    me.isPaid
                        ? 'DumbDate ${me.plan == 'plus' ? 'Plus' : 'Premium'}'
                        : 'Free',
                    onTap: () => state.go(Section.premium),
                  ),
                ],
              ),
              SettingsCard(
                title: 'Notifications',
                children: [
                  for (final entry in notificationLabels.entries)
                    SwitchListTile(
                      value: me.notifications[entry.key] as bool? ?? false,
                      onChanged: (value) => toggle(entry.key, value),
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: Palette.accent,
                      activeTrackColor: Palette.ink,
                      title: Text(
                        entry.value.$1,
                        style: body(15, weight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        entry.value.$2,
                        style: body(13.5, color: Palette.muted),
                      ),
                    ),
                ],
              ),
              SettingsCard(
                title: 'Privacy and safety',
                children: [
                  _row(
                    Icons.verified_outlined,
                    'Photo verification',
                    'Get a blue check on your profile',
                    onTap: () => notInSample('Photo verification'),
                  ),
                  _row(
                    Icons.block_rounded,
                    'Blocked people',
                    'Manage who you have blocked',
                    onTap: () => notInSample('The blocked list'),
                  ),
                  _row(
                    Icons.shield_outlined,
                    'Safety center',
                    'Tips for meeting someone new',
                    onTap: () => openSitePage('/safety'),
                  ),
                  _row(
                    Icons.download_outlined,
                    'Download my data',
                    'A copy of everything we store about you',
                    onTap: () => notInSample('Data export'),
                  ),
                ],
              ),
              SettingsCard(
                title: 'Help',
                children: [
                  _row(
                    Icons.help_outline_rounded,
                    'Help center',
                    'Answers to common questions',
                    onTap: () => openSitePage('/help'),
                  ),
                  _row(
                    Icons.description_outlined,
                    'Terms and privacy',
                    'How DumbDate works and what we collect',
                    onTap: () => openSitePage('/help'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  PillButton(
                    label: 'Log out',
                    icon: Icons.logout_rounded,
                    background: Palette.surface,
                    foreground: Palette.ink,
                    onPressed: state.signOut,
                  ),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: () => notInSample('Deleting your account'),
                    child: Text(
                      'Delete account',
                      style: body(
                        14.5,
                        weight: FontWeight.w600,
                        color: const Color(0xFFB3261E),
                      ),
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

  Widget _row(
    IconData icon,
    String title,
    String value, {
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            Icon(icon, size: 21, color: Palette.inkSoft),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: body(15, weight: FontWeight.w600)),
                  Text(value, style: body(13.5, color: Palette.muted)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Palette.muted),
          ],
        ),
      ),
    );
  }
}
