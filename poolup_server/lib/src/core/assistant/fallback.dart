/// Rule-based answers used when the language model is not configured or
/// does not answer in time. Reuses the voice reminder logic so the
/// assistant still helps: next ride, yes/no for tomorrow, and SOS.
library;

import 'package:serverpod/serverpod.dart';

import '../ride_engine.dart';
import '../voice.dart';
import 'tools.dart';

class Fallback {
  static String _pick(String lang, String en, String hi, String te) =>
      switch (lang) {
        'hi' => hi,
        'te' => te,
        _ => en,
      };

  static String emergencyText(String lang) => _pick(
    lang,
    'I have raised an SOS for you. If you are in danger, please call 112 '
        'right now. Are you safe? Tell me where you are.',
    'मैंने आपका SOS दर्ज कर दिया है। अगर आप खतरे में हैं तो अभी 112 पर कॉल '
        'कीजिए। क्या आप सुरक्षित हैं? मुझे बताइए आप कहाँ हैं।',
    'మీ SOS నమోదు చేశాను. మీరు ప్రమాదంలో ఉంటే వెంటనే 112 కి కాల్ చేయండి. '
        'మీరు క్షేమంగా ఉన్నారా? మీరు ఎక్కడ ఉన్నారో చెప్పండి.',
  );

  static String sorryText(String lang) => _pick(
    lang,
    'Sorry, I am having a little trouble right now. I can tell you about '
        'your next ride. If you are in danger, say help or call 112.',
    'माफ़ कीजिए, अभी मुझे थोड़ी दिक्कत हो रही है। मैं आपकी अगली राइड के बारे '
        'में बता सकती हूँ। अगर आप खतरे में हैं तो मदद बोलिए या 112 पर कॉल कीजिए।',
    'క్షమించండి, ఇప్పుడు నాకు కొంచెం ఇబ్బందిగా ఉంది. మీ తదుపరి రైడ్ గురించి '
        'చెప్పగలను. మీరు ప్రమాదంలో ఉంటే సహాయం అని చెప్పండి లేదా 112 కి కాల్ చేయండి.',
  );

  static String noAccountText(String lang) => _pick(
    lang,
    'Sorry, I could not find your PoolUp account.',
    'माफ़ कीजिए, आपका PoolUp खाता नहीं मिला।',
    'క్షమించండి, మీ PoolUp ఖాతా దొరకలేదు.',
  );

  static String confirmedText(String lang, bool coming) => coming
      ? _pick(
          lang,
          'Done. I have told your crew you are coming tomorrow.',
          'हो गया। मैंने आपकी क्रू को बता दिया है कि आप कल आ रहे हैं।',
          'అయిపోయింది. మీరు రేపు వస్తున్నారని మీ క్రూకి చెప్పాను.',
        )
      : _pick(
          lang,
          'Okay. I have told your crew you are not coming tomorrow.',
          'ठीक है। मैंने आपकी क्रू को बता दिया है कि आप कल नहीं आ रहे।',
          'సరే. మీరు రేపు రావడం లేదని మీ క్రూకి చెప్పాను.',
        );

  static String noCrewText(String lang) => _pick(
    lang,
    'You are not in a crew yet, so there is no ride to confirm.',
    'आप अभी किसी क्रू में नहीं हैं, इसलिए कन्फ़र्म करने के लिए कोई राइड नहीं है।',
    'మీరు ఇంకా ఏ క్రూలోనూ లేరు, కాబట్టి నిర్ధారించడానికి రైడ్ లేదు.',
  );

  static final _tomorrow = RegExp(
    r'\b(tomorrow|kal|repu)\b|कल|రేపు',
    caseSensitive: false,
  );
  static final _ride = RegExp(
    r'\b(ride|rides|crew|pickup|gaadi|gadi|bandi|kab|eppudu|when)\b|'
    r'राइड|गाड़ी|गाडी|कब|రైడ్|బండి|ఎప్పుడు',
    caseSensitive: false,
  );

  static bool mentionsTomorrow(String text) => _tomorrow.hasMatch(text);
  static bool mentionsRide(String text) => _ride.hasMatch(text);

  /// Did the last assistant turn ask about tomorrow's ride?
  static bool askedAboutTomorrow(String? lastAssistant) =>
      lastAssistant != null &&
      lastAssistant.contains('?') &&
      mentionsTomorrow(lastAssistant);

  /// The rule-based reply. Never throws.
  static Future<String> reply(
    ToolContext c, {
    required String text,
    required String lang,
    String? lastAssistant,
  }) async {
    if (c.sosRaised) return emergencyText(lang);
    try {
      final answer = Voice.parseAnswer(text);
      if (answer != null &&
          (mentionsTomorrow(text) || askedAboutTomorrow(lastAssistant))) {
        final crew = await RideEngine.activeCrewFor(c.session, c.riderId);
        if (crew == null) return noCrewText(lang);
        await RideEngine.confirmTomorrow(
          c.session,
          c.riderId,
          answer,
          'assistant_${c.channel}',
        );
        c.action = 'open_ride';
        return confirmedText(lang, answer);
      }
      if (mentionsRide(text) || mentionsTomorrow(text)) {
        final p = await Voice.reminderScript(c.session, c.riderId, lang);
        if (p.hasRide) c.action = 'open_ride';
        return p.text;
      }
    } catch (e) {
      c.session.log('assistant fallback failed: $e', level: LogLevel.warning);
    }
    return sorryText(lang);
  }
}
