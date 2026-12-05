import 'package:flutter/material.dart';

import '../api.dart';
import '../state.dart';
import '../theme.dart';
import 'photo.dart';

class LikedItem {
  const LikedItem.photo(this.index, this.photoUrl) : prompt = null;
  const LikedItem.prompt(this.index, this.prompt) : photoUrl = null;

  final int index;
  final String? photoUrl;
  final Prompt? prompt;

  String get label => prompt != null ? 'prompt:$index' : 'photo:$index';
}

class PromptCard extends StatelessWidget {
  const PromptCard({super.key, required this.prompt, this.onLike, this.compact = false});

  final Prompt prompt;
  final VoidCallback? onLike;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(compact ? 20 : 26, compact ? 20 : 28, compact ? 20 : 18, compact ? 22 : 18),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(prompt.prompt, style: body(14, weight: FontWeight.w600, color: Palette.ink)),
          SizedBox(height: compact ? 8 : 14),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(prompt.answer, style: display(compact ? 22 : 30, weight: FontWeight.w500, height: 1.18)),
          ),
          if (onLike != null)
            Align(alignment: Alignment.centerRight, child: HeartButton(onPressed: onLike!))
          else if (!compact)
            const SizedBox(height: 10),
        ],
      ),
    );
  }
}

class HeartButton extends StatelessWidget {
  const HeartButton({super.key, required this.onPressed, this.size = 50});

  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Like',
      child: Material(
        color: Palette.surface,
        shape: const CircleBorder(side: BorderSide(color: Palette.line)),
        elevation: 3,
        shadowColor: Palette.ink.withValues(alpha: 0.25),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(Icons.favorite_border_rounded, size: size * 0.46, color: Palette.accent),
          ),
        ),
      ),
    );
  }
}

class ProfilePhoto extends StatelessWidget {
  const ProfilePhoto({super.key, required this.url, this.onLike});

  final String url;
  final VoidCallback? onLike;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 4 / 5,
      child: Stack(fit: StackFit.expand, children: [
        Photo(url, borderRadius: BorderRadius.circular(18), alignment: const Alignment(0, -0.3)),
        if (onLike != null) Positioned(right: 16, bottom: 16, child: HeartButton(onPressed: onLike!)),
      ]),
    );
  }
}

class BasicsCard extends StatelessWidget {
  const BasicsCard({super.key, required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final facts = <(IconData, String)>[
      (Icons.cake_outlined, '${profile.age}'),
      (Icons.straighten_rounded, profile.height),
      (Icons.near_me_outlined, profile.distanceLabel),
      (Icons.person_outline_rounded, profile.pronouns),
    ];
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            child: Wrap(
              spacing: 22,
              runSpacing: 12,
              children: [
                for (final (icon, label) in facts)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 18, color: Palette.inkSoft),
                      const SizedBox(width: 7),
                      Text(label, style: body(14, weight: FontWeight.w500)),
                    ],
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          _line(Icons.work_outline_rounded, profile.job),
          const Divider(height: 1, indent: 56),
          _line(Icons.school_outlined, profile.school),
          const Divider(height: 1, indent: 56),
          _line(Icons.home_outlined, profile.neighborhood),
        ],
      ),
    );
  }

  Widget _line(IconData icon, String text) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
    child: Row(
      children: [
        Icon(icon, size: 19, color: Palette.inkSoft),
        const SizedBox(width: 15),
        Expanded(
          child: Text(text, style: body(14.5, weight: FontWeight.w500)),
        ),
      ],
    ),
  );
}

class ProfileDetails extends StatelessWidget {
  const ProfileDetails({
    super.key,
    required this.profile,
    this.onLike,
    this.onLikeItem,
    this.onBlock,
    this.onReport,
    this.showFirstPhoto = false,
    this.showHeader = false,
  });

  final Profile profile;
  final VoidCallback? onLike;
  final void Function(LikedItem item)? onLikeItem;
  final VoidCallback? onBlock;
  final VoidCallback? onReport;
  final bool showFirstPhoto;
  final bool showHeader;

  VoidCallback? _likeFor(LikedItem item) {
    if (onLikeItem != null) return () => onLikeItem!(item);
    return onLike;
  }

