import 'package:aru_mobile_kit/aru_mobile_kit.dart';

/// Game-facing names; shared constants come from the kit.
class AnalyticsEvents {
  AnalyticsEvents._();

  static const appOpen = AruAnalyticsEvents.appOpen;
  static const screenOpen = AruAnalyticsEvents.screenOpen;
  static const playTap = AruAnalyticsEvents.playTap;
  static const levelStart = 'level_start';
  static const levelEnd = 'level_end';
  static const levelQuit = 'level_quit';
  static const settingsOpen = 'settings_open';
  static const howToPlayOpen = 'how_to_play_open';
  static const settingsChange = AruAnalyticsEvents.settingsChange;
}

class AnalyticsParams {
  AnalyticsParams._();

  static const deviceId = 'device_id';
  static const openCount = AruAnalyticsParams.openCount;
  static const screen = AruAnalyticsParams.screen;
  static const level = 'level';
  static const result = 'result';
  static const durationSec = AruAnalyticsParams.durationSec;
  static const stars = 'stars';
  static const hintsUsed = 'hints_used';
  static const resetsUsed = 'resets_used';
  static const from = 'from';
  static const source = 'source';
  static const setting = AruAnalyticsParams.setting;
  static const value = AruAnalyticsParams.value;
}

class AnalyticsValues {
  AnalyticsValues._();

  static const clear = 'clear';
  static const home = AruAnalyticsValues.home;
  static const levels = 'levels';
  static const play = AruAnalyticsValues.play;
  static const settings = AruAnalyticsValues.settings;
  static const howTo = AruAnalyticsValues.howTo;
  static const firstRun = 'first_run';
  static const back = 'back';
  static const language = AruAnalyticsValues.language;
  static const sound = AruAnalyticsValues.sound;
  static const music = AruAnalyticsValues.music;
  static const haptics = AruAnalyticsValues.haptics;
  static const reduceMotion = AruAnalyticsValues.reduceMotion;
}

class AnalyticsLimits {
  AnalyticsLimits._();

  static const maxName = AruAnalyticsLimits.maxName;
  static const maxParams = AruAnalyticsLimits.maxParams;
  static const maxStringValue = AruAnalyticsLimits.maxStringValue;
  static const maxUserPropertyValue = AruAnalyticsLimits.maxUserPropertyValue;
}
