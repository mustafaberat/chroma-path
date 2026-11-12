import 'package:flutter/material.dart';

import '../analytics/analytics_events.dart';
import '../analytics/analytics_service.dart';
import '../app_scope.dart';
import '../config/app_config.dart';
import '../config/tokens.dart';
import '../game/levels.dart';
import '../l10n/app_localizations.dart';
import '../ui/cafe_assets.dart';
import '../ui/cafe_button.dart';
import '../ui/cafe_images.dart';
import '../ui/cafe_scaffold.dart';
import '../widgets/banner_slot.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.logScreen(AnalyticsValues.home);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final settings = AppScope.read(context).settings;
      if (settings.onboardingDone) return;
      Navigator.of(context).pushNamed(AppRoutes.howTo, arguments: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final l10n = AppLocalizations.of(context);

    return CafeScaffold(
      bottom: const BannerSlot(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final short = constraints.maxHeight < 640;
          final heroH = short ? 150.0 : 190.0;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  children: [
                    SizedBox(height: short ? 8 : 18),
                    Image.asset(
                      CafeAssets.logo,
                      height: short ? 52 : 64,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                    ),
                    SizedBox(height: short ? 6 : 10),
                    Text(
                      l10n.homeTagline,
                      textAlign: TextAlign.center,
                      style: CafeFonts.baloo(size: short ? 16 : 19, color: AppColors.ink),
                    ),
                    SizedBox(height: short ? 8 : 14),
                    SizedBox(
                      height: heroH,
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            right: short ? 0 : 8,
                            child: Transform.rotate(
                              angle: -8 * 3.14159265 / 180,
                              child: Image.asset(
                                CafeAssets.boardHomeHero,
                                height: heroH * 0.92,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          Positioned(
                            left: short ? -6 : 0,
                            bottom: -4,
                            child: ChefShadow(
                              height: heroH * 1.05,
                              child: Image.asset(
                                CafeAssets.chefHome,
                                height: heroH * 1.05,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(flex: 2),
                    ListenableBuilder(
                      listenable: services.progress,
                      builder: (context, _) {
                        final progress = services.progress;
                        final fraction = progress.frontier / progress.stars.length;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            NineSlice(
                              asset: CafeAssets.panelCard,
                              center: CafeSlices.panelCard,
                              height: short ? 78 : 88,
                              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    progress.finishedAll
                                        ? l10n.allClear
                                        : l10n.progressLabel(progress.currentNumber, Levels.all.length),
                                    textAlign: TextAlign.center,
                                    style: CafeFonts.baloo(size: 15),
                                  ),
                                  const SizedBox(height: 8),
                                  Expanded(
                                    child: LayoutBuilder(
                                      builder: (context, bar) {
                                        return Stack(
                                          children: [
                                            NineSlice(
                                              asset: CafeAssets.progressTrack,
                                              center: CafeSlices.progress,
                                              width: bar.maxWidth,
                                              height: bar.maxHeight.clamp(12, 18),
                                            ),
                                            ClipRect(
                                              child: Align(
                                                alignment: Alignment.centerLeft,
                                                widthFactor: fraction.clamp(0.04, 1.0),
                                                child: NineSlice(
                                                  asset: CafeAssets.progressFill,
                                                  center: CafeSlices.progress,
                                                  width: bar.maxWidth,
                                                  height: bar.maxHeight.clamp(12, 18),
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: short ? 10 : 14),
                            CafeButton(
                              label: progress.finishedAll ? l10n.playAgain : l10n.play,
                              onPressed: () => _play(context),
                              icon: Image.asset(CafeAssets.iconPlay, width: 16, height: 16),
                            ),
                            const SizedBox(height: 8),
                            CafeButton(
                              style: CafeBtnStyle.panel,
                              label: l10n.levels,
                              onPressed: () {
                                services.audio.unlock();
                                AnalyticsService.instance.logScreen(AnalyticsValues.levels);
                                Navigator.of(context).pushNamed(AppRoutes.levels);
                              },
                            ),
                            const SizedBox(height: 8),
                            CafeButton(
                              style: CafeBtnStyle.panel,
                              label: l10n.settings,
                              onPressed: () {
                                AnalyticsService.instance.logSettingsOpen(AnalyticsValues.home);
                                Navigator.of(context).pushNamed(AppRoutes.settings);
                              },
                              icon: Image.asset(CafeAssets.iconGear, width: 18, height: 18),
                            ),
                          ],
                        );
                      },
                    ),
                    SizedBox(height: short ? 6 : 10),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _play(BuildContext context) {
    final services = AppScope.read(context);
    services.audio.unlock();
    final progress = services.progress;
    final index = progress.finishedAll ? 0 : progress.frontier;
    AnalyticsService.instance.logPlayTap(index + 1);
    Navigator.of(context).pushNamed(AppRoutes.play, arguments: index);
  }
}
