// [담당: 김가현] 기능 ④ 본인정보 확인 체크리스트 - 사용자 건강 프로필 모델
//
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
  String phone;

  EmergencyContact({this.name = '', this.phone = ''});

  bool get isFilled => phone.trim().isNotEmpty;

  /// 화면 표시용 이름 (비어 있으면 '비상 연락처')
  String get label => name.trim().isEmpty ? '비상 연락처' : name.trim();

  Map<String, dynamic> toJson() => {'name': name, 'phone': phone};

  factory EmergencyContact.fromJson(Map<String, dynamic> j) =>
      EmergencyContact(name: j['name'] ?? '', phone: j['phone'] ?? '');
}

class UserProfile {
  String name;
  int? birthYear;
  String bloodType; // 예: 'A', 'B', 'O', 'AB', '모름'
  bool rhNegative;
  List<String> conditions; // medical_phrases.dart 의 conditions 키
  List<String> allergies; // allergies 키
  List<String> medications; // medications 키
  String otherConditions; // 기타 기저질환 (직접 입력)
  String otherAllergies; // 기타 알레르기 (직접 입력)
  String otherMedications; // 기타 복용약 (직접 입력)
  bool withElderly; // 노약자 동반
  bool withInfant; // 영유아 동반
  List<EmergencyContact> emergencyContacts;

  UserProfile({
    this.name = '',
    this.birthYear,
    this.bloodType = '모름',
    this.rhNegative = false,
    List<String>? conditions,
    List<String>? allergies,
    List<String>? medications,
    this.otherConditions = '',
    this.otherAllergies = '',
    this.otherMedications = '',
    this.withElderly = false,
    this.withInfant = false,
    List<EmergencyContact>? emergencyContacts,
  })  : conditions = conditions ?? [],
        allergies = allergies ?? [],
        medications = medications ?? [],
        emergencyContacts = emergencyContacts ?? [];

  int? get age =>
      birthYear == null ? null : DateTime.now().year - birthYear!;

  String get bloodLabel =>
      bloodType == '모름' ? '모름' : '$bloodType Rh${rhNegative ? '-' : '+'}';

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
        'birthYear': birthYear,
        'bloodType': bloodType,
        'rhNegative': rhNegative,
        'conditions': conditions,
        'allergies': allergies,
        'medications': medications,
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

  UserProfile copy() => UserProfile.fromJson(toJson());
}
