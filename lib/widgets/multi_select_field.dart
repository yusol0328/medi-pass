  // [담당: 유유솔] 기타 직접 입력 로직 분류 탭

import 'package:flutter/material.dart';

import '../data/medical_phrases.dart';
import '../theme.dart';

/// 선택한 항목을 칩으로 보여 주고, 버튼을 누르면 팝업에서 여러 개 고르는 입력칸
class MultiSelectField extends StatelessWidget {
  final String title;
  final Map<String, Tr> table;
  final Map<String, List<String>>? groups; // 분류별로 묶어 보여 줄 때
  final List<String> selected; // 선택한 id (프로필의 리스트를 그대로 수정)
  final List<String> others; // 직접 입력한 항목
  final VoidCallback onChanged;

  const MultiSelectField({
    super.key,
    required this.title,
    required this.table,
    this.groups,
    required this.selected,
    required this.others,
    required this.onChanged,
  });

  Future<void> _open(BuildContext context) async {
    final result = await showModalBottomSheet<_PickResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _PickerSheet(
        title: title,
        table: table,
        groups: groups,
        selected: selected,
        others: others,
      ),
    );
    if (result == null) return; // 닫기 → 변경 없음
    selected
      ..clear()
      ..addAll(result.ids);
    others
      ..clear()
      ..addAll(result.others);
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final empty = selected.isEmpty && others.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: empty
              ? const Text('선택한 항목이 없어요',
                  style: TextStyle(color: Colors.black45))
              : Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final id in selected.where(table.containsKey))
                      InputChip(
                        label: Text(table[id]!['ko']!),
                        onDeleted: () {
                          selected.remove(id);
                          onChanged();
                        },
                      ),
                    for (final o in others)
                      InputChip(
                        avatar: const Icon(Icons.edit_outlined, size: 16),
                        label: Text(o),
                        backgroundColor: AppColors.cautionLight,
                        onDeleted: () {
                          others.remove(o);
                          onChanged();
                        },
                      ),
                  ],
                ),
        ),
        OutlinedButton.icon(
          onPressed: () => _open(context),
          icon: const Icon(Icons.add, size: 18),
          label: Text('$title 선택·추가'),
        ),
      ],
    );
  }
}

class _PickResult {
  final List<String> ids;
  final List<String> others;
  _PickResult(this.ids, this.others);
}

class _PickerSheet extends StatefulWidget {
  final String title;
  final Map<String, Tr> table;
  final Map<String, List<String>>? groups;
  final List<String> selected;
  final List<String> others;
  const _PickerSheet({
    required this.title,
    required this.table,
    required this.groups,
    required this.selected,
    required this.others,
  });

  @override
  State<_PickerSheet> createState() => _PickerSheetState();
}

class _PickerSheetState extends State<_PickerSheet> {
  late final Set<String> _ids = {...widget.selected};
  late final List<String> _others = [...widget.others];
  final _search = TextEditingController();
  final _otherCtrl = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _search.dispose();
    _otherCtrl.dispose();
    super.dispose();
  }

  bool get _showSearch => widget.table.length >= 8; // 항목이 많을 때만 검색칸

  bool _match(String id) {
    if (_q.isEmpty) return true;
    final t = widget.table[id]!;
    return (t['ko'] ?? '').toLowerCase().contains(_q) ||
        (t['en'] ?? '').toLowerCase().contains(_q);
  }

  /// 분류별 목록. 분류에 없는 항목은 '그 외'로 모은다.
  List<(String, List<String>)> _sections() {
    final out = <(String, List<String>)>[];
    final used = <String>{};
    widget.groups?.forEach((name, ids) {
      used.addAll(ids);
      final list =
          ids.where((i) => widget.table.containsKey(i) && _match(i)).toList();
      if (list.isNotEmpty) out.add((name, list));
    });
    final rest = widget.table.keys
        .where((i) => !used.contains(i) && _match(i))
        .toList();
    if (rest.isNotEmpty) out.add((widget.groups == null ? '' : '그 외', rest));
    return out;
  }

  void _addOther() {
    final t = _otherCtrl.text.trim();
    if (t.isEmpty) return;
    setState(() {
      if (!_others.contains(t)) _others.add(t);
    });
    _otherCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final inset = MediaQuery.of(context).viewInsets.bottom; // 키보드 높이

    return Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: SizedBox(
        height: size.height * 0.85,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 8, 8),
              child: Row(children: [
                Expanded(
                  child: Text(widget.title,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                ),
                IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close)),
              ]),
            ),
            if (_showSearch)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: TextField(
                  controller: _search,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: '검색',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
                ),
              ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final (name, ids) in _sections()) ...[
                    if (name.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
                        child: Text(name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Colors.black54)),
                      ),
                    for (final id in ids)
                      CheckboxListTile(
                        value: _ids.contains(id),
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(widget.table[id]!['ko']!),
                        onChanged: (v) => setState(() {
                          v == true ? _ids.add(id) : _ids.remove(id);
                        }),
                      ),
                  ],
                  const Divider(height: 32),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('기타 (직접 입력)',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                    child: Row(children: [
                      Expanded(
                        child: TextField(
                          controller: _otherCtrl,
                          onSubmitted: (_) => _addOther(),
                          decoration: const InputDecoration(
                            hintText: '목록에 없으면 직접 입력 (권장: 영문 입력)',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                          onPressed: _addOther, icon: const Icon(Icons.add)),
                    ]),
                  ),
                  if (_others.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final o in _others)
                            InputChip(
                              label: Text(o),
                              onDeleted: () =>
                                  setState(() => _others.remove(o)),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    _addOther(); // 입력만 하고 + 를 안 눌렀어도 함께 담는다
                    Navigator.pop(context,
                        _PickResult(_ids.toList(), List<String>.from(_others)));
                  },
                  child: Text('완료 (${_ids.length + _others.length}개 선택)'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}