import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../analytics/analytics_events.dart';
import '../analytics/analytics_service.dart';
import '../app_scope.dart';
import '../config/app_config.dart';
import '../config/tokens.dart';
import '../game/hint.dart';
import '../game/levels.dart';
import '../game/model.dart';
import '../game/rules.dart';
import '../l10n/app_localizations.dart';
import '../services/audio_service.dart';
import '../services/progress_store.dart';
import '../ui/cafe_assets.dart';
import '../ui/cafe_button.dart';
import '../ui/cafe_images.dart';
import '../ui/cafe_scaffold.dart';
import '../widgets/flow_board.dart';

class PlayScreen extends StatefulWidget {
  const PlayScreen({required this.levelIndex, super.key});

  final int levelIndex;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final Stopwatch _clock = Stopwatch();
  final List<Board> _history = [];
  Board? _boardField;
  ProgressStore? _progress;
  AudioService? _audio;
  int? _strokeColor;
  int? _hintCell;
  List<int> _hintCells = const [];
  int? _hintColor;
  String? _hintFlavor;
  String? _hintDirection;
  int? _flashCell;
  int? _lastReject;
  int _hints = 0;
  int _resets = 0;
  int _earned = 0;
  bool _ready = false;
  bool _solved = false;
  bool _loggedQuit = false;
  Timer? _flashTimer;
  late final AnimationController _win = AnimationController(vsync: this, duration: AppMotion.win);

  FlowLevel get _level => Levels.all[widget.levelIndex];

  Board get _board => _boardField ?? _level.empty;

  set _board(Board value) => _boardField = value;

