import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shared decode cache for cafe PNG assets.
abstract final class CafeImages {
  static final Map<String, ui.Image> _cache = {};
  static final Map<String, Future<ui.Image>> _inflight = {};

  static ui.Image? peek(String asset) => _cache[asset];

  static Future<ui.Image> load(String asset) {
    final hit = _cache[asset];
    if (hit != null) return Future.value(hit);
    return _inflight.putIfAbsent(asset, () async {
      final data = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      _cache[asset] = frame.image;
      _inflight.remove(asset);
      return frame.image;
    });
  }

  static Future<void> preload(Iterable<String> assets) async {
    await Future.wait(assets.map(load));
  }
}

void paintNineSlice(
  Canvas canvas,
  ui.Image image,
  Rect dst, {
  required Rect center,
  Paint? paint,
}) {
  final p = paint ??
      (Paint()
        ..filterQuality = FilterQuality.high
        ..isAntiAlias = true);
  final srcW = image.width.toDouble();
  final srcH = image.height.toDouble();
  final left = center.left.clamp(0.0, srcW);
  final top = center.top.clamp(0.0, srcH);
  final right = center.right.clamp(left, srcW);
  final bottom = center.bottom.clamp(top, srcH);

  final srcRects = <Rect>[
    Rect.fromLTRB(0, 0, left, top),
    Rect.fromLTRB(left, 0, right, top),
    Rect.fromLTRB(right, 0, srcW, top),
    Rect.fromLTRB(0, top, left, bottom),
    Rect.fromLTRB(left, top, right, bottom),
    Rect.fromLTRB(right, top, srcW, bottom),
    Rect.fromLTRB(0, bottom, left, srcH),
    Rect.fromLTRB(left, bottom, right, srcH),
    Rect.fromLTRB(right, bottom, srcW, srcH),
  ];

  final dl = left;
  final dt = top;
  final dr = srcW - right;
  final db = srcH - bottom;
  final midW = (dst.width - dl - dr).clamp(0.0, double.infinity);
  final midH = (dst.height - dt - db).clamp(0.0, double.infinity);

  final dstRects = <Rect>[
    Rect.fromLTWH(dst.left, dst.top, dl, dt),
    Rect.fromLTWH(dst.left + dl, dst.top, midW, dt),
    Rect.fromLTWH(dst.left + dl + midW, dst.top, dr, dt),
    Rect.fromLTWH(dst.left, dst.top + dt, dl, midH),
    Rect.fromLTWH(dst.left + dl, dst.top + dt, midW, midH),
    Rect.fromLTWH(dst.left + dl + midW, dst.top + dt, dr, midH),
    Rect.fromLTWH(dst.left, dst.top + dt + midH, dl, db),
    Rect.fromLTWH(dst.left + dl, dst.top + dt + midH, midW, db),
    Rect.fromLTWH(dst.left + dl + midW, dst.top + dt + midH, dr, db),
  ];

  for (var i = 0; i < 9; i++) {
    if (srcRects[i].width <= 0 || srcRects[i].height <= 0) continue;
    if (dstRects[i].width <= 0 || dstRects[i].height <= 0) continue;
    canvas.drawImageRect(image, srcRects[i], dstRects[i], p);
  }
}

void paintImageRect(Canvas canvas, ui.Image image, Rect dst, {Paint? paint}) {
  final p = paint ??
      (Paint()
        ..filterQuality = FilterQuality.high
        ..isAntiAlias = true);
  canvas.drawImageRect(
    image,
    Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
    dst,
    p,
  );
}

/// 9-slice asset as a box decoration-like widget.
class NineSlice extends StatefulWidget {
  const NineSlice({
    required this.asset,
    required this.center,
    this.width,
    this.height,
    this.padding = EdgeInsets.zero,
    this.child,
    this.fitHeight,
    super.key,
  });

  final String asset;
  final Rect center;
  final double? width;
  final double? height;
  final double? fitHeight;
  final EdgeInsets padding;
  final Widget? child;

  @override
  State<NineSlice> createState() => _NineSliceState();
}

class _NineSliceState extends State<NineSlice> {
  ui.Image? _image;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant NineSlice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset != widget.asset) _resolve();
  }

  Future<void> _resolve() async {
    final image = await CafeImages.load(widget.asset);
    if (!mounted) return;
    setState(() => _image = image);
  }

  @override
  Widget build(BuildContext context) {
    final image = _image ?? CafeImages.peek(widget.asset);
    return SizedBox(
      width: widget.width,
      height: widget.height ?? widget.fitHeight,
      child: CustomPaint(
        painter: image == null ? null : _SlicePainter(image: image, center: widget.center),
        child: Padding(padding: widget.padding, child: widget.child),
      ),
    );
  }
}

class _SlicePainter extends CustomPainter {
  _SlicePainter({required this.image, required this.center});

  final ui.Image image;
  final Rect center;

  @override
  void paint(Canvas canvas, Size size) {
    paintNineSlice(canvas, image, Offset.zero & size, center: center);
  }

  @override
  bool shouldRepaint(covariant _SlicePainter oldDelegate) =>
      oldDelegate.image != image || oldDelegate.center != center;
}

/// 1× center slices from ASSET_MAP.md.
abstract final class CafeSlices {
  static const Rect btnFull = Rect.fromLTRB(32, 15, 249, 50);
  static const Rect btnSm = Rect.fromLTRB(28, 13, 253, 42);
  static const Rect btnHalf = Rect.fromLTRB(29, 14, 96, 44);
  static const Rect tab = Rect.fromLTRB(18, 9, 43, 27);
  static const Rect panelCard = Rect.fromLTRB(19, 35, 307, 131);
  static const Rect panelHint = Rect.fromLTRB(23, 20, 303, 73);
  static const Rect flavorBar = Rect.fromLTRB(19, 9, 274, 30);
  static const Rect progress = Rect.fromLTRB(9, 5, 257, 13);
}
