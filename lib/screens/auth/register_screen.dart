  // [담당: 유유솔] 로그인 시스템 
  // 현재 탭 : 회원가입 화면 

//회원 등록 페이지 생성 & 사인 업 기능 추가 (11/30 수업 ppt 참고)

// 코딩메모 : lib > register.dart 파일 생성하고 login.dart 페이지의 전체 코드 복사해서
//            붙여넣기 후 각 클래스와 State명을 Register로 변경
// *유솔* : 파이어베이스도 권한 추가해뒀으니 하단 페이지 들어가시면 프로젝트 바로 뜰 거예요! 
// 제가 활용해 보려고 넣은건데 혹시 몰라서 가현님 편집자 권한도 추가해뒀어요~~ (필요하심 쓰시면 돼요)
// https://console.firebase.google.com/ 

// 기록용 : 학교 수업 PPT L15 19페이지부터 연동하면 될듯 

// 기록용 : 학교 수업 L14의 날씨앱은 ..."위치 시스템"인데 필요할 때 활용?, 날시 데이터도 출력됨 

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _emailCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  final _pw2Ctrl = TextEditingController();
  final _auth = AuthService();
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _pwCtrl.dispose();
    _pw2Ctrl.dispose();
    super.dispose();
  }

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  String _message(String code) {
    switch (code) {
      case 'email-already-in-use':
        return '이미 가입된 이메일입니다.';
      case 'invalid-email':
        return '이메일 형식이 올바르지 않습니다.';
      case 'weak-password':
        return '비밀번호는 6자 이상이어야 합니다.';
      default:
        return '회원가입에 실패했습니다.';
    }
  }

  Future<void> _signUp() async {
    if (_pwCtrl.text != _pw2Ctrl.text) {
      _snack('비밀번호가 일치하지 않습니다.');
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _loading = true);
    try {
      await _auth.signUp(_emailCtrl.text.trim(), _pwCtrl.text);
      debugPrint('가입 성공 - 스낵바 호출'); // 확인용
      messenger.showSnackBar(
        const SnackBar(
          content: Text('회원가입에 성공했습니다!'),
          backgroundColor: Colors.blue,
        ),
      );
      navigator.popUntil((r) => r.isFirst);
    } on FirebaseAuthException catch (e) {
      _snack(_message(e.code));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('회원가입')),
    
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.flight_takeoff, size: 56, color: cs.primary),
                const SizedBox(height: 12),
                Text('Medi-Pass 시작하기',
                    textAlign: TextAlign.center,
                    style: tt.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('안전한 여행, 당신의 도우미',
                    textAlign: TextAlign.center, style: tt.bodyMedium),
                const SizedBox(height: 32),
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: '이메일',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _pwCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: '비밀번호 (6자 이상)',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _pw2Ctrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: '비밀번호 확인',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _loading ? null : _signUp,
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('회원가입'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('이미 계정이 있나요? 로그인'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
