# Medi-Pass (7조 유유솔 · 김가현) 기획안

안전한 여행, 당신의 도우미. 여행자의 의료와 건강을 책임지는 "제 3의 패스" 앱입니다.

## 1. 실행 방법

```bash
flutter create medi_pass          # 1) 새 프로젝트 만들기
# 2) 이 압축 파일의 lib/, test/, pubspec.yaml 로 덮어쓰기
cd medi_pass
flutter pub get                   # 3) 패키지 설치
flutter run                       # 4) 실행 (안드로이드 에뮬레이터 또는 실기기)
flutter test                      # (선택) 단위 테스트
```

### Android 설정 (꼭 해야 함)
`android/app/src/main/AndroidManifest.xml` 에서 `<application ...>` **위**에 아래를 추가하세요.
안드로이드 11 이상에서 전화 앱 호출과 TTS 엔진 사용에 필요합니다.

```xml
<queries>
    <intent>
        <action android:name="android.intent.action.DIAL" />
        <data android:scheme="tel" />
    </intent>
    <intent>
        <action android:name="android.intent.action.TTS_SERVICE" />
    </intent>
</queries>
```

### 오프라인 음성 확인 (14주차 테스트)
1. 휴대폰 **설정 → 텍스트 음성 변환(TTS) → Google 음성 엔진 → 음성 데이터 설치**에서 일본어·베트남어 등을 미리 다운로드합니다.
2. **비행기 모드**를 켭니다.
3. 응급 탭 → 비상 의료 카드 → "읽어 주기"를 눌러 음성이 나오는지 확인합니다.

에뮬레이터에는 음성 데이터가 없을 수 있으니 실기기로 테스트하는 것을 권장합니다.
전화 연결도 실기기에서만 실제 다이얼러가 열립니다.

## 2. PPT 기능 ↔ 코드 대응

| PPT 기능 | 파일 | 담당 |
|---|---|---|
| ① 오프라인 비상 의료 카드·음성 | `screens/medical_card_screen.dart`, `services/tts_service.dart`, `data/medical_phrases.dart` | 김가현 |
| ② 원터치 현지 긴급 전화 연결 | `services/call_service.dart` (응급 탭 버튼에서 호출) | 유유솔 |
| ③ 여행 일정 D-Day 알림 | `services/dday_service.dart`, `models/trip.dart`, `widgets/trip_form.dart`, 팝업은 `screens/home_shell.dart` | 유유솔 |
| ④ 본인정보 확인 체크리스트 | `widgets/health_profile_form.dart`, `models/user_profile.dart`, `screens/profile_tab.dart` | 김가현 |
| 온보딩·메인 대시보드 | `screens/onboarding_screen.dart`, `screens/dashboard_screen.dart` | 유유솔 |
| 앱 전체 틀·화면 전환·테마 | `main.dart`, `screens/home_shell.dart`, `theme.dart`, `services/app_state.dart` | 유유솔 |
| 하위 탭 (정보·응급·일정·프로필) | `screens/info_tab.dart`, `emergency_tab.dart`, `schedule_tab.dart`, `profile_tab.dart` | 김가현 |
| 맞춤 경보 (02 확장)·국가 데이터 | `services/alert_service.dart`, `data/countries.dart` | 공동 |

## 3. 화면 전환 흐름 (PPT 12p)

```
[여행 전]  온보딩(소개 → 건강 프로필 → 목적지·일정) → 메인 대시보드
           → 정보 탭(안전·기후·감염병 브리핑) → 일정 탭(체크리스트 완료, 기기 저장)
[현지·응급] 대시보드 맞춤 경보 + 앱 실행 시 D-Day 팝업
           → 응급 탭(SOS 전화·증상 말하기) → 비상 의료 카드(큰 글씨 + 음성)
[여행 뒤]  일정 탭에서 별점·메모 피드백 → 다음 여행 등록
```