  @override
  Widget build(BuildContext context) {
    final photoIndexes = [for (var index = showFirstPhoto ? 0 : 1; index < profile.photos.length; index++) index];
    final children = <Widget>[];
    if (showHeader) {
      children.add(Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 2),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(profile.firstName, style: display(40, weight: FontWeight.w600)),
          const SizedBox(height: 4),
          Row(children: [
            if (profile.pronouns.isNotEmpty) Text(profile.pronouns, style: body(14, color: Palette.muted)),
            if (profile.pronouns.isNotEmpty) const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(color: Palette.accentSoft, borderRadius: BorderRadius.circular(99)),
              child: Text('Active today', style: body(12, weight: FontWeight.w600, color: Palette.accent)),
            ),
          ]),
        ]),
      ));
    }
    var promptIndex = 0;
    void addPrompt() {
      if (promptIndex < profile.prompts.length) {
        final index = promptIndex;
        children.add(PromptCard(
          prompt: profile.prompts[index],
          onLike: _likeFor(LikedItem.prompt(index, profile.prompts[index])),
        ));
        promptIndex++;
      }
    }

    for (var position = 0; position < photoIndexes.length; position++) {
      final index = photoIndexes[position];
      children.add(ProfilePhoto(url: profile.photos[index], onLike: _likeFor(LikedItem.photo(index, profile.photos[index]))));
      if (position == 0) {
        addPrompt();
        children.add(BasicsCard(profile: profile));
      } else {
        addPrompt();
      }
    }
    if (photoIndexes.isEmpty) children.add(BasicsCard(profile: profile));
    while (promptIndex < profile.prompts.length) {
      addPrompt();
    }
    if (onBlock != null) {
      children.add(Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        TextButton.icon(
          onPressed: onBlock,
          icon: const Icon(Icons.block_rounded, size: 18, color: Palette.muted),
          label: Text('Block ${profile.firstName}', style: body(14, weight: FontWeight.w600, color: Palette.muted)),
        ),
        if (onReport != null) ...[
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: onReport,
            icon: const Icon(Icons.flag_outlined, size: 18, color: Palette.muted),
            label: Text('Report', style: body(14, weight: FontWeight.w600, color: Palette.muted)),
          ),
        ],
      ]));
    }
    return Column(children: [
      for (final child in children) Padding(padding: const EdgeInsets.only(bottom: 14), child: child),
    ]);
  }
}

class LikeResult {
  const LikeResult(this.comment);

  final String comment;
}

Future<LikeResult?> showLikeSheet(BuildContext context, Profile profile, LikedItem item) {
  final commentController = TextEditingController();
  return showDialog<LikeResult>(
    context: context,
    barrierColor: Palette.ink.withValues(alpha: 0.55),
    builder: (dialogContext) => Dialog(
      backgroundColor: Palette.paper,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: SizedBox(
        width: 420,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(profile.firstName, style: display(26, weight: FontWeight.w600)),
            const SizedBox(height: 14),
            if (item.photoUrl != null)
              SizedBox(
                height: 300,
                child: Photo(item.photoUrl!, borderRadius: BorderRadius.circular(16), alignment: const Alignment(0, -0.3)),
              )
            else
              PromptCard(prompt: item.prompt!, compact: true),
            const SizedBox(height: 14),
            TextField(
              controller: commentController,
              autofocus: true,
              maxLength: 140,
              decoration: const InputDecoration(hintText: 'Add a comment', counterText: ''),
              onSubmitted: (_) => Navigator.pop(dialogContext, LikeResult(commentController.text.trim())),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(dialogContext, LikeResult(commentController.text.trim())),
                style: FilledButton.styleFrom(
                  backgroundColor: Palette.accent,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                child: Text('Send like', style: body(15, weight: FontWeight.w700, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text('Cancel', style: body(14.5, weight: FontWeight.w600)),
              ),
            ),
          ]),
        ),
      ),
    ),
  );
}

