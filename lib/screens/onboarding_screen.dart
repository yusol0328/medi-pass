// [담당: 유유솔] 온보딩 - "앱 시작 전 정보 수집 단계"
//
// 1단계: 소개  →  2단계: 건강 프로필 등록(④)  →  3단계: 목적지·일정 등록(③)
// 여기서 받은 정보로 메인 대시보드 내용이 구성된다.

import 'package:flutter/material.dart';

import '../models/trip.dart';
import '../models/user_profile.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets/health_profile_form.dart';
import '../widgets/trip_form.dart';

class OnboardingScreen extends StatefulWidget {
  final AppState state;
  const OnboardingScreen({super.key, required this.state});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  final UserProfile _profile = UserProfile();
  Trip? _trip;

  Future<void> _finish() async {
    await widget.state.saveTrip(_trip);
    await widget.state.saveProfile(_profile); // 저장 순간 메인 화면으로 전환됨
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_welcome(), _healthStep(), _tripStep()];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 진행 표시
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: List.generate(3, (i) {
                  return Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: i <= _step ? AppColors.primary : Colors.black12,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
            ),
            Expanded(child: pages[_step]),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  if (_step > 0)
                    TextButton(
                      onPressed: () => setState(() => _step--),
                      child: const Text('이전'),
                    ),
                  const Spacer(),
                  if (_step == 2)
                    TextButton(onPressed: () {
                      _trip = null;
                      _finish();
                    }, child: const Text('나중에 등록')),
                  FilledButton(
                    onPressed: () {
                      if (_step < 2) {
                        setState(() => _step++);
                      } else {
                        if (_trip == null) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                              content: Text('국가와 날짜를 선택하거나 "나중에 등록"을 눌러 주세요.')));
                          return;
                        }
                        _finish();
                      }
                    },
                    child: Text(_step == 0 ? '시작하기' : _step == 1 ? '다음' : '완료'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _welcome() {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text('🩺✈️', style: TextStyle(fontSize: 56)),
          SizedBox(height: 16),
          Text('안전한 여행, 당신의 도우미', style: TextStyle(fontSize: 18, color: Colors.black54)),
          Text('Medi-Pass',
              style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: AppColors.primary)),
          SizedBox(height: 16),
          Text(
            '의료(Medical)와 건강을 책임지는 제3의 여권(Pass).\n\n'
            '건강 정보를 한 번 등록해 두면\n'
            '· 목적지 맞춤 안전·보건 경보\n'
            '· D-Day 준비물 알림\n'
            '· 인터넷 없이도 현지 언어로 읽어 주는 비상 의료 카드\n'
            '를 사용할 수 있어요.',
            style: TextStyle(fontSize: 16, height: 1.5),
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
        HealthProfileForm(profile: _profile),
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
