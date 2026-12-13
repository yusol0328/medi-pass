// [화면 담당: 김가현 / D-Day 로직 ③: 유유솔] 일정 탭
//
//  - 여행 일정(D-Day) 등록·수정
//  - D-Day 기반 준비물 체크리스트 (기본 + 국가별 + 건강 맞춤)
//  - 여행 뒤: 평가 및 피드백 → 다음 여행 등록 (사용자 시나리오 '여행 뒤')
//
// [피드백 반영 - 김가현]
//  - 2-1 준비율 % 숫자 → 차오르는 진행 바 (PrepProgressBar)
//  - 2-1 여행 기간·기후 맞춤 주의사항 카드 (AdvisoryCard), 출처·갱신일 표시
//  - 기한이 지난 항목 문구를 "지금 챙기세요"로 더 눈에 띄게

import 'package:flutter/material.dart';

import '../../models/trip.dart';
import '../../services/app_state.dart';
import '../../services/dday_service.dart';
import '../../theme.dart';
import '../../widgets/trip_form.dart';

class ScheduleTab extends StatelessWidget {
  final AppState state;
  const ScheduleTab({super.key, required this.state});

  Future<void> _editTrip(BuildContext context) async {
    Trip? draft = state.trip;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TripForm(initial: state.trip, onChanged: (t) => draft = t),
              const SizedBox(height: 16),
              FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('저장')),
            ],
          ),
        ),
      ),
    );
    if (saved == true && draft != null) await state.saveTrip(draft);
  }

  Future<void> _showEditDialog(
      BuildContext context, ChecklistItem? item) async {
    final titleCtrl = TextEditingController(text: item?.title ?? '');
    final dueCtrl = TextEditingController(text: '${item?.dueDay ?? 7}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(item == null ? '항목 추가' : '항목 수정'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: '할 일'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: dueCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '출국 며칠 전까지',
                suffixText: '일 전',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('취소')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('저장')),
        ],
      ),
    );
    final title = titleCtrl.text.trim();
    final due = int.tryParse(dueCtrl.text.trim());
    if (ok != true || title.isEmpty || due == null || due < 0) return;

    if (item == null) {
      await state.addCustomItem(title, due);
    } else {
      await state.editItem(item.id, title: title, dueDay: due);
    }
  }

  Future<void> _confirmDelete(BuildContext context, ChecklistItem item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('항목을 삭제할까요?'),
        content: Text(item.title),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('취소')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('삭제')),
        ],
      ),
    );
    if (ok == true) await state.deleteItem(item.id);
  }

  @override
  Widget build(BuildContext context) {
    final trip = state.trip;
    final c = state.country;
    final p = state.profile!;

    if (trip == null || c == null) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('📅', style: TextStyle(fontSize: 48)),
          const Text('등록된 여행 일정이 없어요'),
          const SizedBox(height: 12),
          FilledButton(
              onPressed: () => _editTrip(context),
              child: const Text('여행 일정 등록')),
        ]),
      );
    }

    final items = DDayService.buildChecklist(trip, p, c);
    final groups = <String, List<ChecklistItem>>{};
    for (final i in items) {
      groups.putIfAbsent(i.category, () => []).add(i);
    }
    String fmt(DateTime d) => '${d.month}/${d.day}';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(children: [
          const Text('여행 일정',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
          const Spacer(),
          TextButton.icon(
              onPressed: () => _editTrip(context),
              icon: const Icon(Icons.edit, size: 18),
              label: const Text('수정')),
        ]),
        SectionCard(
          color: AppColors.primary,
          child: Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${c.flag} ${c.nameKo}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700)),
                    Text(
                        '${fmt(trip.departure)} 출국 → ${fmt(trip.returnDate)} 귀국',
                        style: const TextStyle(color: Colors.white70)),
                  ]),
            ),
            Text(trip.dDayLabel,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900)),
          ]),
        ),
        if (trip.isFinished)
          _FeedbackCard(state: state, onNewTrip: () => _editTrip(context)),
        SectionTitle('✅ 준비 체크리스트',
            trailing: Text(
                '${(DDayService.progress(trip, p, c) * 100).round()}%',
                style: const TextStyle(
                    fontWeight: FontWeight.w800, color: AppColors.primary))),
        Row(
          children: [
            TextButton.icon(
              onPressed: () => _showEditDialog(context, null),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('항목 추가'),
            ),
            if (trip.hidden.isNotEmpty)
              TextButton.icon(
                onPressed: () => state.restoreHidden(),
                icon: const Icon(Icons.restore, size: 18),
                label: Text('삭제한 항목 복구 (${trip.hidden.length})'),
              ),
          ],
        ),
        ...groups.entries.map((g) => SectionCard(
              padding: const EdgeInsets.symmetric(vertical: 8),
              // 체크 항목의 눌림 효과가 카드 배경 위에 보이도록 투명 Material 로 감싼다
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                      child: Text(g.key,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Colors.black54)),
                    ),
                    ...g.value.map((i) {
                      final done = trip.checked[i.id] == true;
                      final overdue = !done &&
                          trip.daysLeft >= 0 &&
                          trip.daysLeft <= i.dueDay;
                      return CheckboxListTile(
                        value: done,
                        onChanged: (v) => state.toggleCheck(i.id, v ?? false),
                        controlAffinity: ListTileControlAffinity.leading,
                        secondary: PopupMenuButton<String>(
                          onSelected: (v) {
                            if (v == 'edit') _showEditDialog(context, i);
                            if (v == 'delete') _confirmDelete(context, i);
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('수정')),
                            PopupMenuItem(value: 'delete', child: Text('삭제')),
                          ],
                        ),
                        title: Text(i.title,
                            style: TextStyle(
                                decoration:
                                    done ? TextDecoration.lineThrough : null,
                                color: done ? Colors.black38 : null)),
                        subtitle: Text('출국 ${i.dueDay}일 전까지',
                            style: TextStyle(
                                color: overdue ? AppColors.sos : Colors.black45,
                                fontWeight: overdue ? FontWeight.w700 : null)),
                      );
                    }),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}

