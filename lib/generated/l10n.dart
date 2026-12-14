// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Take time to breathe`
  String get tagline {
    return Intl.message(
      'Take time to breathe',
      name: 'tagline',
      desc: '',
      args: [],
    );
  }

  /// `Duration`
  String get durationSettingLabel {
    return Intl.message(
      'Duration',
      name: 'durationSettingLabel',
      desc: '',
      args: [],
    );
  }

  /// `Play Sounds`
  String get playSoundSettingLabel {
    return Intl.message(
      'Play Sounds',
      name: 'playSoundSettingLabel',
      desc: '',
      args: [],
    );
  }

  /// `Zen Mode`
  String get zenModeSettingLabel {
    return Intl.message(
      'Zen Mode',
      name: 'zenModeSettingLabel',
      desc: '',
      args: [],
    );
  }

  /// `Begin`
  String get beginButton {
    return Intl.message('Begin', name: 'beginButton', desc: '', args: []);
  }

  /// `End`
  String get endButton {
    return Intl.message('End', name: 'endButton', desc: '', args: []);
  }

  /// `Home`
  String get homeButton {
    return Intl.message('Home', name: 'homeButton', desc: '', args: []);
  }

  /// `A minimal meditation app. \nThere's no paid courses and no subscriptions.\nIt's just you, the mind, and the breath.`
  String get aboutBlurb {
    return Intl.message(
      'A minimal meditation app. \nThere\'s no paid courses and no subscriptions.\nIt\'s just you, the mind, and the breath.',
      name: 'aboutBlurb',
      desc: '',
      args: [],
    );
  }

  /// `Attributions`
  String get attributonButton {
    return Intl.message(
      'Attributions',
      name: 'attributonButton',
      desc: '',
      args: [],
    );
  }

  /// `Contact`
  String get contactButton {
    return Intl.message('Contact', name: 'contactButton', desc: '', args: []);
  }

  /// `Website`
  String get websiteButton {
    return Intl.message('Website', name: 'websiteButton', desc: '', args: []);
  }

  /// `Whosoever is delighted in solitude is either a wild beast or a god.`
  String get aristotleQuote {
    return Intl.message(
      'Whosoever is delighted in solitude is either a wild beast or a god.',
      name: 'aristotleQuote',
      desc: '',
      args: [],
    );
  }

  /// `Seclusion is the price of greatness.`
  String get yogandaQuote {
    return Intl.message(
      'Seclusion is the price of greatness.',
      name: 'yogandaQuote',
      desc: '',
      args: [],
    );
  }

  /// `People who take the time to be alone usually have depth, originality, and quiet reserve.`
  String get millerQuote {
    return Intl.message(
      'People who take the time to be alone usually have depth, originality, and quiet reserve.',
      name: 'millerQuote',
      desc: '',
      args: [],
    );
  }

  /// `Breathing is the greatest pleasure in life`
  String get papiniQuote {
    return Intl.message(
      'Breathing is the greatest pleasure in life',
      name: 'papiniQuote',
      desc: '',
      args: [],
    );
  }

  /// `Breathe. Let go. And remind yourself that this very moment is the only one you know you have for sure.`
  String get oprahQuote {
    return Intl.message(
      'Breathe. Let go. And remind yourself that this very moment is the only one you know you have for sure.',
      name: 'oprahQuote',
      desc: '',
      args: [],
    );
  }

  /// `Breathe in deeply to bring your mind home to your body.`
  String get hanhQuote {
    return Intl.message(
      'Breathe in deeply to bring your mind home to your body.',
      name: 'hanhQuote',
      desc: '',
      args: [],
    );
  }

  /// `All chronic pain, suffering, and diseases are caused by a lack of oxygen at the cell level.`
  String get guytonQuote {
    return Intl.message(
      'All chronic pain, suffering, and diseases are caused by a lack of oxygen at the cell level.',
      name: 'guytonQuote',
      desc: '',
      args: [],
    );
  }

  /// `Remember to breathe. It is after all, the secret of life.`
  String get maguireQuote {
    return Intl.message(
      'Remember to breathe. It is after all, the secret of life.',
      name: 'maguireQuote',
      desc: '',
      args: [],
    );
  }

  /// `You are where you need to be. Just take a deep breath.`
  String get parillaQuote {
    return Intl.message(
      'You are where you need to be. Just take a deep breath.',
      name: 'parillaQuote',
      desc: '',
      args: [],
    );
  }

  /// `A healthy miind has an easy breath.`
  String get anonQuote {
    return Intl.message(
      'A healthy miind has an easy breath.',
      name: 'anonQuote',
      desc: '',
      args: [],
    );
  }

  /// `The nose is for breathing, the mouth is for eating.`
  String get proverbQuote {
    return Intl.message(
      'The nose is for breathing, the mouth is for eating.',
      name: 'proverbQuote',
      desc: '',
      args: [],
    );
  }

  /// `He lives most life whoever breathes most air.`
  String get browningQuote {
    return Intl.message(
      'He lives most life whoever breathes most air.',
      name: 'browningQuote',
      desc: '',
      args: [],
    );
  }

  /// `In this very breath that we now take lies the secret that all great teachers try to tell us.`
  String get matthiessenQuote {
    return Intl.message(
      'In this very breath that we now take lies the secret that all great teachers try to tell us.',
      name: 'matthiessenQuote',
      desc: '',
      args: [],
    );
  }

  /// `I took a deep breath and listened to the old bray of my heart: I am, I am, I am.`
  String get plathQuote {
    return Intl.message(
      'I took a deep breath and listened to the old bray of my heart: I am, I am, I am.',
      name: 'plathQuote',
      desc: '',
      args: [],
    );
  }

  /// `Side Length`
  String get sideLengthSettingLabel {
    return Intl.message(
      'Side Length',
      name: 'sideLengthSettingLabel',
      desc: '',
      args: [],
    );
  }

  /// `{seconds} seconds`
  String sideLengthOption(Object seconds) {
    return Intl.message(
      '$seconds seconds',
      name: 'sideLengthOption',
      desc: '',
      args: [seconds],
    );
  }

  /// `Breathe in`
  String get breatheInLabel {
    return Intl.message(
      'Breathe in',
      name: 'breatheInLabel',
      desc: '',
      args: [],
    );
  }

  /// `Hold`
  String get holdLabel {
    return Intl.message('Hold', name: 'holdLabel', desc: '', args: []);
  }

  /// `Breathe out`
  String get breatheOutLabel {
    return Intl.message(
      'Breathe out',
      name: 'breatheOutLabel',
      desc: '',
      args: [],
    );
  }

  /// `{minute} minutes`
  String presetDuration(Object minute) {
    return Intl.message(
      '$minute minutes',
      name: 'presetDuration',
      desc: '',
      args: [minute],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'fr', countryCode: 'CA'),
      Locale.fromSubtags(languageCode: 'fr', countryCode: 'FR'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
