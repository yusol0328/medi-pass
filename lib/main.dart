// Medi-Pass : 안전한 여행, 당신의 도우미
// 7조 유유솔(20250620) · 김가현(20250589)
//
// [담당: 유유솔] 앱 전체 틀 · 테마 · 시작 흐름 (온보딩 여부에 따라 화면 분기)

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
// import 'screens/home_shell.dart';
import 'services/app_state.dart';
import 'theme.dart';
import 'screens/auth/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final state = AppState();
  await state.load();
  runApp(MediPassApp(state: state));
}

class MediPassApp extends StatelessWidget {
  final AppState state;
  const MediPassApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Medi-Pass',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: ListenableBuilder(
        
        listenable: state,
        builder: (context, _) {
          if (!state.loaded) {
            return const Scaffold(
                body: Center(child: CircularProgressIndicator()));
          }
          return AuthGate(state: state);
          
        },
      ),
    );
  }
}
