// [담당: 유유솔] 기본 UI - PPT 메인 컬러(파랑) 기반 테마

import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF3B5BDB); // Medi-Pass 블루
  static const primaryLight = Color(0xFFE8EDFF);
  static const sos = Color(0xFFE03131); // 응급 빨강
  static const sosLight = Color(0xFFFFE3E3);
  static const caution = Color(0xFFF08C00);
  static const cautionLight = Color(0xFFFFF4E0);
  static const info = Color(0xFF1C7ED6);
  static const infoLight = Color(0xFFE7F5FF);
  static const bg = Color(0xFFF5F7FB);
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
    scaffoldBackgroundColor: AppColors.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
          fontSize: 20, fontWeight: FontWeight.w800, color: Colors.black87),
    ),
  );
}

/// 공통 카드 컨테이너
class SectionCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsets padding;
  const SectionCard(
      {super.key, required this.child, this.color, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x0F000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: child,
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(text,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
