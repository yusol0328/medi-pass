// [담당: 김가현] 기능 ④ 본인정보 확인 체크리스트 (건강 프로필 입력 폼)
//
// [피드백 반영 - 김가현] 1-2
//  - 이름은 필수: 라벨에 "(필수)" 표시, 비어 있으면 빨간 안내 문구
//    (온보딩의 "다음" 버튼 막기는 온보딩 화면 담당 쪽에서 profile.hasName 으로 확인)
//  - 기저질환·알레르기·복용약 모두 "기타 (직접 입력)" 추가
//  - 복용약: 버튼을 누르면 목록(바텀시트)이 열려 고르는 방식, 고른 약은 칩으로 표시
//  - 비상 연락처: 여러 개 추가·삭제 (최대 3개)

import 'package:flutter/material.dart';

import '../data/medical_phrases.dart';
import '../models/user_profile.dart';
import '../theme.dart';

class HealthProfileForm extends StatefulWidget {
  final UserProfile profile; // 이 객체를 직접 수정한다 (copy 를 넘겨 줄 것)
  final VoidCallback? onChanged;

  /// true 면 처음부터 필수 항목 안내를 보여 준다 (저장 버튼을 눌렀는데 비어 있을 때 등)
  final bool showRequiredErrors;

  const HealthProfileForm({
    super.key,
    required this.profile,
    this.onChanged,
    this.showRequiredErrors = false,
  });

  @override
  State<HealthProfileForm> createState() => _HealthProfileFormState();
}

class _HealthProfileFormState extends State<HealthProfileForm> {
  late final TextEditingController _name;
  late final TextEditingController _birth;
  late final TextEditingController _otherCond;
  late final TextEditingController _otherAllergy;
  late final TextEditingController _otherMed;

  /// 비상 연락처 줄마다 (이름, 전화번호) 입력칸
  final List<(TextEditingController, TextEditingController)> _contactCtrls = [];

  bool _nameTouched = false;

  // "기타" 칩을 눌러 입력칸을 펼쳤는지 (이미 적어 둔 내용이 있으면 펼친 상태로 시작)
  late bool _otherCondOpen;
  late bool _otherAllergyOpen;
  late bool _otherMedOpen;

