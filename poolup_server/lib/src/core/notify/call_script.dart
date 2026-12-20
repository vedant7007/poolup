/// Fixed lines and intent checks for the PoolUp phone line and WhatsApp.
/// Pure, unit tested in test/unit/twilio_test.dart.
library;

class CallScript {
  static const signUpUrl = 'https://poolup.serverpod.space';

  static String greeting(String lang, String firstName) => switch (lang) {
    'hi' =>
      'नमस्ते $firstName! मैं PoolUp से बोल रही हूँ। बताइए, मैं आपकी क्या मदद करूँ? '
          'आप अपनी राइड, ड्राइवर या किराये के बारे में पूछ सकते हैं। मुसीबत में हों तो बस मदद बोलिए।',
    'te' =>
      'నమస్తే $firstName! నేను PoolUp నుండి మాట్లాడుతున్నాను. మీకు ఏం సహాయం కావాలి? '
          'మీ రైడ్, డ్రైవర్ లేదా ఖర్చు గురించి అడగవచ్చు. ఇబ్బందిలో ఉంటే సహాయం అని చెప్పండి.',
    _ =>
      'Hello $firstName! This is PoolUp. How can I help you today? '
          'You can ask about your ride, your driver or the cost. '
          'If you are in trouble, just say help.',
  };

  /// Said after the English greeting so callers can switch language.
  static const offerHindi = 'हिंदी में बात करने के लिए हिंदी बोलिए।';
  static const offerTelugu = 'తెలుగులో మాట్లాడటానికి తెలుగు అనండి.';

  static String switched(String lang) => switch (lang) {
    'hi' => 'ठीक है, अब हम हिंदी में बात करेंगे। बताइए, मैं क्या मदद करूँ?',
    'te' => 'సరే, ఇప్పుడు తెలుగులో మాట్లాడుదాం. చెప్పండి, ఏం సహాయం కావాలి?',
    _ => 'Okay, we will talk in English. How can I help?',
  };

  static String notHeard(String lang) => switch (lang) {
    'hi' => 'माफ़ कीजिए, मुझे सुनाई नहीं दिया। कृपया फिर से बताइए।',
    'te' => 'క్షమించండి, నాకు వినిపించలేదు. దయచేసి మళ్ళీ చెప్పండి.',
    _ => 'Sorry, I did not catch that. Please tell me again.',
  };

  static String goodbye(String lang) => switch (lang) {
    'hi' => 'PoolUp को फ़ोन करने के लिए धन्यवाद। अपना ध्यान रखिए। नमस्ते।',
    'te' => 'PoolUp కి కాల్ చేసినందుకు ధన్యవాదాలు. జాగ్రత్తగా ఉండండి. నమస్తే.',
    _ => 'Thank you for calling PoolUp. Take care. Goodbye.',
  };

  static String silentGoodbye(String lang) => switch (lang) {
    'hi' => 'मुझे कुछ सुनाई नहीं दिया। जब चाहें फिर से फ़ोन कीजिए। नमस्ते।',
    'te' => 'నాకు ఏమీ వినిపించలేదు. ఎప్పుడైనా మళ్ళీ కాల్ చేయండి. నమస్తే.',
    _ => 'I could not hear anything. Call again any time. Goodbye.',
  };

  static String oneMoment(String lang) => switch (lang) {
    'hi' => 'एक पल रुकिए, मैं देख रही हूँ।',
    'te' => 'ఒక్క క్షణం, చూస్తున్నాను.',
    _ => 'One moment, let me check.',
  };

  static String tooSlow(String lang) => switch (lang) {
    'hi' => 'माफ़ कीजिए, इसमें ज़्यादा समय लग रहा है। कृपया एक बार फिर बताइए।',
    'te' =>
      'క్షమించండి, ఇది ఎక్కువ సమయం తీసుకుంటోంది. దయచేసి మళ్ళీ ఒకసారి చెప్పండి.',
    _ => 'Sorry, that is taking too long. Please say it once more.',
  };

  static String anythingElse(String lang) => switch (lang) {
    'hi' => 'और कुछ?',
    'te' => 'ఇంకేమైనా కావాలా?',
    _ => 'Anything else?',
  };

