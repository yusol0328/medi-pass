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
import 'multi_select_field.dart';

class HealthProfileForm extends StatefulWidget {
  final UserProfile profile; // 이 객체를 직접 수정한다 (copy 를 넘겨 줄 것)
  final VoidCallback? onChanged;
<<<<<<< HEAD

  /// true 면 처음부터 필수 항목 안내를 보여 준다 (저장 버튼을 눌렀는데 비어 있을 때 등)
  final bool showRequiredErrors;

=======
  final bool showRequiredErrors; // true 면 비어 있는 필수 항목에 안내를 표시
>>>>>>> a6c8389dbd3004157394b899f51123aae093f8fc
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
  static const _nationalities = ['대한민국', '일본', '중국', '미국', '베트남', '태국'];
  static const _bloodTypes = ['A', 'B', 'O', 'AB', '기타'];

  late final TextEditingController _name;
<<<<<<< HEAD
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
=======
  late final TextEditingController _natOther;
  late final TextEditingController _bloodOther;
  late bool _isNatOther;

  /// 출생연도 선택 범위: 올해 ~ 100년 전
  late final List<int> _years = [
    for (var y = DateTime.now().year; y >= DateTime.now().year - 100; y--) y
  ];
>>>>>>> a6c8389dbd3004157394b899f51123aae093f8fc

  UserProfile get p => widget.profile;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: p.name);
<<<<<<< HEAD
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
=======
    _isNatOther =
        p.nationality.isNotEmpty && !_nationalities.contains(p.nationality);
    _natOther = TextEditingController(text: _isNatOther ? p.nationality : '');
    _bloodOther = TextEditingController(text: p.bloodTypeOther);
    // 연락처 입력칸을 하나는 기본으로 보여 준다 (비어 있으면 저장 때 자동 제외됨)
    if (p.emergencyContacts.isEmpty) {
      p.emergencyContacts.add(EmergencyContact());
>>>>>>> a6c8389dbd3004157394b899f51123aae093f8fc
    }
  }

  @override
  void dispose() {
<<<<<<< HEAD
    for (final c in [_name, _birth, _otherCond, _otherAllergy, _otherMed]) {
      c.dispose();
    }
    for (final (n, ph) in _contactCtrls) {
      n.dispose();
      ph.dispose();
    }
=======
    _name.dispose();
    _natOther.dispose();
    _bloodOther.dispose();
>>>>>>> a6c8389dbd3004157394b899f51123aae093f8fc
    super.dispose();
  }

  void _changed() {
    setState(() {});
    widget.onChanged?.call();
  }

<<<<<<< HEAD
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
=======
  bool get _nameMissing => widget.showRequiredErrors && p.name.trim().isEmpty;
  bool get _natMissing =>
      widget.showRequiredErrors && p.nationality.trim().isEmpty;

  Widget _gender() {
    return DropdownMenu<String>(
      expandedInsets: EdgeInsets.zero, // 가로 폭 가득
      label: const Text('성별'),
      initialSelection: p.gender.isEmpty ? null : p.gender,
      dropdownMenuEntries: const [
        DropdownMenuEntry<String>(value: '남', label: '남'),
        DropdownMenuEntry<String>(value: '여', label: '여'),
        DropdownMenuEntry<String>(value: '그 외', label: '그 외'),
      ],
      onSelected: (v) {
        p.gender = v ?? '';
        _changed();
      },
    );
  }

  Widget _nationality() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownMenu<String>(
          expandedInsets: EdgeInsets.zero,
          label: const Text('국적 *'),
          initialSelection: _isNatOther
              ? '기타'
              : (p.nationality.isEmpty ? null : p.nationality),
          errorText: _natMissing && !_isNatOther ? '국적을 선택해 주세요' : null,
          dropdownMenuEntries: [
            for (final n in _nationalities)
              DropdownMenuEntry<String>(value: n, label: n),
            const DropdownMenuEntry<String>(value: '기타', label: '기타 (직접 입력)'),
          ],
          onSelected: (v) {
            if (v == '기타') {
              _isNatOther = true;
              p.nationality = _natOther.text.trim();
            } else {
              _isNatOther = false;
              p.nationality = v ?? '';
            }
            _changed();
          },
        ),
        if (_isNatOther)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: TextField(
              controller: _natOther,
              decoration: InputDecoration(
                labelText: '국적 직접 입력 (권장: 영문 입력)',
                errorText: _natMissing ? '국적을 입력해 주세요' : null,
              ),
              onChanged: (v) {
                p.nationality = v.trim();
                _changed();
              },
            ),
          ),
>>>>>>> a6c8389dbd3004157394b899f51123aae093f8fc
      ],
    );
  }

<<<<<<< HEAD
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
=======
  Widget _birthYear() {
    return DropdownMenu<int>(
      expandedInsets: EdgeInsets.zero,
      label: const Text('출생연도'),
      initialSelection: p.birthYear,
      enableFilter: true, // 숫자를 입력하면 목록이 걸러짐 (예: 1998)
      requestFocusOnTap: true,
      menuHeight: 280,
      dropdownMenuEntries: [
        for (final y in _years) DropdownMenuEntry<int>(value: y, label: '$y년'),
      ],
      onSelected: (v) {
        p.birthYear = v;
        _changed();
      },
>>>>>>> a6c8389dbd3004157394b899f51123aae093f8fc
    );
  }

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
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
=======
    // 폼 안의 모든 입력칸을 같은 테두리 스타일로 통일
    return Theme(
      data: Theme.of(context).copyWith(
        inputDecorationTheme:
            const InputDecorationTheme(border: OutlineInputBorder()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _name,
                  decoration: InputDecoration(
                    labelText: '이름 * (권장: 영문 입력, 예: Kim Gahyun)',
                    errorText: _nameMissing ? '이름을 입력해 주세요' : null,
                  ),
>>>>>>> a6c8389dbd3004157394b899f51123aae093f8fc
                  onChanged: (v) {
                    p.name = v.trim();
                    _changed();
                  },
                ),
                const SizedBox(height: 16),
                _gender(),
                const SizedBox(height: 16),
                _nationality(),
                const SizedBox(height: 16),
                _birthYear(),
              ],
            ),
          ),
