// [담당: 김가현] 기능 ④ 본인정보 확인 체크리스트 - 사용자 건강 프로필 모델
//
// 기저질환·알레르기·복용약·동반자는 "선택형 ID 목록"(번역 문장과 연결)에 더해
// 목록에 없는 항목을 "기타(직접 입력)"로 저장한다.
//  → 직접 입력 항목은 번역되지 않으므로 의료 카드 화면에는 그대로 보여 주고,
//    음성으로는 읽지 않는다.
// 비상 연락처는 여러 개(최대 kMaxEmergencyContacts) 저장한다.
// 예전 형식(체크 2개, 연락처 1개, 기타 글자 1칸, '모름' 혈액형)으로 저장된 데이터도 읽힌다.

const int kMaxEmergencyContacts = 3;

class EmergencyContact {
  String name; // 이름·관계 (예: Mom)
  String phone;

  EmergencyContact({this.name = '', this.phone = ''});

  /// 이름도 번호도 비어 있음 (저장하지 않는다)
  bool get isEmpty => name.trim().isEmpty && phone.trim().isEmpty;

  /// 전화번호가 있어서 실제로 쓸 수 있는 연락처
  bool get isFilled => phone.trim().isNotEmpty;

  /// 화면 표시용 이름 (비어 있으면 '비상 연락처')
  String get label => name.trim().isEmpty ? '비상 연락처' : name.trim();

  Map<String, dynamic> toJson() => {'name': name, 'phone': phone};

  factory EmergencyContact.fromJson(Map<String, dynamic> j) =>
      EmergencyContact(name: j['name'] ?? '', phone: j['phone'] ?? '');
}

class UserProfile {
  static const maxContacts = kMaxEmergencyContacts;

  String name; // 필수
  String nationality; // 필수
  String gender; // '남' | '여' | '그 외' | '' (미선택)
  int? birthYear;
  String bloodType; // 'A', 'B', 'O', 'AB', '기타', 미선택은 ''
  String bloodTypeOther;
  bool rhNegative;
  List<String> conditions; // medical_phrases.dart 의 conditions 키
  List<String> conditionsOther; // 직접 입력
  List<String> allergies;
  List<String> allergiesOther;
  List<String> medications;
  List<String> medicationsOther;
  List<String> companions; // 'elderly' | 'infant' | 'pregnant'
  List<String> companionsOther;
  List<EmergencyContact> emergencyContacts; // 최대 3명

  UserProfile({
    this.name = '',
    this.nationality = '',
    this.gender = '',
    this.birthYear,
    this.bloodType = '',
    this.bloodTypeOther = '',
    this.rhNegative = false,
    List<String>? conditions,
    List<String>? conditionsOther,
    List<String>? allergies,
    List<String>? allergiesOther,
    List<String>? medications,
    List<String>? medicationsOther,
    List<String>? companions,
    List<String>? companionsOther,
    List<EmergencyContact>? emergencyContacts,
  })  : conditions = conditions ?? [],
        conditionsOther = conditionsOther ?? [],
        allergies = allergies ?? [],
        allergiesOther = allergiesOther ?? [],
        medications = medications ?? [],
        medicationsOther = medicationsOther ?? [],
        companions = companions ?? [],
        companionsOther = companionsOther ?? [],
        emergencyContacts = emergencyContacts ?? [];

  // ── 동반자 (기존 코드 호환용 읽기 전용) ──
  bool get withElderly => companions.contains('elderly');
  bool get withInfant => companions.contains('infant');
  bool get withPregnant => companions.contains('pregnant');

  // ── 기타 항목 (기존 코드 호환용 읽기 전용: 예전엔 글자 하나로 저장했다) ──
  String get otherConditions => conditionsOther.join(', ');
  String get otherAllergies => allergiesOther.join(', ');
  String get otherMedications => medicationsOther.join(', ');

  // ── 필수 항목 ──
  bool get hasName => name.trim().isNotEmpty;
  bool get hasRequired => hasName && nationality.trim().isNotEmpty;

  List<String> get missingRequired => [
        if (!hasName) '이름',
        if (nationality.trim().isEmpty) '국적',
      ];

  // ── 비상 연락처 ──
  /// 번호가 입력된 연락처만
  List<EmergencyContact> get filledContacts =>
      emergencyContacts.where((c) => c.isFilled).toList();

