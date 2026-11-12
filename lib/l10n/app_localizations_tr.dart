// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'ChromaPath: Connect Puzzle';

  @override
  String get homeTagline => 'Waffle doldu mu?';

  @override
  String get play => 'Oyna';

  @override
  String get levels => 'Seviyeler';

  @override
  String get settings => 'Ayarlar';

  @override
  String get howToPlay => 'Nasıl oynanır';

  @override
  String get howToLine => 'Aynı tatları birleştir, waffle dolsun.';

  @override
  String get skip => 'Geç';

  @override
  String get back => 'Geri';

  @override
  String levelLabel(int level) {
    return 'Seviye $level';
  }

  @override
  String progressLabel(int current, int total) {
    return 'Seviye $current / $total';
  }

  @override
  String get nextLevel => 'Sonraki porsiyon';

  @override
  String get levelClear => 'Waffle doldu!';

  @override
  String get allClear => 'Bütün waffle\'lar doldu!';

  @override
  String get playAgain => 'Tekrar oyna';

  @override
  String get undo => 'Geri al';

  @override
  String get reset => 'Sıfırla';

  @override
  String get hint => 'İpucu';

  @override
  String get lockedLevel => 'Kilitli';

  @override
  String starsLabel(int count) {
    return '$count yıldız';
  }

  @override
  String get settingsGeneral => 'Genel';

  @override
  String get settingsGame => 'Oyun';

  @override
  String get settingsAbout => 'Hakkında';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsLanguageSystem => 'Cihaz dili';

  @override
  String get settingsSound => 'Ses';

  @override
  String get settingsMusic => 'Müzik';

  @override
  String get settingsHaptics => 'Titreşim';

  @override
  String get settingsAccessibility => 'Erişilebilirlik';

  @override
  String get settingsReduceMotion => 'Hareketi azalt';

  @override
  String get motionSystem => 'Sistem';

  @override
  String get motionOn => 'Açık';

  @override
  String get motionOff => 'Kapalı';

  @override
  String get settingsPrivacy => 'Gizlilik politikası';

  @override
  String get settingsVersion => 'Sürüm';

  @override
  String get openFailed => 'Sayfa açılamadı.';

  @override
  String get developer => 'ARU Soft';

  @override
  String get resetProgress => 'İlerlemeyi sil';

  @override
  String get resetProgressBody => 'Bitirilen seviyeler silinir.';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get resetAction => 'Sil';

  @override
  String get boardLabel => 'Tahta';

  @override
  String get soundOn => 'Ses açık';

  @override
  String get soundOff => 'Ses kapalı';

  @override
  String get musicOn => 'Müzik açık';

  @override
  String get musicOff => 'Müzik kapalı';

  @override
  String get currentLevel => 'Şu anki seviye';

  @override
  String get clearBoard => 'Waffle silinsin mi?';

  @override
  String get clearBoardYes => 'Sil';

  @override
  String get delicious => 'Lezzetli duruyor!';

  @override
  String get chef100 => 'Şefin elinden 100 porsiyon!';

  @override
  String get nextServing => 'Sonraki porsiyon';

  @override
  String get gotIt => 'Anladım';

  @override
  String get resetCreamPaths => 'Bütün krema yolları silinir.';

  @override
  String hintsLeft(int n) {
    return '$n ipucu kaldı';
  }

  @override
  String hintPull(String flavor, String direction) {
    return 'İpucu: $flavor $direction!';
  }

  @override
  String get flavorStrawberry => 'Çileği';

  @override
  String get flavorMint => 'Naneyi';

  @override
  String get flavorLemon => 'Limonu';

  @override
  String get dirUp => 'yukarı çek';

  @override
  String get dirDown => 'aşağı çek';

  @override
  String get dirLeft => 'sola çek';

  @override
  String get dirRight => 'sağa çek';

  @override
  String wafflesReady(int n) {
    return '$n waffle hazır';
  }

  @override
  String nextLevelCue(int n) {
    return 'Sıradaki: Seviye $n';
  }

  @override
  String sizeTab(int n) {
    return '$n×$n';
  }

  @override
  String get playTip => 'Aynı tatları birleştir, waffle dolsun.';

  @override
  String get howtoRuleConnect => 'Aynı renkteki iki noktayı bağla';

  @override
  String get howtoRuleNoCross => 'Yollar birbirini kesmez';

  @override
  String get howtoRuleFill => 'Bütün kareleri doldur';

  @override
  String get howtoHintTip => 'Sıkışırsan ampule dokun!';

  @override
  String get home => 'Ana sayfa';

  @override
  String get levelsBadge => 'SEVİYE';
}
