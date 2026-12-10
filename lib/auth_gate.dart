import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'services/app_state.dart';

class AuthGate extends StatelessWidget {
  final AppState state;
  const AuthGate({super.key, required this.state});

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
        return snapshot.hasData
            ? HomeShell(state: state)
            : const LoginScreen();
      },
    );
  }
}