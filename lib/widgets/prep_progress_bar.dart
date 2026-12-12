// [담당: 김가현] 여행 준비율 진행 바
//
// 피드백 2-1 반영: "준비 퍼센티지를 바가 차오르는 식으로 보기 좋게"
//  - 0 → 현재 값까지 바가 차오르는 애니메이션
//  - 체크할 때마다 이전 값에서 새 값으로 부드럽게 이어짐
//  - 진행률 구간별 색상 + 안내 문구

import 'package:flutter/material.dart';

import '../../theme.dart';

class PrepProgressBar extends StatelessWidget {
  /// 0.0 ~ 1.0
  final double progress;
  final int doneCount;
  final int totalCount;

  const PrepProgressBar({
    super.key,
    required this.progress,
    required this.doneCount,
    required this.totalCount,
  });

  Color _colorFor(double v) {
    if (v >= 1.0) return const Color(0xFF2B8A3E);
    if (v >= 0.5) return AppColors.primary;
    return AppColors.caution;
  }

  String _messageFor(double v) {
    if (v >= 1.0) return '준비 완료! 즐거운 여행 되세요 ✈️';
    if (v >= 0.7) return '거의 다 됐어요. 남은 항목만 확인하세요';
    if (v >= 0.3) return '절반 가까이 왔어요';
    return '출국 전에 하나씩 챙겨볼까요?';
  }

  @override
  Widget build(BuildContext context) {
    final target = progress.clamp(0.0, 1.0);

    return SectionCard(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: target),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) {
          final color = _colorFor(value);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${(value * 100).round()}%',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: color),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text('$doneCount / $totalCount 완료',
                        style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 14,
                  backgroundColor: Colors.black12,
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
              const SizedBox(height: 8),
              Text(_messageFor(target), style: const TextStyle(color: Colors.black54, fontSize: 13)),
            ],
          );
        },
      ),
    );
  }
}
