// [담당: 김가현] 기능 ④ 본인정보 확인 체크리스트 - 사용자 건강 프로필 모델
//
<<<<<<< HEAD
// 기저질환·알레르기·복용약은 자유 입력이 아니라 "선택형 ID 목록"으로 저장한다.
// → 미리 번역해 둔 문장(medical_phrases.dart)과 연결되므로
//   인터넷이 없어도 현지 언어로 화면 표시·음성 출력이 가능하다.
//
// [피드백 반영 - 김가현] 1-2
//  - 목록에 없는 희귀 질환 등은 "기타(직접 입력)" 칸에 적는다 (other* 필드).
//    → 번역되지 않으므로 의료 카드 화면에는 그대로 보여 주고, 음성으로는 읽지 않는다.
//  - 비상 연락처를 여러 개(최대 kMaxEmergencyContacts) 저장한다.
//    예전 형식(emergencyName/emergencyPhone 한 개)으로 저장된 데이터도 그대로 읽힌다.

const int kMaxEmergencyContacts = 3;

class EmergencyContact {
  String name; // 이름·관계 (예: 엄마)
=======
// 기저질환·알레르기·복용약·동반자는 "선택형 ID 목록"(번역 문장과 연결)에 더해
// 목록에 없는 항목을 직접 입력(Other)으로 저장한다. 직접 입력 항목은 번역되지 않는다.

/// 비상 연락처 1명
class EmergencyContact {
  String name; // 이름·관계
>>>>>>> a6c8389dbd3004157394b899f51123aae093f8fc
  String phone;

  EmergencyContact({this.name = '', this.phone = ''});

<<<<<<< HEAD
  bool get isFilled => phone.trim().isNotEmpty;

  /// 화면 표시용 이름 (비어 있으면 '비상 연락처')
  String get label => name.trim().isEmpty ? '비상 연락처' : name.trim();
=======
  bool get isEmpty => name.trim().isEmpty && phone.trim().isEmpty;
>>>>>>> a6c8389dbd3004157394b899f51123aae093f8fc

  Map<String, dynamic> toJson() => {'name': name, 'phone': phone};

  factory EmergencyContact.fromJson(Map<String, dynamic> j) =>
      EmergencyContact(name: j['name'] ?? '', phone: j['phone'] ?? '');
}

class UserProfile {
  static const maxContacts = 3;

  String name; // 필수
  String nationality; // 필수
  String gender; // '남' | '여' | '그 외' | '' (미선택)
  int? birthYear;
  String bloodType; // 'A', 'B', 'O', 'AB', '기타', 미선택은 ''
  String bloodTypeOther;
  bool rhNegative;
  List<String> conditions; // medical_phrases.dart 의 conditions 키
<<<<<<< HEAD
  List<String> allergies; // allergies 키
  List<String> medications; // medications 키
  String otherConditions; // 기타 기저질환 (직접 입력)
  String otherAllergies; // 기타 알레르기 (직접 입력)
  String otherMedications; // 기타 복용약 (직접 입력)
  bool withElderly; // 노약자 동반
  bool withInfant; // 영유아 동반
  List<EmergencyContact> emergencyContacts;
=======
  List<String> conditionsOther; // 직접 입력
  List<String> allergies;
  List<String> allergiesOther;
  List<String> medications;
  List<String> medicationsOther;
  List<String> companions; // 'elderly' | 'infant' | 'pregnant'
  List<String> companionsOther;
  List<EmergencyContact> emergencyContacts; // 최대 3명
>>>>>>> a6c8389dbd3004157394b899f51123aae093f8fc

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
<<<<<<< HEAD
    this.otherConditions = '',
    this.otherAllergies = '',
    this.otherMedications = '',
    this.withElderly = false,
    this.withInfant = false,
=======
    List<String>? medicationsOther,
    List<String>? companions,
    List<String>? companionsOther,
>>>>>>> a6c8389dbd3004157394b899f51123aae093f8fc
    List<EmergencyContact>? emergencyContacts,
  })  : conditions = conditions ?? [],
        conditionsOther = conditionsOther ?? [],
        allergies = allergies ?? [],
<<<<<<< HEAD
        medications = medications ?? [],
=======
        allergiesOther = allergiesOther ?? [],
        medications = medications ?? [],
        medicationsOther = medicationsOther ?? [],
        companions = companions ?? [],
        companionsOther = companionsOther ?? [],
