import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:poolup_server/src/core/notify/call_script.dart';
import 'package:poolup_server/src/core/notify/sos_alert.dart';
import 'package:poolup_server/src/core/notify/twilio_client.dart';
import 'package:poolup_server/src/core/notify/twiml.dart';
import 'package:poolup_server/src/generated/protocol.dart';
import 'package:test/test.dart';

void main() {
  group('Phones', () {
    test('Indian numbers become +91 E.164', () {
      for (final raw in [
        '9849012345',
        '09849012345',
        '+91 98490 12345',
        '919849012345',
        'whatsapp:+919849012345',
        '98490-12345',
      ]) {
        expect(Phones.e164(raw), '+919849012345', reason: raw);
      }
    });

    test('foreign numbers with + keep their code', () {
      expect(Phones.e164('+1 415 523 8886'), '+14155238886');
      expect(Phones.e164('0014155238886'), '+14155238886');
    });

    test('junk is rejected', () {
      for (final raw in [null, '', 'abc', '12345', '+12']) {
        expect(Phones.e164(raw), isNull, reason: '$raw');
      }
    });

    test('last10 matches how riders are stored', () {
      expect(Phones.last10('whatsapp:+919849012345'), '9849012345');
      expect(Phones.last10('+91 90000 00001'), '9000000001');
      expect(Phones.last10('123'), isNull);
    });

    test('whatsApp address and spoken digits', () {
      expect(Phones.whatsApp('9849012345'), 'whatsapp:+919849012345');
      expect(Phones.spoken('+919849012345'), '9 8 4 9 0 1 2 3 4 5');
    });
  });

  group('TwiML', () {
    test('escapes XML in text', () {
      expect(
        xmlEscape('a < b & "c" > \'d\''),
        'a &lt; b &amp; &quot;c&quot; &gt; &apos;d&apos;',
      );
      expect(xmlEscape('bad\u0001char'), 'badchar');
    });

    test('message keeps Hindi and Telugu as UTF-8 text', () {
      final x = (Twiml()..message('नमस्ते <Ravi> & తెలుగు')).build();
      expect(
        x,
        '<?xml version="1.0" encoding="UTF-8"?><Response>'
        '<Message>नमस्ते &lt;Ravi&gt; &amp; తెలుగు</Message></Response>',
      );
    });

    test('say uses the language voice and strips links and markdown', () {
      final x =
          (Twiml()..say('**Hi** see https://x.y/z now', lang: VoiceLang.hi))
              .build();
      expect(x, contains('voice="Google.hi-IN-Neural2-A"'));
      expect(x, contains('language="hi-IN"'));
      expect(x, contains('>Hi see now</Say>'));
    });

    test('gather is speech, posts back and escapes the action', () {
      final x =
          (Twiml()..gather(
                action: '/twilio/voice/gather?lang=te&sos=1',
                lang: VoiceLang.te,
                inner: (t) => t.say('హలో', lang: VoiceLang.te),
              ))
              .build();
      expect(x, contains('<Gather input="speech" language="te-IN"'));
      expect(x, contains('speechTimeout="auto"'));
      expect(x, contains('action="/twilio/voice/gather?lang=te&amp;sos=1"'));
      expect(x, contains('method="POST"'));
      expect(x, contains('voice="Google.te-IN-Standard-A"'));
      expect(x, endsWith('</Gather></Response>'));
    });

    test('dial, redirect, hangup', () {
      final x =
          (Twiml()
                ..dial('112')
                ..redirect('/a?b=1&c=2')
                ..hangup())
              .build();
      expect(x, contains('<Dial>112</Dial>'));
      expect(x, contains('<Redirect method="POST">/a?b=1&amp;c=2</Redirect>'));
      expect(x, contains('<Hangup/>'));
    });

    test('detectLanguage by script', () {
      expect(detectLanguage('where is my driver'), 'en');
      expect(detectLanguage('मेरा ड्राइवर कहाँ है'), 'hi');
      expect(detectLanguage('నా డ్రైవర్ ఎక్కడ'), 'te');
    });
  });

  group('TwilioSignature', () {
    // Example published in Twilio's request validation docs.
    const token = '12345';
    const url = 'https://mycompany.com/myapp.php?foo=1&bar=2';
    const params = {
      'CallSid': 'CA1234567890ABCDE',
      'Caller': '+14158675309',
      'Digits': '1234',
      'From': '+14158675309',
      'To': '+18005551212',
    };
    const expected = 'RSOYDt4T1cUTdK1PDd93/VVr8B8=';

    test('matches the known example', () {
      expect(TwilioSignature.compute(token, url, params), expected);
      expect(TwilioSignature.valid(token, [url], params, expected), isTrue);
    });

    test('any candidate URL may match', () {
      expect(
        TwilioSignature.valid(
          token,
          ['http://internal:8082/myapp.php', url],
          params,
          expected,
        ),
        isTrue,
      );
    });

    test('rejects tampering and missing signatures', () {
      final changed = Map<String, String>.from(params)..['Digits'] = '9999';
      expect(TwilioSignature.valid(token, [url], changed, expected), isFalse);
      expect(TwilioSignature.valid('other', [url], params, expected), isFalse);
      expect(TwilioSignature.valid(token, [url], params, null), isFalse);
      expect(TwilioSignature.valid(token, [url], params, ''), isFalse);
    });
  });

  group('SosAlert', () {
    test('message has name, maps link, share link and helplines', () {
      final m = SosAlert.message(
        riderName: 'Lakshmi Rao',
        riderPhone: '9849012345',
        lat: 17.4401,
        lng: 78.3489,
        shareToken: 'abc123',
      );
      expect(m, startsWith('PoolUp SOS: Lakshmi Rao reported an emergency'));
      expect(m, contains('https://maps.google.com/?q=17.440100,78.348900'));
      expect(
        m,
        contains('https://poolup.serverpod.space/share?token=abc123'),
      );
      expect(m, contains('+919849012345'));
      expect(m, contains('112'));
      expect(m, contains('1091'));
      expect(m.contains('\u2014'), isFalse);
    });

    test('message without share token has no share link', () {
      final m = SosAlert.message(
        riderName: 'A',
        riderPhone: '9849012345',
        lat: 1,
        lng: 2,
      );
      expect(m, isNot(contains('/share')));
    });

    test('call says the alert twice', () {
      final x = SosAlert.callTwiml(
        riderName: 'Lakshmi',
        riderPhone: '9849012345',
      );
      expect('emergency alert from PoolUp'.allMatches(x).length, 2);
      expect(x, contains('9 8 4 9 0 1 2 3 4 5'));
      expect(x, contains('Google.en-IN-Neural2-A'));
    });

    test('bestPosition prefers a fresh trip ping', () {
      final now = DateTime.utc(2026, 12, 20, 10);
      final s = TripSafety(
        tripKey: 'live:1',
        driverId: 2,
        lastLat: 17.5,
        lastLng: 78.5,
        lastAt: now.subtract(const Duration(seconds: 30)),
      );
      expect(SosAlert.bestPosition(1, 2, s, now: now), (17.5, 78.5));
      final old = s.copyWith(lastAt: now.subtract(const Duration(hours: 1)));
      expect(SosAlert.bestPosition(1, 2, old, now: now), (1.0, 2.0));
      expect(SosAlert.bestPosition(1, 2, null, now: now), (1.0, 2.0));
    });

    test('send: SMS + WhatsApp to all, call to the first only', () async {
      final calls = <String, List<String>>{};
      final mock = MockClient((req) async {
        final form = Uri.splitQueryString(req.body);
        final kind = req.url.path.endsWith('Calls.json')
            ? 'call'
            : (form['To']!.startsWith('whatsapp:') ? 'wa' : 'sms');
        calls.putIfAbsent(kind, () => []).add(form['To']!);
        expect(
          req.headers['Authorization'],
          'Basic ${base64Encode(utf8.encode('AC1:tok'))}',
        );
        // The second contact's WhatsApp fails.
        if (kind == 'wa' && form['To']!.endsWith('9000000002')) {
          return http.Response('{"code":63016}', 400);
        }
        return http.Response('{}', 201);
      });
      final client = TwilioClient(
        const TwilioConfig(
          accountSid: 'AC1',
          authToken: 'tok',
          smsFrom: '+15550001111',
          whatsAppFrom: '+14155238886',
          callFrom: '+15550001111',
        ),
        httpClient: mock,
        log: (_) {},
      );
      final out = await SosAlert.send(
        client,
        rider: Rider(
          name: 'Lakshmi',
          phone: '9849012345',
          vehicle: VehicleType.none,
          referralCode: 'LAKS11',
          createdAt: DateTime.utc(2026),
        ),
        contacts: [
          EmergencyContact(riderId: 1, name: 'Asha', phone: '9000000001'),
          EmergencyContact(riderId: 1, name: 'Ravi', phone: '9000000002'),
        ],
        lat: 17.4,
        lng: 78.3,
        shareToken: 'tok1',
      );
      expect(calls['sms'], ['+919000000001', '+919000000002']);
      expect(calls['wa'], ['whatsapp:+919000000001', 'whatsapp:+919000000002']);
      expect(calls['call'], ['+919000000001']);
      expect(out, ['Asha: SMS, WhatsApp, call', 'Ravi: SMS']);
    });

    test('send is a no-op without credentials', () async {
      var hits = 0;
      final client = TwilioClient(
        const TwilioConfig(),
        httpClient: MockClient((_) async {
          hits++;
          return http.Response('', 201);
        }),
        log: (_) {},
      );
      expect(await client.sendSms('9849012345', 'x'), isFalse);
      expect(await client.sendWhatsApp('9849012345', 'x'), isFalse);
      expect(await client.call('9849012345', '<Response/>'), isFalse);
      expect(hits, 0);
    });

    test('network errors return false, never throw', () async {
      final client = TwilioClient(
        const TwilioConfig(
          accountSid: 'AC1',
          authToken: 't',
          smsFrom: '+15550001111',
        ),
        httpClient: MockClient((_) async => throw Exception('offline')),
        log: (_) {},
      );
      expect(await client.sendSms('9849012345', 'x'), isFalse);
    });
  });

  group('CallScript', () {
    test('language requests', () {
      expect(CallScript.languageRequest('Hindi'), 'hi');
      expect(CallScript.languageRequest('हिंदी में'), 'hi');
      expect(CallScript.languageRequest('Telugu please'), 'te');
      expect(CallScript.languageRequest('తెలుగు'), 'te');
      expect(CallScript.languageRequest('English'), 'en');
      expect(
        CallScript.languageRequest('I want a ride to Hindi college tomorrow'),
        isNull,
      );
    });

    test('goodbye detection', () {
      expect(CallScript.isGoodbye('Okay bye'), isTrue);
      expect(CallScript.isGoodbye("That's all, thank you"), isTrue);
      expect(CallScript.isGoodbye('अलविदा'), isTrue);
      expect(CallScript.isGoodbye('Where is my driver'), isFalse);
      expect(CallScript.isGoodbye(''), isFalse);
    });

    test('yes / no for the 112 offer', () {
      expect(CallScript.yesNo('Yes please'), isTrue);
      expect(CallScript.yesNo('haan'), isTrue);
      expect(CallScript.yesNo('हाँ'), isTrue);
      expect(CallScript.yesNo('అవును'), isTrue);
      expect(CallScript.yesNo('No'), isFalse);
      expect(CallScript.yesNo('nahi'), isFalse);
      expect(CallScript.yesNo('వద్దు'), isFalse);
      expect(CallScript.yesNo('where am I'), isNull);
    });

    test('unknown WhatsApp sender gets the sign up link', () {
      final m = CallScript.unknownWhatsApp('Kamala');
      expect(m, startsWith('Hi Kamala!'));
      expect(m, contains('https://poolup.serverpod.space'));
    });
  });
}
