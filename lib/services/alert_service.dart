// [공동] 02 확장 - 개인 건강 프로필 기반 맞춤 경보
//
// 국가 위험 태그 × 사용자 건강 정보를 조합해 "나에게 해당하는" 경보만 골라 보여 준다.
// (실시간 API 연동 시에는 국가 태그 대신 실시간 경보 데이터를 넣으면 된다.)

import '../data/countries.dart';
import '../models/user_profile.dart';

enum AlertLevel { info, caution, danger }

class PersonalAlert {
  final String icon;
  final String title;
  final String body;
  final AlertLevel level;
  const PersonalAlert(this.icon, this.title, this.body, this.level);
}

class AlertService {
  static List<PersonalAlert> build(UserProfile p, CountryInfo c) {
    final a = <PersonalAlert>[];
    final t = c.riskTags;
    final isElderly = (p.age ?? 0) >= 65 || p.withElderly;

    if (t.contains('air') && (p.conditions.contains('asthma') || isElderly)) {
      a.add(const PersonalAlert('😷', '미세먼지 주의',
          '호흡기 질환·고령자는 미세먼지에 취약합니다. 외출 시 마스크를 쓰고 흡입기를 꼭 지니세요.', AlertLevel.danger));
    }
    if (t.contains('heat') &&
        (p.conditions.contains('heart') || p.conditions.contains('hypertension') || isElderly || p.withInfant)) {
      a.add(const PersonalAlert('🌡️', '폭염·탈수 주의',
          '심혈관 질환자·노약자·영유아는 더위에 특히 위험합니다. 한낮 야외 활동을 줄이고 물을 자주 드세요.', AlertLevel.danger));
    }
    if (t.contains('mosquito')) {
      a.add(PersonalAlert('🦟', '뎅기열 주의',
          '모기 기피제를 사용하고 긴 옷을 입으세요. 고열이 나면 아스피린·이부프로펜은 피하고 병원에 가세요.'
          '${p.medications.contains('anticoagulant') ? ' 항응고제 복용자는 출혈 위험이 더 크니 의심 증상 시 바로 진료받으세요.' : ''}',
          p.medications.contains('anticoagulant') ? AlertLevel.danger : AlertLevel.caution));
    }
    if (t.contains('water')) {
      a.add(PersonalAlert('💧', '여행자 설사 주의',
          '생수만 마시고 얼음·날음식을 조심하세요.'
          '${p.conditions.contains('diabetes') ? ' 당뇨가 있으면 탈수 시 혈당이 크게 변할 수 있습니다.' : ''}',
          p.conditions.contains('diabetes') ? AlertLevel.danger : AlertLevel.caution));
    }
    if (p.allergies.contains('shellfish') || p.allergies.contains('peanut')) {
      a.add(const PersonalAlert('🍤', '음식 알레르기',
          '현지 음식 주문 시 응급 탭의 의료 카드를 보여 주며 알레르기를 먼저 알리세요.', AlertLevel.caution));
    }
    if (p.medications.contains('insulin')) {
      a.add(const PersonalAlert('💉', '인슐린 보관',
          '시차에 맞춰 투약 시간을 조정하고, 고온에 두지 마세요.', AlertLevel.caution));
    }
    if (t.contains('cost')) {
      a.add(const PersonalAlert('💳', '의료비 주의',
          '의료비가 매우 비쌉니다. 여행자 보험 증서를 휴대하세요.', AlertLevel.info));
    }
    if (t.contains('earthquake')) {
      a.add(const PersonalAlert('🏠', '지진 대비',
          '흔들림이 느껴지면 탁자 아래로 몸을 피하고, 숙소 대피 경로를 확인하세요.', AlertLevel.info));
    }
    if (t.contains('network')) {
      a.add(const PersonalAlert('📵', '인터넷 제한 가능',
          '일부 앱이 안 될 수 있습니다. Medi-Pass 의료 카드는 오프라인에서도 작동합니다.', AlertLevel.info));
    }
    return a;
  }
}
