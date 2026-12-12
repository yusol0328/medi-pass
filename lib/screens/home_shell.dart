// [담당: 유유솔] 앱 전체 틀 - 하단 아이콘 묶음으로 탭 전환 + D-Day 확인 팝업
//
// 화면 전환 구조:  메인 대시보드 ─┬─ 정보 탭
//                                ├─ 일정 탭
//                                ├─ 응급 탭 ── 비상 의료 카드(전체 화면)
//                                └─ 프로필 탭

import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../services/dday_service.dart';
import '../theme.dart';
import 'tabs/home_tab.dart';
import 'tabs/emergency_tab.dart';
import 'tabs/info_tab.dart';
import 'tabs/profile_tab.dart';
import 'tabs/schedule_tab.dart';

class HomeShell extends StatefulWidget {
  final AppState state;
  const HomeShell({super.key, required this.state});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // 앱을 열면 기한이 된 준비물을 팝업으로 알려 준다 (기능 ③)
    WidgetsBinding.instance.addPostFrameCallback((_) => _showDDayPopup());
 
  }

  void _goTab(int i) => setState(() => _index = i);

  Future<void> _showDDayPopup() async {
    final s = widget.state;
    final trip = s.trip, profile = s.profile, country = s.country;
    if (trip == null || profile == null || country == null) return;
    final due = DDayService.dueItems(trip, profile, country);
    if (due.isEmpty || !mounted) return;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${country.flag} 출국 ${trip.dDayLabel} · 챙겼나요?'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: due
                .map((i) => ListTile(
                      dense: true,
                      leading: const Icon(Icons.radio_button_unchecked, color: AppColors.caution),
                      title: Text(i.title),
                      subtitle: Text('D-${i.dueDay}까지 · ${i.category}'),
                    ))
                .toList(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('나중에')),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              _goTab(2); // 일정 탭으로 이동
            },
            child: const Text('체크리스트 열기'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final tabs = [
          HomeTab(state: widget.state, onGoTab: _goTab),
          InfoTab(state: widget.state),
          ScheduleTab(state: widget.state),
          EmergencyTab(state: widget.state),
          ProfileTab(state: widget.state),
        ];
        return Scaffold(
          body: SafeArea(child: IndexedStack(index: _index, children: tabs)),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _goTab,
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: '홈'),
              NavigationDestination(icon: Icon(Icons.public_outlined), selectedIcon: Icon(Icons.public), label: '정보'),
              NavigationDestination(icon: Icon(Icons.event_note_outlined), selectedIcon: Icon(Icons.event_note), label: '일정'),
              NavigationDestination(
                  icon: Icon(Icons.sos_outlined, color: AppColors.sos),
                  selectedIcon: Icon(Icons.sos, color: AppColors.sos),
                  label: '응급'),
              NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: '프로필'),
            ],
          ),
        );
      },
    );
  }
}
