// [담당: 김가현] 기능 ④ 본인정보 확인 체크리스트 - 사용자 건강 프로필 모델
//
// 기저질환·알레르기·복용약은 자유 입력이 아니라 "선택형 ID 목록"으로 저장한다.
// → 미리 번역해 둔 문장(medical_phrases.dart)과 연결되므로
//   인터넷이 없어도 현지 언어로 화면 표시·음성 출력이 가능하다.

class UserProfile {
  String name;
  int? birthYear;
  String bloodType; // 예: 'A', 'B', 'O', 'AB', '모름'
  bool rhNegative;
  List<String> conditions; // medical_phrases.dart 의 conditions 키
  List<String> allergies; // allergies 키
  List<String> medications; // medications 키
  bool withElderly; // 노약자 동반
  bool withInfant; // 영유아 동반
  String emergencyName;
  String emergencyPhone;

  UserProfile({
    this.name = '',
    this.birthYear,
    this.bloodType = '모름',
    this.rhNegative = false,
    List<String>? conditions,
    List<String>? allergies,
    List<String>? medications,
    this.withElderly = false,
    this.withInfant = false,
    this.emergencyName = '',
    this.emergencyPhone = '',
  })  : conditions = conditions ?? [],
        allergies = allergies ?? [],
        medications = medications ?? [];

  int? get age =>
      birthYear == null ? null : DateTime.now().year - birthYear!;

  String get bloodLabel =>
      bloodType == '모름' ? '모름' : '$bloodType Rh${rhNegative ? '-' : '+'}';

  Map<String, dynamic> toJson() => {
        'name': name,
        'birthYear': birthYear,
        'bloodType': bloodType,
        'rhNegative': rhNegative,
        'conditions': conditions,
        'allergies': allergies,
        'medications': medications,
        'withElderly': withElderly,
        'withInfant': withInfant,
        'emergencyName': emergencyName,
        'emergencyPhone': emergencyPhone,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        name: j['name'] ?? '',
        birthYear: j['birthYear'],
        bloodType: j['bloodType'] ?? '모름',
        rhNegative: j['rhNegative'] ?? false,
        conditions: List<String>.from(j['conditions'] ?? []),
        allergies: List<String>.from(j['allergies'] ?? []),
        medications: List<String>.from(j['medications'] ?? []),
        withElderly: j['withElderly'] ?? false,
        withInfant: j['withInfant'] ?? false,
        emergencyName: j['emergencyName'] ?? '',
        emergencyPhone: j['emergencyPhone'] ?? '',
      );

  UserProfile copy() => UserProfile.fromJson(toJson());
}
