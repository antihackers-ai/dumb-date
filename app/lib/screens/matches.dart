import 'package:flutter/material.dart';

import '../api.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/photo.dart';
import 'shell.dart';

class MatchesScreen extends StatelessWidget {
  const MatchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final fresh = state.matches
        .where((match) => match.lastMessage == null)
        .toList();
    final talking = state.matches
        .where((match) => match.lastMessage != null)
        .toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final padding = wide ? 48.0 : 20.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(padding, wide ? 34 : 18, padding, 48),
          children: [
            Text(
              'Matches',
              style: display(wide ? 40 : 30, weight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              state.matches.isEmpty
                  ? 'Like a few profiles and your matches will land here.'
                  : 'They liked you back. Your move.',
              style: body(15, color: Palette.muted),
            ),
            const SizedBox(height: 30),
            if (fresh.isNotEmpty) ...[
              _label('NEW MATCHES'),
              const SizedBox(height: 14),
              SizedBox(
                height: 250,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: fresh.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 14),
                  itemBuilder: (context, index) =>
                      _NewMatchTile(match: fresh[index]),
                ),
              ),
              const SizedBox(height: 34),
            ],
            if (talking.isNotEmpty) ...[
              _label('CONVERSATIONS'),
              const SizedBox(height: 14),
              Container(
                decoration: BoxDecoration(
                  color: Palette.surface,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    for (final match in talking) ...[
                      if (match != talking.first)
                        const Divider(height: 1, indent: 92),
                      _ConversationTile(match: match, myId: state.me!.id),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _label(String text) => Text(
    text,
    style: body(
      11.5,
      weight: FontWeight.w600,
      color: Palette.muted,
    ).copyWith(letterSpacing: 1.1),
  );
}

class _NewMatchTile extends StatelessWidget {
  const _NewMatchTile({required this.match});

  final Match match;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => AppScope.read(context).openChat(match.profile.id),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: SizedBox(
          width: 180,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Photo(
                  match.profile.mainPhoto,
                  alignment: const Alignment(0, -0.4),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.5, 1],
                      colors: [Color(0x00000000), Color(0xB3000000)],
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  bottom: 14,
                  child: Text(
                    '${match.profile.firstName}, ${match.profile.age}',
                    style: display(
                      19,
                      weight: FontWeight.w700,
                      color: Colors.white,
                    ),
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

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.match, required this.myId});

  final Match match;
  final int myId;

  @override
  Widget build(BuildContext context) {
    final lastMessage = match.lastMessage!;
    final theirTurn = lastMessage.fromId == myId;
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () => AppScope.read(context).openChat(match.profile.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Avatar(match.profile.mainPhoto, size: 56),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        match.profile.firstName,
                        style: body(16, weight: FontWeight.w700),
                      ),
                      const SizedBox(width: 10),
                      if (!theirTurn)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Palette.accentSoft,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            'Your turn',
                            style: body(
                              11.5,
                              weight: FontWeight.w700,
                              color: Palette.accent,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${theirTurn ? 'You: ' : ''}${lastMessage.text}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: body(14, color: Palette.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              shortTime(lastMessage.sentAt),
              style: body(12.5, color: Palette.muted),
            ),
          ],
        ),
      ),
    );
  }
}
