// [담당: 김가현] 기능 ① 오프라인 비상 의료 카드 화면
//
// 혈액형·기저질환·알레르기·복용약·비상 연락처를 현지 언어 "큰 글씨"로 보여 주고,
// 버튼 한 번으로 현지 언어 음성(TTS)으로 읽어 준다.
// 모든 문장은 기기에 미리 저장돼 있어 인터넷이 없어도 동작한다. (비행기 모드 테스트 대상)
//
// 사용자가 "기타"로 직접 입력한 항목은 번역할 수 없으므로
//  - 화면: 입력한 원문 그대로 표시하고 * 표시 + 안내 문구
//  - 음성: 읽지 않고, 대신 "추가 정보는 화면을 봐 주세요"를 읽는다.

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
  bool _speaking = false;

  @override
  void initState() {
    super.initState();
    final countryLang = widget.state.country?.langCode;
    _lang = MedicalPhrases.languages.contains(countryLang) ? countryLang! : 'en';
  }

  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  String _t(Tr tr) => tr[_lang] ?? tr['en']!;

  /// 혈액형을 직접 입력("기타")했는지
  bool get _bloodCustom {
    final p = widget.state.profile!;
    return p.bloodType == '기타' && p.bloodTypeOther.isNotEmpty;
  }

  /// 직접 입력한 항목이 하나라도 있는지
  bool get _hasCustom {
    final p = widget.state.profile!;
    return _bloodCustom ||
        p.conditionsOther.isNotEmpty ||
        p.allergiesOther.isNotEmpty ||
        p.medicationsOther.isNotEmpty;
  }

  String get _blood {
    final p = widget.state.profile!;
    if (p.bloodType.isEmpty || p.bloodType == '모름') return _t(MedicalPhrases.unknown);
    if (p.bloodType == '기타') {
      return p.bloodTypeOther.isEmpty
          ? _t(MedicalPhrases.unknown)
          : p.bloodTypeOther;
    }
    return '${p.bloodType} Rh${p.rhNegative ? '-' : '+'}';
  }

  List<String> _items(Map<String, Tr> table, List<String> ids) =>
      MedicalPhrases.translateAll(table, ids, _lang);

  /// 전화번호가 있는 비상 연락처 (최대 3명)
  List<String> get _contacts => widget.state.profile!.emergencyContacts
      .where((c) => c.phone.trim().isNotEmpty)
      .map((c) => '${c.name}  ${c.phone}'.trim())
      .toList();

  /// 카드 내용을 읽을 문장 목록으로 변환 (직접 입력 항목은 제외)
  List<String> _sentences() {
    final p = widget.state.profile!;
    String joinOrNone(List<String> l) =>
        l.isEmpty ? _t(MedicalPhrases.none) : l.join(', ');
    return [
      _t(MedicalPhrases.intro),
      if (!_bloodCustom) '${_t(MedicalPhrases.bloodType)}: $_blood',
      '${_t(MedicalPhrases.conditionsTitle)}: ${joinOrNone(_items(MedicalPhrases.conditions, p.conditions))}',
      '${_t(MedicalPhrases.allergiesTitle)}: ${joinOrNone(_items(MedicalPhrases.allergies, p.allergies))}',
      '${_t(MedicalPhrases.medicationsTitle)}: ${joinOrNone(_items(MedicalPhrases.medications, p.medications))}',
      if (_hasCustom) _t(MedicalPhrases.moreOnScreen),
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
              children: MedicalPhrases.languages.map((l) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(MedicalPhrases.langNameKo[l]!),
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
                _field(MedicalPhrases.bloodType,
                    _bloodCustom ? [] : [_blood],
                    big: true,
                    custom: _bloodCustom ? [_blood] : []),
                _field(MedicalPhrases.conditionsTitle,
                    _items(MedicalPhrases.conditions, p.conditions),
                    custom: p.conditionsOther),
                _field(MedicalPhrases.allergiesTitle,
                    _items(MedicalPhrases.allergies, p.allergies),
                    custom: p.allergiesOther),
                _field(MedicalPhrases.medicationsTitle,
                    _items(MedicalPhrases.medications, p.medications),
                    custom: p.medicationsOther),
                if (_contacts.isNotEmpty)
                  _field(MedicalPhrases.emergencyContact, _contacts),
                if (_hasCustom)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(_t(MedicalPhrases.enteredByTraveler),
                        style: const TextStyle(fontSize: 15, color: Colors.black54)),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: SizedBox(
                width: double.infinity,
                height: 64,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _speaking ? Colors.black87 : AppColors.sos,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _speak,
                  icon: Icon(_speaking ? Icons.stop : Icons.volume_up, size: 30),
                  label: Text(
                    _speaking ? '정지' : '${MedicalPhrases.langNameKo[_lang]}로 읽어 주기',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 현지어 제목(작은 한국어 제목 병기) + 큰 글씨 값
  /// [custom]: 사용자가 직접 입력한 원문 항목 (번역 안 됨, * 표시)
  Widget _field(Tr title, List<String> values,
      {bool big = false, List<String> custom = const []}) {
    final style = TextStyle(
        fontSize: big ? 40 : 28,
        fontWeight: FontWeight.w900,
        color: big ? AppColors.sos : Colors.black87,
        height: 1.25);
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
          if (values.isEmpty && custom.isEmpty)
            Text(_t(MedicalPhrases.none), style: style),
          ...values.map((v) => Text(v, style: style)),
          ...custom.map((v) => Text.rich(TextSpan(children: [
                TextSpan(text: v, style: style),
                const TextSpan(
                    text: ' *',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: AppColors.caution)),
              ]))),
        ],
      ),
    );
  }
}