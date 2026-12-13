// [담당: 김가현] 여행 기간 · 기후 맞춤 주의사항 카드 (일정 탭)
//
// 피드백 2-1: 여행 가는 달의 기후에 맞는 주의사항
// 피드백 '정보 최신성': 출처 + 갱신일 표시

import 'package:flutter/material.dart';

import '../data/travel_advisories.dart';
import '../theme.dart';

class AdvisoryCard extends StatelessWidget {
  final String countryCode;
  final DateTime departure;
  final DateTime returnDate;

  const AdvisoryCard({
    super.key,
    required this.countryCode,
    required this.departure,
    required this.returnDate,
  });

  @override
  Widget build(BuildContext context) {
    final data = kTravelAdvisories[countryCode];
    if (data == null) return const SizedBox.shrink();

    final list = data.forTrip(departure, returnDate);

    return SectionCard(
      color: AppColors.cautionLight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (list.isEmpty)
            const Text('여행 기간에 해당하는 계절 주의사항은 없어요.\n국가 전체 정보는 정보 탭에서 볼 수 있어요.',
                style: TextStyle(color: Colors.black54, height: 1.4)),
          ...list.map((a) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.icon, style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(a.detail,
                              style: const TextStyle(color: Colors.black54, fontSize: 13, height: 1.35)),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
          const Divider(height: 20),
          SourceFooter(countryCode: countryCode),
        ],
      ),
    );
  }
}

/// 출처 · 갱신일 한 줄 (일정 탭 · 정보 탭 공용)
class SourceFooter extends StatelessWidget {
  final String countryCode;
  const SourceFooter({super.key, required this.countryCode});

  @override
  Widget build(BuildContext context) {
    final data = kTravelAdvisories[countryCode];
    if (data == null) return const SizedBox.shrink();
    return Text(
      '출처: ${data.source}\n갱신: ${data.updatedAt} · 출국 전 최신 정보를 다시 확인하세요.',
      style: const TextStyle(color: Colors.black45, fontSize: 11, height: 1.4),
    );
  }
}
