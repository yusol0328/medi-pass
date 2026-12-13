# Medi-Pass (7조 유유솔 & 김가현) 

## 1. PPT 기능 <-> 코드 대응

### 김가현 담당
1. [핵심기능 1] 오프라인 비상 의료 카드 화면
   - `screens/medical_card_screen.dart` (크게 보여 주기 / 읽어 주기)
   - `services/tts_service.dart`
   - `data/medical_phrases.dart` (16개 증상 × 5개 언어)
2. [핵심기능 4] 본인정보 확인 체크리스트
   - `widgets/health_profile_form.dart`
   - `models/user_profile.dart`
   - `screens/tabs/profile_tab.dart`
3. 하위 탭 화면 (정보, 응급, 일정, 프로필)
   - `screens/tabs/info_tab.dart` (국가별 출처·갱신일)
   - `screens/tabs/emergency_tab.dart` (위험 증상 묶음, 연락처별 전화 버튼)
   - `screens/tabs/schedule_tab.dart` (화면 구성)
   - `screens/tabs/profile_tab.dart`
4. 일정 탭 안내 UI·기후 정보
   - `widgets/prep_progress_bar.dart` (차오르는 준비율 퍼센테이지)
   - `widgets/advisory_card.dart` (기후 주의사항 카드)
   - `data/travel_advisories.dart` (국가·계절별 데이터)

### 유유솔 담당
1. [핵심기능 2] 원터치 현지 긴급 전화 연결
   - `services/call_service.dart` (전화 앱, 즉 다이얼로그에 번호만 띄움)
2. [핵심기능 3] 여행 일정 D-Day 알림
   - `services/dday_service.dart`
   - `models/trip.dart`
   - `widgets/trip_form.dart` (국가 검색+드롭다운, 가로 날짜 버튼)
   - `screens/home_shell.dart`
   - `screens/tabs/schedule_tab.dart` (체크리스트 추가·수정·삭제 로직)
3. 온보딩·로그인·개인정보 동의
   - `screens/onboarding/` (`onboarding_screen.dart`, `intro_carousel.dart`, `setup_choice_step.dart`)
   - `screens/auth/` (`auth_gate.dart`, `login_screen.dart`, `register_screen.dart`)
   - `services/auth_service.dart` (Firebase 로그인·회원가입 과정 연동)
   - `widgets/health_consent.dart`
   - `widgets/multi_select_field.dart` ("기타 직접 입력" 선택 위젯)
4. 홈 화면
   - `screens/tabs/home_tab.dart`
5. 앱 전체 틀·상태 관리·저장
   - `main.dart`, `theme.dart`
   - `services/app_state.dart` (flutter_secure_storage 암호화 저장)
6. 날씨 API 연동
   - `services/weather_service.dart` (OpenWeatherMap)
   - `screens/tabs/info_tab.dart` (날씨 표시 부분)

### 공동
- 맞춤 경보 및 국가 데이터
  - `services/alert_service.dart`
  - `data/countries.dart`

## 2. 화면 전환 흐름 구성 
1. 여행 전: 
    - 온보딩(소개 -> 로그인 -> 건강 프로필 -> 목적지·일정) 
    - -> 홈 화면 
    - -> 정보 탭(안전·기후·감염병 브리핑) 및 일정 탭(체크리스트 완료, 기기 저장) 및 프로필 탭 확인 가능 

2. 현지 및 응급: 
    - 홈 화면 맞춤 경보 + 앱 실행 시 D-Day 팝업 
    - -> 응급 탭(SOS 전화·증상 말하기) 
    - -> 비상 의료 카드(큰 글씨 + 음성)

## 3. 구현 범위 메모 (발표 및 보고서용)
- 오프라인 번역 방식: 
    - 기저질환·알레르기·약은 선택형으로 입력받고, "미리 번역해 둔" 6개 언어 문장을 기기에 저장해 둔다.
    - 위와 같은 원리로 인터넷 없이 화면 표시와 음성 출력이 된다.
- 국가 정보: 앱에 저장된 예시 데이터로 동작한다(6개국). 긴급번호는 실제 번호이다. 
- 저장: shared_preferences에 저장하므로 서버 없이 기기 안에서 동작한다. 

# Medi-Pass 개발 노트

## 이전 업데이트
- 이전 작업 과정에선 깃허브 활용을 하지 않아 공란으로 두었습니다! 
- 통합 과정이 필요해질 즈음부터 깃허브를 적극적으로 활용했습니다. 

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

## 2026/12/11+12 업데이트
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
            - 대부분의 항목에 "기타(직접입력)" 항목을 추가하여 사용자 케이스 다양화 
            - 비상 연락처 개수 늘림 
            - 이름, 국적 등은 "필수 사항" 으로 지정하여 미입력시 못 넘어가도록 함 
        - 여행 정보 입력 페이지
            - 여행 나라 개수는 프로젝트의 규모를 감안하여 우리나라 근처의 6개국으로 한정 (일본, 중국, 베트남, 태국, 필리핀, 미국)
    4. 체크리스트 삭제 및 수정 세부기능 추가
    5. 건강 정보 평문 -> 암호화 
    - 수정 및 추가한 파일 : 
        - onbording_screen.dart, profile_tab.dart, app_state(수정)
        - intro_carousel.dart (추가)
        - setup_choice_step.dart (추가)
        - asset을 pubspec.yaml에 추가, /images /animaitons 폴더 추가-> 이미지와 JSON 활용 
        - health_consent.dart (추가) -> 개인정보동의문구를 표시를 위해 추가 
        - multi_select_field.dart (추가) -> 기타 항목 설정을 위하여 추가 

