import 'package:flutter/material.dart';

import '../theme.dart';

class Photo extends StatelessWidget {
  const Photo(this.url, {super.key, this.borderRadius = BorderRadius.zero, this.alignment = Alignment.center});

  final String url;
  final BorderRadius borderRadius;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.network(
        url,
        fit: BoxFit.cover,
        alignment: alignment,
        width: double.infinity,
        height: double.infinity,
        gaplessPlayback: true,
        frameBuilder: (context, child, frame, synchronous) {
          if (synchronous || frame != null) return child;
          return const PhotoPlaceholder();
        },
        errorBuilder: (context, error, stackTrace) => const PhotoPlaceholder(),
      ),
    );
  }
}

class PhotoPlaceholder extends StatelessWidget {
  const PhotoPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE9E2D7), Color(0xFFDCD3C6)],
        ),
      ),
      child: Center(child: Icon(Icons.person_outline_rounded, size: 40, color: Palette.ink.withValues(alpha: 0.12))),
    );
  }
}

class Avatar extends StatelessWidget {
  const Avatar(this.url, {super.key, this.size = 44, this.ring = false});

  final String url;
  final double size;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(ring ? 2.5 : 0),
      decoration: BoxDecoration(shape: BoxShape.circle, border: ring ? Border.all(color: Palette.accent, width: 2.5) : null),
      child: ClipOval(child: Photo(url, alignment: const Alignment(0, -0.4))),
    );
  }
}