  UserProfile get p => widget.profile;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: p.name);
    _birth = TextEditingController(text: p.birthYear?.toString() ?? '');
    _otherCond = TextEditingController(text: p.otherConditions);
    _otherAllergy = TextEditingController(text: p.otherAllergies);
    _otherMed = TextEditingController(text: p.otherMedications);
    _otherCondOpen = p.otherConditions.isNotEmpty;
    _otherAllergyOpen = p.otherAllergies.isNotEmpty;
    _otherMedOpen = p.otherMedications.isNotEmpty;

    if (p.emergencyContacts.isEmpty) p.emergencyContacts.add(EmergencyContact());
    for (final c in p.emergencyContacts) {
      _contactCtrls.add((
        TextEditingController(text: c.name),
        TextEditingController(text: c.phone),
      ));
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _birth, _otherCond, _otherAllergy, _otherMed]) {
      c.dispose();
    }
    for (final (n, ph) in _contactCtrls) {
      n.dispose();
      ph.dispose();
    }
    super.dispose();
  }

  void _changed() {
    setState(() {});
    widget.onChanged?.call();
  }

  // ── 선택 칩 + "기타" 칩 ─────────────────────────────
  Widget _chips(
    Map<String, Tr> table,
    List<String> selected, {
    required bool otherOpen,
    required ValueChanged<bool> onOtherToggle,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        ...table.entries.map((e) {
          final on = selected.contains(e.key);
          return FilterChip(
            label: Text(e.value['ko']!),
            selected: on,
            onSelected: (v) {
              v ? selected.add(e.key) : selected.remove(e.key);
              _changed();
            },
          );
        }),
        _otherChip(otherOpen, onOtherToggle),
      ],
    );
  }

  Widget _otherChip(bool open, ValueChanged<bool> onToggle) {
    return FilterChip(
      avatar: open ? null : const Icon(Icons.edit, size: 16),
      label: const Text('기타 (직접 입력)'),
      selected: open,
      onSelected: onToggle,
    );
  }

  /// "기타"를 골랐을 때 펼쳐지는 입력칸
  Widget _otherField(TextEditingController ctrl, String hint, ValueChanged<String> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: '기타 (직접 입력)',
          hintText: hint,
          helperText: '영어로 적으면 현지 의료진이 읽기 쉬워요. (번역·음성 출력은 되지 않아요)',
          helperMaxLines: 2,
        ),
        onChanged: (v) {
          onChanged(v.trim());
          widget.onChanged?.call();
        },
      ),
    );
  }

  // ── 복용약: 버튼 → 목록에서 고르기 ─────────────────────
  Future<void> _pickMedications() async {
    final temp = [...p.medications];
    final result = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Text('복용 중인 약 선택',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: MedicalPhrases.medications.entries.map((e) {
                    return CheckboxListTile(
                      title: Text(e.value['ko']!),
                      subtitle: Text(e.value['en']!,
                          style: const TextStyle(fontSize: 12, color: Colors.black45)),
                      value: temp.contains(e.key),
                      onChanged: (v) => setSheet(() {
                        v == true ? temp.add(e.key) : temp.remove(e.key);
                      }),
                    );
                  }).toList(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, temp),
                  child: Text('선택 완료 (${temp.length}개)'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (result == null) return;
    p.medications
      ..clear()
      ..addAll(result);
    _changed();
  }

  Widget _medicationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (p.medications.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: p.medications
                .where(MedicalPhrases.medications.containsKey)
                .map((id) => InputChip(
                      label: Text(MedicalPhrases.medications[id]!['ko']!),
                      onDeleted: () {
                        p.medications.remove(id);
                        _changed();
                      },
                    ))
                .toList(),
          ),
        const SizedBox(height: 4),
        Wrap(spacing: 8, runSpacing: 4, children: [
          ActionChip(
            avatar: const Icon(Icons.add, size: 18),
            label: Text(p.medications.isEmpty ? '복용 약 선택하기' : '약 추가·변경'),
            onPressed: _pickMedications,
          ),
          _otherChip(_otherMedOpen, (v) => _toggleOther(v, med: true)),
        ]),
        if (_otherMedOpen)
          _otherField(_otherMed, '예: Levothyroxine (갑상선약)', (v) => p.otherMedications = v),
      ],
    );
  }

  /// 기타 칩 켜기/끄기. 끄면 적어 둔 내용도 지운다.
  void _toggleOther(bool open, {bool cond = false, bool allergy = false, bool med = false}) {
    if (cond) {
      _otherCondOpen = open;
      if (!open) {
        _otherCond.clear();
        p.otherConditions = '';
      }
    }
    if (allergy) {
      _otherAllergyOpen = open;
      if (!open) {
        _otherAllergy.clear();
        p.otherAllergies = '';
      }
    }
    if (med) {
      _otherMedOpen = open;
      if (!open) {
        _otherMed.clear();
        p.otherMedications = '';
      }
    }
    _changed();
  }

  // ── 비상 연락처 여러 개 ─────────────────────────────
  void _addContact() {
    if (p.emergencyContacts.length >= kMaxEmergencyContacts) return;
    p.emergencyContacts.add(EmergencyContact());
    _contactCtrls.add((TextEditingController(), TextEditingController()));
    _changed();
  }

  void _removeContact(int i) {
    final (n, ph) = _contactCtrls.removeAt(i);
    n.dispose();
    ph.dispose();
    p.emergencyContacts.removeAt(i);
    if (p.emergencyContacts.isEmpty) {
      p.emergencyContacts.add(EmergencyContact());
      _contactCtrls.add((TextEditingController(), TextEditingController()));
    }
    _changed();
  }

  Widget _contactRow(int i) {
    final (nameCtrl, phoneCtrl) = _contactCtrls[i];
    final c = p.emergencyContacts[i];
    return Padding(
      padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 18, right: 8),
            child: CircleAvatar(
              radius: 12,
              backgroundColor: AppColors.primaryLight,
              child: Text('${i + 1}',
                  style: const TextStyle(fontSize: 12, color: AppColors.primary)),
            ),
          ),
          Expanded(
            child: Column(children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: '이름·관계 (예: 엄마)'),
                onChanged: (v) {
                  c.name = v.trim();
                  widget.onChanged?.call();
                },
              ),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                    labelText: '전화번호 (국가번호 포함, 예: +82-10-1234-5678)'),
                onChanged: (v) {
                  c.phone = v.trim();
                  widget.onChanged?.call();
                },
              ),
            ]),
          ),
          IconButton(
            tooltip: '연락처 삭제',
            onPressed: () => _removeContact(i),
            icon: const Icon(Icons.close, color: Colors.black38),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showNameError = (_nameTouched || widget.showRequiredErrors) && !p.hasName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionCard(
          child: Column(children: [
            TextField(
              controller: _name,
              decoration: InputDecoration(
                labelText: '이름 (필수) · 영문 권장, 예: Hong Gildong',
                errorText: showNameError ? '이름은 꼭 입력해 주세요. 의료 카드에 표시돼요.' : null,
              ),
              onChanged: (v) {
                p.name = v.trim();
                _nameTouched = true;
                _changed();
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
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _chips(MedicalPhrases.conditions, p.conditions,
                otherOpen: _otherCondOpen, onOtherToggle: (v) => _toggleOther(v, cond: true)),
            if (_otherCondOpen)
              _otherField(_otherCond, '예: Thyroid disease (갑상선 질환)', (v) => p.otherConditions = v),
          ]),
        ),
        const SectionTitle('⚠️ 알레르기'),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _chips(MedicalPhrases.allergies, p.allergies,
                otherOpen: _otherAllergyOpen,
                onOtherToggle: (v) => _toggleOther(v, allergy: true)),
            if (_otherAllergyOpen)
              _otherField(_otherAllergy, '예: Ibuprofen, Kiwi', (v) => p.otherAllergies = v),
          ]),
        ),
        const SectionTitle('💊 복용 중인 약'),
        SectionCard(child: _medicationSection()),
        const SectionTitle('👨‍👩‍👧 동반자'),
        SectionCard(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Material(
            type: MaterialType.transparency,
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
        ),
        SectionTitle('📞 비상 연락처 (최대 $kMaxEmergencyContacts개)'),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...List.generate(p.emergencyContacts.length, _contactRow),
              if (p.emergencyContacts.length < kMaxEmergencyContacts)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: OutlinedButton.icon(
                    onPressed: _addContact,
                    icon: const Icon(Icons.person_add_alt_1),
                    label: const Text('연락처 추가'),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
