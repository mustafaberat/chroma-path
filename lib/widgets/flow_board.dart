import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../config/tokens.dart';
import '../game/model.dart';
import '../ui/cafe_assets.dart';
import '../ui/cafe_images.dart';

class FlowBoardView extends StatefulWidget {
  const FlowBoardView({
    required this.board,
    required this.onDown,
    required this.onMove,
    required this.onUp,
    this.hintCells = const [],
    this.hintCell,
    this.hintColor,
    this.flashCell,
    this.fingerCell,
    this.interactive = true,
    this.label = '',
    this.showPlate = true,
    super.key,
  });

  final Board board;
  final List<int> hintCells;
  final int? hintCell;
  final int? hintColor;
  final int? flashCell;
  final int? fingerCell;
  final bool interactive;
  final String label;
  final bool showPlate;
  final ValueChanged<int> onDown;
  final ValueChanged<int> onMove;
  final VoidCallback onUp;

  @override
  State<FlowBoardView> createState() => _FlowBoardViewState();
}

class _FlowBoardViewState extends State<FlowBoardView> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: AppMotion.pulse);
  bool _ready = false;

  List<int> get _hints {
    if (widget.hintCells.isNotEmpty) return widget.hintCells;
    if (widget.hintCell != null) return [widget.hintCell!];
    return const [];
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant FlowBoardView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.board.size != widget.board.size) _load();
  }

  Future<void> _load() async {
    final size = widget.board.size.clamp(5, 9);
    final assets = <String>{
      CafeAssets.wafflePlate,
      CafeAssets.waffleBody(size),
      CafeAssets.hintRing,
      CafeAssets.sparkle,
      for (var c = 0; c < 3; c++) ...[
        CafeAssets.dollop(c),
        CafeAssets.frostStraight(c),
        CafeAssets.frostCorner(c),
        CafeAssets.frostEnd(c),
      ],
    };
    await CafeImages.preload(assets);
    if (mounted) setState(() => _ready = true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = AppScope.of(context).settings.reduceMotionFor(context);
    if (reduce) {
      _pulse.stop();
      _pulse.value = 0;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.board.size.clamp(5, 9);
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = constraints.maxWidth;
          int cellAt(Offset position) {
            final inset = side * 0.08;
            final grid = side - inset * 2;
            final local = position - Offset(inset, inset);
            if (local.dx < 0 || local.dy < 0 || local.dx >= grid || local.dy >= grid) {
              final cell = side / widget.board.size;
              final col = (position.dx / cell).floor().clamp(0, widget.board.size - 1);
              final row = (position.dy / cell).floor().clamp(0, widget.board.size - 1);
              return row * widget.board.size + col;
            }
            final cell = grid / widget.board.size;
            final col = (local.dx / cell).floor().clamp(0, widget.board.size - 1);
            final row = (local.dy / cell).floor().clamp(0, widget.board.size - 1);
            return row * widget.board.size + col;
          }

          return Semantics(
            label: widget.label,
            child: AnimatedBuilder(
              animation: _pulse,
              builder: (context, _) {
                return Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: widget.interactive ? (e) => widget.onDown(cellAt(e.localPosition)) : null,
                  onPointerMove: widget.interactive
                      ? (e) {
                          final p = e.localPosition;
                          if (p.dx < 0 || p.dy < 0 || p.dx >= side || p.dy >= side) return;
                          widget.onMove(cellAt(p));
                        }
                      : null,
                  onPointerUp: widget.interactive ? (_) => widget.onUp() : null,
                  onPointerCancel: widget.interactive ? (_) => widget.onUp() : null,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (widget.showPlate)
                        Padding(
                          padding: EdgeInsets.all(side * 0.02),
                          child: Image.asset(CafeAssets.wafflePlate, fit: BoxFit.contain),
                        ),
                      Padding(
                        padding: EdgeInsets.all(side * (widget.showPlate ? 0.07 : 0.02)),
                        child: _ready
                            ? CustomPaint(
                                painter: _BoardPainter(
                                  board: widget.board,
                                  bodyAsset: CafeAssets.waffleBody(size),
                                  hintCells: _hints,
                                  flashCell: widget.flashCell,
                                  fingerCell: widget.fingerCell,
                                  pulse: _pulse.value,
                                ),
                                child: const SizedBox.expand(),
                              )
                            : Image.asset(CafeAssets.waffleBody(size), fit: BoxFit.contain),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _BoardPainter extends CustomPainter {
  _BoardPainter({
    required this.board,
    required this.bodyAsset,
    required this.hintCells,
    required this.pulse,
    this.flashCell,
    this.fingerCell,
  });

  final Board board;
  final String bodyAsset;
  final List<int> hintCells;
  final int? flashCell;
  final int? fingerCell;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final body = CafeImages.peek(bodyAsset);
    if (body != null) paintImageRect(canvas, body, Offset.zero & size);

    final count = board.size;
    final inset = size.width * 0.06;
    final grid = size.width - inset * 2;
    final cell = grid / count;

    for (var color = 0; color < board.colorCount; color++) {
      _paintPath(canvas, board.paths[color], color, count, cell, inset);
    }

    for (var index = 0; index < board.ends.length; index++) {
      final color = board.ends[index];
      if (color == null) continue;
      final center = _center(index, count, cell, inset);
      final scale = fingerCell == index ? 1.08 : 1.0;
      _paintDollop(canvas, center, color, cell * 0.72 * scale);
    }

    final ring = CafeImages.peek(CafeAssets.hintRing);
    final sparkle = CafeImages.peek(CafeAssets.sparkle);
    for (final cellIndex in hintCells) {
      final center = _center(cellIndex, count, cell, inset);
      final side = cell * (0.92 + pulse * 0.06);
      if (ring != null) {
        paintImageRect(canvas, ring, Rect.fromCenter(center: center, width: side, height: side));
      }
      if (sparkle != null) {
        final s = cell * 0.28;
        paintImageRect(
          canvas,
          sparkle,
          Rect.fromCenter(center: center + Offset(cell * 0.28, -cell * 0.28), width: s, height: s),
        );
      }
    }

    if (flashCell != null) {
      final rect = Rect.fromCenter(
        center: _center(flashCell!, count, cell, inset),
        width: cell * 0.85,
        height: cell * 0.85,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(cell * 0.18)),
        Paint()
          ..color = AppColors.ink.withValues(alpha: 0.28)
          ..style = PaintingStyle.stroke
          ..strokeWidth = cell * 0.06,
      );
    }
  }

  void _paintPath(Canvas canvas, List<int> path, int color, int count, double cell, double inset) {
    if (path.length < 2) return;

    // Straights between consecutive cells.
    for (var i = 0; i < path.length - 1; i++) {
      final a = _center(path[i], count, cell, inset);
      final b = _center(path[i + 1], count, cell, inset);
      _drawStraight(canvas, a, b, color, cell);
    }

    // Corners at turning vertices.
    for (var i = 1; i < path.length - 1; i++) {
      final prev = path[i - 1];
      final cur = path[i];
      final next = path[i + 1];
      final from = _dir(prev, cur, count);
      final to = _dir(cur, next, count);
      if (from == to) continue;
      _drawCorner(canvas, _center(cur, count, cell, inset), from, to, color, cell);
    }
  }

  void _drawStraight(Canvas canvas, Offset a, Offset b, int color, double cell) {
    final img = CafeImages.peek(CafeAssets.frostStraight(color));
    if (img == null) return;
    final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    final angle = math.atan2(b.dy - a.dy, b.dx - a.dx);
    final length = (b - a).distance * 1.12;
    _drawRotated(canvas, img, Rect.fromCenter(center: mid, width: length, height: cell * 0.58), angle);
  }

  void _drawCorner(Canvas canvas, Offset at, _Dir from, _Dir to, int color, double cell) {
    final img = CafeImages.peek(CafeAssets.frostCorner(color));
    if (img == null) return;
    // Asset default: cream enters from the right edge and exits downward
    // (travel arrives moving left, then leaves down).
    final angle = switch ((from, to)) {
      (_Dir.left, _Dir.down) => 0.0,
      (_Dir.up, _Dir.left) => math.pi / 2,
      (_Dir.right, _Dir.up) => math.pi,
      (_Dir.down, _Dir.right) => -math.pi / 2,
      (_Dir.down, _Dir.left) => math.pi / 2,
      (_Dir.left, _Dir.up) => math.pi,
      (_Dir.up, _Dir.right) => -math.pi / 2,
      (_Dir.right, _Dir.down) => 0.0,
      _ => 0.0,
    };
    // Mirror elbows that aren't covered by the default orientation set.
    final mirror = switch ((from, to)) {
      (_Dir.right, _Dir.down) || (_Dir.down, _Dir.left) || (_Dir.left, _Dir.up) || (_Dir.up, _Dir.right) => true,
      _ => false,
    };
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    if (mirror) canvas.scale(-1, 1);
    paintImageRect(
      canvas,
      img,
      Rect.fromCenter(center: Offset.zero, width: cell * 1.05, height: cell * 1.08),
    );
    canvas.restore();
  }

  void _paintDollop(Canvas canvas, Offset center, int color, double side) {
    final img = CafeImages.peek(CafeAssets.dollop(color));
    if (img == null) return;
    paintImageRect(canvas, img, Rect.fromCenter(center: center, width: side, height: side));
  }

  void _drawRotated(Canvas canvas, ui.Image image, Rect dst, double angle) {
    canvas.save();
    canvas.translate(dst.center.dx, dst.center.dy);
    canvas.rotate(angle);
    paintImageRect(canvas, image, Rect.fromCenter(center: Offset.zero, width: dst.width, height: dst.height));
    canvas.restore();
  }

  Offset _center(int index, int count, double cell, double inset) {
    final row = index ~/ count;
    final col = index % count;
    return Offset(inset + (col + 0.5) * cell, inset + (row + 0.5) * cell);
  }

  _Dir _dir(int a, int b, int size) {
    final ar = a ~/ size;
    final ac = a % size;
    final br = b ~/ size;
    final bc = b % size;
    if (br == ar && bc == ac + 1) return _Dir.right;
    if (br == ar && bc == ac - 1) return _Dir.left;
    if (bc == ac && br == ar + 1) return _Dir.down;
    return _Dir.up;
  }

  @override
  bool shouldRepaint(covariant _BoardPainter oldDelegate) {
    return oldDelegate.board.signature != board.signature ||
        oldDelegate.bodyAsset != bodyAsset ||
        !_listEq(oldDelegate.hintCells, hintCells) ||
        oldDelegate.flashCell != flashCell ||
        oldDelegate.fingerCell != fingerCell ||
        oldDelegate.pulse != pulse;
  }

  bool _listEq(List<int> a, List<int> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

enum _Dir { up, down, left, right }
