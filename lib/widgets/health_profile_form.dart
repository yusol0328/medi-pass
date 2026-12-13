// [담당: 김가현] 기능 ④ 본인정보 확인 체크리스트 (건강 프로필 입력 폼)
//
// [피드백 반영]
//  - 필수 항목: 이름·국적. 비어 있으면 빨간 안내 문구
//    (온보딩·저장의 "다음" 버튼 막기는 해당 화면에서 profile.hasRequired 로 확인)
//  - 성별·국적·출생연도는 드롭다운, 혈액형은 선택 칩
//  - 기저질환·알레르기·복용약·동반자: "선택·추가" 버튼 → 목록 팝업에서 여러 개 선택,
//    고른 항목은 칩으로 표시. 목록에 없으면 팝업 안의 "기타 (직접 입력)"에 적는다
//    (직접 입력은 번역·음성 출력이 되지 않는다)
//  - 비상 연락처: 여러 개 추가·삭제 (최대 3개)

import 'package:flutter/material.dart';

import '../data/medical_phrases.dart';
import '../models/user_profile.dart';
import '../theme.dart';
import 'multi_select_field.dart';

class HealthProfileForm extends StatefulWidget {
  final UserProfile profile; // 이 객체를 직접 수정한다 (copy 를 넘겨 줄 것)
  final VoidCallback? onChanged;

  /// true 면 처음부터 필수 항목 안내를 보여 준다 (저장·다음 버튼을 눌렀는데 비어 있을 때 등)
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
  static const _nationalities = ['대한민국', '일본', '중국', '미국', '베트남', '태국'];
  static const _bloodTypes = ['A', 'B', 'O', 'AB', '기타'];

  late final TextEditingController _name;
  late final TextEditingController _natOther;
  late final TextEditingController _bloodOther;
  late bool _isNatOther;
  bool _nameTouched = false;

  /// 출생연도 선택 범위: 올해 ~ 100년 전
  late final List<int> _years = [
    for (var y = DateTime.now().year; y >= DateTime.now().year - 100; y--) y
  ];

  UserProfile get p => widget.profile;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: p.name);
    _isNatOther =
        p.nationality.isNotEmpty && !_nationalities.contains(p.nationality);
    _natOther = TextEditingController(text: _isNatOther ? p.nationality : '');
    _bloodOther = TextEditingController(text: p.bloodTypeOther);
    // 연락처 입력칸을 하나는 기본으로 보여 준다 (비어 있으면 저장 때 자동 제외됨)
    if (p.emergencyContacts.isEmpty) {
      p.emergencyContacts.add(EmergencyContact());
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _natOther.dispose();
    _bloodOther.dispose();
    super.dispose();
  }

  void _changed() {
    setState(() {});
    widget.onChanged?.call();
  }

  bool get _nameMissing =>
      (_nameTouched || widget.showRequiredErrors) && !p.hasName;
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
      ],
    );
  }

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
    );
  }

  @override
  Widget build(BuildContext context) {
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
                    errorText:
                        _nameMissing ? '이름은 꼭 입력해 주세요. 의료 카드에 표시돼요.' : null,
                  ),
                  onChanged: (v) {
                    p.name = v.trim();
                    _nameTouched = true;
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
          SectionTitle('📞 비상 연락처 (최대 ${UserProfile.maxContacts}명)'),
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
      ],
    );
  }
}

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