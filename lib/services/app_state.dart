// [담당: 유유솔] 앱 전체 상태 관리 + 기기 저장 (flutter_secure_storage)
//
// 모든 데이터를 기기 안에 암호화해서 저장하므로(iOS 키체인 / Android Keystore)
// 비행기 모드(오프라인)에서도 그대로 동작한다.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../data/countries.dart';
import '../models/trip.dart';
import '../models/user_profile.dart';

/// [개인정보동의 안내] 동의문 내용을 바꾸면 이 값을 올려서 다시 동의를 받는다
const kHealthConsentVersion = '1';

class AppState extends ChangeNotifier {
  static const _storage = FlutterSecureStorage();

  static const _kProfile = 'profile';
  static const _kTrip = 'trip';

  // [개인정보동의 안내]
  static const _kConsentAt = 'health_consent_at';
  static const _kConsentVer = 'health_consent_ver';

  String? healthConsentAt;
  String? healthConsentVersion;
  bool get hasHealthConsent => healthConsentVersion == kHealthConsentVersion;

  UserProfile? profile;
  Trip? trip;
  bool loaded = false;

  bool get onboarded => profile != null;

  /// 현재 설정된 국가 (여행 일정이 없으면 null)
  CountryInfo? get country =>
      trip == null ? null : kCountries[trip!.countryCode];

  Future<void> load() async {
    final p = await _storage.read(key: _kProfile);
    final t = await _storage.read(key: _kTrip);
    if (p != null) profile = UserProfile.fromJson(jsonDecode(p));
    if (t != null) trip = Trip.fromJson(jsonDecode(t));

    healthConsentAt = await _storage.read(key: _kConsentAt);
    healthConsentVersion = await _storage.read(key: _kConsentVer);

    loaded = true;
    notifyListeners();
  }

  Future<void> saveHealthConsent() async {
    healthConsentAt = DateTime.now().toIso8601String();
    healthConsentVersion = kHealthConsentVersion;
    await _storage.write(key: _kConsentAt, value: healthConsentAt!);
    await _storage.write(key: _kConsentVer, value: healthConsentVersion!);
    notifyListeners();
  }

  Future<void> saveProfile(UserProfile p) async {
    profile = p;
    await _storage.write(key: _kProfile, value: jsonEncode(p.toJson()));
    notifyListeners();
  }

  Future<void> saveTrip(Trip? t) async {
    trip = t;
    if (t == null) {
      await _storage.delete(key: _kTrip);
    } else {
      await _storage.write(key: _kTrip, value: jsonEncode(t.toJson()));
    }
    notifyListeners();
  }

  Future<void> toggleCheck(String itemId, bool value) async {
    if (trip == null) return;
    trip!.checked[itemId] = value;
    await saveTrip(trip);
  }

  Future<void> resetAll() async {
    healthConsentAt = null;
    healthConsentVersion = null;
    await _storage.deleteAll();
    profile = null;
    trip = null;
    notifyListeners();
  }

  bool _isCustom(String id) => id.startsWith('custom_');

  Future<void> deleteItem(String id) async {
    final t = trip;
    if (t == null) return;
    if (_isCustom(id)) {
      t.customItems.removeWhere((m) => m['id'] == id);
    } else {
      t.hidden.add(id);
    }
    t.checked.remove(id);
    await saveTrip(t);
  }

  Future<void> editItem(String id,
      {required String title, required int dueDay}) async {
    final t = trip;
    if (t == null) return;
    if (_isCustom(id)) {
      final m = t.customItems.firstWhere((m) => m['id'] == id);
      m['title'] = title;
      m['dueDay'] = dueDay;
    } else {
      t.titleOverrides[id] = title;
      t.dueOverrides[id] = dueDay;
    }
    await saveTrip(t);
  }

  Future<void> addCustomItem(String title, int dueDay) async {
    final t = trip;
    if (t == null) return;
    t.customItems.add({
      'id': 'custom_${DateTime.now().millisecondsSinceEpoch}',
      'title': title,
      'dueDay': dueDay,
    });
    await saveTrip(t);
  }

  /// 삭제한 기본 항목 전부 복구
  Future<void> restoreHidden() async {
    final t = trip;
    if (t == null || t.hidden.isEmpty) return;
    t.hidden.clear();
    await saveTrip(t);
  }
}
