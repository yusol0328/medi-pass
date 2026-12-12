// [담당: 유유솔] 기능 ③ 여행 일정 등록 폼 (목적지 국가 검색 + 출국·귀국일)

import 'package:flutter/material.dart';

import '../data/countries.dart';
import '../models/trip.dart';
import '../theme.dart';

class TripForm extends StatefulWidget {
  final Trip? initial;
  final ValueChanged<Trip?> onChanged; // 국가·날짜가 모두 정해지면 Trip, 아니면 null
  const TripForm({super.key, this.initial, required this.onChanged});

  @override
  State<TripForm> createState() => _TripFormState();
}

class _TripFormState extends State<TripForm> {
  String? _code;
  DateTimeRange? _range;

  String _label(CountryInfo c) => '${c.flag} ${c.nameKo}';

  @override
  void initState() {
    super.initState();
    final t = widget.initial;
    if (t != null) {
      _code = t.countryCode;
      _range = DateTimeRange(start: t.departure, end: t.returnDate);
    }
  }

  void _emit() {
    if (_code == null || _range == null) {
      widget.onChanged(null);
      return;
    }
    final init = widget.initial;
    final trip = Trip(
      countryCode: _code!,
      departure: _range!.start,
      returnDate: _range!.end,
    );
    if (init != null && init.countryCode == _code) {
      trip.copyChecklistEditsFrom(init);
    }
    widget.onChanged(trip);
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final r = await showDateRangePicker(
      context: context,
      // 이미 시작된 여행을 수정할 수도 있으므로 과거 1년까지 허용
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 730)),
      initialDateRange: _range,
      helpText: '출국일 ~ 귀국일 선택',
    );
    if (r != null) {
      setState(() => _range = r);
      _emit();
    }
  }

  String _fmt(DateTime d) => '${d.year}.${d.month}.${d.day}';

  String _duration(DateTimeRange r) {
    final nights = r.end.difference(r.start).inDays;
    return '$nights박 ${nights + 1}일';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('🌏 목적지 국가'),
        Autocomplete<CountryInfo>(
          initialValue: _code == null
              ? null
              : TextEditingValue(text: _label(kCountries[_code]!)),
          displayStringForOption: _label,
          optionsBuilder: (value) {
            final q = value.text.trim();
            final all = kCountries.values;
            if (q.isEmpty) return all; // 포커스만 줘도 전체 목록 표시
            return all.where((c) => c.nameKo.contains(q));
          },
          onSelected: (c) {
            setState(() => _code = c.code);
            _emit();
            FocusScope.of(context).unfocus();
          },
          fieldViewBuilder: (context, controller, focusNode, onSubmit) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                suffixIcon: Icon(Icons.arrow_drop_down),
                hintText: '국가 이름 검색 (예: 베트남)',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) {
                // 선택 후 글자를 고치면 선택 해제
                if (_code != null) {
                  setState(() => _code = null);
                  _emit();
                }
              },
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 4,
                color: Theme.of(context).colorScheme.surface, // 추가
                borderRadius: BorderRadius.circular(8),
                clipBehavior: Clip.antiAlias, // 추가: 둥근 모서리 밖으로 터치 효과가 안 나가게
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: 240,
                    maxWidth: MediaQuery.of(context).size.width - 40,
                  ),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (context, i) {
                      final c = options.elementAt(i);
                      return InkWell(
                        onTap: () => onSelected(c),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          child: Text(_label(c)),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        const Text(
          '※ 현재는 한국인 주요 여행국 6개국만 지원해요.',
          style: TextStyle(fontSize: 12, color: Colors.black45),
        ),
        const SizedBox(height: 24),
        const SectionTitle('📅 여행 일정'),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton(
            onPressed: _pickDates,
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: Row(
              children: [
                const Icon(Icons.date_range),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _range == null
                        ? '출국일 · 귀국일 선택'
                        : '${_fmt(_range!.start)} ~ ${_fmt(_range!.end)}',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                if (_range != null)
                  Text(_duration(_range!), style: TextStyle(color: cs.primary)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
