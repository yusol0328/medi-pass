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

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 1) 로그인 전: 소개 → 로그인
        if (!snapshot.hasData) {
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