<<<<<<< HEAD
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
=======
          const SectionTitle('🩸 혈액형'),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  children: _bloodTypes.map((b) {
                    return ChoiceChip(
                      label: Text(b),
                      selected: p.bloodType == b,
                      onSelected: (sel) {
                        p.bloodType = sel ? b : ''; // 다시 누르면 선택 해제
                        _changed();
                      },
                    );
                  }).toList(),
                ),
                if (['A', 'B', 'O', 'AB'].contains(p.bloodType))
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Rh- (음성)'),
                    value: p.rhNegative,
                    onChanged: (v) {
                      p.rhNegative = v;
                      _changed();
                    },
                  ),
                if (p.bloodType == '기타')
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: TextField(
                      controller: _bloodOther,
                      decoration: const InputDecoration(
                          labelText: '혈액형 직접 입력 (권장: 영문 입력)'),
                      onChanged: (v) {
                        p.bloodTypeOther = v.trim();
                        _changed();
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SectionTitle('🏥 기저질환'),
          SectionCard(
            child: MultiSelectField(
              title: '기저질환',
              table: MedicalPhrases.conditions,
              selected: p.conditions,
              others: p.conditionsOther,
              onChanged: _changed,
            ),
          ),
          const SectionTitle('⚠️ 알레르기'),
          SectionCard(
            child: MultiSelectField(
              title: '알레르기',
              table: MedicalPhrases.allergies,
              selected: p.allergies,
              others: p.allergiesOther,
              onChanged: _changed,
            ),
          ),
          const SectionTitle('💊 복용 중인 약'),
          SectionCard(
            child: MultiSelectField(
              title: '복용 중인 약',
              table: MedicalPhrases.medications,
              groups: MedicalPhrases.medicationGroups,
              selected: p.medications,
              others: p.medicationsOther,
              onChanged: _changed,
            ),
          ),
          const SectionTitle('👨‍👩‍👧 동반자'),
          SectionCard(
            child: MultiSelectField(
              title: '동반자',
              table: MedicalPhrases.companions,
              selected: p.companions,
              others: p.companionsOther,
              onChanged: _changed,
            ),
          ),
          const SectionTitle('📞 비상 연락처 (최대 3명)'),
          SectionCard(
            child: _ContactsEditor(
              contacts: p.emergencyContacts,
              onChanged: _changed,
            ),
          ),
        ],
      ),
    );
  }
}

/// 비상 연락처 목록 편집 (최대 3명)
class _ContactsEditor extends StatefulWidget {
  final List<EmergencyContact> contacts;
  final VoidCallback onChanged;
  const _ContactsEditor({required this.contacts, required this.onChanged});

  @override
  State<_ContactsEditor> createState() => _ContactsEditorState();
}

class _ContactsEditorState extends State<_ContactsEditor> {
  @override
  Widget build(BuildContext context) {
    final list = widget.contacts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < list.length; i++)
          _ContactRow(
            key: ObjectKey(list[i]),
            index: i,
            contact: list[i],
            onChanged: widget.onChanged,
            onRemove: () {
              setState(() => list.removeAt(i));
              widget.onChanged();
            },
          ),
        if (list.length < UserProfile.maxContacts)
          TextButton.icon(
            onPressed: () {
              setState(() => list.add(EmergencyContact()));
              widget.onChanged();
            },
            icon: const Icon(Icons.add, size: 18),
            label: Text('연락처 추가 (${list.length}/${UserProfile.maxContacts})'),
          ),
>>>>>>> a6c8389dbd3004157394b899f51123aae093f8fc
      ],
    );
  }
}
<<<<<<< HEAD
=======

class _ContactRow extends StatefulWidget {
  final int index;
  final EmergencyContact contact;
  final VoidCallback onChanged;
  final VoidCallback onRemove;
  const _ContactRow({
    super.key,
    required this.index,
    required this.contact,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  State<_ContactRow> createState() => _ContactRowState();
}

class _ContactRowState extends State<_ContactRow> {
  late final _name = TextEditingController(text: widget.contact.name);
  late final _phone = TextEditingController(text: widget.contact.phone);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text('연락처 ${widget.index + 1}',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const Spacer(),
            IconButton(
              tooltip: '삭제',
              onPressed: widget.onRemove,
              icon: const Icon(Icons.close, size: 20),
            ),
          ]),
          TextField(
            controller: _name,
            decoration:
                const InputDecoration(labelText: '이름·관계 (권장: 영문 입력, 예: Mom)'),
            onChanged: (v) {
              widget.contact.name = v.trim();
              widget.onChanged();
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
                labelText: '전화번호 (국가번호 포함, 예: +82-10-1234-5678)'),
            onChanged: (v) {
              widget.contact.phone = v.trim();
              widget.onChanged();
            },
          ),
        ],
      ),
    );
  }
}
>>>>>>> a6c8389dbd3004157394b899f51123aae093f8fc
