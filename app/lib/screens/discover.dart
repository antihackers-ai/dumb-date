import 'package:flutter/material.dart';

import '../api.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/photo.dart';
import '../widgets/profile_details.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final scroller = ScrollController();
  List<Profile> queue = [];
  bool loading = true;
  bool deciding = false;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    scroller.dispose();
    super.dispose();
  }

  Future<void> load() async {
    try {
      final profiles = await AppScope.read(context).api.discover();
      if (mounted) {
        setState(() {
          queue = profiles;
          loading = false;
        });
      }
    } catch (exception) {
      if (mounted) {
        setState(() {
          error = exception.toString();
          loading = false;
        });
      }
    }
  }

  Future<void> like(LikedItem item) async {
    final profile = queue.first;
    final result = await showLikeSheet(context, profile, item);
    if (result == null) return;
    await decide(like: true, item: item.label, comment: result.comment);
  }

  Future<void> decide({
    required bool like,
    String? item,
    String? comment,
  }) async {
    if (queue.isEmpty || deciding) return;
    final profile = queue.first;
    setState(() => deciding = true);
    final state = AppScope.read(context);
    try {
      final matched = await state.api.swipe(
        profile.id,
        like: like,
        item: item,
        comment: comment,
      );
      setState(() => queue.removeAt(0));
      if (scroller.hasClients) scroller.jumpTo(0);
      if (matched) {
        await state.refresh();
        if (mounted) showMatch(profile);
      } else if (like && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Like sent to ${profile.firstName}.'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (exception) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(exception.toString())));
    } finally {
      if (mounted) setState(() => deciding = false);
    }
  }

  Future<void> block(Profile profile) async {
    if (!await confirmBlock(context, profile) || !mounted) return;
    await AppScope.read(context).block(profile.id);
    setState(
      () => queue.removeWhere((candidate) => candidate.id == profile.id),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "${profile.firstName} is blocked. You won't see each other.",
          ),
        ),
      );
    }
  }

  Future<void> report(Profile profile) async {
    if (!await reportProfile(context, profile) || !mounted) return;
    setState(
      () => queue.removeWhere((candidate) => candidate.id == profile.id),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Thanks. We got your report about ${profile.firstName}.'),
      ),
    );
  }

  void showMatch(Profile profile) {
    final state = AppScope.read(context);
    showDialog<void>(
      context: context,
      barrierColor: Palette.ink.withValues(alpha: 0.85),
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 210,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.translate(
                      offset: const Offset(-62, 0),
                      child: Transform.rotate(
                        angle: -0.08,
                        child: _matchPhoto(state.me!.mainPhoto),
                      ),
                    ),
                    Transform.translate(
                      offset: const Offset(62, 0),
                      child: Transform.rotate(
                        angle: 0.08,
                        child: _matchPhoto(profile.mainPhoto),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Text(
                "It's a match",
                style: display(
                  46,
                  weight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You and ${profile.firstName} liked each other.',
                style: body(16, color: Colors.white70),
              ),
              const SizedBox(height: 28),
              PillButton(
                label: 'Send a message',
                background: Colors.white,
                foreground: Palette.ink,
                expand: true,
                onPressed: () {
                  Navigator.pop(dialogContext);
                  state.openChat(profile.id);
                },
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(
                  'Keep looking',
                  style: body(15, weight: FontWeight.w600, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _matchPhoto(String url) => Container(
    width: 150,
    height: 196,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Colors.white, width: 4),
    ),
    child: Photo(
      url,
      borderRadius: BorderRadius.circular(14),
      alignment: const Alignment(0, -0.4),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1000;
        final horizontal = wide ? 48.0 : 16.0;
        final header = Padding(
          padding: EdgeInsets.fromLTRB(wide ? 0 : 4, 0, 0, 22),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Discover',
                      style: display(wide ? 40 : 30, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      loading
                          ? 'Finding people near you'
                          : '${queue.length} people near ${state.me!.neighborhood} today',
                      style: body(15, color: Palette.muted),
                    ),
                  ],
                ),
              ),
              if (wide)
                const _FilterChip(
                  icon: Icons.tune_rounded,
                  label: '26 to 38 · within 10 km',
                ),
            ],
          ),
        );

        Widget feed;
        if (loading) {
          feed = const Padding(
            padding: EdgeInsets.only(top: 120),
            child: Center(
              child: CircularProgressIndicator(
                color: Palette.ink,
                strokeWidth: 2,
              ),
            ),
          );
        } else if (error != null) {
          feed = Text(error!, style: body(15, color: Palette.muted));
        } else if (queue.isEmpty) {
          feed = _caughtUp(wide);
        } else {
          final profile = queue.first;
          feed = AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: ProfileDetails(
              key: ValueKey(profile.id),
              profile: profile,
              showHeader: true,
              showFirstPhoto: true,
              onLikeItem: like,
              onBlock: () => block(profile),
              onReport: () => report(profile),
            ),
          );
        }

        final column = ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [header, feed],
          ),
        );

        final scrollingFeed = ListView(
          controller: scroller,
          padding: EdgeInsets.fromLTRB(
            horizontal,
            wide ? 34 : 18,
            horizontal,
            120,
          ),
          children: [
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Align(alignment: Alignment.topCenter, child: column),
                  ),
                  const SizedBox(width: 40),
                  SizedBox(width: 300, child: _rail()),
                ],
              )
            else
              Center(child: column),
          ],
        );

        return Stack(
          children: [
            scrollingFeed,
            if (queue.isNotEmpty && !loading)
              Positioned(
                left: wide ? 40 : 20,
                bottom: wide ? 36 : 20,
                child: PassButton(onPressed: () => decide(like: false)),
              ),
          ],
        );
      },
    );
  }

  Widget _rail() {
    final upNext = queue.skip(1).take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 92),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Palette.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Palette.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Like something specific',
                style: display(20, weight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap the heart on a photo or prompt and add a comment. A real line beats a blind like every time.',
                style: body(14, color: Palette.inkSoft, height: 1.5),
              ),
            ],
          ),
        ),
        if (upNext.isNotEmpty) ...[
          const SizedBox(height: 26),
          Text(
            'UP NEXT',
            style: body(
              11.5,
              weight: FontWeight.w600,
              color: Palette.muted,
            ).copyWith(letterSpacing: 1.1),
          ),
          const SizedBox(height: 12),
          for (final profile in upNext)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Avatar(profile.mainPhoto, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${profile.firstName}, ${profile.age}',
                          style: body(14.5, weight: FontWeight.w600),
                        ),
                        Text(
                          profile.job,
                          style: body(13, color: Palette.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Palette.ink,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Standouts',
                style: display(
                  20,
                  weight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Premium picks people we think you will really like, every week.',
                style: body(
                  14,
                  color: Colors.white.withValues(alpha: 0.75),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 14),
              PillButton(
                label: 'See Premium',
                background: Colors.white,
                foreground: Palette.ink,
                onPressed: () => AppScope.read(context).go(Section.premium),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _caughtUp(bool wide) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: AspectRatio(
        aspectRatio: 4 / 5,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const Photo(
              'images/photos/campaign-caught-up.jpg',
              alignment: Alignment(0.3, 0),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0xC0000000)],
                  stops: [0.4, 1],
                ),
              ),
            ),
            Positioned(
              left: 32,
              bottom: 32,
              right: 32,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "You've seen everyone for today",
                    style: display(
                      34,
                      weight: FontWeight.w600,
                      color: Colors.white,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'New people join near you every day. Check back tonight, or say something to the matches you already have.',
                    style: body(
                      15,
                      color: Colors.white.withValues(alpha: 0.88),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  PillButton(
                    label: 'Go to matches',
                    background: Colors.white,
                    foreground: Palette.ink,
                    onPressed: () => AppScope.read(context).go(Section.matches),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Palette.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Palette.inkSoft),
          const SizedBox(width: 8),
          Text(label, style: body(13.5, weight: FontWeight.w600)),
        ],
      ),
    );
  }
}
