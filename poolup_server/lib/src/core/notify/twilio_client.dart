/// Twilio REST client for SMS, WhatsApp and outbound voice calls.
///
/// Credentials come from the Serverpod passwords file:
///   twilioAccountSid, twilioAuthToken,
///   twilioSmsFrom (E.164, e.g. +14155550123),
///   twilioWhatsAppFrom (e.g. whatsapp:+14155238886 for the sandbox),
///   twilioCallFrom (E.164, defaults to twilioSmsFrom).
/// When something is missing every send logs and returns false. Nothing
/// here ever throws.
library;

import 'dart:async';
import 'dart:io';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

/// Phone helpers shared by the notifier and the webhooks.
class Phones {
  /// E.164 for a phone typed in India. "9849012345", "09849012345",
  /// "+91 98490 12345" and "919849012345" all give "+919849012345".
  /// Numbers written with a leading + keep their country code. Null when
  /// the input cannot be a phone number.
  static String? e164(String? raw) {
    if (raw == null) return null;
    final s = raw.trim().replaceFirst(
      RegExp(r'^whatsapp:', caseSensitive: false),
      '',
    );
    final plus = s.startsWith('+');
    var d = s.replaceAll(RegExp(r'\D'), '');
    if (d.isEmpty) return null;
    if (plus) {
      return d.length >= 8 && d.length <= 15 ? '+$d' : null;
    }
    if (d.startsWith('00') && d.length > 10) {
      d = d.substring(2);
      return d.length >= 8 && d.length <= 15 ? '+$d' : null;
    }
    if (d.length == 11 && d.startsWith('0')) d = d.substring(1);
    if (d.length == 10) return '+91$d';
    if (d.length == 12 && d.startsWith('91')) return '+$d';
    return null;
  }

  /// Last 10 digits, which is how riders are stored ("9849012345").
  /// Null when fewer than 10 digits.
  static String? last10(String? raw) {
    if (raw == null) return null;
    final d = raw.replaceAll(RegExp(r'\D'), '');
    return d.length < 10 ? null : d.substring(d.length - 10);
  }

  /// "whatsapp:+919849012345", or null.
  static String? whatsApp(String? raw) {
    final e = e164(raw);
    return e == null ? null : 'whatsapp:$e';
  }

  /// Digits spaced out so a voice reads them one by one: "9 8 4 9 ...".
  static String spoken(String phone) =>
      (last10(phone) ?? phone).split('').join(' ');
}

class TwilioConfig {
  const TwilioConfig({
    this.accountSid,
    this.authToken,
    this.smsFrom,
    this.whatsAppFrom,
    this.callFrom,
  });

  final String? accountSid;
  final String? authToken;
  final String? smsFrom;
  final String? whatsAppFrom;
  final String? callFrom;

  factory TwilioConfig.fromPasswords(Map<String, String> p) {
    String? v(String k) {
      final s = p[k]?.trim();
      return s == null || s.isEmpty ? null : s;
    }

    return TwilioConfig(
      accountSid: v('twilioAccountSid'),
      authToken: v('twilioAuthToken'),
      smsFrom: v('twilioSmsFrom'),
      whatsAppFrom: v('twilioWhatsAppFrom'),
      callFrom: v('twilioCallFrom') ?? v('twilioSmsFrom'),
    );
  }

  bool get hasAccount => accountSid != null && authToken != null;
  bool get canSms => hasAccount && smsFrom != null;
  bool get canWhatsApp => hasAccount && whatsAppFrom != null;
  bool get canCall => hasAccount && callFrom != null;

  /// "whatsapp:+14155238886" whether or not the prefix was configured.
  String? get whatsAppSender {
    final w = whatsAppFrom;
    if (w == null) return null;
    return w.toLowerCase().startsWith('whatsapp:') ? w : 'whatsapp:$w';
  }
}

class TwilioClient {
  TwilioClient(
    this.config, {
    http.Client? httpClient,
    void Function(String message)? log,
    this.timeout = const Duration(seconds: 10),
  }) : _http = httpClient,
       _log = log ?? ((m) => stdout.writeln(m));

  /// Client configured from the session's passwords, logging to the
  /// session while it is open and to stdout after.
  factory TwilioClient.of(Session session, {http.Client? httpClient}) {
    return TwilioClient(
      TwilioConfig.fromPasswords(session.passwords),
      httpClient: httpClient,
      log: (m) {
        try {
          session.log(m, level: LogLevel.warning);
        } catch (_) {
          stdout.writeln(m);
        }
      },
    );
  }

