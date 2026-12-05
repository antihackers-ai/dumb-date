import 'package:flutter/material.dart';

import '../api.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/photo.dart';
import '../widgets/profile_details.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.match});

  final Match match;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final composer = TextEditingController();
  final scroller = ScrollController();
  List<Message> messages = [];
  bool loading = true;
  bool sending = false;

  Profile get other => widget.match.profile;

  @override
  void initState() {
    super.initState();
    AppScope.read(context).api.messages(other.id).then((loaded) {
      if (mounted) {
        setState(() {
          messages = loaded;
          loading = false;
        });
      }
    });
  }

  Future<void> send([String? preset]) async {
    final text = (preset ?? composer.text).trim();
    if (text.isEmpty || sending) return;
    final state = AppScope.read(context);
    setState(() => sending = true);
    try {
      final message = await state.api.sendMessage(
        senderId: state.me!.id,
        recipientId: other.id,
        text: text,
      );
      composer.clear();
      setState(() => messages.add(message));
      state.refreshMatches();
    } catch (exception) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(exception.toString())));
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> report() async {
    final messenger = ScaffoldMessenger.of(context);
    if (await reportProfile(context, other)) {
      messenger.showSnackBar(SnackBar(content: Text('Thanks. We got your report about ${other.firstName}.')));
    }
  }

  Future<void> block() async {
    if (!await confirmBlock(context, other) || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    await AppScope.read(context).block(other.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          "${other.firstName} is blocked. You won't see each other.",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = AppScope.of(context).me!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1100;
        final conversation = Container(
          color: Palette.surface,
          child: Column(
            children: [
              _header(wide),
              const Divider(height: 1),
              Expanded(
                child: loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Palette.ink,
                          strokeWidth: 2,
                        ),
                      )
                    : messages.isEmpty
                    ? _empty()
                    : ListView(
                        controller: scroller,
                        reverse: true,
                        padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
                        children: [
                          for (final message in messages.reversed)
                            _bubble(message, mine: message.fromId == me.id),
                          _matchedNote(),
                        ],
                      ),
              ),
              _composer(),
            ],
          ),
        );
        if (!wide) return conversation;
        return Row(
          children: [
            Expanded(child: conversation),
            Container(
              width: 400,
              decoration: const BoxDecoration(
                color: Palette.paper,
                border: Border(left: BorderSide(color: Palette.line)),
              ),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  ProfileDetails(
                    profile: other,
                    showHeader: true,
                    showFirstPhoto: true,
                    onBlock: block,
                    onReport: report,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _header(bool wide) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back to matches',
            onPressed: () => AppScope.read(context).go(Section.matches),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () => showProfilePage(context, other),
            child: Avatar(other.mainPhoto, size: 44),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(other.firstName, style: body(17, weight: FontWeight.w700)),
                Text(
                  '${other.age}  ·  ${other.job}',
                  style: body(13, color: Palette.muted),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'More',
            icon: const Icon(Icons.more_horiz_rounded),
            color: Palette.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            onSelected: (value) {
              if (value == 'block') block();
              if (value == 'report') report();
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'block',
                child: Row(
                  children: [
                    const Icon(Icons.block_rounded, size: 18),
                    const SizedBox(width: 12),
                    Text(
                      'Block ${other.firstName}',
                      style: body(14, weight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'report',
                child: Row(
                  children: [
                    const Icon(Icons.flag_outlined, size: 18),
                    const SizedBox(width: 12),
                    Text(
                      'Report',
                      style: body(
                        14,
                        weight: FontWeight.w500,
                        color: Palette.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _matchedNote() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        children: [
          Avatar(other.mainPhoto, size: 72, ring: true),
          const SizedBox(height: 12),
          Text(
            'You matched with ${other.firstName}',
            style: body(14, weight: FontWeight.w600),
          ),
          Text(
            'Be kind. Be curious. Be yourself.',
            style: body(13, color: Palette.muted),
          ),
        ],
      ),
    );
  }

  Widget _bubble(Message message, {required bool mine}) {
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 440),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: mine ? Palette.ink : Palette.paper,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(22),
            topRight: const Radius.circular(22),
            bottomLeft: Radius.circular(mine ? 22 : 6),
            bottomRight: Radius.circular(mine ? 6 : 22),
          ),
        ),
        child: Text(
          message.text,
          style: body(
            15,
            color: mine ? Colors.white : Palette.ink,
            height: 1.4,
          ),
        ),
      ),
    );
  }

  Widget _empty() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            children: [
              _matchedNote(),
              Text(
                'Reply to a prompt',
                style: body(13, weight: FontWeight.w600, color: Palette.muted),
              ),
              const SizedBox(height: 12),
              for (final prompt in other.prompts.take(2))
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => composer.text =
                        'Okay, "${prompt.answer}" made me laugh. ',
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        border: Border.all(color: Palette.line),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            prompt.prompt,
                            style: body(
                              12.5,
                              weight: FontWeight.w600,
                              color: Palette.muted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            prompt.answer,
                            style: display(17, weight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _composer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: composer,
              onSubmitted: (_) => send(),
              decoration: InputDecoration(
                hintText: 'Message ${other.firstName}',
                hintStyle: body(15, color: Palette.muted),
                fillColor: Palette.paper,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(99),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(99),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(99),
                  borderSide: const BorderSide(color: Palette.ink, width: 1.2),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: Palette.ink,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: send,
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: sending
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.arrow_upward_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
