import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:poolup_server/src/core/assistant/brain.dart';
import 'package:poolup_server/src/core/assistant/fallback.dart';
import 'package:poolup_server/src/core/assistant/language.dart';
import 'package:poolup_server/src/core/assistant/llm_client.dart';
import 'package:poolup_server/src/core/assistant/places.dart';
import 'package:poolup_server/src/core/assistant/prompt.dart';
import 'package:poolup_server/src/core/assistant/speech.dart';
import 'package:poolup_server/src/core/assistant/tools.dart';
import 'package:test/test.dart';

Map<String, dynamic> _text(String t) => {
  'content': [
    {'type': 'text', 'text': t},
  ],
  'stop_reason': 'end_turn',
};

Map<String, dynamic> _toolUse(String id, String name, Map input) => {
  'content': [
    {'type': 'text', 'text': 'Let me check.'},
    {'type': 'tool_use', 'id': id, 'name': name, 'input': input},
  ],
  'stop_reason': 'tool_use',
};

void main() {
  group('Lang.detect', () {
    final cases = {
      'I need a ride to HITEC City': 'en',
      'मुझे गाचीबोवली जाना है': 'hi',
      'mujhe office jana hai abhi': 'hi',
      'kal ki ride kab hai bhai': 'hi',
      'నాకు హైటెక్ సిటీకి వెళ్ళాలి': 'te',
      'naaku ride kavali ippudu': 'te',
      'repu ride eppudu undi': 'te',
    };
    cases.forEach((text, lang) {
      test('"$text" is $lang', () => expect(Lang.detect(text), lang));
    });
    test('short neutral text keeps the hint', () {
      expect(Lang.detect('ok', hint: 'te'), 'te');
      expect(Lang.detect('8 30', hint: 'hi'), 'hi');
      expect(Lang.detect('', hint: 'hi'), 'hi');
    });
    test('unknown hint falls back to en', () {
      expect(Lang.detect('yes', hint: 'fr'), 'en');
    });
    test('longer English ignores the hint', () {
      expect(Lang.detect('where is my driver now', hint: 'hi'), 'en');
    });
    test('romanized', () {
      expect(Lang.isRomanized('kal ki ride'), isTrue);
      expect(Lang.isRomanized('कल की राइड'), isFalse);
    });
  });

  group('Emergency.detect', () {
    for (final t in [
      'help',
      'Help!',
      'please help me',
      'bachao',
      'Bachao bachao!!',
      'kapadandi',
      'someone is following me',
      'I feel unsafe in this car',
      'we had an accident',
      'the driver is harassing me',
      'मदद करो',
      'बचाओ',
      'కాపాడండి',
      'ప్రమాదం జరిగింది',
      'SOS',
      'I have chest pain',
    ]) {
      test('"$t" is an emergency', () => expect(Emergency.detect(t), isTrue));
    }
    for (final t in [
      'help me find a ride to Kompally',
      'can you help me book a ride',
      'when is my ride tomorrow',
      'Sosa street',
      'how much did I save',
      '',
    ]) {
      test('"$t" is not', () => expect(Emergency.detect(t), isFalse));
    }
  });

  group('Places', () {
    test('aliases in three scripts', () {
      expect(Places.find('hitech city')!.label, 'HITEC City');
      expect(Places.find('హైటెక్ సిటీ')!.label, 'HITEC City');
      expect(Places.find('शमशाबाद एयरपोर्ट')!.label, 'RGIA Airport');
      expect(
        Places.find('near Kompally X Roads bus stop')!.label,
        'Kompally X Roads',
      );
      expect(Places.find('Narnia'), isNull);
    });
    test('home, work and here', () {
      final home = Places.resolve(
        'ghar',
        homeLabel: 'Kompally',
        homeLat: 17.54,
        homeLng: 78.48,
      );
      expect(home!.label, 'Kompally');
      expect(Places.resolve('office'), isNull);
      expect(
        Places.resolve('current location', lat: 17.4, lng: 78.4)!.lat,
        17.4,
      );
      expect(Places.resolve('here'), isNull);
    });
  });

  group('tool schemas', () {
    final schemas = AssistantTools.schemas;
    test('names unique and valid', () {
      final names = schemas.map((s) => s['name'] as String).toList();
      expect(names.toSet().length, names.length);
      for (final n in names) {
        expect(RegExp(r'^[a-z_]{1,64}$').hasMatch(n), isTrue, reason: n);
      }
      expect(
        names,
        containsAll([
          'my_profile',
          'next_ride',
          'confirm_tomorrow',
          'find_rides',
          'request_live_ride',
          'live_status',
          'cancel_live_ride',
          'driver_open_requests',
          'accept_live_request',
          'schedule_trip',
          'my_scheduled_trips',
          'my_savings',
          'transit_options',
          'known_places',
          'share_trip',
          'emergency_contacts',
          'add_emergency_contact',
          'raise_sos',
        ]),
      );
    });
    test('every schema is a JSON object schema with known required', () {
      for (final s in schemas) {
        expect((s['description'] as String).isNotEmpty, isTrue);
        final input = s['input_schema'] as Map<String, dynamic>;
        expect(input['type'], 'object');
        final props = input['properties'] as Map<String, dynamic>;
        for (final r in input['required'] as List) {
          expect(props.containsKey(r), isTrue, reason: '${s['name']}.$r');
        }
        expect(() => jsonEncode(s), returnsNormally);
      }
    });
    test('side-effect tools require confirmed', () {
      for (final s in schemas) {
        if (!AssistantTools.sideEffects.contains(s['name'])) continue;
        final req = (s['input_schema'] as Map)['required'] as List;
        expect(req, contains('confirmed'), reason: '${s['name']}');
      }
      final sos = schemas.firstWhere((s) => s['name'] == 'raise_sos');
      expect(((sos['input_schema'] as Map)['required'] as List), isEmpty);
    });
  });

  group('time and date parsing', () {
    // 2026-12-20 12:30 UTC = 18:00 IST, a Sunday.
    final now = DateTime.utc(2026, 12, 20, 12, 30);
    test('times', () {
      expect(AssistantTools.parseTime('08:30', now), 510);
      expect(AssistantTools.parseTime('8:30 pm', now), 1230);
      expect(AssistantTools.parseTime('12 am', now), 0);
      expect(AssistantTools.parseTime('now', now), 18 * 60);
      expect(AssistantTools.parseTime('25:00', now), isNull);
      expect(AssistantTools.parseTime('soon', now), isNull);
    });
    test('dates', () {
      expect(
        AssistantTools.parseDate('today', now),
        DateTime.utc(2026, 12, 20),
      );
      expect(
        AssistantTools.parseDate('tomorrow', now),
        DateTime.utc(2026, 12, 21),
      );
      expect(
        AssistantTools.parseDate('2026-12-25', now),
        DateTime.utc(2026, 12, 25),
      );
      expect(
        AssistantTools.parseDate('friday', now),
        DateTime.utc(2026, 12, 25),
      );
      expect(AssistantTools.parseDate('2026-02-30', now), isNull);
    });
  });

  group('prompt', () {
    test('has context and rules', () {
      final p = Prompt.build(
        PromptContext(
          riderName: 'Lakshmi Devi',
          isDriver: false,
          vehicle: 'none',
          channel: 'phone',
          language: 'te',
          nowUtc: DateTime.utc(2026, 12, 20, 12, 30),
          homeLabel: 'Kompally',
        ),
      );
      expect(p, contains('Lakshmi'));
      expect(p, contains('Sunday 2026-12-20 18:00 IST'));
      expect(p, contains('Telugu'));
      expect(p, contains('phone call'));
      expect(p, contains('raise_sos'));
    });
    test('clean strips markdown, emoji and long dashes', () {
      expect(
        Prompt.clean(
          '**Ravi** is coming \u2014 in a *Swift* 🚗\n- plate TS 08',
        ),
        'Ravi is coming, in a *Swift* plate TS 08',
      );
    });
  });

  group('tool-use loop', () {
    test('runs a tool then returns the final text', () async {
      final bodies = <Map<String, dynamic>>[];
      final calls = <String>[];
      var n = 0;
      Future<Map<String, dynamic>> fake(Map<String, dynamic> body) async {
        bodies.add(jsonDecode(jsonEncode(body)) as Map<String, dynamic>);
        n++;
        return n == 1
            ? _toolUse('t1', 'next_ride', {})
            : _text('Your ride leaves at 8:30 AM from Kompally.');
      }

      final r = await runToolLoop(
        post: fake,
        model: 'm',
        system: 'sys',
        messages: [
          {'role': 'user', 'content': 'when is my ride'},
        ],
        tools: AssistantTools.schemas,
        runTool: (name, input) async {
          calls.add(name);
          return jsonEncode({'ok': true, 'departTime': '8:30 AM'});
        },
      );
      expect(r.text, 'Your ride leaves at 8:30 AM from Kompally.');
      expect(r.toolCalls, ['next_ride']);
      expect(calls, ['next_ride']);
      expect(bodies, hasLength(2));
      final second = bodies[1]['messages'] as List;
      expect(second, hasLength(3));
      expect(second[1]['role'], 'assistant');
      final result = (second[2]['content'] as List).single as Map;
      expect(result['type'], 'tool_result');
      expect(result['tool_use_id'], 't1');
      expect(result['content'], contains('8:30 AM'));
      expect(bodies[0]['max_tokens'], LlmConfig.maxTokens);
      expect(bodies[0]['tools'], isNotEmpty);
    });

    test('stops after max iterations with tools switched off', () async {
      final bodies = <Map<String, dynamic>>[];
      final r = await runToolLoop(
        post: (b) async {
          bodies.add(b);
          return b.containsKey('tool_choice')
              ? _text('Done.')
              : _toolUse('x${bodies.length}', 'known_places', {});
        },
        model: 'm',
        system: 's',
        messages: [
          {'role': 'user', 'content': 'hi'},
        ],
        tools: AssistantTools.schemas,
        runTool: (_, _) async => '{}',
      );
      expect(bodies, hasLength(LlmConfig.maxIterations));
      expect(bodies.last['tool_choice'], {'type': 'none'});
      expect(r.text, 'Done.');
    });

    test('a throwing tool becomes an error result, not a crash', () async {
      var n = 0;
      final r = await runToolLoop(
        post: (b) async {
          n++;
          if (n == 2) {
            final last = (b['messages'] as List).last['content'] as List;
            expect(last.single['is_error'], isTrue);
            return _text('Sorry, I could not check.');
          }
          return _toolUse('a', 'live_status', {});
        },
        model: 'm',
        system: 's',
        messages: [
          {'role': 'user', 'content': 'status'},
        ],
        tools: const [],
        runTool: (_, _) async => throw StateError('db down'),
      );
      expect(r.text, 'Sorry, I could not check.');
    });
  });

  group('converse', () {
    Future<String> run(LlmPost? post) => AssistantBrain.converse(
      post: post,
      model: 'm',
      system: 's',
      history: const [],
      userText: 'hello',
      tools: const [],
      runTool: (_, _) async => '{}',
      fallback: () async => 'FALLBACK',
    );

    test('falls back when the model call throws', () async {
      expect(await run((_) async => throw LlmException('timeout')), 'FALLBACK');
    });
    test('falls back when no key is configured', () async {
      expect(await run(null), 'FALLBACK');
    });
    test('falls back on an empty answer', () async {
      expect(await run((_) async => _text('  ')), 'FALLBACK');
    });
    test('uses the cleaned model answer', () async {
      expect(await run((_) async => _text('**Hi** there')), 'Hi there');
    });
  });

  group('buildMessages', () {
    test('alternates, starts with user, merges repeats', () {
      final m = AssistantBrain.buildMessages([
        (role: 'assistant', text: 'orphan'),
        (role: 'user', text: 'a'),
        (role: 'user', text: 'b'),
        (role: 'assistant', text: ''),
        (role: 'assistant', text: 'c'),
      ], 'd');
      expect(m.map((e) => e['role']), ['user', 'assistant', 'user']);
      expect(m.first['content'], 'a\nb');
      expect(m.last['content'], 'd');
    });
  });

  group('fallback texts', () {
    test('emergency text points to 112 in every language', () {
      for (final l in ['en', 'hi', 'te']) {
        expect(Fallback.emergencyText(l), contains('112'));
        expect(Fallback.sorryText(l), contains('112'));
      }
    });
    test('intent words', () {
      expect(Fallback.mentionsRide('kal ki ride kab hai'), isTrue);
      expect(Fallback.mentionsTomorrow('రేపు వస్తాను'), isTrue);
      expect(Fallback.askedAboutTomorrow('Are you coming tomorrow?'), isTrue);
      expect(Fallback.askedAboutTomorrow('Shall I book it?'), isFalse);
    });
  });

  group('GnaniSpeech', () {
    test('TTS request and base64 audio', () async {
      late http.Request seen;
      final wav = [0x52, 0x49, 0x46, 0x46, 1, 2, 3];
      final client = MockClient((req) async {
        seen = req;
        return http.Response.bytes(
          wav,
          200,
          headers: {'content-type': 'audio/wav'},
        );
      });
      final out = await GnaniSpeech.speakWith(
        apiKey: 'k1',
        text: '**Namaste** 🚗',
        language: 'hi',
        client: client,
      );
      expect(base64Decode(out), wav);
      expect(seen.url.toString(), GnaniSpeech.ttsUrl);
      expect(seen.headers['X-API-Key-ID'], 'k1');
      final body = jsonDecode(seen.body) as Map;
      expect(body['text'], 'Namaste');
      expect(body['language'], 'hi-IN');
      expect(body['voice'], 'Shivani');
      expect(body['model'], 'timbre-v3.0');
      expect(body['audio_config']['container'], 'wav');
    });
    test('TTS error or no key gives empty string', () async {
      final client = MockClient(
        (_) async => http.Response('{"message":"bad key"}', 401),
      );
      final logs = <String>[];
      expect(
        await GnaniSpeech.speakWith(
          apiKey: 'k',
          text: 'hi',
          language: 'en',
          client: client,
          log: logs.add,
        ),
        '',
      );
      expect(logs.single, contains('bad key'));
      expect(
        await GnaniSpeech.speakWith(apiKey: null, text: 'hi', language: 'en'),
        '',
      );
    });
    test('STT multipart request and transcript', () async {
      final req = GnaniSpeech.buildSttRequest('k2', [1, 2, 3], 'audio/webm');
      expect(req.url.toString(), GnaniSpeech.sttUrl);
      expect(req.headers['X-API-Key-ID'], 'k2');
      expect(req.fields['model'], 'prisma-v3.0');
      expect(req.fields['language_code'], 'indic-auto');
      expect(req.files.single.field, 'audio_file');
      expect(req.files.single.filename, 'audio.webm');
      expect(GnaniSpeech.fileNameFor('audio/mp4'), 'audio.m4a');
      expect(GnaniSpeech.fileNameFor('audio/ogg;codecs=opus'), 'audio.ogg');

      final client = MockClient(
        (_) async => http.Response(
          jsonEncode({'transcript': ' मुझे राइड चाहिए '}),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      );
      expect(
        await GnaniSpeech.listenWith(
          apiKey: 'k2',
          audioBase64: base64Encode([1, 2, 3]),
          mimeType: 'audio/wav',
          client: client,
        ),
        'मुझे राइड चाहिए',
      );
      expect(
        await GnaniSpeech.listenWith(
          apiKey: 'k2',
          audioBase64: 'not base64!!',
          mimeType: 'audio/wav',
          client: client,
        ),
        '',
      );
    });
  });
}
