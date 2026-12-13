// [담당: 김가현] 프로필 탭 - 본인 정보 확인·수정 (기능 ④)
//
// 메인 대시보드의 개인 내용과 비상 의료 카드는 여기서 수정한 정보로 바뀐다.

import 'package:flutter/material.dart';

import '../../data/medical_phrases.dart';
import '../../models/user_profile.dart';
import '../../services/app_state.dart';
import '../../theme.dart';
import '../../widgets/health_profile_form.dart';
import '../../services/auth_service.dart';
import '../../widgets/health_consent.dart';

class ProfileTab extends StatelessWidget {
  final AppState state;
  const ProfileTab({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final p = state.profile!;
    String ko(Map<String, Tr> t, List<String> ids, List<String> others) {
      final l = [...MedicalPhrases.translateAll(t, ids, 'ko'), ...others];
      return l.isEmpty ? '없음' : l.join(', ');
    }

    // 본인 정보 확인 체크리스트: 비어 있는 항목을 알려 준다
    final checks = <(String, bool)>[
      ('이름 입력', p.name.isNotEmpty),
      ('국적 입력', p.nationality.isNotEmpty), // 추가
      // 체크리스트의 혈액형 줄
      ('혈액형 입력', p.bloodType.isNotEmpty), // p.bloodType != '모름' 대신
      ('기저질환·알레르기·복용약 확인', true),
      ('비상 연락처 입력', p.emergencyPhone.isNotEmpty),
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(children: [
          const Text('내 프로필',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
          const Spacer(),
          FilledButton.tonalIcon(
            onPressed: () async {
              if (!await ensureHealthConsent(context, state)) return;
              if (!context.mounted) return;
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => _EditProfileScreen(state: state)));
            },
            icon: const Icon(Icons.edit, size: 18),
            label: const Text('수정'),
          ), // [개인정보동의 ] - 온보딩에서 "나중에 작성하기"를 고른 사용자가 처음 수정을 누를 때 동의 화면이 뜨고, 동의한 뒤에는 다시 묻지 않음.
        ]),
        const SizedBox(height: 12),
        SectionCard(
          child: Row(children: [
            const CircleAvatar(
              radius: 30,
              backgroundColor: AppColors.primaryLight,
              child: Icon(Icons.person, size: 34, color: AppColors.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name.isEmpty ? '이름 미입력' : p.name,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                    Text(
                        '${p.age == null ? '' : '${p.age}세 · '}혈액형 ${p.bloodLabel}'),
                  ]),
            ),
          ]),
        ),
        const SectionTitle('📋 본인 정보 확인 체크리스트'),
        SectionCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          // 체크리스트 줄(ListTile)이 카드 배경 위에 제대로 그려지도록 투명 Material 로 감싼다
          child: Material(
            type: MaterialType.transparency,
            child: Column(
            children: checks
                .map((c) => ListTile(
                      dense: true,
                      leading: Icon(
                          c.$2 ? Icons.check_circle : Icons.error_outline,
                          color: c.$2
                              ? const Color(0xFF2B8A3E)
                              : AppColors.caution),
                      title: Text(c.$1),
                      trailing: c.$2
                          ? null
                          : const Text('입력 필요',
                              style: TextStyle(color: AppColors.caution)),
                    ))
                .toList(),
            ),
          ),
        ),
        const SectionTitle('🩺 건강 정보'),
        SectionCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _kv('국적', p.nationality.isEmpty ? '미입력' : p.nationality),
            _kv('성별', p.gender.isEmpty ? '미입력' : p.gender),
            _kv('기저질환',
                ko(MedicalPhrases.conditions, p.conditions, p.conditionsOther)),
            _kv('알레르기',
                ko(MedicalPhrases.allergies, p.allergies, p.allergiesOther)),
            _kv(
                '복용 약물',
                ko(MedicalPhrases.medications, p.medications,
                    p.medicationsOther)),
// "🩺 건강 정보" 카드의 동반자 줄 전체를 교체
            _kv('동반자',
                ko(MedicalPhrases.companions, p.companions, p.companionsOther)),
            _kv(
                '비상 연락처',
                p.filledContacts.isEmpty
                    ? '없음'
                    : p.filledContacts
                        .map((c) => '${c.name} ${c.phone}'.trim())
                        .join('\n')),
          ]),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _confirmLogout(context, state),
          icon: const Icon(Icons.logout),
          label: const Text('로그아웃'),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('모든 정보 초기화'),
                content: const Text('건강 프로필과 여행 일정이 모두 삭제됩니다.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('취소')),
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('삭제')),
                ],
              ),
            );
            if (ok == true) await state.resetAll();
          },
          child:
              const Text('모든 정보 초기화', style: TextStyle(color: Colors.black45)),
        ),
      ],
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 90,
              child: Text(k, style: const TextStyle(color: Colors.black54))),
          Expanded(
              child:
                  Text(v, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      );
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}

class _EditProfileScreen extends StatefulWidget {
  final AppState state;
  const _EditProfileScreen({required this.state});

  @override
  State<_EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<_EditProfileScreen> {
  late final UserProfile _draft = widget.state.profile!.copy();
  bool _showErrors = false; // 추가

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('건강 프로필 수정'),
        actions: [
          TextButton(
            // 저장 버튼 onPressed
            onPressed: () async {
              if (!_draft.hasRequired) {
                setState(() => _showErrors = true);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(
                        '필수 항목을 입력해 주세요: ${_draft.missingRequired.join(', ')}')));
                return;
              }
              await widget.state.saveProfile(_draft);
              if (context.mounted) Navigator.pop(context);
            },
            child:
                const Text('저장', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          HealthProfileForm(profile: _draft, showRequiredErrors: _showErrors)
        ],
      ),
    );
  }
}

Future<void> _confirmLogout(BuildContext context, AppState state) async {
  // 0: 취소, 1: 그냥 로그아웃, 2: 기기 데이터 삭제 후 로그아웃
  // 정보를 "로컬"에 저장하므로 사용자의 희망에 따라 2번의 경우도 추가해 놓은 것.
  final choice = await showDialog<int>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('로그아웃'),
      content: const Text('로그아웃합니다.\n이 기기에 저장된 건강 정보와 여행 일정은 어떻게 할까요?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, 0),
          child: const Text('취소'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, 1),
          child: const Text('그냥 로그아웃'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, 2),
          child: const Text('데이터 삭제 후 로그아웃'),
        ),
      ],
    ),
  );
  if (choice == null || choice == 0) return;

  // 삭제를 먼저 해서, 중간에 문제가 생겨도 민감 정보는 지워지게 함
  if (choice == 2) await state.resetAll();
  await AuthService().signOut();
}