  bool get _isLastLevel => widget.levelIndex + 1 >= Levels.all.length;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AnalyticsService.instance.logScreen(AnalyticsValues.play);
    AnalyticsService.instance.logLevelStart(widget.levelIndex + 1);
    _clock.start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final services = AppScope.read(context);
    _progress = services.progress;
    _audio = services.audio;
    if (_ready) return;
    _ready = true;
    _board = _level.empty;
    final draft = services.progress.draft;
    if (draft != null && draft.levelIndex == widget.levelIndex && draft.paths.length == _level.colorCount) {
      _board = Board(size: _level.size, ends: _level.ends, paths: draft.paths);
      _hints = draft.hints;
      _resets = draft.resets;
      if (Rules.isSolved(_board)) {
        _solved = true;
        _earned = Rules.starsFor(_hints, _resets);
        _win.value = 1;
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (!_solved) _clock.start();
      return;
    }
    _clock.stop();
    if (!_solved) _saveDraft();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _flashTimer?.cancel();
    _win.dispose();
    if (_ready && !_solved) _saveDraft();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final finger = _strokeColor == null || _board.paths[_strokeColor!].isEmpty ? null : _board.paths[_strokeColor!].last;
    final remainingHints = (3 - _hints).clamp(0, 99);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: CafeScaffold(
        body: Stack(
          children: [
            Column(
              children: [
                SizedBox(
                  height: 48,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      children: [
                        CafeHudButton(
                          asset: CafeAssets.hudBack,
                          onPressed: _leave,
                          tooltip: l10n.back,
                        ),
                        Expanded(
                          child: Text(
                            l10n.levelLabel(_level.id),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: CafeFonts.paytone(size: 18),
                          ),
                        ),
                        CafeHudButton(
                          asset: CafeAssets.hudUndo,
                          onPressed: _history.isEmpty || _solved ? null : _undo,
                          tooltip: l10n.undo,
                          enabled: _history.isNotEmpty && !_solved,
                        ),
                        CafeHudButton(
                          asset: CafeAssets.hudBulb,
                          onPressed: _solved ? null : _hint,
                          tooltip: l10n.hint,
                          enabled: !_solved,
                          badge: _solved ? null : '$remainingHints',
                        ),
                        CafeHudButton(
                          asset: CafeAssets.hudReset,
                          onPressed: _solved || !_dirty ? null : _askReset,
                          tooltip: l10n.reset,
                          enabled: !_solved && _dirty,
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: FlowBoardView(
                          board: _board,
                          hintCells: _hintCells,
                          hintCell: _hintCell,
                          hintColor: _hintColor,
                          flashCell: _flashCell,
                          fingerCell: finger,
                          interactive: !_solved,
                          label: l10n.boardLabel,
                          onDown: _down,
                          onMove: _move,
                          onUp: _up,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                  child: _hintCells.isNotEmpty
                      ? _HintBanner(
                          message: l10n.hintPull(_hintFlavor ?? '', _hintDirection ?? ''),
                          left: l10n.hintsLeft((3 - _hints).clamp(0, 99)),
                          flipChef: true,
                        )
                      : _TipBanner(message: l10n.playTip),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                  child: _FlavorBar(board: _board, level: _level),
                ),
              ],
            ),
            if (_solved)
              Positioned.fill(
                child: FadeTransition(
                  opacity: _win,
                  child: _isLastLevel
                      ? _AllClearOverlay(
                          onReplay: () => unawaited(_replay()),
                          onHome: _leave,
                        )
                      : _WinOverlay(
                          stars: _earned,
                          onNext: () => unawaited(_next()),
                          onHome: _leave,
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  bool get _dirty => _board.paths.any((path) => path.isNotEmpty);

  void _clearHint() {
    _hintCell = null;
    _hintCells = const [];
    _hintColor = null;
    _hintFlavor = null;
    _hintDirection = null;
  }

  void _down(int cell) {
    if (_solved) return;
    _audio?.unlock();
    _lastReject = null;
    final color = _board.ends[cell] ?? _board.ownerOf(cell);
    if (color == null) {
      _reject(cell);
      return;
    }
    final next = Rules.startStroke(_board, cell);
    if (next == null) return;
    if (next.signature != _board.signature) {
      _history.add(_board);
      if (_history.length > 80) _history.removeAt(0);
    }
    setState(() {
      _board = next;
      _strokeColor = color;
      _clearHint();
    });
  }

  void _move(int target) {
    final color = _strokeColor;
    if (color == null || _solved) return;
    var board = _board;
    var connected = false;
    var guard = 0;
    while (guard++ < _level.size * _level.size) {
      final path = board.paths[color];
      if (path.isEmpty) break;
      if (path.last == target) break;
      final step = stepToward(path.last, target, board.size);
      if (step == null) break;
      final next = Rules.extend(board, color, step);
      if (next == null) {
        _reject(step);
        break;
      }
      if (next.signature == board.signature) break;
      final wasConnected = Rules.connects(board, color);
      board = next;
      _lastReject = null;
      if (!wasConnected && Rules.connects(board, color)) connected = true;
      if (Rules.isSolved(board)) {
        _board = board;
        _audio?.playTick();
        _finish();
        return;
      }
    }
    if (board.signature == _board.signature) return;
    if (connected) {
      _audio?.playConnect();
    } else {
      _audio?.playTick();
    }
    setState(() {
      _board = board;
      _clearHint();
    });
  }

  void _up() {
    _strokeColor = null;
    _lastReject = null;
    if (!_solved) _saveDraft();
  }

  void _undo() {
    if (_history.isEmpty || _solved) return;
    setState(() {
      _board = _history.removeLast();
      _clearHint();
      _strokeColor = null;
    });
    _audio?.playTap();
    _saveDraft();
  }

  void _hint() {
    if (_solved) return;
    final info = _hintInfo();
    if (info == null) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _hints += 1;
      _hintCell = info.cells.first;
      _hintCells = info.cells;
      _hintColor = info.color;
      _hintFlavor = _flavorName(l10n, info.color);
      _hintDirection = _dirName(l10n, info.direction);
    });
    _audio?.playTap();
    _saveDraft();
  }

  _HintInfo? _hintInfo() {
    final cell = HintSystem.nextCell(_level, _board);
    if (cell == null) return null;
    for (var color = 0; color < _level.colorCount; color++) {
      final solution = _level.flows[color];
      final player = _board.paths[color];
      for (final source in [solution, solution.reversed.toList()]) {
        final prefix = _prefixLen(source, player);
        final nextIndex = prefix == 0 && source.length > 1 ? 1 : prefix;
        if (nextIndex >= source.length) continue;
        if (source[nextIndex] != cell) continue;
        final cells = <int>[];
        for (var i = nextIndex; i < source.length && cells.length < 3; i++) {
          cells.add(source[i]);
        }
        final from = prefix == 0 ? source.first : source[prefix - 1 < 0 ? 0 : prefix - 1];
        // Direction from current tip (or start) toward first hint cell.
        final origin = player.isEmpty ? source.first : player.last;
        final direction = _directionOf(origin, cell, _level.size);
        return _HintInfo(color: color, cells: cells, direction: direction, from: from);
      }
    }
    return _HintInfo(color: 0, cells: [cell], direction: _Dir.up, from: cell);
  }

  int _prefixLen(List<int> solution, List<int> player) {
    if (player.isEmpty || solution.isEmpty || player.first != solution.first) return 0;
    var count = 0;
    final limit = player.length < solution.length ? player.length : solution.length;
    for (var i = 0; i < limit; i++) {
      if (player[i] != solution[i]) break;
      count++;
    }
    return count;
  }

  _Dir _directionOf(int from, int to, int size) {
    final fr = from ~/ size;
    final fc = from % size;
    final tr = to ~/ size;
    final tc = to % size;
    final dr = tr - fr;
    final dc = tc - fc;
    if (dr.abs() >= dc.abs()) return dr > 0 ? _Dir.down : _Dir.up;
    return dc > 0 ? _Dir.right : _Dir.left;
  }

  String _flavorName(AppLocalizations l10n, int color) {
    return switch (color % 3) {
      1 => l10n.flavorMint,
      2 => l10n.flavorLemon,
      _ => l10n.flavorStrawberry,
    };
  }

  String _dirName(AppLocalizations l10n, _Dir dir) {
    return switch (dir) {
      _Dir.up => l10n.dirUp,
      _Dir.down => l10n.dirDown,
      _Dir.left => l10n.dirLeft,
      _Dir.right => l10n.dirRight,
    };
  }

  Future<void> _askReset() async {
    final l10n = AppLocalizations.of(context);
    final clear = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'reset',
      barrierColor: Colors.transparent,
      pageBuilder: (context, anim, secondary) {
        return Stack(
          children: [
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                child: Image.asset(CafeAssets.overlayDim, fit: BoxFit.cover),
              ),
            ),
            Center(
              child: Material(
                color: Colors.transparent,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: NineSlice(
                    asset: CafeAssets.panelCard,
                    center: CafeSlices.panelCard,
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(CafeAssets.iconResetLg, width: 36, height: 36),
                        const SizedBox(height: 10),
                        Text(l10n.clearBoard, textAlign: TextAlign.center, style: CafeFonts.paytone(size: 22)),
                        const SizedBox(height: 6),
                        Text(
                          l10n.resetCreamPaths,
                          textAlign: TextAlign.center,
                          style: CafeFonts.baloo(size: 14, weight: FontWeight.w600, color: AppColors.muted),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: CafeButton(
                                style: CafeBtnStyle.panel,
                                size: CafeBtnSize.half,
                                label: l10n.cancel,
                                onPressed: () => Navigator.of(context).pop(false),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: CafeButton(
                                size: CafeBtnSize.half,
                                label: l10n.clearBoardYes,
                                onPressed: () => Navigator.of(context).pop(true),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 8,
              bottom: 24,
              child: ChefShadow(
                height: 130,
                child: Image.asset(CafeAssets.chefPoint, height: 130),
              ),
            ),
          ],
        );
      },
    );
    if (clear != true || !mounted || _solved) return;
    _history.add(_board);
    setState(() {
      _board = Rules.cleared(_board);
      _resets += 1;
      _clearHint();
      _strokeColor = null;
    });
    _audio?.playTap();
    _saveDraft();
  }

  void _reject(int cell) {
    if (_lastReject == cell) return;
    _lastReject = cell;
    _audio?.playInvalid();
    if (AppScope.read(context).settings.haptics) HapticFeedback.lightImpact();
    setState(() => _flashCell = cell);
    _flashTimer?.cancel();
    _flashTimer = Timer(const Duration(milliseconds: 180), () {
      if (mounted) setState(() => _flashCell = null);
    });
  }

  void _finish() {
    if (_solved) return;
    final stars = Rules.starsFor(_hints, _resets);
    _clock.stop();
    setState(() {
      _solved = true;
      _earned = stars;
      _strokeColor = null;
      _clearHint();
    });
    final reduce = AppScope.read(context).settings.reduceMotionFor(context);
    if (reduce) {
      _win.value = 1;
    } else {
      _win.forward(from: 0);
    }
    _audio?.playWin();
    AnalyticsService.instance.logLevelEnd(
      level: _level.id,
      durationSec: _clock.elapsed.inSeconds,
      stars: stars,
      hintsUsed: _hints,
      resetsUsed: _resets,
    );
    unawaited(_progress?.markComplete(widget.levelIndex, stars));
  }

  Future<void> _next() async {
    await AppScope.read(context).ads.showInterstitial();
    if (!mounted) return;
    final next = widget.levelIndex + 1;
    if (next >= Levels.all.length) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pushReplacementNamed(AppRoutes.play, arguments: next);
  }

  Future<void> _replay() async {
    await AppScope.read(context).ads.showInterstitial();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.play, arguments: 0);
  }

  void _leave() {
    if (!_solved && !_loggedQuit) {
      _loggedQuit = true;
      AnalyticsService.instance.logLevelQuit(
        level: _level.id,
        durationSec: _clock.elapsed.inSeconds,
        from: AnalyticsValues.back,
      );
      _saveDraft();
    }
    Navigator.of(context).pop();
  }

  void _saveDraft() {
    final progress = _progress;
    if (progress == null || _solved) return;
    unawaited(
      progress.saveDraft(
        PuzzleDraft(levelIndex: widget.levelIndex, paths: _board.paths, hints: _hints, resets: _resets),
      ),
    );
  }
}

enum _Dir { up, down, left, right }

class _HintInfo {
  const _HintInfo({required this.color, required this.cells, required this.direction, required this.from});

  final int color;
  final List<int> cells;
  final _Dir direction;
  final int from;
}

class _TipBanner extends StatelessWidget {
  const _TipBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return NineSlice(
      asset: CafeAssets.panelCard,
      center: CafeSlices.panelCard,
      height: 72,
      padding: const EdgeInsets.fromLTRB(6, 8, 12, 12),
      child: Row(
        children: [
          Image.asset(CafeAssets.chefPoint, height: 64),
          const SizedBox(width: 4),
          Expanded(
            child: Text(message, style: CafeFonts.baloo(size: 13, weight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _HintBanner extends StatelessWidget {
  const _HintBanner({required this.message, required this.left, this.flipChef = false});

  final String message;
  final String left;
  final bool flipChef;

  @override
  Widget build(BuildContext context) {
    final chef = Image.asset(CafeAssets.chefPoint, height: 78);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            children: [
              Image.asset(CafeAssets.panelHintTail, width: 22, height: 18),
              NineSlice(
                asset: CafeAssets.panelHint,
                center: CafeSlices.panelHint,
                height: 78,
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Image.asset(CafeAssets.iconBulb, width: 18, height: 18),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(message, style: CafeFonts.baloo(size: 14)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(left, style: CafeFonts.baloo(size: 12, weight: FontWeight.w600, color: AppColors.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
        Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()..scaleByDouble(flipChef ? -1.0 : 1.0, 1, 1, 1),
          child: chef,
        ),
      ],
    );
  }
}

class _FlavorBar extends StatelessWidget {
  const _FlavorBar({required this.board, required this.level});

  final Board board;
  final FlowLevel level;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return NineSlice(
      asset: CafeAssets.panelFlavorBar,
      center: CafeSlices.flavorBar,
      height: 40,
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var color = 0; color < level.colorCount; color++) ...[
              if (color > 0) const SizedBox(width: 10),
              _FlavorChip(
                color: color,
                label: switch (color % 3) {
                  1 => l10n.flavorMint,
                  2 => l10n.flavorLemon,
                  _ => l10n.flavorStrawberry,
                },
                done: Rules.connects(board, color) && board.paths[color].length == level.flows[color].length,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FlavorChip extends StatelessWidget {
  const _FlavorChip({required this.color, required this.label, required this.done});

  final int color;
  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(CafeAssets.chip(color), width: 22, height: 22),
            if (done) Image.asset(CafeAssets.iconCheckWhite, width: 10, height: 8),
          ],
        ),
        const SizedBox(width: 4),
        Text(
          done ? label : label,
          style: CafeFonts.baloo(
            size: 12,
            weight: FontWeight.w700,
            color: done ? AppColors.ink : AppColors.muted,
          ),
        ),
      ],
    );
  }
}

class _WinOverlay extends StatelessWidget {
  const _WinOverlay({required this.stars, required this.onNext, required this.onHome});

  final int stars;
  final VoidCallback onNext;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        const CafeBackground(),
        Image.asset(CafeAssets.overlayRays, fit: BoxFit.cover),
        Image.asset(CafeAssets.overlayConfettiWin, fit: BoxFit.cover),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            child: Column(
              children: [
                const Spacer(flex: 1),
                Text(
                  l10n.levelClear,
                  textAlign: TextAlign.center,
                  style: CafeFonts.paytone(
                    size: 40,
                    color: AppColors.berry,
                    shadows: const [
                      Shadow(color: Colors.white, blurRadius: 0, offset: Offset(0, 2)),
                      Shadow(color: Colors.white, blurRadius: 0, offset: Offset(2, 0)),
                      Shadow(color: Colors.white, blurRadius: 0, offset: Offset(-2, 0)),
                      Shadow(color: Colors.white, blurRadius: 0, offset: Offset(0, -2)),
                      Shadow(color: Colors.white, blurRadius: 0, offset: Offset(1, 1)),
                      Shadow(color: Colors.white, blurRadius: 0, offset: Offset(-1, -1)),
                    ],
                  ),
                ),
                Text(l10n.delicious, style: CafeFonts.baloo(size: 16, color: AppColors.ink)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Opacity(
                          opacity: i < stars ? 1 : 0.35,
                          child: Image.asset(CafeAssets.iconStarLg, width: i == 1 ? 44 : 36, height: i == 1 ? 44 : 36),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  flex: 5,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Transform.rotate(
                        angle: 6 * 3.14159265 / 180,
                        child: Image.asset(CafeAssets.boardWinRotated, fit: BoxFit.contain),
                      ),
                      Positioned(
                        left: 0,
                        bottom: 10,
                        child: ChefShadow(
                          height: 180,
                          child: Image.asset(CafeAssets.chefWin, height: 180),
                        ),
                      ),
                    ],
                  ),
                ),
                CafeButton(
                  label: l10n.nextServing,
                  onPressed: onNext,
                  icon: Image.asset(CafeAssets.iconPlay, width: 16, height: 16),
                ),
                const SizedBox(height: 8),
                CafeButton(
                  style: CafeBtnStyle.panel,
                  label: l10n.home,
                  onPressed: onHome,
                  icon: Image.asset(CafeAssets.iconHome, width: 18, height: 18),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AllClearOverlay extends StatelessWidget {
  const _AllClearOverlay({required this.onReplay, required this.onHome});

  final VoidCallback onReplay;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        const CafeBackground(),
        Image.asset(CafeAssets.overlayRays, fit: BoxFit.cover),
        Image.asset(CafeAssets.overlayConfettiAll, fit: BoxFit.cover),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            child: Column(
              children: [
                Text(
                  l10n.allClear,
                  textAlign: TextAlign.center,
                  style: CafeFonts.paytone(
                    size: 34,
                    color: AppColors.berry,
                    shadows: const [
                      Shadow(color: Colors.white, blurRadius: 0, offset: Offset(0, 2)),
                      Shadow(color: Colors.white, blurRadius: 0, offset: Offset(2, 0)),
                      Shadow(color: Colors.white, blurRadius: 0, offset: Offset(-2, 0)),
                      Shadow(color: Colors.white, blurRadius: 0, offset: Offset(0, -2)),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(l10n.chef100, textAlign: TextAlign.center, style: CafeFonts.baloo(size: 15)),
                const SizedBox(height: 12),
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      for (final entry in [
                        (angle: -6.0, dx: -18.0, dy: 10.0),
                        (angle: 5.0, dx: 10.0, dy: -4.0),
                        (angle: -2.0, dx: 0.0, dy: 0.0),
                      ])
                        Transform.translate(
                          offset: Offset(entry.dx, entry.dy),
                          child: Transform.rotate(
                            angle: entry.angle * 3.14159265 / 180,
                            child: Image.asset(CafeAssets.boardStack, height: 150),
                          ),
                        ),
                      Positioned(
                        left: 8,
                        top: 24,
                        child: SizedBox(
                          width: 110,
                          height: 110,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Image.asset(CafeAssets.burstGold, fit: BoxFit.contain),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('100', style: CafeFonts.luckiest(size: 28)),
                                  Text(l10n.levelsBadge, style: CafeFonts.luckiest(size: 14)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()..scaleByDouble(-1.0, 1, 1, 1),
                          child: ChefShadow(
                            height: 170,
                            child: Image.asset(CafeAssets.chefAll, height: 170),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                CafeButton(
                  label: l10n.playAgain,
                  onPressed: onReplay,
                  icon: Image.asset(CafeAssets.iconReset, width: 18, height: 18),
                ),
                const SizedBox(height: 8),
                CafeButton(
                  style: CafeBtnStyle.panel,
                  label: l10n.home,
                  onPressed: onHome,
                  icon: Image.asset(CafeAssets.iconHome, width: 18, height: 18),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
