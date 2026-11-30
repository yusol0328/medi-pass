// [담당: 김가현] 기능 ④ 본인정보 확인 체크리스트 (건강 프로필 입력 폼)

import 'package:flutter/material.dart';

import '../data/medical_phrases.dart';
import '../models/user_profile.dart';
import '../theme.dart';

class HealthProfileForm extends StatefulWidget {
  final UserProfile profile; // 이 객체를 직접 수정한다 (copy 를 넘겨 줄 것)
  final VoidCallback? onChanged;
  const HealthProfileForm({super.key, required this.profile, this.onChanged});

  @override
  State<HealthProfileForm> createState() => _HealthProfileFormState();
}

class _HealthProfileFormState extends State<HealthProfileForm> {
  late final TextEditingController _name;
  late final TextEditingController _birth;
  late final TextEditingController _eName;
  late final TextEditingController _ePhone;

  UserProfile get p => widget.profile;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: p.name);
    _birth = TextEditingController(text: p.birthYear?.toString() ?? '');
    _eName = TextEditingController(text: p.emergencyName);
    _ePhone = TextEditingController(text: p.emergencyPhone);
  }

  @override
  void dispose() {
    _name.dispose();
    _birth.dispose();
    _eName.dispose();
    _ePhone.dispose();
    super.dispose();
  }

  void _changed() {
    setState(() {});
    widget.onChanged?.call();
  }

  Widget _chips(Map<String, Tr> table, List<String> selected) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: table.entries.map((e) {
        final on = selected.contains(e.key);
        return FilterChip(
          label: Text(e.value['ko']!),
          selected: on,
          onSelected: (v) {
            v ? selected.add(e.key) : selected.remove(e.key);
            _changed();
          },
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionCard(
          child: Column(children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: '이름 (영문 권장, 예: Kim Gahyun)'),
              onChanged: (v) {
                p.name = v.trim();
                widget.onChanged?.call();
              },
            ),
            TextField(
              controller: _birth,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: '출생연도 (예: 1960)'),
              onChanged: (v) {
                p.birthYear = int.tryParse(v);
                widget.onChanged?.call();
              },
            ),
          ]),
        ),
        const SectionTitle('🩸 혈액형'),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                children: ['A', 'B', 'O', 'AB', '모름'].map((b) {
                  return ChoiceChip(
                    label: Text(b),
                    selected: p.bloodType == b,
                    onSelected: (_) {
                      p.bloodType = b;
                      _changed();
                    },
                  );
                }).toList(),
              ),
              if (p.bloodType != '모름')
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Rh- (음성)'),
                  value: p.rhNegative,
                  onChanged: (v) {
                    p.rhNegative = v;
                    _changed();
                  },
                ),
            ],
          ),
        ),
        const SectionTitle('🏥 기저질환'),
        SectionCard(child: _chips(MedicalPhrases.conditions, p.conditions)),
        const SectionTitle('⚠️ 알레르기'),
        SectionCard(child: _chips(MedicalPhrases.allergies, p.allergies)),
        const SectionTitle('💊 복용 중인 약'),
        SectionCard(child: _chips(MedicalPhrases.medications, p.medications)),
        const SectionTitle('👨‍👩‍👧 동반자'),
        SectionCard(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(children: [
            CheckboxListTile(
              title: const Text('노약자(65세 이상) 동반'),
              value: p.withElderly,
              onChanged: (v) {
                p.withElderly = v ?? false;
                _changed();
              },
            ),
            CheckboxListTile(
              title: const Text('영유아 동반'),
              value: p.withInfant,
              onChanged: (v) {
                p.withInfant = v ?? false;
                _changed();
              },
            ),
          ]),
        ),
        const SectionTitle('📞 비상 연락처'),
        SectionCard(
          child: Column(children: [
            TextField(
              controller: _eName,
              decoration: const InputDecoration(labelText: '이름·관계 (예: 엄마)'),
              onChanged: (v) {
                p.emergencyName = v.trim();
                widget.onChanged?.call();
              },
            ),
            TextField(
              controller: _ePhone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: '전화번호 (국가번호 포함, 예: +82-10-1234-5678)'),
              onChanged: (v) {
                p.emergencyPhone = v.trim();
                widget.onChanged?.call();
              },
            ),
          ]),
        ),
      ],
    );
  }
}