## 4. 구현 범위 메모 (발표·보고서용)
- **오프라인 번역 방식**: 기저질환·알레르기·약은 선택형으로 입력받고, 미리 번역해 둔 5개 언어(영·일·중·베·태) 문장을 기기에 저장해 둡니다. 그래서 인터넷 없이 화면 표시와 음성 출력이 됩니다.
- **국가 정보**: 이번 학기에는 앱에 저장된 예시 데이터로 동작합니다(6개국). 긴급번호는 실제 번호입니다. 외교부 여행경보 API를 이용한 실시간 연동은 확장 목표입니다.
- **저장**: shared_preferences에 저장하므로 서버 없이 기기 안에서 동작합니다.

# Medi-Pass 개발 노트
## 2026/12/10 업데이트 
- 유솔
    - 파이어베이스 기반 로그인&회원가입 페이지 생성 및 연동 
    - 파이어베이스 데이터베이스 생성 
    - 로그인&회원가입&로그아웃 기능 추가 완료 
    - 기능에 맞게 screen 폴더를 정리
    - 수정 및 추가한 파일 : 
        - 수정 : 
            - main.dart -> 
            - profile_tab.dart -> 로그아웃 기능 세분화(그냥 로그아웃/데이터 삭제 후 로그아웃) 추가 
        - 추가 : 
            - register_screen.dart -> 회원가입 페이지 
            - login_screen.dart -> 로그인 페이지 
            - auth_service.dart, auth_gate.dart -> 파이어베이스 계정 연동 관련 파일  

## 2026/12/11 업데이트
- 유솔
    1. 아이콘 이미지 갱신 + lottie 활용 pub get 
    2. 온보딩 단계 세분화 
        - 1단계 : 스플래시 네이티브 -> 확장 추가, 어플 로고 강조 
        - 2단계 : 온보딩 메인
            - 2-1 : 어플 이름+로고 강조, 어플 개요 작성
            - 2-2 : 기능 3개 안내 (단계적으로)
                - 목적지 맞춤 안전 및 보건 정보
                - D-Day 개인화 준비물 
                - 오프라인 현지 언어 음성 
            - 2-3 : 건강 프로필/여행지 등록
                - 건강 프로필 등록은 지금 작성하기 or 나중에 작성하기 택1
                    -> 지금 작성 시 : 기존 건강 프로필 등록 탭 나옴
                - 여행지 등록도 지금 작성하기 or 나중에 작성하기 택1
                    -> 지금 작성 시 : 기존 여행지 선정 탭 나옴 
        - 3단계 : 로그인 화면 제공 
            - 계정이 있을 시 : 로그인하여 접속
            - 계정이 없을 시 : 회원가입 페이지로 이동 
    3. 온보딩 세부 내용 수정 
        - 건강 정보 입력 페이지
            - 버튼 클릭 -> 드롭다운 제시로 가시성 개선 
            - 모든 항목에 "기타(직접입력)" 항목을 추가하여 사용자 케이스 다양화 
            - 비상 연락처 개수 늘림 
            - 이름, 국적 등은 "필수 사항" 으로 지정하여 미입력시 못 넘어가도록 함 
        - 여행 정보 입력 페이지
            - 여행 나라 개수는 프로젝트의 규모를 감안하여 우리나라 근처의 6개국으로 한정 (일본, 중국, 베트남, 태국, 필리핀, 미국)
            - 기타(직접입력) 추가 
    4. 체크리스트 삭제 및 수정 세부기능 추가
    5. 건강 정보 평문 -> 암호화 
    - 수정 및 추가한 파일 : 
        - onbording_screen.dart, profile_tab.dart, app_state(수정)
        - intro_carousel.dart (추가)
        - setup_choice_step.dart (추가)
        - asset을 pubspec.yaml에 추가, /images /animaitons 폴더 추가-> 이미지와 JSON 활용 
        - health_consent.dart (추가) -> 개인정보동의문구를 표시를 위해 추가 
        - multi_select_field.dart (추가) -> 기타 항목 설정을 위하여 추가 