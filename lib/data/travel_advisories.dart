// [담당: 김가현] 국가 · 계절(기후)별 여행 주의사항 + 정보 출처·갱신일
//
// 피드백 반영
//  - 2-1 "어떤 기후에 어떤 곳을 가면 이런 주의사항" → 여행 기간(달)에 맞는 주의사항
//  - 정보 최신성 → 국가마다 출처(source) + 갱신일(updatedAt) 명시
//
// 원칙
//  - 앱 안에 내장된 정적 데이터 (오프라인 동작, 서버와 직접 연결하지 않음)
//  - 공식 자료를 확인·정제한 뒤 앱 버전 업데이트로 갱신
//  - 의학적 판단이 아니라 "일반적인 준비 안내"만 담는다
//
// ⚠️ 발표 전 할 일: 외교부 해외안전여행(0404.go.kr)·질병관리청 해외감염병NOW 에서
//    내용을 다시 확인하고 updatedAt 을 실제로 확인한 날짜로 바꿀 것.
//
// key 는 countries.dart 의 국가 코드 (Trip.countryCode, CountryInfo.code)

class SeasonalAdvisory {
  final String icon;
  final String title;
  final String detail;

  /// 해당하는 달 (1~12)
  final Set<int> months;

  const SeasonalAdvisory({
    required this.icon,
    required this.title,
    required this.detail,
    required this.months,
  });
}

class CountryAdvisory {
  final String source;
  final String updatedAt;
  final List<SeasonalAdvisory> seasonal;

  const CountryAdvisory({
    required this.source,
    required this.updatedAt,
    required this.seasonal,
  });

  /// 출국~귀국 사이에 걸친 달에 해당하는 주의사항만
  List<SeasonalAdvisory> forTrip(DateTime departure, DateTime returnDate) {
    final tripMonths = <int>{};
    var d = DateTime(departure.year, departure.month);
    final end = DateTime(returnDate.year, returnDate.month);
    while (!d.isAfter(end) && tripMonths.length < 12) {
      tripMonths.add(d.month);
      d = DateTime(d.year, d.month + 1);
    }
    return seasonal.where((a) => a.months.any(tripMonths.contains)).toList();
  }
}

const _kSource = '외교부 해외안전여행 · 질병관리청 해외감염병NOW';
const _kUpdated = '2026.12'; // TODO: 실제 확인 날짜로 교체

const Map<String, CountryAdvisory> kTravelAdvisories = {
  'JP': CountryAdvisory(
    source: '$_kSource · 일본 기상청',
    updatedAt: _kUpdated,
    seasonal: [
      SeasonalAdvisory(icon: '🌧️', title: '장마철', months: {6, 7},
          detail: '우산·방수 신발을 챙기고 미끄러운 길을 조심하세요.'),
      SeasonalAdvisory(icon: '🥵', title: '폭염 · 열사병', months: {7, 8},
          detail: '고온다습해요. 물을 자주 마시고 모자·양산을 챙기세요.'),
      SeasonalAdvisory(icon: '🌀', title: '태풍 시기', months: {8, 9, 10},
          detail: '항공·교통 운행 정보와 현지 기상 특보를 확인하세요.'),
      SeasonalAdvisory(icon: '🧊', title: '한파 · 빙판길', months: {12, 1, 2},
          detail: '홋카이도 등 북부는 눈이 많아요. 미끄럼 방지 신발을 챙기세요.'),
    ],
  ),
  'CN': CountryAdvisory(
    source: _kSource,
    updatedAt: _kUpdated,
    seasonal: [
      SeasonalAdvisory(icon: '😷', title: '미세먼지 · 황사', months: {11, 12, 1, 2, 3, 4, 5},
          detail: 'KF94 마스크를 챙기세요. 호흡기 질환이 있다면 상비약을 꼭 챙기세요.'),
      SeasonalAdvisory(icon: '🥵', title: '무더위 · 폭우', months: {6, 7, 8},
          detail: '물을 자주 마시고 우산을 챙기세요.'),
      SeasonalAdvisory(icon: '🧊', title: '북부 한파', months: {12, 1, 2},
          detail: '베이징 등 북부는 매우 추워요. 방한용품을 챙기세요.'),
    ],
  ),
  'VN': CountryAdvisory(
    source: _kSource,
    updatedAt: _kUpdated,
    seasonal: [
      SeasonalAdvisory(icon: '🌧️', title: '우기 · 침수', months: {5, 6, 7, 8, 9, 10},
          detail: '갑작스러운 폭우와 침수가 잦아요. 우비를 챙기세요. 모기도 늘어나는 시기예요.'),
      SeasonalAdvisory(icon: '🥵', title: '더위 · 탈수', months: {4, 5, 6, 7, 8},
          detail: '한낮 야외 활동을 줄이고 수분을 자주 보충하세요.'),
    ],
  ),
  'TH': CountryAdvisory(
    source: _kSource,
    updatedAt: _kUpdated,
    seasonal: [
      SeasonalAdvisory(icon: '🥵', title: '혹서기 · 열사병', months: {3, 4, 5},
          detail: '1년 중 가장 더운 시기예요. 한낮 야외 활동을 줄이고 물을 자주 마시세요.'),
      SeasonalAdvisory(icon: '🌧️', title: '우기', months: {6, 7, 8, 9, 10},
          detail: '우비와 방수 가방을 챙기세요. 모기가 늘어나는 시기예요.'),
    ],
  ),
  'PH': CountryAdvisory(
    source: _kSource,
    updatedAt: _kUpdated,
    seasonal: [
      SeasonalAdvisory(icon: '🌀', title: '태풍 · 우기', months: {6, 7, 8, 9, 10, 11},
          detail: '태풍 경로와 항공·선박 운항 정보를 확인하세요.'),
      SeasonalAdvisory(icon: '🥵', title: '건기 더위', months: {3, 4, 5},
          detail: '자외선 차단제와 물을 챙기세요. 해양 활동 뒤 수분 보충이 중요해요.'),
    ],
  ),
  'US': CountryAdvisory(
    source: _kSource,
    updatedAt: _kUpdated,
    seasonal: [
      SeasonalAdvisory(icon: '🔥', title: '폭염 · 산불', months: {6, 7, 8, 9},
          detail: '서부·남부는 폭염과 산불이 잦아요. 현지 경보를 확인하세요.'),
      SeasonalAdvisory(icon: '🌀', title: '허리케인 시기', months: {6, 7, 8, 9, 10, 11},
          detail: '동남부·멕시코만 연안을 간다면 기상 경보를 확인하세요.'),
      SeasonalAdvisory(icon: '❄️', title: '폭설 · 한파', months: {12, 1, 2},
          detail: '동북부·중서부는 폭설로 교통이 끊길 수 있어요.'),
    ],
  ),
};