  /// 첫 번째 연락처 (기존 코드 호환용)
  EmergencyContact? get primaryContact =>
      filledContacts.isEmpty ? null : filledContacts.first;

  String get emergencyName => primaryContact?.name ?? '';
  String get emergencyPhone => primaryContact?.phone ?? '';

  int? get age => birthYear == null ? null : DateTime.now().year - birthYear!;

  String get bloodLabel {
    if (bloodType.isEmpty) return '미입력';
    if (bloodType == '기타') {
      return bloodTypeOther.isEmpty ? '기타' : bloodTypeOther;
    }
    return '$bloodType Rh${rhNegative ? '-' : '+'}';
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'nationality': nationality,
        'gender': gender,
        'birthYear': birthYear,
        'bloodType': bloodType,
        'bloodTypeOther': bloodTypeOther,
        'rhNegative': rhNegative,
        'conditions': conditions,
        'conditionsOther': conditionsOther,
        'allergies': allergies,
        'allergiesOther': allergiesOther,
        'medications': medications,
        'medicationsOther': medicationsOther,
        'companions': companions,
        'companionsOther': companionsOther,
        // 빈 칸으로 남은 연락처는 저장하지 않는다
        'emergencyContacts': emergencyContacts
            .where((c) => !c.isEmpty)
            .map((c) => c.toJson())
            .toList(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        name: j['name'] ?? '',
        nationality: j['nationality'] ?? '',
        gender: j['gender'] ?? '',
        birthYear: j['birthYear'],
        bloodType: _bloodFrom(j['bloodType']),
        bloodTypeOther: j['bloodTypeOther'] ?? '',
        rhNegative: j['rhNegative'] ?? false,
        conditions: List<String>.from(j['conditions'] ?? []),
        conditionsOther:
            _otherFrom(j, 'conditionsOther', 'otherConditions'),
        allergies: List<String>.from(j['allergies'] ?? []),
        allergiesOther: _otherFrom(j, 'allergiesOther', 'otherAllergies'),
        medications: List<String>.from(j['medications'] ?? []),
        medicationsOther:
            _otherFrom(j, 'medicationsOther', 'otherMedications'),
        companions: _companionsFrom(j),
        companionsOther: _companionsOtherFrom(j),
        emergencyContacts: _contactsFrom(j),
      );

  /// 예전의 '모름'은 미선택('')으로 바꾼다
  static String _bloodFrom(dynamic v) {
    final s = (v ?? '') as String;
    return s == '모름' ? '' : s;
  }

  /// 새 형식(목록) 또는 예전 형식(글자 하나)의 기타 항목을 목록으로 읽는다
  static List<String> _otherFrom(
      Map<String, dynamic> j, String listKey, String oldKey) {
    final raw = j[listKey];
    if (raw is List) return List<String>.from(raw);
    final old = (j[oldKey] ?? '').toString().trim();
    return old.isEmpty ? [] : [old];
  }

  /// 예전 저장 데이터(체크 2개)를 새 목록 형식으로 옮긴다
  static List<String> _companionsFrom(Map<String, dynamic> j) {
    final raw = j['companions'];
    if (raw is List) return List<String>.from(raw);
    return [
      if (j['withElderly'] == true) 'elderly',
      if (j['withInfant'] == true) 'infant',
    ];
  }

  static List<String> _companionsOtherFrom(Map<String, dynamic> j) {
    final raw = j['companionsOther'];
    if (raw is List) return List<String>.from(raw);
    final old = (j['companionOther'] ?? '').toString();
    return old.isEmpty ? [] : [old];
  }

  /// 예전 저장 데이터(연락처 1개)를 새 목록 형식으로 옮긴다
  static List<EmergencyContact> _contactsFrom(Map<String, dynamic> j) {
    final raw = j['emergencyContacts'];
    if (raw is List) {
      return raw
          .map((e) => EmergencyContact.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    final n = (j['emergencyName'] ?? '').toString();
    final p = (j['emergencyPhone'] ?? '').toString();
    return (n.isNotEmpty || p.isNotEmpty)
        ? [EmergencyContact(name: n, phone: p)]
        : [];
  }

  UserProfile copy() => UserProfile.fromJson(toJson());
}