  static String sosOffer(String lang) => switch (lang) {
    'hi' =>
      'मैंने आपके परिवार को आपकी लोकेशन के साथ अलर्ट भेज दिया है। '
          'क्या मैं आपको अभी 112 इमरजेंसी से जोड़ूँ? हाँ या ना बोलिए।',
    'te' =>
      'మీ కుటుంబానికి మీ లొకేషన్‌తో అలర్ట్ పంపించాను. '
          'ఇప్పుడే 112 ఎమర్జెన్సీకి కనెక్ట్ చేయాలా? అవును లేదా వద్దు అని చెప్పండి.',
    _ =>
      'I have alerted your family with your location. '
          'Do you want me to connect you to emergency number 112 now? '
          'Please say yes or no.',
  };

  static String connecting112(String lang) => switch (lang) {
    'hi' => 'आपको अभी 112 से जोड़ रही हूँ। लाइन पर बने रहिए।',
    'te' => 'మిమ్మల్ని ఇప్పుడే 112 కి కలుపుతున్నాను. లైన్‌లో ఉండండి.',
    _ => 'Connecting you to 112 now. Please stay on the line.',
  };

  static const unknownCaller =
      'Welcome to PoolUp. This phone number is not registered yet. '
      'Please ask a family member to sign up in the PoolUp app at '
      'poolup dot serverpod dot space with this number, then call again. Goodbye.';

  static String unknownWhatsApp(String? profileName) {
    final n = profileName?.trim();
    final hi = n == null || n.isEmpty ? 'Hi!' : 'Hi $n!';
    return '$hi This WhatsApp number is not on PoolUp yet. Sign up at '
        '$signUpUrl with this phone number, then message me here again. '
        'I can find you a ride, track your trip and alert your family in an '
        'emergency.';
  }

  static const mediaOnly =
      'I can read text, voice notes and shared locations. Please type or '
      'speak your question, or share your location.';

  static const voiceNotHeard =
      'Sorry, I could not hear that voice note clearly. Please say it '
      'again a little slowly, or type it.';

  static const locationOnly = 'Here is my location';

  static String _norm(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}\s]', unicode: true), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  /// Language the caller asked to switch to ("Hindi", "हिंदी", "Telugu",
  /// "తెలుగు"), only when that is basically all they said.
  static String? languageRequest(String speech) {
    final s = _norm(speech);
    if (s.isEmpty || s.split(' ').length > 4) return null;
    if (RegExp(r'(^| )(hindi|हिंदी|हिन्दी)( |$)').hasMatch(s)) return 'hi';
    if (RegExp(r'(^| )(telugu|తెలుగు)( |$)').hasMatch(s)) return 'te';
    if (RegExp(r'(^| )(english|इंग्लिश|ఇంగ్లీష్)( |$)').hasMatch(s)) {
      return 'en';
    }
    return null;
  }

  static final _bye = RegExp(
    r'(^| )(bye|goodbye|good bye|bye bye|that s all|thats all|nothing else|'
    r'no thanks|no thank you|alvida|bas itna hi|बाय|अलविदा|बस इतना ही|'
    r'और कुछ नहीं|बाय बाय|ఇంకేమీ లేదు|బై|సరే బై)( |$)',
  );

  /// Caller wants to end the call.
  static bool isGoodbye(String speech) {
    final s = _norm(speech);
    if (s.isEmpty) return false;
    return _bye.hasMatch(s);
  }

  static final _yes = RegExp(
    r'(^| )(yes|yeah|yep|ya|haan|han|ha|haa|ji|ji haan|okay|ok|please|connect|'
    r'हाँ|हां|जी|हाँ जी|ठीक है|అవును|ఔను|సరే|కలపండి)( |$)',
  );
  static final _no = RegExp(
    r'(^| )(no|nope|nahi|nahin|mat|na|नहीं|ना|मत|వద్దు|లేదు|కాదు)( |$)',
  );

  /// True for a clear yes, false for a clear no, null otherwise.
  static bool? yesNo(String speech) {
    final s = _norm(speech);
    final no = _no.hasMatch(s);
    final yes = _yes.hasMatch(s);
    if (no && !yes) return false;
    if (yes && !no) return true;
    return null;
  }
}
