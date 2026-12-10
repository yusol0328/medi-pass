// [담당: 유유솔] 메인 대시보드
//
// 온보딩에서 받은 정보(건강 프로필 + 목적지·일정)에 따라 내용이 구성된다.
//  - 여행 D-Day 와 준비 진행률
//  - 나에게 해당하는 맞춤 안전·보건 경보 (01 통합 + 02 확장)
//  - 내 건강 요약
//  - 응급 SOS 바로가기

import 'package:flutter/material.dart';

import '../../data/medical_phrases.dart';
import '../../services/alert_service.dart';
import '../../services/app_state.dart';
import '../../services/dday_service.dart';
import '../../theme.dart';
import '../medical_card_screen.dart';

class HomeTab extends StatelessWidget {
  final AppState state;
  final ValueChanged<int> onGoTab;
  const HomeTab({super.key, required this.state, required this.onGoTab});

  @override
  Widget build(BuildContext context) {
    final p = state.profile!;
    final trip = state.trip;
    final c = state.country;
    final alerts = c == null ? <PersonalAlert>[] : AlertService.build(p, c);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            const Text('MEDI-PASS',
                style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.primary, fontSize: 16)),
            const Spacer(),
            IconButton(onPressed: () => onGoTab(4), icon: const Icon(Icons.account_circle_outlined)),
          ],
        ),
        Text('${p.name.isEmpty ? '여행자' : p.name}님,\n안전한 여행 되세요!',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.3)),
        const SizedBox(height: 16),

        // ── 여행 카드 ──
        if (trip == null || c == null)
          SectionCard(
            color: AppColors.primaryLight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('등록된 여행이 없어요', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                FilledButton(onPressed: () => onGoTab(2), child: const Text('여행 일정 등록하기')),
              ],
            ),
          )
        else
          InkWell(
            onTap: () => onGoTab(2),
            child: SectionCard(
              color: AppColors.primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text('${c.flag}  ${c.nameKo}',
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Text(trip.dDayLabel,
                        style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
                  ]),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: DDayService.progress(trip, p, c),
                      minHeight: 8,
                      backgroundColor: const Color(0x55FFFFFF),
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('준비 ${(DDayService.progress(trip, p, c) * 100).round()}% 완료',
                      style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ),

        // ── 맞춤 경보 ──
        if (alerts.isNotEmpty) ...[
          SectionTitle('🔔 나를 위한 안전·보건 경보',
              trailing: TextButton(onPressed: () => onGoTab(1), child: const Text('전체 보기'))),
          ...alerts.take(3).map((a) => AlertTile(alert: a)),
        ],

        // ── 내 건강 요약 ──
        SectionTitle('🩺 내 건강 요약',
            trailing: TextButton(onPressed: () => onGoTab(4), child: const Text('수정'))),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _row('혈액형', p.bloodLabel),
              _row('기저질환', _ko(MedicalPhrases.conditions, p.conditions)),
              _row('알레르기', _ko(MedicalPhrases.allergies, p.allergies)),
              _row('복용 약물', _ko(MedicalPhrases.medications, p.medications)),
            ],
          ),
        ),

        // ── SOS 바로가기 ──
        const SizedBox(height: 4),
        SizedBox(
          height: 64,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.sos,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => MedicalCardScreen(state: state))),
            icon: const Icon(Icons.medical_information, size: 28),
            label: const Text('비상 의료 카드 열기',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => onGoTab(3),
          icon: const Icon(Icons.sos, color: AppColors.sos),
          label: const Text('응급 탭 (긴급 전화·증상 말하기)'),
        ),
      ],
    );
  }

  static String _ko(Map<String, Tr> table, List<String> ids) {
    final list = MedicalPhrases.translateAll(table, ids, 'ko');
    return list.isEmpty ? '없음' : list.join(', ');
  }

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 80, child: Text(k, style: const TextStyle(color: Colors.black54))),
            Expanded(child: Text(v, style: const TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
      );
}

/// 경보 한 줄 (대시보드·정보 탭 공용)
class AlertTile extends StatelessWidget {
  final PersonalAlert alert;
  const AlertTile({super.key, required this.alert});

  @override
  Widget build(BuildContext context) {
    final (bg, fg, label) = switch (alert.level) {
      AlertLevel.danger => (AppColors.sosLight, AppColors.sos, '위험'),
      AlertLevel.caution => (AppColors.cautionLight, AppColors.caution, '주의'),
      AlertLevel.info => (AppColors.infoLight, AppColors.info, '정보'),
    };
    return SectionCard(
      color: bg,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(alert.icon, style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: fg, borderRadius: BorderRadius.circular(6)),
                    child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 11)),
                  ),
                  const SizedBox(width: 6),
                  Text(alert.title, style: TextStyle(fontWeight: FontWeight.w700, color: fg)),
                ]),
                const SizedBox(height: 4),
                Text(alert.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
