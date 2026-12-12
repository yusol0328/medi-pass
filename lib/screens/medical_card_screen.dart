// [담당: 김가현] 기능 ① 오프라인 비상 의료 카드 화면
//
// 혈액형·기저질환·알레르기·복용약·비상 연락처를 현지 언어 "큰 글씨"로 보여 주고,
// 버튼 한 번으로 현지 언어 음성(TTS)으로 읽어 준다.
// 모든 문장은 기기에 미리 저장돼 있어 인터넷이 없어도 동작한다. (비행기 모드 테스트 대상)
//
// [피드백 반영 - 김가현] 2-2 "보여줄 수 있고, 말하게 할 수 있고" 강조
//  - 아래 버튼을 [크게 보여 주기] + [읽어 주기] 두 개로 나란히 배치
//  - [크게 보여 주기]: 검은 배경·흰 큰 글씨 전체 화면 (상대에게 휴대폰을 건네는 용도)
//  - 언어 선택: 여행 국가 언어를 맨 앞에 "📍 현지어"로 표시 + 주요 언어 기본 제공

import 'package:flutter/material.dart';

import '../data/medical_phrases.dart';
import '../services/app_state.dart';
import '../services/tts_service.dart';
import '../theme.dart';

class MedicalCardScreen extends StatefulWidget {
  final AppState state;
  const MedicalCardScreen({super.key, required this.state});

  @override
  State<MedicalCardScreen> createState() => _MedicalCardScreenState();
}

class _MedicalCardScreenState extends State<MedicalCardScreen> {
  late String _lang;
  String? _localLang; // 여행 국가 언어 (없으면 null)
  bool _speaking = false;

  @override
  void initState() {
    super.initState();
    final countryLang = widget.state.country?.langCode;
    _localLang = MedicalPhrases.languages.contains(countryLang) ? countryLang : null;
    _lang = _localLang ?? 'en';
  }

  /// 현지어를 맨 앞으로, 나머지 주요 언어는 원래 순서대로
  List<String> get _orderedLanguages => [
        if (_localLang != null) _localLang!,
        ...MedicalPhrases.languages.where((l) => l != _localLang),
      ];

