import 'package:flutter/material.dart';

import '../api.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/photo.dart';
import 'chat.dart';
import 'discover.dart';
import 'likes.dart';
import 'matches.dart';
import 'preferences.dart';
import 'premium.dart';
import 'profile.dart';
import 'settings.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final openMatch = state.openChatId == null
        ? null
        : state.matchFor(state.openChatId!);
    final Widget content = switch (state.section) {
      Section.discover => const DiscoverScreen(),
      Section.matches =>
        openMatch != null
            ? ChatScreen(key: ValueKey(openMatch.profile.id), match: openMatch)
            : const MatchesScreen(),
      Section.likes => const LikesScreen(),
      Section.profile => const ProfileScreen(),
      Section.preferences => const PreferencesScreen(),
      Section.premium => const PremiumScreen(),
      Section.settings => const SettingsScreen(),
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 1000) {
          return Scaffold(
            body: Row(
              children: [
                const Sidebar(),
                Expanded(child: content),
              ],
            ),
          );
        }
        return Scaffold(
          drawer: const _MobileDrawer(),
          body: SafeArea(
            child: Column(
              children: [
                Builder(
                  builder: (context) => Container(
                    height: 56,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: const BoxDecoration(
                      color: Palette.surface,
                      border: Border(bottom: BorderSide(color: Palette.line)),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Menu',
                          onPressed: () => Scaffold.of(context).openDrawer(),
                          icon: const Icon(Icons.menu_rounded),
                        ),
                        const SizedBox(width: 4),
                        const Wordmark(size: 20),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Settings',
                          onPressed: () => state.go(Section.settings),
                          icon: const Icon(Icons.settings_outlined),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(child: content),
              ],
            ),
          ),
          bottomNavigationBar: NavigationBar(
            backgroundColor: Palette.surface,
            indicatorColor: Palette.accentSoft,
            selectedIndex: switch (state.section) {
              Section.discover => 0,
              Section.likes || Section.premium => 1,
              Section.matches => 2,
              _ => 3,
            },
            onDestinationSelected: (index) => state.go(
              [Section.discover, Section.likes, Section.matches, Section.profile][index],
            ),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.style_outlined), selectedIcon: Icon(Icons.style), label: 'Discover'),
              NavigationDestination(
                icon: Icon(Icons.favorite_border_rounded),
                selectedIcon: Icon(Icons.favorite_rounded),
                label: 'Likes',
              ),
              NavigationDestination(
                icon: Icon(Icons.chat_bubble_outline_rounded),
                selectedIcon: Icon(Icons.chat_bubble_rounded),
                label: 'Matches',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final me = state.me!;
    return Container(
      width: 312,
      decoration: const BoxDecoration(
        color: Palette.surface,
        border: Border(right: BorderSide(color: Palette.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(28, 30, 28, 26),
            child: Wordmark(size: 24),
          ),
          _NavItem(icon: Icons.style_outlined, label: 'Discover', section: Section.discover),
          _NavItem(
            icon: Icons.favorite_border_rounded,
            label: 'Likes you',
            section: Section.likes,
            badge: state.likes.length,
          ),
          _NavItem(
            icon: Icons.chat_bubble_outline_rounded,
            label: 'Matches',
            section: Section.matches,
            badge: state.matches.length,
          ),
          _NavItem(icon: Icons.person_outline_rounded, label: 'Your profile', section: Section.profile),
          _NavItem(icon: Icons.tune_rounded, label: 'Preferences', section: Section.preferences),
          _NavItem(icon: Icons.settings_outlined, label: 'Settings', section: Section.settings),
          const Padding(padding: EdgeInsets.fromLTRB(28, 18, 28, 0), child: Divider(height: 1)),
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 22, 28, 10),
            child: Text(
              'CONVERSATIONS',
              style: body(
                11,
                weight: FontWeight.w600,
                color: Palette.muted,
              ).copyWith(letterSpacing: 1.1),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              children: [
                for (final match in state.matches)
                  _ConversationRow(match: match),
              ],
            ),
          ),
          if (!me.isPaid) const _PremiumCard(),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
            child: Row(
              children: [
                Avatar(me.mainPhoto, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        me.firstName,
                        style: body(14, weight: FontWeight.w600),
                      ),
                      Text(
                        me.isPaid ? 'DumbDate ${me.plan == 'plus' ? 'Plus' : 'Premium'}' : 'Free plan',
                        style: body(12, color: Palette.muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Sign out',
                  onPressed: state.signOut,
                  icon: const Icon(
                    Icons.logout_rounded,
                    size: 20,
                    color: Palette.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileDrawer extends StatelessWidget {
  const _MobileDrawer();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final me = state.me!;
    void go(Section section) {
      Navigator.pop(context);
      state.go(section);
    }

    final items = [
      (Icons.style_outlined, 'Discover', Section.discover),
      (Icons.favorite_border_rounded, 'Likes you', Section.likes),
      (Icons.chat_bubble_outline_rounded, 'Matches', Section.matches),
      (Icons.person_outline_rounded, 'Your profile', Section.profile),
      (Icons.tune_rounded, 'Preferences', Section.preferences),
      (Icons.workspace_premium_outlined, 'Premium', Section.premium),
      (Icons.settings_outlined, 'Settings', Section.settings),
    ];
    return Drawer(
      backgroundColor: Palette.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(padding: EdgeInsets.fromLTRB(24, 24, 24, 20), child: Wordmark(size: 22)),
            for (final (icon, label, section) in items)
              ListTile(
                leading: Icon(icon, color: state.section == section ? Palette.ink : Palette.inkSoft),
                title: Text(
                  label,
                  style: body(15.5, weight: state.section == section ? FontWeight.w700 : FontWeight.w500),
                ),
                selected: state.section == section,
                selectedTileColor: Palette.paper,
                onTap: () => go(section),
              ),
            const Spacer(),
            const Divider(height: 1),
            ListTile(
              leading: Avatar(me.mainPhoto, size: 36),
              title: Text(me.firstName, style: body(15, weight: FontWeight.w600)),
              subtitle: Text(me.isPaid ? 'Premium' : 'Free plan', style: body(12.5, color: Palette.muted)),
              trailing: IconButton(
                tooltip: 'Log out',
                onPressed: () {
                  Navigator.pop(context);
                  state.signOut();
                },
                icon: const Icon(Icons.logout_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _PremiumCard extends StatelessWidget {
  const _PremiumCard();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Palette.ink, borderRadius: BorderRadius.circular(20)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.bolt_rounded, color: Palette.accentOnDark, size: 20),
            const SizedBox(width: 6),
            Text('DumbDate Premium', style: body(13, weight: FontWeight.w700, color: Palette.accentOnDark)),
          ]),
          const SizedBox(height: 8),
          Text('${state.likes.length} people already like you.',
              style: display(17, weight: FontWeight.w600, color: Colors.white, height: 1.25)),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => state.go(Section.premium),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Palette.ink,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text('Upgrade', style: body(14, weight: FontWeight.w700)),
            ),
          ),
        ]),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.section,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final Section section;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final selected = state.section == section;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      child: Material(
        color: selected ? Palette.paper : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => state.go(section),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 21,
                  color: selected ? Palette.ink : Palette.inkSoft,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: body(
                      15,
                      weight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (badge > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Palette.accent,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '$badge',
                      style: body(12, weight: FontWeight.w700, color: Colors.white),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConversationRow extends StatelessWidget {
  const _ConversationRow({required this.match});

  final Match match;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final selected = state.openChatId == match.profile.id;
    final lastMessage = match.lastMessage;
    final preview = lastMessage == null
        ? 'New match. Say hello.'
        : '${lastMessage.fromId == state.me!.id ? 'You: ' : ''}${lastMessage.text}';
    return Material(
      color: selected ? Palette.paper : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => state.openChat(match.profile.id),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Avatar(
                match.profile.mainPhoto,
                size: 46,
                ring: lastMessage == null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            match.profile.firstName,
                            style: body(14.5, weight: FontWeight.w600),
                          ),
                        ),
                        if (lastMessage != null)
                          Text(
                            shortTime(lastMessage.sentAt),
                            style: body(11.5, color: Palette.muted),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      preview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: body(13, color: Palette.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String shortTime(DateTime time) {
  final difference = DateTime.now().difference(time);
  if (difference.inMinutes < 1) return 'now';
  if (difference.inMinutes < 60) return '${difference.inMinutes}m';
  if (difference.inHours < 24) return '${difference.inHours}h';
  return '${difference.inDays}d';
}
