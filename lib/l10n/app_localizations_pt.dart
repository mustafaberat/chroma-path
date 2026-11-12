// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'ChromaPath: Connect Puzzle';

  @override
  String get homeTagline => 'Ligue cada cor.';

  @override
  String get play => 'Jogar';

  @override
  String get levels => 'Níveis';

  @override
  String get settings => 'Ajustes';

  @override
  String get howToPlay => 'Como jogar';

  @override
  String get howToLine =>
      'Arraste entre dois pontos iguais e preencha o tabuleiro.';

  @override
  String get skip => 'Pular';

  @override
  String get back => 'Voltar';

  @override
  String levelLabel(int level) {
    return 'Nível $level';
  }

  @override
  String progressLabel(int current, int total) {
    return 'Nível $current de $total';
  }

  @override
  String get nextLevel => 'Próximo nível';

  @override
  String get levelClear => 'Tabuleiro cheio';

  @override
  String get allClear => 'Todos os níveis estão cheios';

  @override
  String get playAgain => 'Jogar de novo';

  @override
  String get undo => 'Desfazer';

  @override
  String get reset => 'Reiniciar';

  @override
  String get hint => 'Dica';

  @override
  String get lockedLevel => 'Bloqueado';

  @override
  String starsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count estrelas',
      one: '1 estrela',
    );
    return '$_temp0';
  }

  @override
  String get settingsGeneral => 'Geral';

  @override
  String get settingsGame => 'Jogo';

  @override
  String get settingsAbout => 'Sobre';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Idioma do aparelho';

  @override
  String get settingsSound => 'Som';

  @override
  String get settingsMusic => 'Música';

  @override
  String get settingsHaptics => 'Vibração';

  @override
  String get settingsAccessibility => 'Acessibilidade';

  @override
  String get settingsReduceMotion => 'Reduzir movimento';

  @override
  String get motionSystem => 'Sistema';

  @override
  String get motionOn => 'Sim';

  @override
  String get motionOff => 'Não';

  @override
  String get settingsPrivacy => 'Política de privacidade';

  @override
  String get settingsVersion => 'Versão';

  @override
  String get openFailed => 'Não foi possível abrir a página.';

  @override
  String get developer => 'ARU Soft';

  @override
  String get resetProgress => 'Apagar progresso';

  @override
  String get resetProgressBody => 'Os níveis concluídos serão apagados.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get resetAction => 'Apagar';

  @override
  String get boardLabel => 'Tabuleiro';

  @override
  String get soundOn => 'Som ligado';

  @override
  String get soundOff => 'Som desligado';

  @override
  String get musicOn => 'Música ligada';

  @override
  String get musicOff => 'Música desligada';

  @override
  String get currentLevel => 'Nível atual';

  @override
  String get clearBoard => 'Limpar o tabuleiro?';

  @override
  String get clearBoardYes => 'Limpar';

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
