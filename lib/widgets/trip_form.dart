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
  String _query = '';
  String? _code;
  DateTimeRange? _range;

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
    final keepChecks = widget.initial?.countryCode == _code ? widget.initial?.checked : null;
    widget.onChanged(Trip(
      countryCode: _code!,
      departure: _range!.start,
      returnDate: _range!.end,
      checked: keepChecks == null ? null : Map.of(keepChecks),
    ));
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

  @override
  Widget build(BuildContext context) {
    final list = kCountries.values
        .where((c) => _query.isEmpty || c.nameKo.contains(_query))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('🌏 목적지 국가'),
        TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: '국가 이름 검색 (예: 베트남)',
            border: OutlineInputBorder(),
          ),
          onChanged: (v) => setState(() => _query = v.trim()),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: list.map((c) {
            return ChoiceChip(
              label: Text('${c.flag} ${c.nameKo}'),
              selected: _code == c.code,
              onSelected: (_) {
                setState(() => _code = c.code);
                _emit();
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        const SectionTitle('📅 여행 일정'),
        OutlinedButton.icon(
          onPressed: _pickDates,
          icon: const Icon(Icons.date_range),
          label: Text(_range == null
              ? '출국일 · 귀국일 선택'
              : '${_fmt(_range!.start)} ~ ${_fmt(_range!.end)}'),
        ),
      ],
    );
  }
}