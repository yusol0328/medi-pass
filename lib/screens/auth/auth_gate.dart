  // [담당: 유유솔] 로그인 시스템 
  // 현재 탭 : 로그인 상태를 지켜보다가 홈/로그인 화면으로 자동 전환
  

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../home_shell.dart';
import '../onboarding/intro_carousel.dart';
import '../onboarding/onboarding_screen.dart';
import 'login_screen.dart';
import '../../services/app_state.dart';

class AuthGate extends StatefulWidget {
  final AppState state;
  const AuthGate({super.key, required this.state});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _introSeen = false; // 앱을 켠 뒤 소개를 봤는지 (메모리에만 보관)

  // build 마다 새로 만들지 않도록 한 번만 생성
  late final Stream<User?> _authStream =
      FirebaseAuth.instance.authStateChanges();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authStream,
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data ?? FirebaseAuth.instance.currentUser;

        // 이미 로그인된 사용자가 있으면 스피너를 보여 주지 않음
        if (user == null &&
            snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 1) 로그인 전: 소개 → 로그인
        if (user == null) {
          if (!_introSeen) {
            return Scaffold(
              body: SafeArea(
                child: IntroCarousel(
                  onDone: () => setState(() => _introSeen = true),
                ),
              ),
            );
          }
          return const LoginScreen();
        }

        // 2) 로그인 후: 건강/여행지 입력 → 메인
        return widget.state.onboarded
            ? HomeShell(state: widget.state)
            : OnboardingScreen(state: widget.state);
      },
    );
  }
}