  // [담당: 유유솔] 로그인 시스템 
  // 현재 탭 : firebase 로그인 및 회원가입 서비스 관리
  

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart'; // debugPrint

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  // 회원가입+일반 설정 문서 생성
  Future<void> signUp(String email, String password) async {
  final cred = await _auth.createUserWithEmailAndPassword(
      email: email, password: password);
  try {
    await _db
        .collection('users')
        .doc(cred.user!.uid)
        .set({
          'language': 'ko',
          'notificationsOn': true,
          'createdAt': FieldValue.serverTimestamp(),
        })
        .timeout(const Duration(seconds: 8));
  } catch (e) {
    // 설정 문서는 나중에 다시 만들 수 있으므로 가입은 성공 처리
    debugPrint('설정 문서 저장 실패: $e');
  }
}

  Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> signOut() => _auth.signOut();

  // 회원삭제: 재인증 -> Firestore 데이터 삭제 ->  계정 삭제 순서
  Future<void> deleteAccount(String password) async {
    final user = _auth.currentUser!;
    final cred = EmailAuthProvider.credential(
      email: user.email!, password: password);
    await user.reauthenticateWithCredential(cred);

    await _db.collection('users').doc(user.uid).delete();
    await user.delete();
  }
}