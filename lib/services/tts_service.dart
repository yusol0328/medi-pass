// [담당: 김가현] 기능 ① 오프라인 음성 출력 (flutter_tts)
//
// flutter_tts 는 기기에 내장된 TTS 엔진을 사용한다.
// → 해당 언어 음성 데이터가 기기에 설치돼 있으면 인터넷 없이도 읽어 준다.
// → 설치돼 있지 않으면 isLanguageAvailable 이 false 이므로,
//   출국 전 체크리스트(D-3)에서 "음성 데이터 다운로드"를 안내한다.

import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  TtsService._();
  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  Future<void> _init() async {
    if (_initialized) return;
    await _tts.setSpeechRate(0.45); // 현지 의료진이 알아듣기 쉽게 천천히
    await _tts.setVolume(1.0);
    await _tts.awaitSpeakCompletion(true);
    _initialized = true;
  }

  /// 해당 언어 음성이 기기에서 사용 가능한지 확인
  Future<bool> isAvailable(String locale) async {
    try {
      final result = await _tts.isLanguageAvailable(locale);
      return result == true || result == 1;
    } catch (_) {
      return false;
    }
  }

  /// 문장 목록을 순서대로 읽기
  Future<bool> speakAll(List<String> sentences, String locale) async {
    await _init();
    final mySession = ++_session; // 새로 읽기 시작하면 이전 읽기는 중단
    await _tts.stop();
    final ok = await isAvailable(locale);
    if (!ok) return false;
    await _tts.setLanguage(locale);
    for (final s in sentences) {
      if (mySession != _session) break; // 정지 버튼 / 다른 문장 재생 시 중단
      if (s.trim().isEmpty) continue;
      await _tts.speak(s);
    }
    return true;
  }

  int _session = 0;

  Future<bool> speak(String text, String locale) => speakAll([text], locale);

  Future<void> stop() async {
    _session++;
    await _tts.stop();
  }
}
