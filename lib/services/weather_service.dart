  // [담당: 유유솔] 날씨 연동
  // 현재 탭 : OpenWeatherMap을 이용한 api 키 활용 

import 'dart:convert';
import 'package:http/http.dart' as http;

class CountryWeather {
  final int tempC;
  final String description;
  final int weatherId;
  final DateTime fetchedAt;

  const CountryWeather({
    required this.tempC,
    required this.description,
    required this.weatherId,
    required this.fetchedAt,
  });

  String get formattedTime {
    final h = fetchedAt.hour.toString().padLeft(2, '0');
    final m = fetchedAt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

class WeatherService {
  static const String _apiKey = '652253ee788eb3c959903e9dd9ff50db';

  static const Map<String, ({String cityKo, double lat, double lon})> _coordsByCountry = {
    'JP': (cityKo: '도쿄', lat: 35.6762, lon: 139.6503),
    'CN': (cityKo: '베이징', lat: 39.9042, lon: 116.4074),
    'VN': (cityKo: '하노이', lat: 21.0285, lon: 105.8542),
    'TH': (cityKo: '방콕', lat: 13.7563, lon: 100.5018),
    'PH': (cityKo: '마닐라', lat: 14.5995, lon: 120.9842),
    'US': (cityKo: '뉴욕', lat: 40.7128, lon: -74.0060),
  };

  static String? cityNameFor(String countryCode) => _coordsByCountry[countryCode]?.cityKo;

  static Future<CountryWeather?> fetchByCountryCode(String countryCode) async {
    final target = _coordsByCountry[countryCode];
    if (target == null) return null;

    final uri = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather'
      '?lat=${target.lat}&lon=${target.lon}&appid=${_apiKey.trim()}&units=metric&lang=kr',
    );

    try {
      final response = await http.get(uri);
      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final mainMap = data['main'] as Map<String, dynamic>;
      final weatherList = data['weather'] as List<dynamic>;
      final first = weatherList.first as Map<String, dynamic>;

      final num temp = mainMap['temp'] as num;
      return CountryWeather(
        tempC: temp.round(),
        description: (first['description'] as String?) ?? '',
        weatherId: (first['id'] as int?) ?? 800,
        fetchedAt: DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }
}