/// TwiML building, language voices and Twilio webhook signatures.
/// Pure helpers, unit tested in test/unit/twilio_test.dart.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Voice and speech settings per app language (en, hi, te).
class VoiceLang {
  const VoiceLang(this.code, this.locale, this.voice);

  /// App language: en, hi or te.
  final String code;

  /// Twilio `<Say>` / `<Gather>` language, e.g. en-IN.
  final String locale;

  /// Natural sounding Twilio voice for that language.
  final String voice;

  static const en = VoiceLang('en', 'en-IN', 'Google.en-IN-Neural2-A');
  static const hi = VoiceLang('hi', 'hi-IN', 'Google.hi-IN-Neural2-A');
  static const te = VoiceLang('te', 'te-IN', 'Google.te-IN-Standard-A');

  static VoiceLang of(String? code) => switch (code) {
    'hi' => hi,
    'te' => te,
    _ => en,
  };
}

/// Guesses en / hi / te from the script of [text]. Romanised Hindi
/// stays "en"; the assistant still answers in the language it detects.
String detectLanguage(String text) {
  var deva = 0, telugu = 0;
  for (final r in text.runes) {
    if (r >= 0x0900 && r <= 0x097F) deva++;
    if (r >= 0x0C00 && r <= 0x0C7F) telugu++;
  }
  if (deva == 0 && telugu == 0) return 'en';
  return telugu > deva ? 'te' : 'hi';
}

/// Escapes text for XML content and attribute values. Also drops control
/// characters XML 1.0 does not allow.
String xmlEscape(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    switch (r) {
      case 0x26:
        b.write('&amp;');
      case 0x3C:
        b.write('&lt;');
      case 0x3E:
        b.write('&gt;');
      case 0x22:
        b.write('&quot;');
      case 0x27:
        b.write('&apos;');
      default:
        if (r < 0x20 && r != 0x09 && r != 0x0A && r != 0x0D) continue;
        b.writeCharCode(r);
    }
  }
  return b.toString();
}

/// Small TwiML writer. Text is always escaped.
class Twiml {
  final _b = StringBuffer();

  static String _attrs(Map<String, String?> a) => a.entries
      .where((e) => e.value != null)
      .map((e) => ' ${e.key}="${xmlEscape(e.value!)}"')
      .join();

  /// `<Say>` in the voice for [lang].
  Twiml say(String text, {VoiceLang lang = VoiceLang.en}) {
    if (text.trim().isEmpty) return this;
    _b.write(
      '<Say${_attrs({'voice': lang.voice, 'language': lang.locale})}>'
      '${xmlEscape(speakable(text))}</Say>',
    );
    return this;
  }

  Twiml pause(int seconds) {
    _b.write('<Pause length="$seconds"/>');
    return this;
  }

  /// Speech `<Gather>` that posts to [action]. [inner] usually holds the
  /// question so the caller can talk over it.
  Twiml gather({
    required String action,
    required VoiceLang lang,
    void Function(Twiml t)? inner,
    String speechTimeout = 'auto',
    int timeoutSeconds = 6,
  }) {
    final t = Twiml();
    inner?.call(t);
    _b.write(
      '<Gather${_attrs({
        'input': 'speech',
        'language': lang.locale,
        'speechTimeout': speechTimeout,
        'timeout': '$timeoutSeconds',
        'action': action,
        'method': 'POST',
        'actionOnEmptyResult': 'true',
      })}>${t._b}</Gather>',
    );
    return this;
  }

  Twiml message(String text) {
    _b.write('<Message>${xmlEscape(text)}</Message>');
    return this;
  }

  Twiml dial(String number) {
    _b.write('<Dial>${xmlEscape(number)}</Dial>');
    return this;
  }

  Twiml redirect(String url) {
    _b.write('<Redirect method="POST">${xmlEscape(url)}</Redirect>');
    return this;
  }

  Twiml hangup() {
    _b.write('<Hangup/>');
    return this;
  }

  /// The whole document.
  String build() =>
      '<?xml version="1.0" encoding="UTF-8"?><Response>$_b</Response>';

  @override
  String toString() => build();

  /// Text a voice can read: markdown symbols, links and emoji removed.
  static String speakable(String text) {
    var s = text
        .replaceAll(RegExp(r'https?://\S+'), '')
        .replaceAll(RegExp(r'[*_#`~>|]'), '')
        .replaceAll(
          RegExp(
            '[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}]',
            unicode: true,
          ),
          '',
        );
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    return s;
  }
}

/// X-Twilio-Signature check: base64(HMAC-SHA1(authToken, url + each POST
/// param name and value, sorted by name)).
class TwilioSignature {
  static String compute(
    String authToken,
    String url,
    Map<String, String> params,
  ) {
    final keys = params.keys.toList()..sort();
    final data = StringBuffer(url);
    for (final k in keys) {
      data
        ..write(k)
        ..write(params[k]);
    }
    final mac = Hmac(sha1, utf8.encode(authToken));
    return base64Encode(mac.convert(utf8.encode(data.toString())).bytes);
  }

  /// True when [signature] matches any of the candidate [urls] (the public
  /// URL behind the proxy, and the URL the server saw).
  static bool valid(
    String authToken,
    Iterable<String> urls,
    Map<String, String> params,
    String? signature,
  ) {
    if (signature == null || signature.isEmpty) return false;
    for (final u in urls) {
      if (_equal(compute(authToken, u, params), signature)) return true;
    }
    return false;
  }

  /// Constant time comparison.
  static bool _equal(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
