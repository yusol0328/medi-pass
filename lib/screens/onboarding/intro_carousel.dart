// [담당: 유유솔] 온보딩 - "앱 시작 전 정보 수집 단계"
//
// 1단계: 소개(로고 + 기능 3장 슬라이드) <<<여기의 "로고"
// 2단계: 건강 프로필 - 지금 작성하기 / 나중에 작성하기
// 3단계: 목적지·일정 - 지금 작성하기 / 나중에 작성하기

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../theme.dart';

class _IntroPage {
  final String lottie, title, desc;
  const _IntroPage(this.lottie, this.title, this.desc);
}

const _pages = [
  _IntroPage('assets/animations/road trip.json', '목적지 맞춤 안전·보건 경보',
      '가려는 나라의 안전·보건 소식을 미리 확인하세요.'),
  _IntroPage('assets/animations/WMD-01.json', 'D-Day 개인화 준비물 알림',
      '출국일에 맞춰 챙길 나만의 준비물을 알려 드려요.'),
  _IntroPage('assets/animations/Audio Translation.json',
      '오프라인 현지 언어 음성 비상 의료 카드', '인터넷이 없어도 현지 언어로 증상을 전달할 수 있어요.'),
];

class IntroCarousel extends StatefulWidget {
  final VoidCallback onDone;
  const IntroCarousel({super.key, required this.onDone});

  @override
  State<IntroCarousel> createState() => _IntroCarouselState();
}

class _IntroCarouselState extends State<IntroCarousel> {
  final _ctrl = PageController();
  int _page = 0; // ← 다시 추가
  int get _count => _pages.length + 1; // 로고 1장 + 기능 3장
  bool get _last => _page == _count - 1;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_last) {
      widget.onDone();
    } else {
      _ctrl.nextPage(
          duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child:
                TextButton(onPressed: widget.onDone, child: const Text('건너뛰기')),
          ),
          Expanded(
            child: PageView.builder(
              controller: _ctrl,
              itemCount: _count,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) =>
                  i == 0 ? _logoPage() : _featurePage(_pages[i - 1]),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _count,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: i == _page ? 22 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i == _page ? AppColors.primary : Colors.black12,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                  onPressed: _next, child: Text(_last ? '시작하기' : '다음')),
            ),
          ),
        ],
      ),
    );
  }

  // ↓ 두 메서드를 클래스 안으로 이동
  Widget _logoPage() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image(
            image: AssetImage('assets/images/medipass_logo.png'),
            width: 140,
            height: 140,
            fit: BoxFit.contain,
            semanticLabel: 'Medi-Pass 로고',
          ),
          SizedBox(height: 8),
          Text('안전한 여행, 당신의 도우미',
              style: TextStyle(fontSize: 18, color: Colors.black54)),
          Text('Medi-Pass',
              style: TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary)),
          SizedBox(height: 16),
          Text(
              '의료(Medical)와 건강을 책임지는 제3의 PASS.\n\n'
              '한번 등록한 정보로 다양한 기능들을 활용해 보세요!',
              style: TextStyle(fontSize: 16, height: 1.5)),
        ],
      ),
    );
  }

  Widget _featurePage(_IntroPage p) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            p.lottie,
            height: 260,
            errorBuilder: (_, __, ___) => const Icon(
                Icons.image_not_supported_outlined,
                size: 96,
                color: Colors.black26),
          ),
          const SizedBox(height: 32),
          Text(p.title,
              textAlign: TextAlign.center,
              style: tt.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(p.desc, textAlign: TextAlign.center, style: tt.bodyMedium),
        ],
      ),
    );
  }
}