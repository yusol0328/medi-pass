// [담당: 유유솔] 기능 ③ 여행 일정 기반 D-Day 알림
//
// 출국일을 기준으로 "D-몇일에 챙길 것"을 정해 두고,
// 앱을 열었을 때 기한이 지났는데 아직 체크하지 않은 항목을 팝업으로 알려 준다.
// 체크리스트는 기본 항목 + 국가별 항목 + 건강 프로필 맞춤 항목으로 만들어진다.

import '../data/countries.dart';
import '../models/trip.dart';
import '../models/user_profile.dart';

class ChecklistItem {
  final String id;
  final String title;
  final int dueDay; // 출국 며칠 전까지 (D-30 → 30)
  final String category; // 서류 / 건강 / 비상약 / 앱 준비
  const ChecklistItem(this.id, this.title, this.dueDay, this.category);
}

class DDayService {
  static List<ChecklistItem> buildChecklist(
      Trip trip, UserProfile profile, CountryInfo country) {
    final items = <ChecklistItem>[
      const ChecklistItem('passport', '여권 유효기간 확인 (6개월 이상)', 30, '서류'),
      const ChecklistItem('vaccine_check', '필요한 예방접종 확인·접종', 30, '건강'),
      const ChecklistItem('insurance', '여행자 보험 가입', 14, '서류'),
      const ChecklistItem(
          'warning_level', '외교부 여행경보 단계 확인 (0404.go.kr)', 7, '서류'),
      const ChecklistItem('first_aid', '상비약 준비 (해열진통제·소화제·밴드)', 7, '비상약'),
      const ChecklistItem('card_check', '비상 의료 카드 내용 확인', 3, '앱 준비'),
      ChecklistItem('tts_pack', '${country.langNameKo} 음성 데이터 다운로드 (오프라인 음성용)',
          3, '앱 준비'),
      const ChecklistItem('charger', '보조배터리·충전기 챙기기', 1, '서류'),
    ];

    // 국가별 항목
    if (country.riskTags.contains('mosquito')) {
      items.add(
          const ChecklistItem('repellent', '모기 기피제 준비 (뎅기열 예방)', 7, '비상약'));
    }
    if (country.riskTags.contains('water')) {
      items.add(const ChecklistItem(
          'antidiarrheal', '지사제·수분 보충제 준비 (여행자 설사)', 7, '비상약'));
    }
    if (country.riskTags.contains('air')) {
      items.add(const ChecklistItem('mask', 'KF94 마스크 준비 (미세먼지)', 7, '비상약'));
    }
    if (country.riskTags.contains('heat')) {
      items.add(const ChecklistItem('sun', '모자·자외선 차단제 준비 (폭염)', 3, '비상약'));
    }

    // 건강 프로필 맞춤 항목
    if (profile.medications.isNotEmpty) {
      final days = trip.returnDate.difference(trip.departure).inDays + 1;
      items.add(ChecklistItem(
          'meds_enough', '복용약 여유분 챙기기 (여행 $days일 + 여분)', 7, '건강'));
      items.add(const ChecklistItem('prescription', '영문 처방전·진단서 발급', 14, '건강'));
    }
    if (profile.medications.contains('insulin')) {
      items.add(const ChecklistItem(
          'insulin_cool', '인슐린 보냉 파우치 준비 (기내 반입)', 3, '건강'));
    }
    if (profile.conditions.contains('asthma')) {
      items.add(
          const ChecklistItem('inhaler_spare', '천식 흡입기 예비 1개 더 챙기기', 3, '건강'));
    }
    if (profile.withInfant) {
      items.add(const ChecklistItem('infant_med', '영유아용 해열제·체온계 준비', 7, '비상약'));
    }
    if (profile.withElderly) {
      items.add(
          const ChecklistItem('elderly_check', '동반 어르신 복용약·건강 상태 확인', 7, '건강'));
    }

    final result = <ChecklistItem>[
      for (final i in items)
        if (!trip.hidden.contains(i.id))
          ChecklistItem(
            i.id,
            trip.titleOverrides[i.id] ?? i.title,
            trip.dueOverrides[i.id] ?? i.dueDay,
            i.category,
          ),
      for (final m in trip.customItems)
        ChecklistItem(m['id'], m['title'], m['dueDay'], '직접 추가'),
    ];
    result.sort((a, b) => b.dueDay.compareTo(a.dueDay));
    return result;
  }

  /// 기한이 됐는데 아직 체크 안 한 항목 (팝업 대상)
  static List<ChecklistItem> dueItems(
      Trip trip, UserProfile profile, CountryInfo country) {
    if (trip.daysLeft < 0) return [];
    return buildChecklist(trip, profile, country)
        .where((i) => trip.daysLeft <= i.dueDay && trip.checked[i.id] != true)
        .toList();
  }

  static double progress(Trip trip, UserProfile profile, CountryInfo country) {
    final all = buildChecklist(trip, profile, country);
    if (all.isEmpty) return 0;
    final done = all.where((i) => trip.checked[i.id] == true).length;
    return done / all.length;
  }
}
