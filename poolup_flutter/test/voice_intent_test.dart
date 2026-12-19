import 'package:flutter_test/flutter_test.dart';
import 'package:poolup/features/voice/voice_intent.dart';

void main() {
  VoiceIntent p(String s) => VoiceIntentParser.parse(s);

  group('confirm', () {
    for (final s in [
      "I'm in for tomorrow",
      'Yes',
      'coming tomorrow',
      'haan',
      'Haan, kal aa raha hoon',
      'avunu',
      'repu vastanu',
      'हाँ',
      'हां मैं आऊंगा',
      'అవును',
      'రేపు వస్తాను',
      'OK.',
    ]) {
      test(s, () => expect(p(s), VoiceIntent.confirm));
    }
  });

  group('decline', () {
    for (final s in [
      'not coming',
      "I'm not coming tomorrow",
      'no',
      'nahi',
      'kal nahi aaunga',
      'raanu',
      'ledu',
      'नहीं',
      'कल नहीं आऊंगा',
      'రేపు రాను',
      "can't come tomorrow",
    ]) {
      test(s, () => expect(p(s), VoiceIntent.decline));
    }
  });

  group('ride now', () {
    for (final s in [
      'ride now',
      'I missed my bus',
      'abhi ride chahiye',
      'bus miss ho gayi',
      'बस छूट गई',
      'ఇప్పుడే రైడ్ కావాలి',
      'బస్ మిస్ అయింది',
    ]) {
      test(s, () => expect(p(s), VoiceIntent.rideNow));
    }
  });

  group('sos', () {
    for (final s in ['SOS', 'help me', 'bachao', 'बचाओ', 'సహాయం', 'sahayam']) {
      test(s, () => expect(p(s), VoiceIntent.sos));
    }
  });

  group('savings', () {
    for (final s in [
      'How much did I save?',
      'kitna bachaya',
      'मैंने कितना बचाया',
      'నేను ఎంత ఆదా చేశాను',
    ]) {
      test(s, () => expect(p(s), VoiceIntent.savings));
    }
  });

  group('streak', () {
    for (final s in ['my streak', 'मेरी स्ट्रीक', 'నా స్ట్రీక్']) {
      test(s, () => expect(p(s), VoiceIntent.streak));
    }
  });

  group('when', () {
    for (final s in [
      'When is my ride?',
      'what time tomorrow',
      'meri ride kab hai',
      'मेरी राइड कब है',
      'నా రైడ్ ఎప్పుడు',
    ]) {
      test(s, () => expect(p(s), VoiceIntent.whenRide));
    }
  });

  test('unknown and empty', () {
    expect(p(''), VoiceIntent.unknown);
    expect(p('   ...  '), VoiceIntent.unknown);
    expect(p('play some music'), VoiceIntent.unknown);
  });

  test('bachaya (saved) is not bachao (help)', () {
    expect(p('bachaya'), VoiceIntent.savings);
  });

  test('yesNo', () {
    expect(VoiceIntentParser.yesNo('haan'), isTrue);
    expect(VoiceIntentParser.yesNo('రాను'), isFalse);
    expect(VoiceIntentParser.yesNo('hello'), isNull);
  });
}
