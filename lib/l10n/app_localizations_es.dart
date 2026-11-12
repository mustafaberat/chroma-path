// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'ChromaPath: Connect Puzzle';

  @override
  String get homeTagline => 'Conecta cada color.';

  @override
  String get play => 'Jugar';

  @override
  String get levels => 'Niveles';

  @override
  String get settings => 'Ajustes';

  @override
  String get howToPlay => 'Cómo jugar';

  @override
  String get howToLine =>
      'Arrastra entre dos puntos iguales y llena el tablero.';

  @override
  String get skip => 'Saltar';

  @override
  String get back => 'Atrás';

  @override
  String levelLabel(int level) {
    return 'Nivel $level';
  }

  @override
  String progressLabel(int current, int total) {
    return 'Nivel $current de $total';
  }

  @override
  String get nextLevel => 'Siguiente nivel';

  @override
  String get levelClear => 'Tablero lleno';

  @override
  String get allClear => 'Todos los niveles están llenos';

  @override
  String get playAgain => 'Jugar de nuevo';

  @override
  String get undo => 'Deshacer';

  @override
  String get reset => 'Reiniciar';

  @override
  String get hint => 'Pista';

  @override
  String get lockedLevel => 'Bloqueado';

  @override
  String starsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count estrellas',
      one: '1 estrella',
    );
    return '$_temp0';
  }

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsGame => 'Juego';

  @override
  String get settingsAbout => 'Información';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Idioma del dispositivo';

  @override
  String get settingsSound => 'Sonido';

  @override
  String get settingsMusic => 'Música';

  @override
  String get settingsHaptics => 'Vibración';

  @override
  String get settingsAccessibility => 'Accesibilidad';

  @override
  String get settingsReduceMotion => 'Reducir movimiento';

  @override
  String get motionSystem => 'Sistema';

  @override
  String get motionOn => 'Sí';

  @override
  String get motionOff => 'No';

  @override
  String get settingsPrivacy => 'Política de privacidad';

  @override
  String get settingsVersion => 'Versión';

  @override
  String get openFailed => 'No se pudo abrir la página.';

  @override
  String get developer => 'ARU Soft';

  @override
  String get resetProgress => 'Borrar progreso';

  @override
  String get resetProgressBody => 'Se borrarán los niveles completados.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get resetAction => 'Borrar';

  @override
  String get boardLabel => 'Tablero';

  @override
  String get soundOn => 'Sonido activado';

  @override
  String get soundOff => 'Sonido desactivado';

  @override
  String get musicOn => 'Música activada';

  @override
  String get musicOff => 'Música desactivada';

  @override
  String get currentLevel => 'Nivel actual';

  @override
  String get clearBoard => '¿Borrar el tablero?';

  @override
  String get clearBoardYes => 'Borrar';

  @override
  String get delicious => 'Looks delicious!';

  @override
  String get chef100 => '100 servings from the chef!';

  @override
  String get nextServing => 'Next serving';

  @override
  String get gotIt => 'Got it';

  @override
  String get resetCreamPaths => 'All cream paths will be cleared.';

  @override
  String hintsLeft(int n) {
    return '$n hints left';
  }

  @override
  String hintPull(String flavor, String direction) {
    return 'Hint: Pull $flavor $direction!';
  }

  @override
  String get flavorStrawberry => 'Strawberry';

  @override
  String get flavorMint => 'Mint';

  @override
  String get flavorLemon => 'Lemon';

  @override
  String get dirUp => 'up';

  @override
  String get dirDown => 'down';

  @override
  String get dirLeft => 'left';

  @override
  String get dirRight => 'right';

  @override
  String wafflesReady(int n) {
    return '$n waffles ready';
  }

  @override
  String nextLevelCue(int n) {
    return 'Next: Level $n';
  }

  @override
  String sizeTab(int n) {
    return '$n×$n';
  }

  @override
  String get playTip => 'Connect matching flavors so the waffle fills up.';

  @override
  String get howtoRuleConnect => 'Connect two dots of the same color';

  @override
  String get howtoRuleNoCross => 'Paths never cross';

  @override
  String get howtoRuleFill => 'Fill every square';

  @override
  String get howtoHintTip => 'Stuck? Tap the lightbulb!';

  @override
  String get home => 'Home';

  @override
  String get levelsBadge => 'LEVEL';
}
