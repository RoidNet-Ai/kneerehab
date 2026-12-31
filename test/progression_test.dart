import 'package:flutter_test/flutter_test.dart';
import 'package:kneerehab/features/program/progression.dart';

/// One test per branch, and the wording is asserted as well as the decision:
/// the enum is not what the person reads, the sentence is.
void main() {
  test('pain inside the tolerable range advances, and says so', () {
    final decision = decideProgression(painAfter: 3, painBefore: 3);
    expect(decision.action, Progression.advance);
    expect(decision.reasonEn, contains('3 out of 10'));
    expect(decision.reasonEn, contains('tolerable'));
    expect(decision.nextEn, contains('stage your team approved'));
    expect(decision.reasonAr, contains('3'));
    expect(decision.nextAr, contains('المرحلة التالية'));
  });

  test('no pain at all advances', () {
    final decision = decideProgression(painAfter: 0);
    expect(decision.action, Progression.advance);
    expect(decision.reasonEn, contains('0 out of 10'));
  });

  test('pain one point past tolerable holds, and names the number', () {
    final decision = decideProgression(painAfter: 4, painBefore: 3);
    expect(decision.action, Progression.hold);
    expect(decision.reasonEn, contains('4 out of 10'));
    expect(decision.reasonEn, contains('past the 3'));
    expect(decision.nextEn, contains('General information'));
    expect(decision.reasonAr, contains('4'));
    expect(decision.nextAr, contains('أعد هذه المرحلة'));
  });

  test('pain at the top of the hold band still holds', () {
    final decision = decideProgression(painAfter: 6);
    expect(decision.action, Progression.hold);
    expect(decision.reasonEn, contains('6 out of 10'));
  });

  test('severe pain steps back', () {
    final decision = decideProgression(painAfter: 7, painBefore: 5);
    expect(decision.action, Progression.stepBack);
    expect(decision.reasonEn, contains('7 out of 10'));
    expect(decision.reasonEn, contains('rose from 5'));
    expect(decision.nextEn, contains('ease back'));
    expect(decision.reasonAr, contains('7'));
    expect(decision.nextAr, contains('عد مرحلة واحدة'));
  });

  test('the top of the scale steps back', () {
    final decision = decideProgression(painAfter: 10);
    expect(decision.action, Progression.stepBack);
    expect(decision.reasonEn, contains('10 out of 10'));
  });

  test('a sharp rise is named even when the pain stays in the hold band', () {
    final decision = decideProgression(painAfter: 5, painBefore: 2);
    expect(decision.action, Progression.hold);
    expect(decision.reasonEn, contains('rose from 2'));
    expect(decision.reasonAr, contains('2'));
  });

  test('a one point rise is not called a rise', () {
    final decision = decideProgression(painAfter: 5, painBefore: 4);
    expect(decision.action, Progression.hold);
    expect(decision.reasonEn, isNot(contains('rose from')));
  });

  test('unsettled swelling with pain above tolerable rests, and says why', () {
    final decision = decideProgression(painAfter: 5, swelling: 8);
    expect(decision.action, Progression.rest);
    expect(decision.reasonEn, contains('Swelling scored 8'));
    expect(decision.reasonEn, contains('elevated'));
    expect(decision.nextEn, contains('General information'));
    expect(decision.nextEn, contains('does not decide for you'));
    expect(decision.reasonAr, contains('8'));
    expect(decision.nextAr, contains('ارتح اليوم'));
  });

  test('high swelling with tolerable pain does not stop the climb', () {
    // Swelling alone is expected after knee surgery, and the leaflet only
    // treats it as a problem when it does not settle. Pain is the gate.
    final decision = decideProgression(painAfter: 3, swelling: 9);
    expect(decision.action, Progression.advance);
  });

  test('every branch tells the person what to do next', () {
    for (final pain in [0, 3, 4, 7, 10]) {
      for (final swelling in [0, 8]) {
        final decision = decideProgression(painAfter: pain, swelling: swelling);
        expect(decision.nextEn, isNotEmpty, reason: 'pain $pain swelling $swelling');
        expect(decision.nextAr, isNotEmpty, reason: 'pain $pain swelling $swelling');
        expect(decision.reasonEn, isNotEmpty);
        expect(decision.reasonAr, isNotEmpty);
      }
    }
  });

  test('scores outside the scale are clamped, not trusted', () {
    final decision = decideProgression(painAfter: 42);
    expect(decision.action, Progression.stepBack);
    expect(decision.reasonEn, contains('10 out of 10'));
  });
}
