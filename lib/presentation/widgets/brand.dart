import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/app_palette.dart';

/// Custom Unscroll brand emblem rendered from SVG or crisp vector fallback.
class UnscrollLogoMark extends StatelessWidget {
  const UnscrollLogoMark({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/brand/unscroll-icon.svg',
      width: size,
      height: size,
    );
  }
}

/// Brand wordmark combining the Unscroll symbol and stylized Cyber Calm wordmark.
class UnscrollWordmark extends StatelessWidget {
  const UnscrollWordmark({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          'assets/brand/unscroll-symbol.svg',
          width: compact ? 22 : 28,
          height: compact ? 22 : 28,
        ),
        const SizedBox(width: 9),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [
              AppPalette.textPrimary,
              AppPalette.emeraldGlow,
              AppPalette.violetGlow,
            ],
          ).createShader(bounds),
          child: Text(
            'unscroll',
            style: TextStyle(
              fontFamily: 'InterTight',
              fontSize: compact ? 20 : 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.7,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
