import 'package:flutter/material.dart';

import '../config/tokens.dart';
import 'cafe_assets.dart';
import 'cafe_images.dart';

enum CafeBtnStyle { berry, panel, gold }

enum CafeBtnSize { full, sm, half }

class CafeButton extends StatefulWidget {
  const CafeButton({
    required this.label,
    required this.onPressed,
    this.style = CafeBtnStyle.berry,
    this.size = CafeBtnSize.full,
    this.icon,
    this.height,
    this.width,
    this.enabled = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final CafeBtnStyle style;
  final CafeBtnSize size;
  final Widget? icon;
  final double? height;
  final double? width;
  final bool enabled;

  @override
  State<CafeButton> createState() => _CafeButtonState();
}

class _CafeButtonState extends State<CafeButton> {
  bool _pressed = false;

  String get _asset {
    final pressed = _pressed && widget.onPressed != null && widget.enabled;
    return switch ((widget.style, widget.size, pressed)) {
      (CafeBtnStyle.berry, CafeBtnSize.full, false) => CafeAssets.btnBerry,
      (CafeBtnStyle.berry, CafeBtnSize.full, true) => CafeAssets.btnBerryPressed,
      (CafeBtnStyle.berry, CafeBtnSize.sm, _) => CafeAssets.btnBerrySm,
      (CafeBtnStyle.berry, CafeBtnSize.half, _) => CafeAssets.btnBerryHalf,
      (CafeBtnStyle.panel, CafeBtnSize.full, false) => CafeAssets.btnPanel,
      (CafeBtnStyle.panel, CafeBtnSize.full, true) => CafeAssets.btnPanelPressed,
      (CafeBtnStyle.panel, CafeBtnSize.sm, _) => CafeAssets.btnPanelSm,
      (CafeBtnStyle.panel, CafeBtnSize.half, _) => CafeAssets.btnPanelHalf,
      (CafeBtnStyle.gold, CafeBtnSize.full, false) => CafeAssets.btnGold,
      (CafeBtnStyle.gold, CafeBtnSize.full, true) => CafeAssets.btnGoldPressed,
      (CafeBtnStyle.gold, CafeBtnSize.sm, _) => CafeAssets.btnGoldSm,
      (CafeBtnStyle.gold, CafeBtnSize.half, _) => CafeAssets.btnGoldHalf,
    };
  }

  Rect get _center => switch (widget.size) {
        CafeBtnSize.full => CafeSlices.btnFull,
        CafeBtnSize.sm => CafeSlices.btnSm,
        CafeBtnSize.half => CafeSlices.btnHalf,
      };

  double get _defaultHeight => switch (widget.size) {
        CafeBtnSize.full => 56,
        CafeBtnSize.sm => 48,
        CafeBtnSize.half => 50,
      };

  Color get _textColor {
    if (widget.style == CafeBtnStyle.panel) return AppColors.ink;
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled && widget.onPressed != null;
    final height = widget.height ?? _defaultHeight;
    final labelStyle = TextStyle(
      fontFamily: 'Baloo2',
      fontWeight: FontWeight.w800,
      fontSize: widget.size == CafeBtnSize.half ? 16 : 18,
      height: 1.05,
      color: _textColor.withValues(alpha: enabled ? 1 : 0.45),
    );

    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: SizedBox(
        width: widget.width ?? (widget.size == CafeBtnSize.half ? null : double.infinity),
        height: height,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: enabled
              ? (_) {
                  setState(() => _pressed = false);
                  widget.onPressed?.call();
                }
              : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          child: NineSlice(
            asset: _asset,
            center: _center,
            height: height,
            padding: EdgeInsets.fromLTRB(
              12,
              widget.size == CafeBtnSize.sm ? 6 : 8,
              12,
              widget.size == CafeBtnSize.sm ? 10 : 14,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  widget.icon!,
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: labelStyle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CafeHudButton extends StatelessWidget {
  const CafeHudButton({
    required this.asset,
    required this.onPressed,
    required this.tooltip,
    this.badge,
    this.enabled = true,
    super.key,
  });

  final String asset;
  final VoidCallback? onPressed;
  final String tooltip;
  final String? badge;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          customBorder: const CircleBorder(),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Image.asset(asset, fit: BoxFit.contain, filterQuality: FilterQuality.high),
                ),
                if (badge != null)
                  Positioned(
                    right: -2,
                    top: -4,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 16),
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: AppColors.berry,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        badge!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Baloo2',
                          fontWeight: FontWeight.w800,
                          fontSize: 10,
                          color: Colors.white,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
