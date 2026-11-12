import 'dart:async';

import 'package:flutter/material.dart';

import '../analytics/analytics_events.dart';
import '../analytics/analytics_service.dart';
import '../app_scope.dart';
import '../config/app_config.dart';
import '../config/tokens.dart';
import '../l10n/app_localizations.dart';
import '../ui/cafe_assets.dart';
import '../ui/cafe_button.dart';
import '../ui/cafe_images.dart';
import '../ui/cafe_scaffold.dart';

class HowToPlayScreen extends StatefulWidget {
  const HowToPlayScreen({required this.firstRun, super.key});

  final bool firstRun;

  @override
  State<HowToPlayScreen> createState() => _HowToPlayScreenState();
}

class _HowToPlayScreenState extends State<HowToPlayScreen> {
  @override
  void initState() {
    super.initState();
    AnalyticsService.instance
        .logHowToPlayOpen(widget.firstRun ? AnalyticsValues.firstRun : AnalyticsValues.settings);
    AnalyticsService.instance.logScreen(AnalyticsValues.howTo);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return CafeScaffold(
      body: Column(
        children: [
          CafeHeader(
            title: l10n.howToPlay,
            onBack: widget.firstRun ? _play : _close,
            backTooltip: l10n.back,
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final short = constraints.maxHeight < 520;
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight - 8),
                    child: Column(
                      children: [
                        NineSlice(
                          asset: CafeAssets.panelCard,
                          center: CafeSlices.panelCard,
                          padding: EdgeInsets.fromLTRB(16, short ? 14 : 18, 16, short ? 14 : 18),
                          child: Column(
                            children: [
                              Text.rich(
                                TextSpan(
                                  style: CafeFonts.baloo(size: short ? 15 : 17),
                                  children: [
                                    TextSpan(text: l10n.howToLine.split('waffle')[0]),
                                    if (l10n.howToLine.contains('waffle'))
                                      TextSpan(
                                        text: 'waffle${l10n.howToLine.split('waffle').skip(1).join('waffle')}',
                                        style: CafeFonts.baloo(size: short ? 15 : 17, color: AppColors.berry),
                                      ),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: short ? 10 : 14),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(CafeAssets.howtoBefore, height: short ? 100 : 120),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                    child: Icon(Icons.arrow_forward_rounded, color: AppColors.berry.withValues(alpha: 0.8)),
                                  ),
                                  Image.asset(CafeAssets.howtoAfter, height: short ? 100 : 120),
                                ],
                              ),
                              SizedBox(height: short ? 10 : 14),
                              _Rule(icon: CafeAssets.iconCheckWhite, badge: CafeAssets.badge1, text: l10n.howtoRuleConnect),
                              _Rule(icon: CafeAssets.iconX, badge: CafeAssets.badge0, text: l10n.howtoRuleNoCross),
                              _Rule(icon: CafeAssets.iconCheckWhite, badge: CafeAssets.badge2, text: l10n.howtoRuleFill),
                            ],
                          ),
                        ),
                        SizedBox(height: short ? 10 : 16),
                        Row(
                          children: [
                            ChefShadow(
                              height: short ? 90 : 110,
                              child: Image.asset(CafeAssets.chefPoint, height: short ? 90 : 110),
                            ),
                            Expanded(
                              child: NineSlice(
                                asset: CafeAssets.panelHint,
                                center: CafeSlices.panelHint,
                                height: 64,
                                padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
                                child: Center(
                                  child: Text(
                                    l10n.howtoHintTip,
                                    textAlign: TextAlign.center,
                                    style: CafeFonts.baloo(size: 14),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: short ? 12 : 18),
                        CafeButton(
                          label: l10n.gotIt,
                          onPressed: widget.firstRun ? _play : _close,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _close() {
    final settings = AppScope.read(context).settings;
    Navigator.of(context).pop();
    unawaited(settings.setOnboardingDone(true));
  }

  void _play() {
    final settings = AppScope.read(context).settings;
    AppScope.read(context).audio.unlock();
    unawaited(settings.setOnboardingDone(true));
    AnalyticsService.instance.logPlayTap(1);
    Navigator.of(context).pushReplacementNamed(AppRoutes.play, arguments: 0);
  }
}

class _Rule extends StatelessWidget {
  const _Rule({required this.icon, required this.badge, required this.text});

  final String icon;
  final String badge;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(badge, width: 28, height: 28),
                Image.asset(icon, width: 12, height: 12),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: CafeFonts.baloo(size: 14, weight: FontWeight.w600))),
        ],
      ),
    );
  }
}
