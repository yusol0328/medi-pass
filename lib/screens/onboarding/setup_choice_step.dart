// [담당: 유유솔] 온보딩 - "앱 시작 전 정보 수집 단계"
//
// 지금하는지 나중에하는지 선택 

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../theme.dart';

class SetupChoiceStep extends StatelessWidget {
  final IconData icon;
  final String? lottie; // 애니메이션 경로 (없으면 아이콘 표시)
  final String title, desc;
  final VoidCallback onNow, onLater;
  const SetupChoiceStep({
    super.key,
    required this.icon,
    this.lottie,
    required this.title,
    required this.desc,
    required this.onNow,
    required this.onLater,
  });

  Widget _visual() {
    final fallback = Icon(icon, size: 88, color: AppColors.primary);
    if (lottie == null) return fallback;
    return Lottie.asset(
      lottie!,
      height: 220,
      errorBuilder: (_, __, ___) => fallback,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Spacer(),
            _visual(),
            const SizedBox(height: 28),
            Text(title,
                textAlign: TextAlign.center,
                style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(desc, textAlign: TextAlign.center, style: tt.bodyMedium),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                  onPressed: onNow, child: const Text('지금 작성하기')),
            ),
            TextButton(onPressed: onLater, child: const Text('나중에 작성하기')),
          ],
        ),
      ),
    );
  }
}