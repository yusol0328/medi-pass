// [담당: 유유솔] [개인정보 동의] - 안내사항 정보 탭

import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../theme.dart';

const _consentItems = <(String, String)>[
  ('처리 목적', '비상 의료 카드 제공, 건강 상태에 맞춘 준비물 및 안전 안내'),
  (
    '처리 항목',
    '이름, 나이, 혈액형, 기저질환(선택 항목 및 직접 입력), 알레르기, 복용 약물, 영유아·노약자 동반 여부, 비상 연락처(이름·전화번호)'
  ),
  ('저장 위치와 기간', '이 기기에만 저장하며 서버로 전송하지 않습니다. 직접 삭제·초기화하기 전까지 기기 내에서 보관합니다.'),
  (
    '안내 방식과 한계',
    '선택하신 질환·약물에 따라 미리 정해진 안내를 제공합니다. 앱은 진단·처방 등 의학적 판단을 하지 않으며, 응급 상황에서는 현지 응급번호와 의료진의 판단을 따라 주십시오.'
  ),
  (
    '동의 거부 권리',
    "동의하지 않아도 앱을 사용할 수 있으나, '비상 의료 카드'와 '건강 맞춤 안내' 등의 핵심 기능을 이용할 수 없습니다."
  ),
  ('철회·삭제 방법', '프로필 탭 → 수정, 또는 "모든 정보 초기화" 의 과정을 이용해 주십시오.'),
];

/// 동의문 + 체크박스 + 버튼 (온보딩 안에서도, 단독 화면에서도 사용)
class HealthConsentView extends StatefulWidget {
  final VoidCallback onAgree;
  final VoidCallback onDecline;
  const HealthConsentView(
      {super.key, required this.onAgree, required this.onDecline});

  @override
  State<HealthConsentView> createState() => _HealthConsentViewState();
}

class _HealthConsentViewState extends State<HealthConsentView> {
  bool _checked = false; // 기본값은 체크 해제

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('[필수] 건강정보 처리 동의',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('건강 프로필을 등록하기 전에 아래 내용을 확인해 주세요.',
                  style: TextStyle(color: Colors.black54)),
              const SizedBox(height: 16),
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < _consentItems.length; i++)
                      Padding(
                        padding: EdgeInsets.only(
                            bottom: i == _consentItems.length - 1 ? 0 : 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${i + 1}. ${_consentItems[i].$1}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text(_consentItems[i].$2,
                                style: const TextStyle(height: 1.5)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            children: [
              CheckboxListTile(
                value: _checked,
                onChanged: (v) => setState(() => _checked = v ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: const Text('위 내용을 확인했으며 건강정보 처리에 동의합니다.'),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _checked ? widget.onAgree : null,
                  child: const Text('동의하고 계속'),
                ),
              ),
              TextButton(
                  onPressed: widget.onDecline, child: const Text('동의하지 않음')),
            ],
          ),
        ),
      ],
    );
  }
}

/// 프로필 탭 등에서 단독 화면으로 띄울 때 사용
class HealthConsentScreen extends StatelessWidget {
  const HealthConsentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(), // 뒤로가기 화살표만 표시
      body: SafeArea(
        child: HealthConsentView(
          onAgree: () => Navigator.pop(context, true),
          onDecline: () => Navigator.pop(context, false),
        ),
      ),
    );
  }
}

/// 동의문을 팝업(다이얼로그)으로 띄운다. 동의하면 true, 거부/바깥 터치면 false.
Future<bool> showHealthConsentDialog(BuildContext context) async {
  final agreed = await showDialog<bool>(
    context: context,
    barrierDismissible: false, // 바깥 터치로 닫히지 않게 (동의/거부를 명확히 선택)
    barrierColor: Colors.black.withOpacity(0.5), // 배경 어두운 정도 (0.4~0.5 추천)
    builder: (ctx) => Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.8,
          maxWidth: 480,
        ),
        child: HealthConsentView(
          onAgree: () => Navigator.pop(ctx, true),
          onDecline: () => Navigator.pop(ctx, false),
        ),
      ),
    ),
  );
  return agreed == true;
}

/// 건강 정보를 입력하기 전에 호출. 이미 동의했으면 바로 true,
/// 아니면 동의 팝업을 띄우고 동의하면 기록을 저장한 뒤 true를 돌려준다.
Future<bool> ensureHealthConsent(BuildContext context, AppState state) async {
  if (state.hasHealthConsent) return true;
  final agreed = await showHealthConsentDialog(context);
  if (!agreed) return false;
  await state.saveHealthConsent();
  return true;
}
