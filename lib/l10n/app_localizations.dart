import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('tr'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'ChromaPath: Connect Puzzle'**
  String get appTitle;

  /// No description provided for @homeTagline.
  ///
  /// In en, this message translates to:
  /// **'Is the waffle full?'**
  String get homeTagline;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @levels.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get levels;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @howToPlay.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get howToPlay;

  /// No description provided for @howToLine.
  ///
  /// In en, this message translates to:
  /// **'Connect matching flavors so the waffle fills up.'**
  String get howToLine;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @levelLabel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelLabel(int level);

  /// No description provided for @progressLabel.
  ///
  /// In en, this message translates to:
  /// **'Level {current} of {total}'**
  String progressLabel(int current, int total);

  /// No description provided for @nextLevel.
  ///
  /// In en, this message translates to:
  /// **'Next serving'**
  String get nextLevel;

  /// No description provided for @levelClear.
  ///
  /// In en, this message translates to:
  /// **'Waffle filled!'**
  String get levelClear;

  /// No description provided for @allClear.
  ///
  /// In en, this message translates to:
  /// **'Every waffle filled!'**
  String get allClear;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// No description provided for @lockedLevel.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get lockedLevel;

  /// No description provided for @starsLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String starsLabel(int count);

  /// No description provided for @settingsGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneral;

  /// No description provided for @settingsGame.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get settingsGame;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get settingsSound;

  /// No description provided for @settingsMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get settingsMusic;

  /// No description provided for @settingsHaptics.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get settingsHaptics;

  /// No description provided for @settingsAccessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get settingsAccessibility;

  /// No description provided for @settingsReduceMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get settingsReduceMotion;

  /// No description provided for @motionSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get motionSystem;

  /// No description provided for @motionOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get motionOn;

  /// No description provided for @motionOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get motionOff;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacy;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @openFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the page.'**
  String get openFailed;

  /// No description provided for @developer.
  ///
  /// In en, this message translates to:
  /// **'ARU Soft'**
  String get developer;

  /// No description provided for @resetProgress.
  ///
  /// In en, this message translates to:
  /// **'Reset progress'**
  String get resetProgress;

  /// No description provided for @resetProgressBody.
  ///
  /// In en, this message translates to:
  /// **'Completed levels will be cleared.'**
  String get resetProgressBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @resetAction.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetAction;

  /// No description provided for @boardLabel.
  ///
  /// In en, this message translates to:
  /// **'Puzzle board'**
  String get boardLabel;

  /// No description provided for @soundOn.
  ///
  /// In en, this message translates to:
  /// **'Sound on'**
  String get soundOn;

  /// No description provided for @soundOff.
  ///
  /// In en, this message translates to:
  /// **'Sound off'**
  String get soundOff;

  /// No description provided for @musicOn.
  ///
  /// In en, this message translates to:
  /// **'Music on'**
  String get musicOn;

  /// No description provided for @musicOff.
  ///
  /// In en, this message translates to:
  /// **'Music off'**
  String get musicOff;

  /// No description provided for @currentLevel.
  ///
  /// In en, this message translates to:
  /// **'Current level'**
  String get currentLevel;

  /// No description provided for @clearBoard.
  ///
  /// In en, this message translates to:
  /// **'Wipe this waffle?'**
  String get clearBoard;

  /// No description provided for @clearBoardYes.
  ///
  /// In en, this message translates to:
  /// **'Wipe'**
  String get clearBoardYes;

  /// No description provided for @delicious.
  ///
  /// In en, this message translates to:
  /// **'Looks delicious!'**
  String get delicious;

  /// No description provided for @chef100.
  ///
  /// In en, this message translates to:
  /// **'100 servings from the chef!'**
  String get chef100;

  /// No description provided for @nextServing.
  ///
  /// In en, this message translates to:
  /// **'Next serving'**
  String get nextServing;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @resetCreamPaths.
  ///
  /// In en, this message translates to:
  /// **'All cream paths will be cleared.'**
  String get resetCreamPaths;

  /// No description provided for @hintsLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} hints left'**
  String hintsLeft(int n);

  /// No description provided for @hintPull.
  ///
  /// In en, this message translates to:
  /// **'Hint: Pull {flavor} {direction}!'**
  String hintPull(String flavor, String direction);

  /// No description provided for @flavorStrawberry.
  ///
  /// In en, this message translates to:
  /// **'Strawberry'**
  String get flavorStrawberry;

  /// No description provided for @flavorMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get flavorMint;

  /// No description provided for @flavorLemon.
  ///
  /// In en, this message translates to:
  /// **'Lemon'**
  String get flavorLemon;

  /// No description provided for @dirUp.
  ///
  /// In en, this message translates to:
  /// **'up'**
  String get dirUp;

  /// No description provided for @dirDown.
  ///
  /// In en, this message translates to:
  /// **'down'**
  String get dirDown;

  /// No description provided for @dirLeft.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get dirLeft;

  /// No description provided for @dirRight.
  ///
  /// In en, this message translates to:
  /// **'right'**
  String get dirRight;

  /// No description provided for @wafflesReady.
  ///
  /// In en, this message translates to:
  /// **'{n} waffles ready'**
  String wafflesReady(int n);

  /// No description provided for @nextLevelCue.
  ///
  /// In en, this message translates to:
  /// **'Next: Level {n}'**
  String nextLevelCue(int n);

  /// No description provided for @sizeTab.
  ///
  /// In en, this message translates to:
  /// **'{n}×{n}'**
  String sizeTab(int n);

  /// No description provided for @playTip.
  ///
  /// In en, this message translates to:
  /// **'Connect matching flavors so the waffle fills up.'**
  String get playTip;

  /// No description provided for @howtoRuleConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect two dots of the same color'**
  String get howtoRuleConnect;

  /// No description provided for @howtoRuleNoCross.
  ///
  /// In en, this message translates to:
  /// **'Paths never cross'**
  String get howtoRuleNoCross;

  /// No description provided for @howtoRuleFill.
  ///
  /// In en, this message translates to:
  /// **'Fill every square'**
  String get howtoRuleFill;

  /// No description provided for @howtoHintTip.
  ///
  /// In en, this message translates to:
  /// **'Stuck? Tap the lightbulb!'**
  String get howtoHintTip;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @levelsBadge.
  ///
  /// In en, this message translates to:
  /// **'LEVEL'**
  String get levelsBadge;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ja',
    'ko',
    'pt',
    'tr',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'tr':
      return AppLocalizationsTr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
