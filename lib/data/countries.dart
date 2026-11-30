// [공동] 국가별 정보 데이터 (오프라인 내장)
//
// 01 통합: 안전·기후·보건 정보를 한 화면에 모으기 위한 데이터.
// ※ 이번 학기 구현 범위: 앱 안에 미리 저장한 '예시 데이터'로 동작.
//    실시간 연동(외교부 여행경보 공공데이터 API, 날씨 API)은 확장 목표이며
//    CountryInfoService 만 바꾸면 화면 코드는 그대로 쓸 수 있게 분리해 두었다.
// ※ 긴급번호는 실제 번호, 안전·보건 문구는 일반적인 주의사항 예시이다.
//    실제 여행경보 단계는 외교부 해외안전여행(0404.go.kr)에서 확인할 것.

class CountryInfo {
  final String code;
  final String nameKo;
  final String flag;
  final String langCode; // medical_phrases.dart 언어 키
  final String ttsLocale; // flutter_tts 언어 코드
  final String langNameKo;
  final String police;
  final String ambulance;
  final List<String> safety; // 안전 정보
  final List<String> climate; // 기후 정보
  final List<String> health; // 감염병·보건 정보
  final List<String> riskTags; // 맞춤 경보 규칙용 태그

  const CountryInfo({
    required this.code,
    required this.nameKo,
    required this.flag,
    required this.langCode,
    required this.ttsLocale,
    required this.langNameKo,
    required this.police,
    required this.ambulance,
    required this.safety,
    required this.climate,
    required this.health,
    required this.riskTags,
  });
}

/// 해외 어디서나 쓸 수 있는 외교부 영사콜센터 (24시간)
const String kConsularCallCenter = '+82-2-3210-0404';

const Map<String, CountryInfo> kCountries = {
  'JP': CountryInfo(
    code: 'JP',
    nameKo: '일본',
    flag: '🇯🇵',
    langCode: 'ja',
    ttsLocale: 'ja-JP',
    langNameKo: '일본어',
    police: '110',
    ambulance: '119',
    safety: ['지진·해일 발생 시 대피 요령을 미리 확인하세요.', '숙소 주변 대피소 위치를 알아 두세요.'],
    climate: ['여름(7~8월) 폭염과 높은 습도에 주의하세요.', '8~10월은 태풍 시기입니다.'],
    health: ['여름철 열사병 환자가 많이 발생합니다.', '의료비가 비싸므로 여행자 보험을 권장합니다.'],
    riskTags: ['heat', 'earthquake'],
  ),
  'CN': CountryInfo(
    code: 'CN',
    nameKo: '중국',
    flag: '🇨🇳',
    langCode: 'zh',
    ttsLocale: 'zh-CN',
    langNameKo: '중국어',
    police: '110',
    ambulance: '120',
    safety: ['여권을 항상 지니고 다니세요(신분 확인이 잦습니다).', '일부 해외 앱·사이트 접속이 제한될 수 있습니다.'],
    climate: ['겨울~봄철 미세먼지 농도가 높을 수 있습니다.', '지역별 기온 차가 큽니다.'],
    health: ['호흡기 질환자는 마스크를 준비하세요.', '생수를 마시는 것을 권장합니다.'],
    riskTags: ['air', 'network'],
  ),
  'VN': CountryInfo(
    code: 'VN',
    nameKo: '베트남',
    flag: '🇻🇳',
    langCode: 'vi',
    ttsLocale: 'vi-VN',
    langNameKo: '베트남어',
    police: '113',
    ambulance: '115',
    safety: ['오토바이 날치기에 주의하세요.', '도로 횡단 시 오토바이 흐름을 잘 살피세요.'],
    climate: ['덥고 습한 기후, 5~10월 우기에는 폭우가 잦습니다.'],
    health: ['모기가 옮기는 뎅기열에 주의하세요.', '여행자 설사가 흔합니다. 얼음·생수에 주의하세요.'],
    riskTags: ['heat', 'mosquito', 'water'],
  ),
  'TH': CountryInfo(
    code: 'TH',
    nameKo: '태국',
    flag: '🇹🇭',
    langCode: 'th',
    ttsLocale: 'th-TH',
    langNameKo: '태국어',
    police: '191',
    ambulance: '1669',
    safety: ['관광지 사기·바가지 요금에 주의하세요.', '관광경찰 번호: 1155'],
    climate: ['3~5월은 매우 덥고, 6~10월은 우기입니다.'],
    health: ['뎅기열 등 모기 매개 감염병에 주의하세요.', '여행자 설사에 대비해 지사제를 챙기세요.'],
    riskTags: ['heat', 'mosquito', 'water'],
  ),
  'PH': CountryInfo(
    code: 'PH',
    nameKo: '필리핀',
    flag: '🇵🇭',
    langCode: 'en',
    ttsLocale: 'en-US',
    langNameKo: '영어',
    police: '911',
    ambulance: '911',
    safety: ['야간 단독 외출을 삼가세요.', '일부 지역은 여행경보가 높으니 반드시 확인하세요.'],
    climate: ['6~11월 태풍·우기 시즌입니다.'],
    health: ['뎅기열에 주의하세요.', '수돗물은 마시지 마세요.'],
    riskTags: ['heat', 'mosquito', 'water'],
  ),
  'US': CountryInfo(
    code: 'US',
    nameKo: '미국',
    flag: '🇺🇸',
    langCode: 'en',
    ttsLocale: 'en-US',
    langNameKo: '영어',
    police: '911',
    ambulance: '911',
    safety: ['총기 사고 대비: 낯선 지역 야간 이동을 피하세요.'],
    climate: ['지역별 기후 차가 큽니다(폭염·한파·허리케인).'],
    health: ['의료비가 매우 비쌉니다. 여행자 보험 가입을 강력히 권장합니다.'],
    riskTags: ['cost'],
  ),
};
