import 'package:flutter/material.dart';

import '../analytics/analytics_service.dart';
import '../app_scope.dart';
import '../config/app_config.dart';
import '../config/tokens.dart';
import '../game/bands.dart';
import '../game/levels.dart';
import '../l10n/app_localizations.dart';
import '../ui/cafe_assets.dart';
import '../ui/cafe_images.dart';
import '../ui/cafe_scaffold.dart';

class LevelsScreen extends StatefulWidget {
  const LevelsScreen({super.key});

  @override
  State<LevelsScreen> createState() => _LevelsScreenState();
}

class _LevelsScreenState extends State<LevelsScreen> {
  int? _bandIndex;
  bool _bandReady = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_bandReady) return;
    _bandReady = true;
    final frontier = AppScope.of(context).progress.frontier;
    final level = (frontier >= Levels.all.length ? Levels.all.length : frontier + 1).clamp(1, 100);
    _bandIndex = LevelBand.all.indexWhere((b) => level >= b.from && level <= b.to).clamp(0, LevelBand.all.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final progress = AppScope.of(context).progress;
    final bandIndex = _bandIndex ?? 0;
    final band = LevelBand.all[bandIndex];
    final levels = [
      for (final level in Levels.all)
        if (level.id >= band.from && level.id <= band.to) level,
    ];
    final ready = progress.stars.where((s) => s > 0).length;
    final next = progress.finishedAll ? Levels.all.length : progress.currentNumber;

    return CafeScaffold(
      body: Column(
        children: [
          CafeHeader(
            title: l10n.levels,
            onBack: () => Navigator.of(context).pop(),
            backTooltip: l10n.back,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Row(
              children: [
                for (var i = 0; i < LevelBand.all.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: _SizeTab(
                        label: l10n.sizeTab(LevelBand.all[i].size),
                        selected: i == bandIndex,
                        onTap: () => setState(() => _bandIndex = i),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 10,
                crossAxisSpacing: 8,
                childAspectRatio: 0.78,
              ),
              itemCount: levels.length,
              itemBuilder: (context, i) {
                final level = levels[i];
                final index = level.index;
                final unlocked = progress.isUnlocked(index);
                final stars = progress.stars[index];
                final current = index == progress.frontier;
                return _LevelTile(
                  number: level.id,
                  stars: stars,
                  unlocked: unlocked,
                  current: current,
                  label: unlocked
                      ? (stars > 0
                          ? '${l10n.levelLabel(level.id)}, ${l10n.starsLabel(stars)}'
                          : current
                              ? '${l10n.levelLabel(level.id)}, ${l10n.currentLevel}'
                              : l10n.levelLabel(level.id))
                      : '${l10n.levelLabel(level.id)}, ${l10n.lockedLevel}',
                  onTap: unlocked
                      ? () {
                          AppScope.read(context).audio.unlock();
                          AnalyticsService.instance.logPlayTap(level.id);
                          Navigator.of(context).pushNamed(AppRoutes.play, arguments: index);
                        }
                      : null,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: NineSlice(
              asset: CafeAssets.panelCard,
              center: CafeSlices.panelCard,
              height: 92,
              padding: const EdgeInsets.fromLTRB(8, 10, 14, 14),
              child: Row(
                children: [
                  ChefShadow(
                    height: 86,
                    child: Image.asset(CafeAssets.chefPoint, height: 86, fit: BoxFit.contain),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.wafflesReady(ready), style: CafeFonts.baloo(size: 15)),
                        const SizedBox(height: 2),
                        Text(
                          l10n.nextLevelCue(next),
                          style: CafeFonts.baloo(size: 13, weight: FontWeight.w600, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SizeTab extends StatelessWidget {
  const _SizeTab({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: NineSlice(
        asset: selected ? CafeAssets.tabOn : CafeAssets.tabOff,
        center: CafeSlices.tab,
        height: 34,
        padding: const EdgeInsets.only(bottom: 4),
        child: Center(
          child: Text(
            label,
            style: CafeFonts.baloo(
              size: 13,
              color: selected ? Colors.white : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.number,
    required this.stars,
    required this.unlocked,
    required this.current,
    required this.label,
    required this.onTap,
  });

  final int number;
  final int stars;
  final bool unlocked;
  final bool current;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final asset = !unlocked
        ? CafeAssets.levelLocked
        : current
            ? CafeAssets.levelCur
            : CafeAssets.levelDone;
    final numberStyle = CafeFonts.paytone(
      size: 22,
      color: unlocked ? Colors.white : const Color(0xFFB9A79A),
      shadows: unlocked
          ? const [
              Shadow(color: Color(0xFF5B3426), blurRadius: 0, offset: Offset(0, 1)),
              Shadow(color: Color(0xFF5B3426), blurRadius: 0, offset: Offset(1, 0)),
              Shadow(color: Color(0xFF5B3426), blurRadius: 0, offset: Offset(-1, 0)),
              Shadow(color: Color(0xFF5B3426), blurRadius: 0, offset: Offset(0, -1)),
            ]
          : null,
    );

    return Semantics(
      button: true,
      enabled: unlocked,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          children: [
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(child: Image.asset(asset, fit: BoxFit.contain)),
                  Text('$number', style: numberStyle),
                ],
              ),
            ),
            SizedBox(
              height: 14,
              child: stars > 0
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < 3; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 1),
                            child: Image.asset(
                              CafeAssets.iconStar,
                              width: 12,
                              height: 12,
                              color: i < stars ? null : AppColors.faint.withValues(alpha: 0.35),
                              colorBlendMode: i < stars ? null : BlendMode.modulate,
                            ),
                          ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