Future<bool> confirmBlock(BuildContext context, Profile profile) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Palette.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text('Block ${profile.firstName}?', style: display(24)),
      content: SizedBox(
        width: 380,
        child: Text(
          "They won't see your profile or be able to message you. They won't be told you blocked them.",
          style: body(15, color: Palette.inkSoft, height: 1.45),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('Cancel', style: body(15, weight: FontWeight.w600)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Palette.ink,
            shape: const StadiumBorder(),
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(
            'Block',
            style: body(15, weight: FontWeight.w600, color: Colors.white),
          ),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

const reportReasons = {
  'fake': 'Fake profile or scam',
  'inappropriate': 'Inappropriate photos or messages',
  'harassment': 'Harassment or threats',
  'underage': 'Might be under 18',
  'other': 'Something else',
};

Future<bool> reportProfile(BuildContext context, Profile profile) async {
  var reason = 'fake';
  final detailsController = TextEditingController();
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        backgroundColor: Palette.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Report ${profile.firstName}', style: display(24)),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "We won't tell them. Reporting also blocks them.",
                style: body(14.5, color: Palette.inkSoft),
              ),
              const SizedBox(height: 12),
              RadioGroup<String>(
                groupValue: reason,
                onChanged: (value) =>
                    setDialogState(() => reason = value ?? reason),
                child: Column(
                  children: [
                    for (final entry in reportReasons.entries)
                      RadioListTile<String>(
                        value: entry.key,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        activeColor: Palette.ink,
                        title: Text(
                          entry.value,
                          style: body(14.5, weight: FontWeight.w500),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: detailsController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Anything else we should know? (optional)',
                ),
              ),
            ],
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: body(15, weight: FontWeight.w600)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Palette.ink,
              shape: const StadiumBorder(),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Send report',
              style: body(15, weight: FontWeight.w600, color: Colors.white),
            ),
          ),
        ],
      ),
    ),
  );
  if (confirmed != true || !context.mounted) return false;
  await AppScope.read(
    context,
  ).report(profile.id, reason, detailsController.text);
  return true;
}

Future<void> showProfilePage(
  BuildContext context,
  Profile profile, {
  Future<void> Function(bool like, {LikedItem? item, String comment})? onDecide,
}) {
  return Navigator.of(context).push(MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (pageContext) => ProfilePage(profile: profile, onDecide: onDecide),
  ));
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.profile, this.onDecide});

  final Profile profile;
  final Future<void> Function(bool like, {LikedItem? item, String comment})? onDecide;

  @override
  Widget build(BuildContext context) {
    Future<void> like(LikedItem item) async {
      final result = await showLikeSheet(context, profile, item);
      if (result == null || !context.mounted) return;
      Navigator.pop(context);
      await onDecide?.call(true, item: item, comment: result.comment);
    }

    Future<void> pass() async {
      Navigator.pop(context);
      await onDecide?.call(false);
    }

    Future<void> block() async {
      if (!await confirmBlock(context, profile) || !context.mounted) return;
      await AppScope.read(context).block(profile.id);
      if (context.mounted) Navigator.pop(context);
    }

    Future<void> report() async {
      if (await reportProfile(context, profile) && context.mounted) Navigator.pop(context);
    }

    return Scaffold(
      backgroundColor: Palette.paper,
      body: Stack(children: [
        ListView(padding: const EdgeInsets.fromLTRB(16, 28, 16, 120), children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ProfileDetails(
                profile: profile,
                showHeader: true,
                showFirstPhoto: true,
                onLikeItem: onDecide == null ? null : like,
                onBlock: block,
                onReport: report,
              ),
            ),
          ),
        ]),
        Positioned(
          top: 20,
          right: 20,
          child: Material(
            color: Palette.surface,
            shape: const CircleBorder(side: BorderSide(color: Palette.line)),
            child: IconButton(tooltip: 'Close', onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
          ),
        ),
        if (onDecide != null) Positioned(left: 28, bottom: 28, child: PassButton(onPressed: pass)),
      ]),
    );
  }
}

class PassButton extends StatelessWidget {
  const PassButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Pass',
      child: Material(
        color: Palette.surface,
        shape: const CircleBorder(side: BorderSide(color: Palette.line)),
        elevation: 6,
        shadowColor: Palette.ink.withValues(alpha: 0.3),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: const SizedBox(width: 64, height: 64, child: Icon(Icons.close_rounded, size: 30, color: Palette.ink)),
        ),
      ),
    );
  }
}
