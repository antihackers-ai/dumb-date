import 'package:flutter/material.dart';

import '../theme.dart';

class SampleBanner extends StatelessWidget {
  const SampleBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Palette.sampleBackground,
      child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      child: SizedBox(width: double.infinity, child: Text.rich(
        TextSpan(children: [
          TextSpan(text: 'SAMPLE  ', style: body(12, weight: FontWeight.w700, color: Palette.sampleText).copyWith(letterSpacing: 0.8)),
          TextSpan(
            text: "DumbDate isn't a real dating app. It's an Antihackers demo with security mistakes left in on purpose. "
                "Every person here is made up. Don't enter real details.",
            style: body(12, color: Palette.sampleText),
          ),
        ]),
        textAlign: TextAlign.center,
      )),
    ));
  }
}

class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 26, this.color = Palette.ink});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size * 1.05,
          height: size * 0.8,
          child: Stack(children: [
            Positioned(left: 0, top: 0, child: _dot(size * 0.62, Palette.accent)),
            Positioned(right: 0, bottom: 0, child: _dot(size * 0.62, color.withValues(alpha: 0.92))),
          ]),
        ),
        SizedBox(width: size * 0.3),
        Text('dumbdate', style: wordmarkStyle(size, color)),
      ],
    );
  }

  Widget _dot(double diameter, Color fill) =>
      Container(width: diameter, height: diameter, decoration: BoxDecoration(color: fill, shape: BoxShape.circle));
}

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.background = Palette.ink,
    this.foreground = Colors.white,
    this.icon,
    this.expand = false,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;
  final IconData? icon;
  final bool expand;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: background.withValues(alpha: 0.6),
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
        shape: const StadiumBorder(),
        textStyle: body(15, weight: FontWeight.w600),
      ),
      child: busy
          ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: foreground))
          : Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
              Text(label),
            ]),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