  /// 크게 보여 주기 (전체 화면)
  void _showFullScreen() {
    TtsService.instance.stop();
    setState(() => _speaking = false);
    final p = widget.state.profile!;
    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _ShowModeScreen(
          name: p.name,
          lines: _sentences(),
          locale: MedicalPhrases.ttsLocale[_lang]!,
        ),
      ),
    );
  }

  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  String _t(Tr tr) => tr[_lang] ?? tr['en']!;

  String get _blood {
    final p = widget.state.profile!;
    if (p.bloodType == '모름') return _t(MedicalPhrases.unknown);
    return '${p.bloodType} Rh${p.rhNegative ? '-' : '+'}';
  }

  List<String> _items(Map<String, Tr> table, List<String> ids) =>
      MedicalPhrases.translateAll(table, ids, _lang);

  /// 카드 내용을 읽을 문장 목록으로 변환
  List<String> _sentences() {
    final p = widget.state.profile!;
    String joinOrNone(List<String> l) =>
        l.isEmpty ? _t(MedicalPhrases.none) : l.join(', ');
    return [
      _t(MedicalPhrases.intro),
      '${_t(MedicalPhrases.bloodType)}: $_blood',
      '${_t(MedicalPhrases.conditionsTitle)}: ${joinOrNone(_items(MedicalPhrases.conditions, p.conditions))}',
      '${_t(MedicalPhrases.allergiesTitle)}: ${joinOrNone(_items(MedicalPhrases.allergies, p.allergies))}',
      '${_t(MedicalPhrases.medicationsTitle)}: ${joinOrNone(_items(MedicalPhrases.medications, p.medications))}',
    ];
  }

  Future<void> _speak() async {
    if (_speaking) {
      await TtsService.instance.stop();
      setState(() => _speaking = false);
      return;
    }
    setState(() => _speaking = true);
    final ok = await TtsService.instance
        .speakAll(_sentences(), MedicalPhrases.ttsLocale[_lang]!);
    if (!mounted) return;
    setState(() => _speaking = false);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        duration: const Duration(seconds: 5),
        content: Text('이 기기에 ${MedicalPhrases.langNameKo[_lang]} 음성 데이터가 없어요. '
            '화면을 보여 주세요.\n(설정 > 텍스트 음성 변환에서 미리 다운로드하면 오프라인 음성이 가능해요)'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.state.profile!;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.sos,
        foregroundColor: Colors.white,
        title: const Text('비상 의료 카드',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
      ),
      body: Column(
        children: [
          // 언어 선택
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: _orderedLanguages.map((l) {
                final isLocal = l == _localLang;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(isLocal
                        ? '📍 ${MedicalPhrases.langNameKo[l]!} (현지어)'
                        : MedicalPhrases.langNameKo[l]!),
                    selected: _lang == l,
                    onSelected: (_) {
                      TtsService.instance.stop();
                      setState(() {
                        _lang = l;
                        _speaking = false;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.sosLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(_t(MedicalPhrases.intro),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, height: 1.4)),
                ),
                const SizedBox(height: 8),
                if (p.name.isNotEmpty)
                  Text(p.name,
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
                _field(MedicalPhrases.bloodType, [_blood], big: true),
                _field(MedicalPhrases.conditionsTitle, _items(MedicalPhrases.conditions, p.conditions)),
                _field(MedicalPhrases.allergiesTitle, _items(MedicalPhrases.allergies, p.allergies)),
                _field(MedicalPhrases.medicationsTitle, _items(MedicalPhrases.medications, p.medications)),
                if (p.emergencyPhone.isNotEmpty)
                  _field(MedicalPhrases.emergencyContact,
                      ['${p.emergencyName}  ${p.emergencyPhone}'.trim()]),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: SizedBox(
                height: 64,
                child: Row(children: [
                  // 보여 주기
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.sos,
                        side: const BorderSide(color: AppColors.sos, width: 2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: _showFullScreen,
                      icon: const Icon(Icons.fullscreen, size: 28),
                      label: const Text('크게 보여 주기',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // 말하게 하기
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: _speaking ? Colors.black87 : AppColors.sos,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: _speak,
                      icon: Icon(_speaking ? Icons.stop : Icons.volume_up, size: 28),
                      label: Text(
                        _speaking ? '정지' : '읽어 주기',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 현지어 제목(작은 한국어 제목 병기) + 큰 글씨 값
  Widget _field(Tr title, List<String> values, {bool big = false}) {
    final shown = values.isEmpty ? [_t(MedicalPhrases.none)] : values;
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.only(bottom: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.black12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${_t(title)}  ·  ${title['ko']}',
              style: const TextStyle(fontSize: 15, color: Colors.black54, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          ...shown.map((v) => Text(v,
              style: TextStyle(
                  fontSize: big ? 40 : 28,
                  fontWeight: FontWeight.w900,
                  color: big ? AppColors.sos : Colors.black87,
                  height: 1.25))),
        ],
      ),
    );
  }
}

/// [피드백 반영 - 김가현] 크게 보여 주기 - 상대에게 휴대폰 화면을 그대로 보여 주는 용도
/// 검은 배경 + 흰 큰 글씨 (밝은 곳·어두운 곳 모두 잘 보이게)
class _ShowModeScreen extends StatelessWidget {
  final String name;
  final List<String> lines;
  final String locale;
  const _ShowModeScreen({required this.name, required this.lines, required this.locale});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(24, 64, 24, 100),
            children: [
              if (name.isNotEmpty)
                Text(name,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900)),
              ...lines.map((l) => Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Text(l,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            height: 1.35)),
                  )),
            ],
          ),
          Positioned(
            top: 8,
            right: 8,
            child: IconButton(
              onPressed: () {
                TtsService.instance.stop();
                Navigator.pop(context);
              },
              icon: const Icon(Icons.close, color: Colors.white, size: 32),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 16,
            child: SizedBox(
              height: 60,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.sos,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () async {
                  final ok = await TtsService.instance.speakAll(lines, locale);
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('이 기기에 이 언어 음성 데이터가 없어요. 화면을 보여 주세요.')));
                  }
                },
                icon: const Icon(Icons.volume_up, size: 28),
                label: const Text('읽어 주기',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
