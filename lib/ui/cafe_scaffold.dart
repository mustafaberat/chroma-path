import 'package:flutter/material.dart';

import '../config/tokens.dart';
import 'cafe_assets.dart';

/// Cafe wall + wood table. Keeps the table edge near 0.52 of a 780dp frame;
/// extra height goes to the wood.
class CafeBackground extends StatelessWidget {
  const CafeBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        final w = constraints.maxWidth;
        // Design: 360×780, edge at 406. Scale by width, then clamp.
        final edge = (406 * (w / 360)).clamp(h * 0.42, h * 0.58);
        return Stack(
          fit: StackFit.expand,
          children: [
            // Full cafe art, top-aligned so wood gains height on tall devices.
            Positioned.fill(
              child: Image.asset(
                CafeAssets.bgCafe,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                filterQuality: FilterQuality.high,
              ),
            ),
            // Soft wash so short phones don't crop awkwardly when cover zooms.
            Positioned(
              left: 0,
              right: 0,
              top: edge,
              bottom: 0,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0x00B57A4A),
                        const Color(0x22A56A3C),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class CafeScaffold extends StatelessWidget {
  const CafeScaffold({
    required this.body,
    this.bottom,
    this.extendBodyBehindSafeArea = true,
    super.key,
  });

  final Widget body;
  final Widget? bottom;
  final bool extendBodyBehindSafeArea;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.wallInner,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CafeBackground(),
          SafeArea(
            bottom: !extendBodyBehindSafeArea,
            child: Column(
              children: [
                Expanded(child: body),
                ?bottom,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CafeHeader extends StatelessWidget {
  const CafeHeader({
    required this.title,
    required this.onBack,
    this.backTooltip,
    this.trailing,
    super.key,
  });

  final String title;
  final VoidCallback onBack;
  final String? backTooltip;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            CafeHudBack(onPressed: onBack, tooltip: backTooltip ?? ''),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'PaytoneOne',
                  fontSize: 22,
                  height: 1.1,
                  color: AppColors.ink,
                ),
              ),
            ),
            if (trailing != null) trailing! else const SizedBox(width: 40),
          ],
        ),
      ),
    );
  }
}

class CafeHudBack extends StatelessWidget {
  const CafeHudBack({required this.onPressed, this.tooltip = '', super.key});

  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Image.asset(CafeAssets.hudBack, fit: BoxFit.contain),
        ),
      ),
    );
  }
}

class ChefShadow extends StatelessWidget {
  const ChefShadow({required this.child, this.height, this.flip = false, super.key});

  final Widget child;
  final double? height;
  final bool flip;

  @override
  Widget build(BuildContext context) {
    final image = flip
        ? Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()..scaleByDouble(-1, 1, 1, 1),
            child: child,
          )
        : child;
    return SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 12,
            right: 12,
            bottom: 2,
            child: Container(
              height: 14,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99),
                boxShadow: const [
                  BoxShadow(color: Color(0x405A3A2E), blurRadius: 14, offset: Offset(0, 5)),
                ],
              ),
            ),
          ),
          image,
        ],
      ),
    );
  }
}
