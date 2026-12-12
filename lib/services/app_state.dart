// [담당: 유유솔] 앱 전체 상태 관리 + 기기 저장 (shared_preferences)
//
// 모든 데이터를 기기 안에 저장하므로 비행기 모드(오프라인)에서도 그대로 동작한다.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/countries.dart';
import '../models/trip.dart';
import '../models/user_profile.dart';

/// [개인정보동의 안내] 동의문 내용을 바꾸면 이 값을 올려서 다시 동의를 받는다
const kHealthConsentVersion = '1';

class AppState extends ChangeNotifier {
  static const _kProfile = 'profile';
  static const _kTrip = 'trip';

  // [개인정보동의 안내]
  static const _kConsentAt = 'health_consent_at';
  static const _kConsentVer = 'health_consent_ver';

  String? healthConsentAt;
  String? healthConsentVersion;
  bool get hasHealthConsent => healthConsentVersion == kHealthConsentVersion;

  // 이어서 다른 파일
  UserProfile? profile;
  Trip? trip;
  bool loaded = false;

  bool get onboarded => profile != null;

  /// 현재 설정된 국가 (여행 일정이 없으면 null)
  CountryInfo? get country =>
      trip == null ? null : kCountries[trip!.countryCode];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final p = prefs.getString(_kProfile);
    final t = prefs.getString(_kTrip);
    if (p != null) profile = UserProfile.fromJson(jsonDecode(p));
    if (t != null) trip = Trip.fromJson(jsonDecode(t));

    healthConsentAt = prefs.getString(_kConsentAt);
    healthConsentVersion = prefs.getString(_kConsentVer); //[개인정보동의 안내 추가]

    loaded = true;
    notifyListeners();
  }

  Future<void> saveHealthConsent() async {
    healthConsentAt = DateTime.now().toIso8601String();
    healthConsentVersion = kHealthConsentVersion;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kConsentAt, healthConsentAt!);
    await prefs.setString(_kConsentVer, healthConsentVersion!);
    notifyListeners();
  } //[개인정보 동의] - 저장 메서드 추가

  Future<void> saveProfile(UserProfile p) async {
    profile = p;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kProfile, jsonEncode(p.toJson()));
    notifyListeners();
  }

  Future<void> saveTrip(Trip? t) async {
    trip = t;
    final prefs = await SharedPreferences.getInstance();
    if (t == null) {
      await prefs.remove(_kTrip);
    } else {
      await prefs.setString(_kTrip, jsonEncode(t.toJson()));
    }
    notifyListeners();
  }

  Future<void> toggleCheck(String itemId, bool value) async {
    if (trip == null) return;
    trip!.checked[itemId] = value;
    await saveTrip(trip);
  }

  Future<void> resetAll() async {
    healthConsentAt = null; // 추가 [ 개인정보 동의]
    healthConsentVersion = null; // 추가 [개인정보동의]

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    profile = null;
    trip = null;
    notifyListeners();
  }
}