/// 여행 뒤 - 평가 및 피드백, 정보 갱신
class _FeedbackCard extends StatefulWidget {
  final AppState state;
  final VoidCallback onNewTrip;
  const _FeedbackCard({required this.state, required this.onNewTrip});

  @override
  State<_FeedbackCard> createState() => _FeedbackCardState();
}

class _FeedbackCardState extends State<_FeedbackCard> {
  late int _rating = widget.state.trip?.rating ?? 0;
  late final _memo =
      TextEditingController(text: widget.state.trip?.feedback ?? '');

  @override
  void dispose() {
    _memo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      color: AppColors.cautionLight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('여행은 어떠셨나요? Medi-Pass가 도움이 됐나요?',
              style: TextStyle(fontWeight: FontWeight.w700)),
          Row(
            children: List.generate(5, (i) {
              return IconButton(
                onPressed: () => setState(() => _rating = i + 1),
                icon: Icon(i < _rating ? Icons.star : Icons.star_border,
                    color: AppColors.caution),
              );
            }),
          ),
          TextField(
            controller: _memo,
            decoration:
                const InputDecoration(hintText: '다음 여행을 위한 메모 (예: 지사제 더 챙기기)'),
          ),
          const SizedBox(height: 8),
          Row(children: [
            FilledButton(
              onPressed: () async {
                final t = widget.state.trip!;
                t.rating = _rating;
                t.feedback = _memo.text.trim();
                await widget.state.saveTrip(t);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('피드백을 저장했어요.')));
                }
              },
              child: const Text('저장'),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
                onPressed: widget.onNewTrip, child: const Text('다음 여행 등록')),
          ]),
        ],
      ),
    );
  }
}
