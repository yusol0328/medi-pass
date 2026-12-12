// [담당: 유유솔] 온보딩 - "앱 시작 전 정보 수집 단계"
//
// 1단계: 소개(로고 + 기능 3장 슬라이드)
// 2단계: 건강 프로필 - 지금 작성하기 / 나중에 작성하기
// 3단계: 목적지·일정 - 지금 작성하기 / 나중에 작성하기

import 'package:flutter/material.dart';

import '../../models/trip.dart';
import '../../models/user_profile.dart';
import '../../services/app_state.dart';
import '../../theme.dart';
import '../../widgets/health_profile_form.dart';
import 'intro_carousel.dart';
import 'setup_choice_step.dart';
import '../../widgets/trip_form.dart';
import 'package:lottie/lottie.dart';
import '../../widgets/health_consent.dart'; //개인정보 동의 임포트 추가

class OnboardingScreen extends StatefulWidget {
  final AppState state;
  const OnboardingScreen({super.key, required this.state});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  bool _healthForm = false; // 건강 프로필 입력 화면을 펼쳤는지
  bool _tripForm = false; // 여행 정보 입력 화면을 펼쳤는지
  bool _showErrors = false; // 필수 항목 안내 표시 여부
  final UserProfile _profile = UserProfile();
  Trip? _trip;

  Future<void> _finish() async {
    await widget.state.saveTrip(_trip);
    await widget.state.saveProfile(_profile); // 저장 순간 메인 화면으로 전환됨
  }

  bool get _showBottomBar =>
      (_step == 1 && _healthForm) || (_step == 2 && _tripForm);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (_step > 0) _progress(),
            Expanded(child: _body()),
            if (_showBottomBar) _bottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _progress() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: List.generate(2, (i) {
          return Expanded(
            child: Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: i < _step ? AppColors.primary : Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _body() {
    switch (_step) {
      case 0:
        return IntroCarousel(onDone: () => setState(() => _step = 1));
      case 1:
        if (_healthForm) return _healthStep();
        return SetupChoiceStep(
          icon: Icons.health_and_safety_outlined,
          lottie: 'assets/animations/Medical Healthcare.json',
          title: '건강 프로필을 등록할까요?',
          desc: '응급 상황에서 현지 의료진에게 전달될 정보예요.\n'
              '입력한 정보는 이 기기에만 저장돼요.',
          onNow: () async {
            final agreed = await ensureHealthConsent(context, widget.state);
            if (!mounted) return;
            if (agreed) {
              setState(() => _healthForm = true);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text(
                      '동의하지 않으면 건강 프로필을 등록할 수 없어요. 나중에 작성하기로 넘어갈 수 있어요.')));
            }
          },
          onLater: () => setState(() => _step = 2),
        );
      default:
        return _tripForm
            ? _tripStep()
            : SetupChoiceStep(
                icon: Icons.flight_takeoff,
                lottie: 'assets/animations/Travel.json',
                title: '어디로 떠나시나요?',
                desc: '출국일 기준으로 준비물 알림을 드려요.',
                onNow: () => setState(() => _tripForm = true),
                onLater: () {
                  _trip = null;
                  _finish();
                },
              );
    }
  }

  Widget _bottomBar() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          TextButton(
            // 입력 화면 -> 같은 단계의 선택 화면으로 돌아감
            onPressed: () => setState(() {
              if (_step == 1) _healthForm = false;
              if (_step == 2) _tripForm = false;
            }),
            child: const Text('이전'),
          ),
          const Spacer(),
          FilledButton(
            onPressed: () {
              if (_step == 1) {
                if (!_profile.hasRequired) {
                  setState(() => _showErrors = true);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(
                          '필수 항목을 입력해 주세요: ${_profile.missingRequired.join(', ')}')));
                  return;
                }
                setState(() => _step = 2);
              } else {
                if (_trip == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('국가와 날짜를 선택해 주세요.')));
                  return;
                }
                _finish();
              }
            },
            child: Text(_step == 1 ? '다음' : '완료'),
          ),
        ],
      ),
    );
  }

  Widget _healthStep() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('건강 프로필 등록',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const Text('응급 상황에서 현지 의료진에게 전달될 정보예요.',
            style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 16),
        HealthProfileForm(profile: _profile, showRequiredErrors: _showErrors),
      ],
    );
  }

  Widget _tripStep() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('어디로 떠나시나요?',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const Text('출국일 기준으로 준비물 알림을 드려요.',
            style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 16),
        TripForm(initial: _trip, onChanged: (t) => _trip = t),
      ],
    );
  }
}