>>>>>>> a6c8389dbd3004157394b899f51123aae093f8fc
        emergencyContacts = emergencyContacts ?? [];

  // ── 동반자 (기존 코드 호환용 읽기 전용) ──
  bool get withElderly => companions.contains('elderly');
  bool get withInfant => companions.contains('infant');
  bool get withPregnant => companions.contains('pregnant');

  // ── 필수 항목 ──
  bool get hasRequired =>
      name.trim().isNotEmpty && nationality.trim().isNotEmpty;

  List<String> get missingRequired => [
        if (name.trim().isEmpty) '이름',
        if (nationality.trim().isEmpty) '국적',
      ];

  // ── 비상 연락처 ──
  List<EmergencyContact> get filledContacts =>
      emergencyContacts.where((c) => !c.isEmpty).toList();

  /// 전화번호가 있는 첫 번째 연락처 (기존 코드 호환용)
  EmergencyContact? get primaryContact {
    for (final c in emergencyContacts) {
      if (c.phone.trim().isNotEmpty) return c;
    }
    return null;
  }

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

  /// 필수 항목: 이름
  bool get hasName => name.trim().isNotEmpty;

  /// 번호가 입력된 비상 연락처만
  List<EmergencyContact> get filledContacts =>
      emergencyContacts.where((c) => c.isFilled).toList();

  // 예전 코드와의 호환용 (첫 번째 연락처)
  String get emergencyName =>
      filledContacts.isEmpty ? '' : filledContacts.first.name;
  String get emergencyPhone =>
      filledContacts.isEmpty ? '' : filledContacts.first.phone;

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
<<<<<<< HEAD
        'otherConditions': otherConditions,
        'otherAllergies': otherAllergies,
        'otherMedications': otherMedications,
        'withElderly': withElderly,
        'withInfant': withInfant,
        'emergencyContacts': emergencyContacts.map((c) => c.toJson()).toList(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) {
    // 새 형식: emergencyContacts 목록 / 예전 형식: emergencyName·emergencyPhone 한 개
    final contacts = <EmergencyContact>[];
    if (j['emergencyContacts'] is List) {
      for (final c in j['emergencyContacts']) {
        contacts.add(EmergencyContact.fromJson(Map<String, dynamic>.from(c)));
      }
    } else if ((j['emergencyPhone'] ?? '').toString().isNotEmpty) {
      contacts.add(EmergencyContact(
          name: j['emergencyName'] ?? '', phone: j['emergencyPhone']));
    }

    return UserProfile(
      name: j['name'] ?? '',
      birthYear: j['birthYear'],
      bloodType: j['bloodType'] ?? '모름',
      rhNegative: j['rhNegative'] ?? false,
      conditions: List<String>.from(j['conditions'] ?? []),
      allergies: List<String>.from(j['allergies'] ?? []),
      medications: List<String>.from(j['medications'] ?? []),
      otherConditions: j['otherConditions'] ?? '',
      otherAllergies: j['otherAllergies'] ?? '',
      otherMedications: j['otherMedications'] ?? '',
      withElderly: j['withElderly'] ?? false,
      withInfant: j['withInfant'] ?? false,
      emergencyContacts: contacts,
    );
  }
=======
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
        conditionsOther: List<String>.from(j['conditionsOther'] ?? []),
        allergies: List<String>.from(j['allergies'] ?? []),
        allergiesOther: List<String>.from(j['allergiesOther'] ?? []),
        medications: List<String>.from(j['medications'] ?? []),
        medicationsOther: List<String>.from(j['medicationsOther'] ?? []),
        companions: _companionsFrom(j),
        companionsOther: _companionsOtherFrom(j),
        emergencyContacts: _contactsFrom(j),
      );
>>>>>>> a6c8389dbd3004157394b899f51123aae093f8fc

  /// 예전의 '모름'은 미선택('')으로 바꾼다
  static String _bloodFrom(dynamic v) {
    final s = (v ?? '') as String;
    return s == '모름' ? '' : s;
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
    final old = (j['companionOther'] ?? '') as String;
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
    final n = (j['emergencyName'] ?? '') as String;
    final p = (j['emergencyPhone'] ?? '') as String;
    return (n.isNotEmpty || p.isNotEmpty)
        ? [EmergencyContact(name: n, phone: p)]
        : [];
  }

  UserProfile copy() => UserProfile.fromJson(toJson());
}