// [공동] 단위 확인용 테스트 (12~13주차 '단위 확인' 계획)
// 실행: flutter test

import 'package:flutter_test/flutter_test.dart';
import 'package:medi_pass/data/countries.dart';
import 'package:medi_pass/data/medical_phrases.dart';
import 'package:medi_pass/models/trip.dart';
import 'package:medi_pass/models/user_profile.dart';
import 'package:medi_pass/services/alert_service.dart';
import 'package:medi_pass/services/dday_service.dart';

void main() {
  test('모든 의료 문장이 5개 언어 번역을 가지고 있다', () {
    final tables = [
      MedicalPhrases.conditions,
      MedicalPhrases.allergies,
      MedicalPhrases.medications,
      MedicalPhrases.symptoms,
    ];
    for (final t in tables) {
      for (final tr in t.values) {
        for (final lang in MedicalPhrases.languages) {
          expect(tr[lang], isNotNull, reason: '${tr['ko']} - $lang 누락');
        }
      }
    }
  });

  test('D-5 일 때 D-7 항목은 팝업 대상, D-3 항목은 아님', () {
    final now = DateTime.now();
    final trip = Trip(
      countryCode: 'VN',
      departure: now.add(const Duration(days: 5)),
      returnDate: now.add(const Duration(days: 10)),
    );
    final profile = UserProfile(medications: ['insulin']);
    final due = DDayService.dueItems(trip, profile, kCountries['VN']!);
    expect(due.any((i) => i.id == 'first_aid'), isTrue);
    expect(due.any((i) => i.id == 'card_check'), isFalse);
    expect(trip.dDayLabel, 'D-5');
  });

  test('천식 환자가 중국에 가면 미세먼지 경보가 나온다', () {
    final alerts = AlertService.build(
        UserProfile(conditions: ['asthma']), kCountries['CN']!);
    expect(alerts.any((a) => a.title.contains('미세먼지')), isTrue);
  });
}
