// [화면 담당: 김가현 / 전화 연결 기능 ②: 유유솔] 응급 탭 (응급 상황 도움말)
//
//  - 원터치 현지 긴급 전화 (구급차·경찰·영사콜센터·비상 연락처)
//  - 비상 의료 카드 열기
//  - 증상 버튼 → 현지 언어로 크게 보여 주고 음성으로 말해 주기
//
// [피드백 반영 - 김가현]
//  - 2-3 증상 8개 → 16개 (신체 부위·증상 추가)
//  - 위험 증상(가슴 통증·호흡곤란·심한 출혈·쓰러짐)은 따로 묶어 빨갛게 표시하고,
//    누르면 문장과 함께 "구급차 바로 부르기" 버튼을 크게 보여 준다.
//    → 앱이 진단하는 것이 아니라, 정해진 목록대로 똑같이 안내만 한다.
//  - 전화 버튼은 전화 앱(다이얼러)에 번호를 띄우기만 하고 자동으로 걸지 않는다 (기능 ②, 유유솔)

import 'package:flutter/material.dart';

import '../../data/countries.dart';
import '../../data/medical_phrases.dart';
import '../../services/app_state.dart';
import '../../services/call_service.dart';
import '../../services/tts_service.dart';
import '../../theme.dart';
import '../medical_card_screen.dart';

class EmergencyTab extends StatelessWidget {
  final AppState state;
  const EmergencyTab({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final c = state.country;
    final p = state.profile!;
    final lang = (c != null && MedicalPhrases.languages.contains(c.langCode)) ? c.langCode : 'en';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('응급 SOS', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
        Text(
          c == null
              ? '여행 국가를 등록하면 현지 긴급번호가 자동 설정돼요.'
              : '${c.flag} ${c.nameKo} 기준 · 인터넷 없이 사용 가능',
          style: const TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 16),

        // ── 원터치 긴급 전화 (기능 ②) ──
        const SectionTitle('📞 원터치 긴급 전화'),
        if (c != null)
          Row(children: [
            Expanded(
                child: _CallButton(
                    icon: Icons.local_hospital,
                    label: '구급차',
                    number: c.ambulance,
                    color: AppColors.sos)),
            const SizedBox(width: 10),
            Expanded(
                child: _CallButton(
                    icon: Icons.local_police,
                    label: '경찰',
                    number: c.police,
                    color: AppColors.primary)),
          ]),
        if (c != null) const SizedBox(height: 10),
        Row(children: [
          const Expanded(
              child: _CallButton(
                  icon: Icons.support_agent,
                  label: '영사콜센터',
                  number: kConsularCallCenter,
                  color: Color(0xFF495057))),
          if (p.emergencyPhone.isNotEmpty) ...[
            const SizedBox(width: 10),
            Expanded(
                child: _CallButton(
                    icon: Icons.family_restroom,
                    label: p.emergencyName.isEmpty ? '비상 연락처' : p.emergencyName,
                    number: p.emergencyPhone,
                    color: const Color(0xFF2B8A3E))),
          ],
        ]),
        const SizedBox(height: 20),

        // ── 비상 의료 카드 (기능 ①) ──
        SizedBox(
          height: 72,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.sos,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => MedicalCardScreen(state: state))),
            icon: const Icon(Icons.medical_information, size: 30),
            label: const Text('비상 의료 카드 · 음성 출력',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ),
        ),
        const SizedBox(height: 20),

        // ── 증상 말하기 ──
        SectionTitle('🗣️ 증상 말하기 (${MedicalPhrases.langNameKo[lang]})'),
        const Text('🚨 위험 증상 · 누르면 구급차 연결 버튼이 함께 나와요',
            style: TextStyle(fontSize: 13, color: AppColors.sos, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        _symptomGrid(context, lang, redFlag: true),
        const SizedBox(height: 14),
        const Text('그 밖의 증상', style: TextStyle(fontSize: 13, color: Colors.black54, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        _symptomGrid(context, lang, redFlag: false),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => _showPhrase(context, MedicalPhrases.callAmbulance, lang),
          icon: const Icon(Icons.campaign),
          label: const Text('"구급차를 불러 주세요" 보여 주기'),
        ),
      ],
    );
  }

  /// 증상 버튼 묶음 (redFlag: 위험 증상만 / 나머지만)
  Widget _symptomGrid(BuildContext context, String lang, {required bool redFlag}) {
    final entries = MedicalPhrases.symptoms.entries
        .where((e) => MedicalPhrases.redFlagSymptoms.contains(e.key) == redFlag)
        .toList();
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 0.85,
      children: entries.map((e) {
        return InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _showPhrase(context, e.value, lang, redFlag: redFlag),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: redFlag ? AppColors.sosLight : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: redFlag ? Border.all(color: AppColors.sos, width: 1.5) : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(MedicalPhrases.symptomIcons[e.key] ?? '❗',
                    style: const TextStyle(fontSize: 26)),
                const SizedBox(height: 4),
                Text(e.value['ko']!,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 11.5,
                        height: 1.2,
                        fontWeight: redFlag ? FontWeight.w700 : null,
                        color: redFlag ? AppColors.sos : null)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  /// 증상 문장을 현지어 큰 글씨 + 음성으로
  /// redFlag 이면 위쪽에 "구급차 바로 부르기" 버튼을 함께 보여 준다.
  void _showPhrase(BuildContext context, Tr phrase, String lang, {bool redFlag = false}) {
    final c = state.country;
    final text = phrase[lang] ?? phrase['en']!;
    final locale = MedicalPhrases.ttsLocale[lang]!;
    TtsService.instance.speak(text, locale);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (redFlag && c != null) ...[
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.sos,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () {
                      TtsService.instance.stop();
                      CallService.confirmAndCall(ctx, '구급차', c.ambulance);
                    },
                    icon: const Icon(Icons.local_hospital, size: 28),
                    label: Text('구급차 바로 부르기 (${c.ambulance})',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(height: 6),
                const Text('위험할 수 있는 증상이에요. 망설이지 말고 도움을 요청하세요.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.sos)),
                const SizedBox(height: 16),
              ],
              Text(text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, height: 1.3)),
              const SizedBox(height: 8),
              Text(phrase['ko']!, style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => TtsService.instance.speak(text, locale),
                    icon: const Icon(Icons.replay),
                    label: const Text('다시 듣기'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      TtsService.instance.stop();
                      Navigator.pop(ctx);
                    },
                    child: const Text('닫기'),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    ).whenComplete(() => TtsService.instance.stop());
  }
}

class _CallButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String number;
  final Color color;
  const _CallButton(
      {required this.icon, required this.label, required this.number, required this.color});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => CallService.confirmAndCall(context, label, number),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 30),
              const SizedBox(height: 6),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
              Text(number, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
