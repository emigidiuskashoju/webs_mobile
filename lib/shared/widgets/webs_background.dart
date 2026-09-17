import 'package:flutter/material.dart';

class WebsBackground extends StatelessWidget {
  final Widget child;
  final double opacity;

  const WebsBackground({
    super.key,
    required this.child,
    this.opacity = 0.18, // Adjust 0.05 (very faint) to 0.25 (bold)
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. Base color — this replaces the grey background of the image
        Container(
          color: const Color(0xFFF4F9F4), // Your light green tint
        ),

        // 2. The web image, blended so only the green lines show
        Positioned.fill(
          child: Opacity(
            opacity: opacity,
            child: Image.asset(
              'assets/images/webs_bg.png',
              fit: BoxFit.cover,
              alignment: Alignment.topLeft,
              // Blend mode makes white/grey disappear, only green lines show
              colorBlendMode: BlendMode.multiply,
              color: const Color(0xFFF4F9F4),
            ),
          ),
        ),

        // 3. Your screen content on top
        child,
      ],
    );
  }
}
