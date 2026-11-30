// [담당: 유유솔] 기능 ③ 여행 일정 기반 D-Day 알림 - 여행 일정 모델

class Trip {
  String countryCode; // countries.dart 의 키 (예: 'VN')
  DateTime departure;
  DateTime returnDate;

  /// 체크리스트 항목 id → 완료 여부
  Map<String, bool> checked;

  /// 여행 뒤 평가·피드백 (사용자 시나리오 '여행 뒤')
  int? rating;
  String feedback;

  Trip({
    required this.countryCode,
    required this.departure,
    required this.returnDate,
    Map<String, bool>? checked,
    this.rating,
    this.feedback = '',
  }) : checked = checked ?? {};

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// 출국까지 남은 일수 (D-7 이면 7, 출국 당일 0, 출국 후 음수)
  int get daysLeft =>
      _day(departure).difference(_day(DateTime.now())).inDays;

  bool get isTraveling {
    final today = _day(DateTime.now());
    return !today.isBefore(_day(departure)) && !today.isAfter(_day(returnDate));
  }

  bool get isFinished => _day(DateTime.now()).isAfter(_day(returnDate));

  String get dDayLabel {
    if (isFinished) return '여행 종료';
    if (isTraveling) return '여행 중';
    return daysLeft == 0 ? 'D-Day' : 'D-$daysLeft';
  }

  Map<String, dynamic> toJson() => {
        'countryCode': countryCode,
        'departure': departure.toIso8601String(),
        'returnDate': returnDate.toIso8601String(),
        'checked': checked,
        'rating': rating,
        'feedback': feedback,
      };

  factory Trip.fromJson(Map<String, dynamic> j) => Trip(
        countryCode: j['countryCode'],
        departure: DateTime.parse(j['departure']),
        returnDate: DateTime.parse(j['returnDate']),
        checked: Map<String, bool>.from(j['checked'] ?? {}),
        rating: j['rating'],
        feedback: j['feedback'] ?? '',
      );
}
