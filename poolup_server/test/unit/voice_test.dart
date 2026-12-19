import 'package:poolup_server/src/core/payments.dart';
import 'package:poolup_server/src/core/voice.dart';
import 'package:test/test.dart';

void main() {
  group('Voice.parseAnswer', () {
    for (final yes in [
      'yes',
      'Yeah!',
      'HAAN',
      'ha',
      'haa',
      'avunu',
      'sare',
      'ok',
      'okay',
      'Coming',
      'vastanu',
      'aunu',
      'yes I am coming',
    ]) {
      test('"$yes" is yes', () => expect(Voice.parseAnswer(yes), isTrue));
    }
    for (final no in [
      'no',
      'Nahi',
      'nahin',
      'ledu',
      'kaadu',
      'raanu',
      'not coming',
      'I am not coming',
      'cancel',
      'please cancel.',
    ]) {
      test('"$no" is no', () => expect(Voice.parseAnswer(no), isFalse));
    }
    for (final unknown in ['', '  ', 'maybe', 'hello', 'nothing']) {
      test('"$unknown" is unknown', () {
        expect(Voice.parseAnswer(unknown), isNull);
      });
    }
  });

  test('normalizePhone keeps the last 10 digits', () {
    expect(Voice.normalizePhone('+91 98480-22222'), '9848022222');
    expect(Voice.normalizePhone('09848022222'), '9848022222');
  });

  test('formatDepart', () {
    expect(Voice.formatDepart(510), '8:30 AM');
    expect(Voice.formatDepart(0), '12:00 AM');
    expect(Voice.formatDepart(1110), '6:30 PM');
  });

  test('Payments.resolvedAmount', () {
    double r(String reason) => Payments.resolvedAmount(
      reason: reason,
      amount: 100,
      tollCost: 60,
      riders: 2,
    );
    expect(r('didNotRide'), 0);
    expect(r('tollNotTaken'), 80);
    expect(r('wrongDistance'), 80);
    expect(r('other'), 100);
  });
}
