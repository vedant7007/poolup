/// Language and emergency detection for the assistant. Pure functions,
/// unit tested in test/unit/assistant_test.dart.
library;

class Lang {
  static const supported = {'en', 'hi', 'te'};

  static final _devanagari = RegExp(r'[\u0900-\u097F]');
  static final _telugu = RegExp(r'[\u0C00-\u0C7F]');

  /// Common Hindi words written in Latin letters (Hinglish).
  static const _hinglish = {
    'hai',
    'hain',
    'kya',
    'kyu',
    'kyun',
    'mujhe',
    'mujhko',
    'mera',
    'meri',
    'mere',
    'nahi',
    'nahin',
    'kahan',
    'kaha',
    'jana',
    'jaana',
    'chahiye',
    'bhai',
    'bhaiya',
    'kab',
    'kitna',
    'kitne',
    'aap',
    'aapka',
    'hum',
    'gaadi',
    'gadi',
    'abhi',
    'kal',
    'aaj',
    'haan',
    'theek',
    'thik',
    'karo',
    'kijiye',
    'batao',
    'bataiye',
    'chalo',
    'raha',
    'rahi',
    'rahe',
    'ho',
    'hoon',
    'hu',
    'main',
    'mai',
    'ko',
    'se',
    'ka',
    'ki',
    'ke',
    'bachao',
    'madad',
    'ghar',
    'daftar',
    'paisa',
    'paise',
    'samay',
    'baje',
    'jaldi',
    'accha',
    'acha',
    'namaste',
    'shukriya',
    'dhanyavad',
    'kaun',
    'kaise',
  };

  /// Common Telugu words written in Latin letters (Tenglish).
  static const _tenglish = {
    'ekkada',
    'enti',
    'emiti',
    'kavali',
    'kaavali',
    'cheppandi',
    'cheppu',
    'vellali',
    'vellaali',
    'velthanu',
    'naaku',
    'naku',
    'nenu',
    'meeru',
    'miru',
    'undi',
    'ledu',
    'baaga',
    'bagundi',
    'ela',
    'entha',
    'eppudu',
    'repu',
    'ivala',
    'ippudu',
    'avunu',
    'sare',
    'kaadu',
    'raanu',
    'vastanu',
    'vasthanu',
    'kapadandi',
    'kaapadandi',
    'sahayam',
    'illu',
    'intiki',
    'andi',
    'garu',
    'chesi',
    'cheyyandi',
    'ikkada',
    'akkada',
    'dhanyavadalu',
    'namaskaram',
    'emaindi',
    'bayam',
    'bhayam',
    'ostunnaru',
    'vastunnaru',
  };

  static List<String> _words(String text) => text
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z\s]'), ' ')
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();

  /// en, hi or te for [text]. Script wins; then Hinglish/Tenglish words;
  /// very short or empty text keeps the [hint] (the app or call language).
  static String detect(String text, {String hint = 'en'}) {
    final h = supported.contains(hint) ? hint : 'en';
    final te = _telugu.allMatches(text).length;
    final hi = _devanagari.allMatches(text).length;
    if (te > 0 || hi > 0) return te >= hi ? 'te' : 'hi';
    final words = _words(text);
    if (words.isEmpty) return h;
    var hiScore = 0, teScore = 0;
    for (final w in words) {
      if (_hinglish.contains(w)) hiScore++;
      if (_tenglish.contains(w)) teScore++;
    }
    if (hiScore == 0 && teScore == 0) {
      // "ok", "yes", "8 30" carry no language: keep the conversation's.
      return words.length <= 2 ? h : 'en';
    }
    if (teScore > hiScore) return 'te';
    if (hiScore > teScore) return 'hi';
    return h == 'en' ? 'hi' : h;
  }

  /// True when Hindi or Telugu is written in Latin letters (so a chat
  /// reply can mirror it).
  static bool isRomanized(String text) =>
      !_telugu.hasMatch(text) && !_devanagari.hasMatch(text);
}

/// Danger signals. A strong phrase raises SOS at once, before the
/// language model is even asked, so it also works when the model is down.
class Emergency {
  static const _strong = [
    // English
    'sos', 'emergency', 'accident', 'unsafe', 'not safe', 'i am in danger',
    "i'm in danger", 'in danger', 'following me', 'followed me', 'stalking me',
    'harass', 'molest', 'touching me', 'touched me', 'attack', 'kidnap',
    'help me please', 'please help me', 'save me', 'call police',
    'i need help', 'need help now', 'i need urgent help', 'urgent help',
    'mujhe madad chahiye', 'madad chahiye', 'मुझे मदद चाहिए', 'मदद चाहिए',
    'i am not safe', "i'm not safe", 'someone is following',
    'call the police', 'chest pain', 'heart attack', 'cant breathe',
    "can't breathe", 'cannot breathe', 'bleeding', 'fainted', 'unconscious',
    'driver is drunk', 'drunk driver', 'threatening me', 'he hit me',
    'scared for my life', 'rash driving', 'stop the car',
    // Hindi (Latin and Devanagari)
    'bachao', 'bachaao', 'bacha lo', 'madad karo', 'madad kijiye',
    'khatra', 'peecha kar', 'pichha kar', 'chhed', 'police bulao',
    'बचाओ', 'बचा लो', 'मदद करो', 'मदद कीजिए', 'खतरा', 'खतरे', 'दुर्घटना',
    'एक्सीडेंट', 'पीछा कर', 'छेड़', 'पुलिस बुलाओ', 'सीने में दर्द',
    // Telugu (Latin and Telugu)
    'kapadandi', 'kaapadandi', 'kapadu', 'kaapaadu', 'pramadam', 'pramaadam',
    'pramadamu',
    'sahayam cheyandi',
    'police ni pilavandi',
    'venakale vastunnadu',
    'కాపాడండి', 'కాపాడు', 'ప్రమాదం', 'సహాయం చేయండి', 'రక్షించండి',
    'వెంబడిస్తున్నాడు', 'పోలీసులను పిలవండి', 'ఛాతి నొప్పి',
  ];

  /// Lone cries for help: only an emergency when that is (nearly) all
  /// the message says, so "help me find a ride" is not one.
  static const _alone = {
    'help',
    'help help',
    'help me',
    'please help',
    'madad',
    'मदद',
    'sahayam',
    'సహాయం',
    'help please',
  };

  static String _norm(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[.,!?;:()"\-_]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static bool detect(String text) {
    final t = _norm(text);
    if (t.isEmpty) return false;
    if (_alone.contains(t)) return true;
    final padded = ' $t ';
    for (final k in _strong) {
      final latin = RegExp(r'^[a-z\x27 ]+$').hasMatch(k);
      // Latin phrases match from a word start ("harass" covers
      // "harassing"); short ones must be whole words ("sos" not "sosa").
      // Indic scripts match anywhere (they inflect with suffixes).
      final hit = !latin
          ? t.contains(k)
          : k.length <= 4
          ? padded.contains(' $k ')
          : padded.contains(' $k');
      if (hit) return true;
    }
    return false;
  }
}
