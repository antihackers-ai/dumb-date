import 'dart:ui';

import 'package:flutter/material.dart';

import '../api.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/photo.dart';
import '../widgets/profile_details.dart';

class LikesScreen extends StatelessWidget {
  const LikesScreen({super.key});

  Future<void> decide(
    BuildContext context,
    Profile profile,
    bool like, {
    LikedItem? item,
    String comment = '',
  }) async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final matched = await state.api.swipe(
      profile.id,
      like: like,
      item: item?.label,
      comment: comment,
    );
    await state.refresh();
    if (matched) {
      messenger.showSnackBar(
        SnackBar(
          content: Text("It's a match with ${profile.firstName}."),
          action: SnackBarAction(
            label: 'Say hi',
            onPressed: () => state.openChat(profile.id),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final me = state.me!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final padding = wide ? 48.0 : 16.0;
        final columns = (constraints.maxWidth / 300).floor().clamp(1, 3);
        return ListView(
          padding: EdgeInsets.fromLTRB(padding, wide ? 34 : 18, padding, 48),
          children: [
            Text(
              'Likes you',
              style: display(wide ? 40 : 30, weight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              state.likes.isEmpty
                  ? 'No new likes yet. A great first prompt helps.'
                  : '${state.likes.length} people liked something on your profile. Like them back to match.',
              style: body(15, color: Palette.muted),
            ),
            const SizedBox(height: 28),
            if (!me.isPaid && state.likes.isNotEmpty) ...[
              _UpgradeBanner(count: state.likes.length),
              const SizedBox(height: 24),
            ],
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final profile in state.likes)
                  SizedBox(
                    width:
                        (constraints.maxWidth -
                            padding * 2 -
                            16 * (columns - 1)) /
                        columns,
                    child: _LikeCard(
                      profile: profile,
                      me: me,
                      locked: !me.isPaid,
                      onOpen: () => me.isPaid
                          ? showProfilePage(
                              context,
                              profile,
                              onDecide: (like, {item, comment = ''}) => decide(
                                context,
                                profile,
                                like,
                                item: item,
                                comment: comment,
                              ),
                            )
                          : state.go(Section.premium),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _UpgradeBanner extends StatelessWidget {
  const _UpgradeBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(28, 24, 24, 24),
      decoration: BoxDecoration(
        color: Palette.accentSoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Flex(
        direction: MediaQuery.sizeOf(context).width < 700 ? Axis.vertical : Axis.horizontal,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            fit: FlexFit.loose,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'See everyone who likes you',
                  style: display(26, weight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text(
                  'Premium shows all $count of them, with what they liked and what they said, so you can match in one tap.',
                  style: body(15, color: Palette.inkSoft, height: 1.45),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20, height: 16),
          PillButton(
            label: 'Get Premium',
            onPressed: () => AppScope.read(context).go(Section.premium),
          ),
        ],
      ),
    );
  }
}

class _LikeCard extends StatelessWidget {
  const _LikeCard({
    required this.profile,
    required this.me,
    required this.locked,
    required this.onOpen,
  });

  final Profile profile;
  final Profile me;
  final bool locked;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final parts = profile.likedItem.split(':');
    final index = parts.length == 2 ? int.tryParse(parts[1]) ?? 0 : 0;
    final likedPrompt = parts.first == 'prompt' && index < me.prompts.length
        ? me.prompts[index]
        : null;
    final likedPhoto = parts.first == 'photo' && index < me.photos.length
        ? me.photos[index]
        : null;
    final likedWhat = likedPrompt != null
        ? 'Liked your prompt'
        : (likedPhoto != null ? 'Liked your photo' : 'Liked you');
    final photo = Photo(profile.mainPhoto, alignment: const Alignment(0, -0.4));

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onOpen,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Palette.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Palette.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                likedWhat,
                style: body(13, weight: FontWeight.w600, color: Palette.muted),
              ),
              const SizedBox(height: 8),
              if (likedPrompt != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Palette.paper,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    likedPrompt.answer,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: display(16, weight: FontWeight.w500),
                  ),
                )
              else if (likedPhoto != null)
                SizedBox(
                  height: 64,
                  width: 52,
                  child: Photo(
                    likedPhoto,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              if (profile.likeComment.isNotEmpty && !locked) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Palette.accentSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    profile.likeComment,
                    style: body(14, color: Palette.ink, height: 1.35),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              AspectRatio(
                aspectRatio: 4 / 5,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      locked
                          ? ImageFiltered(
                              imageFilter: ImageFilter.blur(
                                sigmaX: 24,
                                sigmaY: 24,
                              ),
                              child: photo,
                            )
                          : photo,
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0.6, 1],
                            colors: [Color(0x00000000), Color(0xA6000000)],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 14,
                        child: locked
                            ? Row(
                                children: [
                                  const Icon(
                                    Icons.lock_rounded,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Upgrade to see who',
                                    style: body(
                                      14,
                                      weight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${profile.firstName}, ${profile.age}',
                                    style: display(
                                      22,
                                      weight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    profile.distanceLabel,
                                    style: body(
                                      13,
                                      color: Colors.white.withValues(
                                        alpha: 0.85,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
