/// Chroma Path analytics — backed by [aru_mobile_kit].
library;

import 'package:aru_mobile_kit/aru_mobile_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'analytics_events.dart';

export 'package:aru_mobile_kit/aru_mobile_kit.dart'
    show AnalyticsSink, ConsoleAnalyticsSink, connectFirebaseAnalytics;

class AnalyticsService {
  AnalyticsService([AruAnalytics? inner]) : _inner = inner ?? AruAnalytics();

  static AnalyticsService instance = AnalyticsService(AruAnalytics.instance);

  final AruAnalytics _inner;

  bool get isEnabled => _inner.isEnabled;

  static void debugResetInstance() {
    instance = AnalyticsService(AruAnalytics());
  }

  Future<void> start(
    SharedPreferences prefs, {
    AnalyticsConnector connect = connectFirebaseAnalytics,
  }) => _inner.start(prefs, connect: connect);

  void logScreen(String screen) => _inner.screen(screen);

  void logPlayTap(int level) =>
      _inner.log(AnalyticsEvents.playTap, {AnalyticsParams.level: level});

  void logLevelStart(int level) =>
      _inner.log(AnalyticsEvents.levelStart, {AnalyticsParams.level: level});

  void logLevelEnd({
    required int level,
    required int durationSec,
    required int stars,
    required int hintsUsed,
    required int resetsUsed,
  }) {
    _inner.log(AnalyticsEvents.levelEnd, {
      AnalyticsParams.level: level,
      AnalyticsParams.result: AnalyticsValues.clear,
      AnalyticsParams.durationSec: durationSec,
      AnalyticsParams.stars: stars,
      AnalyticsParams.hintsUsed: hintsUsed,
      AnalyticsParams.resetsUsed: resetsUsed,
    });
  }

  void logLevelQuit({
    required int level,
    required int durationSec,
    required String from,
  }) {
    _inner.log(AnalyticsEvents.levelQuit, {
      AnalyticsParams.level: level,
      AnalyticsParams.durationSec: durationSec,
      AnalyticsParams.from: from,
    });
  }

  void logSettingsOpen(String source) => _inner.log(
    AnalyticsEvents.settingsOpen,
    {AnalyticsParams.source: source},
  );

  void logHowToPlayOpen(String source) => _inner.log(
    AnalyticsEvents.howToPlayOpen,
    {AnalyticsParams.source: source},
  );

  void logSettingsChange(String setting, String value) =>
      _inner.settingsChange(setting, value);
}