## 2026/12/13 업데이트
- 가현
    - 일정 탭 (피드백 2-1)
        - 준비율 % 숫자 -> 차오르는 진행 바로 변경
            - 진행률에 따라 색 변화 (주황 -> 파랑 -> 초록)
            - "n / m 완료" 개수 + 안내 문구 표시
        - 여행 기간 기후 주의사항 카드 추가
            - 출국~귀국 사이 달에 해당하는 주의사항만 표시 (예: 8월 일본 -> 폭염·태풍)
            - 6개국(일본·중국·베트남·태국·필리핀·미국) 계절별 데이터 작성
            - 출처 + 갱신일 표시 (정보 최신성 피드백 대응)
        - 기한 지난 준비물은 "⚠️ 지금 챙기세요"로 강조

    - 응급 SOS 탭 (피드백 2-3)
        - 증상 8개 -> 16개로 확장
            - 추가: 어지러움, 다리 통증, 치통, 두드러기, 화상, 심한 출혈, 알레르기 반응, 일행이 쓰러짐
            - 각 증상 문장을 영어·일본어·중국어·베트남어·태국어로 미리 저장 (오프라인)
        - 위험 증상 4개(가슴 통증·호흡곤란·심한 출혈·쓰러짐)는 빨간 칸으로 따로 묶음
            - 누르면 현지어 문장과 함께 "구급차 바로 부르기" 버튼 표시
            - 진단이 아니라 정해진 목록대로만 안내 (앱은 의학적 판단을 하지 않는다는 원칙 유지)
        - 전화 버튼: 확인 창 -> 전화 앱에 번호만 띄움, 자동 발신 안 됨 (테스트 중에도 안전)
        - 비상 연락처 여러 개 -> 연락처마다 전화 버튼 (한 줄에 2개씩)

    - 비상 의료 카드 (피드백 2-2 "보여줄 수 있고, 말하게 할 수 있고")
        - 하단 버튼을 [크게 보여 주기] + [읽어 주기] 두 개로 분리
        - 크게 보여 주기: 검은 배경 + 흰 큰 글씨 전체 화면 (상대에게 휴대폰을 건네는 용도)
        - 여행국 언어를 "📍 현지어"로 맨 앞에 표시 + 주요 언어 기본 제공
        - 음성 데이터가 없는 언어는 "화면을 보여 주세요" 안내

    - 정보 탭 (피드백 2-4)
        - 화면 구성은 그대로, 국가별 출처 + 갱신일만 추가

    - 건강 프로필 폼 (피드백 1-2)
        - 이름 필수 표시: "(필수)" 라벨, 비어 있으면 빨간 안내 문구
            - 프로필 수정 화면은 이름이 없으면 저장 안 됨
        - 기저질환·알레르기·복용약에 "기타 (직접 입력)" 추가
            - 의료 카드에는 그대로 표시, 음성으로는 읽지 않음 (영어 입력 권장 안내)
        - 복용약: 버튼 누르면 목록(바텀시트)에서 선택 -> 고른 약은 지울 수 있는 칩으로 표시
        - 비상 연락처 최대 3개까지 추가·삭제
            - 예전 형식(연락처 1개)으로 저장된 데이터도 자동 변환

   -  프로필 탭
        - 기타 입력 내용, 여러 연락처 표시
        - 본인 정보 확인 체크리스트에 "이름 입력 (필수)" 반영

    - 수정 및 추가한 파일 :
        schedule_tab.dart, emergency_tab.dart, info_tab.dart, profile_tab.dart, medical_card_screen.dart (수정)
        health_profile_form.dart, user_profile.dart, medical_phrases.dart (수정)
        prep_progress_bar.dart (추가) -> 차오르는 준비율 진행 바
        advisory_card.dart (추가) -> 기후 주의사항 카드 + 출처·갱신일 표시
        travel_advisories.dart (추가) -> 국가·계절별 주의사항 데이터

- 유솔:  
    - 1. 체크리스트 수정 및 삭제 기능 재점검
    - 2. 날씨 API 연동
        - openWeatherMap 가입 및 사용(https://openweathermap.org/)
        - http 패키지 설치 
        - 수정 : weather_service.dart, info_tab.dart 에 관련 내용 추가 

## 오프라인 음성 확인 (실행 테스트)
1. 휴대폰 설정 -> 텍스트 음성 변환(TTS) -> Google 음성 엔진 -> 음성 데이터 설치** 에서 일본어·베트남어 등을 미리 다운로드한다.
2. "비행기 모드"를 켠다.
3. 응급 탭 -> 비상 의료 카드 -> "읽어 주기"를 눌러 음성이 나오는지 확인한다.

*에뮬레이터에는 음성 데이터가 없을 수 있으니 실기기로 테스트하는 것을 권장한다.
*전화 연결도 실기기에서만 실제 다이얼러가 열린다.