  final TwilioConfig config;
  final http.Client? _http;
  final void Function(String) _log;
  final Duration timeout;

  static const apiBase = 'https://api.twilio.com/2010-04-01';

  Future<bool> sendSms(String to, String body) async {
    if (!config.canSms) {
      _log('twilio: SMS not configured, skipped');
      return false;
    }
    final dest = Phones.e164(to);
    if (dest == null) {
      _log('twilio: bad SMS number, skipped');
      return false;
    }
    return _post('Messages.json', {
      'To': dest,
      'From': config.smsFrom!,
      'Body': clip(body, 1500),
    }, 'SMS');
  }

  Future<bool> sendWhatsApp(String to, String body) async {
    if (!config.canWhatsApp) {
      _log('twilio: WhatsApp not configured, skipped');
      return false;
    }
    final dest = Phones.whatsApp(to);
    if (dest == null) {
      _log('twilio: bad WhatsApp number, skipped');
      return false;
    }
    return _post('Messages.json', {
      'To': dest,
      'From': config.whatsAppSender!,
      'Body': clip(body, 1500),
    }, 'WhatsApp');
  }

  /// Places an outbound call that plays [twiml] (a full `<Response>`).
  Future<bool> call(String to, String twiml) async {
    if (!config.canCall) {
      _log('twilio: voice calls not configured, skipped');
      return false;
    }
    final dest = Phones.e164(to);
    if (dest == null) {
      _log('twilio: bad call number, skipped');
      return false;
    }
    return _post('Calls.json', {
      'To': dest,
      'From': config.callFrom!,
      'Twiml': twiml,
    }, 'call');
  }

  /// Downloads an inbound media file (a WhatsApp voice note). Twilio
  /// answers with a redirect to a signed storage URL, which must be
  /// fetched without our credentials. Returns null on any failure.
  Future<List<int>?> downloadMedia(String url, {int maxBytes = 3000000}) async {
    if (config.accountSid == null || config.authToken == null) return null;
    final auth = base64Encode(
      utf8.encode('${config.accountSid}:${config.authToken}'),
    );
    final owned = _http == null;
    final client = _http ?? http.Client();
    try {
      var uri = Uri.parse(url);
      for (var hop = 0; hop < 4; hop++) {
        final req = http.Request('GET', uri)..followRedirects = false;
        if (uri.host.endsWith('twilio.com')) {
          req.headers['Authorization'] = 'Basic $auth';
        }
        final res = await http.Response.fromStream(
          await client.send(req).timeout(timeout),
        );
        if (res.statusCode >= 300 && res.statusCode < 400) {
          final loc = res.headers['location'];
          if (loc == null) return null;
          uri = uri.resolve(loc);
          continue;
        }
        if (res.statusCode != 200) {
          _log('media download failed: ${res.statusCode}');
          return null;
        }
        if (res.bodyBytes.length > maxBytes) return null;
        return res.bodyBytes;
      }
      return null;
    } catch (e) {
      _log('media download failed: $e');
      return null;
    } finally {
      if (owned) client.close();
    }
  }

  Future<bool> _post(String path, Map<String, String> form, String what) async {
    final url = Uri.parse(
      '$apiBase/Accounts/${config.accountSid}/$path',
    );
    final auth = base64Encode(
      utf8.encode('${config.accountSid}:${config.authToken}'),
    );
    final owned = _http == null;
    final client = _http ?? http.Client();
    try {
      final res = await client
          .post(
            url,
            headers: {
              'Authorization': 'Basic $auth',
              'Content-Type':
                  'application/x-www-form-urlencoded; charset=utf-8',
            },
            body: form,
            encoding: utf8,
          )
          .timeout(timeout);
      if (res.statusCode >= 200 && res.statusCode < 300) return true;
      _log('twilio: $what failed ${res.statusCode}: ${clip(res.body, 300)}');
      return false;
    } catch (e) {
      _log('twilio: $what error: $e');
      return false;
    } finally {
      if (owned) client.close();
    }
  }

  /// Cuts [s] to at most [max] characters (on a rune boundary).
  static String clip(String s, int max) {
    final r = s.runes.toList();
    if (r.length <= max) return s;
    return '${String.fromCharCodes(r.take(max - 3))}...';
  }
}
