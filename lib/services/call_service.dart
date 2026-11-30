// [담당: 유유솔] 기능 ② 원터치 현지 긴급 전화 연결
//
// 국가별 번호를 외울 필요 없이, 설정된 국가 번호로 전화 앱(다이얼러)을 바로 띄운다.
// 전화 앱 호출은 인터넷이 필요 없다.

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class CallService {
  static Future<void> call(BuildContext context, String number) async {
    final uri = Uri(scheme: 'tel', path: number.replaceAll(' ', ''));
    bool ok = false;
    try {
      ok = await launchUrl(uri);
    } catch (_) {
      ok = false;
    }
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('전화 앱을 열 수 없습니다. 직접 $number 로 전화하세요.')),
      );
    }
  }

  /// 실수로 누르는 것을 막기 위한 확인 창 후 전화
  static Future<void> confirmAndCall(
      BuildContext context, String label, String number) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('$label 연결'),
        content: Text('$number 로 전화를 겁니다.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('취소')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('전화 걸기')),
        ],
      ),
    );
    if (yes == true && context.mounted) await call(context, number);
  }
}
