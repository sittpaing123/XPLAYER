import 'dart:ui';
import 'package:flutter/material.dart';

const double kTopBar = 84; // height reserved for the capsule nav

/// Liquid Glass surface: white 14% + blur 24, radius 22-32.
class Glass extends StatelessWidget {
  const Glass({super.key, required this.child, this.radius = 28, this.padding = EdgeInsets.zero, this.opacity = .14});
  final Widget child;
  final double radius, opacity;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: opacity),
            borderRadius: r,
            border: Border.all(color: Colors.white.withValues(alpha: .25)),
          ),
          child: child,
        ),
      ),
    );
  }
}

class GlassCircle extends StatelessWidget {
  const GlassCircle({super.key, required this.icon, this.onTap, this.size = 52});
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Glass(radius: size / 2, child: SizedBox(width: size, height: size, child: Icon(icon, color: Colors.white))),
      );
}

/// White pill = the main action.
class WhitePill extends StatelessWidget {
  const WhitePill({super.key, required this.label, this.icon, this.onTap});
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon ?? Icons.play_arrow_rounded),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
        ),
      );
}

class GlassChip extends StatelessWidget {
  const GlassChip({super.key, required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final text = Text(label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: selected ? Colors.black : Colors.white));
    const pad = EdgeInsets.symmetric(horizontal: 22, vertical: 12);
    return GestureDetector(
      onTap: onTap,
      child: selected
          ? Container(padding: pad, decoration: const ShapeDecoration(color: Colors.white, shape: StadiumBorder()), child: text)
          : Glass(radius: 30, padding: pad, child: text),
    );
  }
}

/// Colour comes from artwork: soft blobs behind content.
class GlowBackdrop extends StatelessWidget {
  const GlowBackdrop({super.key, required this.a, required this.b});
  final Color a, b;
  Widget _blob(Color c) => Container(
        width: 440,
        height: 440,
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [c.withValues(alpha: .75), Colors.transparent])),
      );
  @override
  Widget build(BuildContext context) => Stack(children: [
        Container(color: Colors.black),
        Positioned(top: -140, right: -100, child: _blob(a)),
        Positioned(top: 100, left: -160, child: _blob(b)),
      ]);
}

const _palette = [
  [Color(0xFFFF6A3D), Color(0xFF3355FF)],
  [Color(0xFFFFB84D), Color(0xFF7B3DFF)],
  [Color(0xFFFF3D6E), Color(0xFF2B8CFF)],
  [Color(0xFF16D9B0), Color(0xFFB83DFF)],
];

/// Poster/thumbnail: network image over a generated gradient fallback.
class ArtCard extends StatelessWidget {
  const ArtCard({super.key, required this.title, this.imageUrl = '', this.onTap, this.onLongPress, this.favorite = false});
  final String title, imageUrl;
  final VoidCallback? onTap, onLongPress;
  final bool favorite;
  @override
  Widget build(BuildContext context) {
    final c = _palette[title.hashCode.abs() % _palette.length];
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(fit: StackFit.expand, children: [
          Container(decoration: BoxDecoration(gradient: RadialGradient(center: const Alignment(-.5, -.6), radius: 1.1, colors: [c[0], Colors.black]))),
          Container(decoration: BoxDecoration(gradient: RadialGradient(center: const Alignment(.7, .8), radius: .9, colors: [c[1].withValues(alpha: .8), Colors.transparent]))),
          if (imageUrl.isNotEmpty) Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox()),
          Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.center, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black87]))),
          Positioned(
            left: 16, right: 16, bottom: 14,
            child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ),
          if (favorite) const Positioned(top: 12, right: 12, child: Icon(Icons.favorite_rounded, color: Colors.white, size: 22)),
          Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), border: Border.all(color: Colors.white.withValues(alpha: .18)))),
        ]),
      ),
    );
  }
}
