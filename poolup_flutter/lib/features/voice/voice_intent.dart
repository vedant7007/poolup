/// What the rider asked the PoolUp voice assistant to do.
enum VoiceIntent {
  confirm,
  decline,
  rideNow,
  sos,
  savings,
  streak,
  whenRide,
  unknown,
}

/// Keyword parser for spoken or typed commands in English, Hindi and
/// Telugu (romanized and native script). Pure Dart, no network.
///
/// Order matters: safety first, then ride now, then "no" phrases before
/// "yes" ones so "not coming" is a decline.
abstract final class VoiceIntentParser {
  static const _sos = [
    'sos',
    'help',
    'emergency',
    'danger',
    'unsafe',
    'bachao',
    'bachaao',
    'madad',
    'sahayam',
    'kapadandi',
    'kaapadandi',
    'बचाओ',
    'मदद',
    'खतरा',
    'सहायता',
    'సహాయం',
    'కాపాడండి',
    'కాపాడు',
    'ప్రమాదం',
  ];

  static const _rideNow = [
    'ride now',
    'right now',
    'car now',
    'cab now',
    'need a ride',
    'missed my bus',
    'missed the bus',
    'missed bus',
    'miss my bus',
    'bus miss',
    'bus missed',
    'bus chhut',
    'bus chut',
    'bus chhoot',
    'abhi ride',
    'ride abhi',
    'abhi chahiye',
    'ippude',
    'ippudu ride',
    'live pool',
    'अभी राइड',
    'राइड अभी',
    'बस छूट',
    'बस मिस',
    'अभी चाहिए',
    'ఇప్పుడే',
    'బస్ మిస్',
    'ఇప్పుడు రైడ్',
  ];

  static const _decline = [
    'no',
    'nope',
    'not coming',
    'not come',
    'can t come',
    'cant come',
    'cannot come',
    'won t come',
    'wont come',
    'skip',
    'cancel',
    'nahi',
    'nahin',
    'nai',
    'na',
    'ledu',
    'kaadu',
    'raanu',
    'ranu',
    'नहीं',
    'नही',
    'ना',
    'नहीं आ',
    'रद्द',
    'రాను',
    'లేదు',
    'కాదు',
    'రావడం లేదు',
  ];

  static const _savings = [
    'save',
    'saved',
    'saving',
    'savings',
    'money',
    'kitna bachaya',
    'bachaya',
    'bachat',
    'paisa',
    'paise',
    'aada',
    'entha',
    'co2',
    'carbon',
    'बचाया',
    'बचत',
    'पैसे',
    'कितना',
    'ఆదా',
    'ఎంత',
    'డబ్బు',
  ];

  static const _streak = ['streak', 'स्ट्रीक', 'స్ట్రీక్'];

  static const _when = [
    'when',
    'what time',
    'my ride',
    'next ride',
    'tomorrow s ride',
    'kab',
    'kitne baje',
    'eppudu',
    'enni gantalaki',
    'कब',
    'कितने बजे',
    'मेरी राइड',
    'ఎప్పుడు',
    'ఎన్ని గంటలకు',
    'నా రైడ్',
  ];

  static const _confirm = [
    'yes',
    'yeah',
    'yep',
    'yup',
    'sure',
    'ok',
    'okay',
    'i m in',
    'im in',
    'i am in',
    'count me in',
    'coming',
    'will come',
    'i ll come',
    'haan',
    'han',
    'ha',
    'haa',
    'haanji',
    'aa raha',
    'aa rahi',
    'aaunga',
    'aaungi',
    'avunu',
    'aunu',
    'sare',
    'vastanu',
    'vasta',
    'vastunna',
    'हाँ',
    'हां',
    'हा',
    'जी हाँ',
    'आ रहा',
    'आ रही',
    'आऊंगा',
    'आऊँगा',
    'आऊंगी',
    'ठीक है',
    'అవును',
    'వస్తాను',
    'వస్తున్నా',
    'సరే',
    'ఓకే',
  ];

  static final _punct = RegExp(r'[^\p{L}\p{M}\p{N}\s]', unicode: true);
  static final _spaces = RegExp(r'\s+');

  /// Lower case, punctuation to spaces, single spaces.
  static String normalize(String input) => input
      .toLowerCase()
      .replaceAll(_punct, ' ')
      .replaceAll(_spaces, ' ')
      .trim();

  static bool _has(String padded, List<String> phrases) =>
      phrases.any((p) => padded.contains(' $p '));

  static VoiceIntent parse(String input) {
    final text = normalize(input);
    if (text.isEmpty) return VoiceIntent.unknown;
    final padded = ' $text ';
    if (_has(padded, _sos)) return VoiceIntent.sos;
    if (_has(padded, _rideNow)) return VoiceIntent.rideNow;
    if (_has(padded, _streak)) return VoiceIntent.streak;
    if (_has(padded, _savings)) return VoiceIntent.savings;
    if (_has(padded, _decline)) return VoiceIntent.decline;
    if (_has(padded, _when)) return VoiceIntent.whenRide;
    if (_has(padded, _confirm)) return VoiceIntent.confirm;
    return VoiceIntent.unknown;
  }

  /// Yes / no for the reminder call: true, false or null (not understood).
  static bool? yesNo(String input) => switch (parse(input)) {
    VoiceIntent.confirm => true,
    VoiceIntent.decline => false,
    _ => null,
  };
}
