import 'package:flutter/material.dart';

import '../api.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/photo.dart';
import '../widgets/profile_details.dart';
import 'preferences.dart';

const promptChoices = [
  'A shower thought I recently had',
  'My simple pleasures',
  "I'll fall for you if",
  'Typical Sunday',
  'The way to win me over is',
  'My most irrational fear',
  'Two truths and a lie',
  'I geek out on',
  'Together, we could',
  'Green flags I look for',
  'My ideal first date',
  'Change my mind about',
];

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool previewing = false;
  bool saving = false;
  late List<Prompt> prompts;
  late final Map<String, TextEditingController> fields;

  @override
  void initState() {
    super.initState();
    final me = AppScope.read(context).me!;
    prompts = List.of(me.prompts);
    fields = {
      'job': TextEditingController(text: me.job),
      'school': TextEditingController(text: me.school),
      'height': TextEditingController(text: me.height),
      'pronouns': TextEditingController(text: me.pronouns),
    };
  }

  @override
  void dispose() {
    for (final controller in fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> save() async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => saving = true);
    try {
      state.updateMe(
        await state.api.updateProfile({
          for (final entry in fields.entries) entry.key: entry.value.text,
          'prompts': [
            for (final prompt in prompts)
              {'prompt': prompt.prompt, 'answer': prompt.answer},
          ],
        }),
      );
      messenger.showSnackBar(const SnackBar(content: Text('Profile saved.')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> editPrompt(int? index) async {
    final existing = index == null ? null : prompts[index];
    var choice =
        existing?.prompt ??
        promptChoices.firstWhere(
          (candidate) => !prompts.any((prompt) => prompt.prompt == candidate),
        );
    final answerController = TextEditingController(
      text: existing?.answer ?? '',
    );
    final result = await showDialog<Prompt?>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: Palette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            existing == null ? 'Add a prompt' : 'Edit prompt',
            style: display(24),
          ),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: choice,
                  isExpanded: true,
                  borderRadius: BorderRadius.circular(16),
                  dropdownColor: Palette.surface,
                  items: [
                    for (final option in promptChoices)
                      DropdownMenuItem(
                        value: option,
                        child: Text(
                          option,
                          style: body(14.5, weight: FontWeight.w500),
                        ),
                      ),
                  ],
                  onChanged: (value) =>
                      setDialogState(() => choice = value ?? choice),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: answerController,
                  maxLines: 3,
                  maxLength: 160,
                  decoration: const InputDecoration(hintText: 'Your answer'),
                ),
              ],
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: body(15, weight: FontWeight.w600)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Palette.ink,
                shape: const StadiumBorder(),
              ),
              onPressed: () => Navigator.pop(
                context,
                Prompt(prompt: choice, answer: answerController.text.trim()),
              ),
              child: Text(
                'Done',
                style: body(15, weight: FontWeight.w600, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
    if (result == null || result.answer.isEmpty) return;
    setState(() {
      if (index == null) {
        prompts.add(result);
      } else {
        prompts[index] = result;
      }
    });
  }

  void photoNotice() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Photo uploads are turned off in this sample.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final me = state.me!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final padding = wide ? 48.0 : 20.0;
        final toggle = SegmentedButton<bool>(
          segments: const [
            ButtonSegment(
              value: false,
              label: Text('Edit'),
              icon: Icon(Icons.edit_outlined, size: 17),
            ),
            ButtonSegment(
              value: true,
              label: Text('Preview'),
              icon: Icon(Icons.visibility_outlined, size: 17),
            ),
          ],
          selected: {previewing},
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(
            selectedBackgroundColor: Palette.ink,
            selectedForegroundColor: Colors.white,
            backgroundColor: Palette.surface,
            side: const BorderSide(color: Palette.line),
          ),
          onSelectionChanged: (selection) =>
              setState(() => previewing = selection.first),
        );

        final header = PageHeader(
          title: 'Your profile',
          subtitle: '${me.firstName}, ${me.age}  ·  ${me.neighborhood}',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              toggle,
              if (!previewing) ...[
                const SizedBox(width: 12),
                PillButton(label: 'Save', busy: saving, onPressed: save),
              ],
            ],
          ),
        );

        if (previewing) {
          return ListView(
            padding: EdgeInsets.fromLTRB(padding, wide ? 34 : 18, padding, 48),
            children: [
              header,
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    children: [
                      ProfileDetails(profile: me, showHeader: true, showFirstPhoto: true),
                    ],
                  ),
                ),
              ),
            ],
          );
        }

        final photoGrid = GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 3 / 4,
          children: [
            for (var index = 0; index < 6; index++)
              index < me.photos.length
                  ? _photoSlot(me.photos[index], index == 0)
                  : _emptySlot(),
          ],
        );

        final editor = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SettingsCard(
              title: 'Prompts',
              subtitle: 'Three good answers do more than ten photos.',
              children: [
                for (var index = 0; index < prompts.length; index++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => editPrompt(index),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
                        decoration: BoxDecoration(
                          color: Palette.paper,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    prompts[index].prompt,
                                    style: body(
                                      13,
                                      weight: FontWeight.w600,
                                      color: Palette.muted,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    prompts[index].answer,
                                    style: display(
                                      18,
                                      weight: FontWeight.w600,
                                      height: 1.25,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Remove',
                              onPressed: () =>
                                  setState(() => prompts.removeAt(index)),
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: Palette.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (prompts.length < 3)
                  OutlinedButton.icon(
                    onPressed: () => editPrompt(null),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(
                      'Add a prompt',
                      style: body(14.5, weight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Palette.ink,
                      side: const BorderSide(color: Palette.line),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
              ],
            ),
            SettingsCard(
              title: 'Basics',
              children: [
                for (final (key, label, icon) in [
                  ('job', 'Work', Icons.work_outline_rounded),
                  ('school', 'School', Icons.school_outlined),
                  ('height', 'Height', Icons.straighten_rounded),
                  ('pronouns', 'Pronouns', Icons.person_outline_rounded),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextField(
                      controller: fields[key],
                      decoration: InputDecoration(
                        labelText: label,
                        prefixIcon: Icon(icon, size: 20),
                      ),
                    ),
                  ),
              ],
            ),
            SettingsCard(
              title: 'Private',
              subtitle: 'Only you can see this.',
              children: [
                _privateRow('Email', me.email ?? ''),
                _privateRow('Birthday', me.birthDate ?? ''),
                const SizedBox(height: 10),
              ],
            ),
          ],
        );

        return ListView(
          padding: EdgeInsets.fromLTRB(padding, wide ? 34 : 18, padding, 48),
          children: [
            header,
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 440,
                    child: SettingsCard(
                      title: 'Photos',
                      subtitle:
                          'Drag to reorder. Your first photo is your cover.',
                      children: [photoGrid, const SizedBox(height: 10)],
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: editor,
                    ),
                  ),
                ],
              )
            else ...[
              SettingsCard(
                title: 'Photos',
                children: [photoGrid, const SizedBox(height: 10)],
              ),
              editor,
            ],
          ],
        );
      },
    );
  }

  Widget _photoSlot(String url, bool cover) {
    return GestureDetector(
      onTap: photoNotice,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Photo(
            url,
            borderRadius: BorderRadius.circular(16),
            alignment: const Alignment(0, -0.3),
          ),
          if (cover)
            Positioned(
              left: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Palette.accent,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text('Cover', style: body(11, weight: FontWeight.w700, color: Colors.white)),
              ),
            ),
          Positioned(
            right: 8,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.edit_outlined,
                size: 14,
                color: Palette.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptySlot() {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: photoNotice,
      child: Container(
        decoration: BoxDecoration(
          color: Palette.paper,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Palette.line, width: 1.5),
        ),
        child: const Center(
          child: Icon(Icons.add_rounded, color: Palette.muted, size: 26),
        ),
      ),
    );
  }

  Widget _privateRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(label, style: body(14, color: Palette.muted)),
        ),
        Expanded(
          child: Text(value, style: body(14.5, weight: FontWeight.w500)),
        ),
      ],
    ),
  );
}
