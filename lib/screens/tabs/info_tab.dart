// [담당: 김가현 & 유유솔] 정보 탭 - 목적지 안전·기후·감염병 브리핑 (01 통합)
//김가현
  // 대사관 공지·날씨·감염병 정보처럼 흩어진 정보를 국가별 한 화면에 모아 보여 주고,
  // 내 건강 프로필에 해당하는 맞춤 경보를 맨 위에 띄운다.
  //
  // [피드백 반영 - 김가현] 정보 최신성: 국가별 출처 + 갱신일 표시 (화면 구성은 그대로)

//유유솔
  // 날씨 표시 카드 추가 

import 'package:flutter/material.dart';

import '../../data/countries.dart';
import '../../services/alert_service.dart';
import '../../services/app_state.dart';
import '../../services/weather_service.dart';
import '../../theme.dart';
import '../../widgets/advisory_card.dart' show SourceFooter;
import 'home_tab.dart' show AlertTile;

class InfoTab extends StatefulWidget {
  final AppState state;
  const InfoTab({super.key, required this.state});

  @override
  State<InfoTab> createState() => _InfoTabState();
}

class _InfoTabState extends State<InfoTab> {
  String? _code;
  final Map<String, CountryWeather> _weatherCache = {};
  final Set<String> _loadingCodes = {};

  @override
  void initState() {
    super.initState();
    final initialCode =
        _code ?? widget.state.trip?.countryCode ?? kCountries.keys.first;
    _loadWeather(initialCode);
  }

  Future<void> _loadWeather(String code) async {
    if (_weatherCache.containsKey(code) || _loadingCodes.contains(code)) return;

    setState(() => _loadingCodes.add(code));
    try {
      final weather = await WeatherService.fetchByCountryCode(code);
      if (!mounted) return;
      setState(() {
        _loadingCodes.remove(code);
        if (weather != null) {
          _weatherCache[code] = weather;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingCodes.remove(code));
    }
  }

  @override
  Widget build(BuildContext context) {
    final code =
        _code ?? widget.state.trip?.countryCode ?? kCountries.keys.first;
    final c = kCountries[code]!;
    final profile = widget.state.profile;
    final alerts =
        profile != null ? AlertService.build(profile, c) : <PersonalAlert>[];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('국가 정보',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: kCountries.values.map((x) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text('${x.flag} ${x.nameKo}'),
                  selected: x.code == code,
                  onSelected: (_) {
                    setState(() => _code = x.code);
                    _loadWeather(x.code);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          color: AppColors.primaryLight,
          child: Row(children: [
            Text(c.flag, style: const TextStyle(fontSize: 40)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.nameKo,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800)),
                    Text(
                        '구급 ${c.ambulance} · 경찰 ${c.police} · 언어 ${c.langNameKo}'),
                  ]),
            ),
          ]),
        ),
        const SizedBox(height: 10),
        _weatherBanner(
            c, _weatherCache[c.code], _loadingCodes.contains(c.code)),
        if (alerts.isNotEmpty) ...[
          const SectionTitle('🔔 나에게 해당하는 경보'),
          ...alerts.map((a) => AlertTile(alert: a)),
        ],
        _section('🛡️ 안전 정보', c.safety),
        _climateSection(c),
        _section('🦠 감염병·보건 정보', c.health),
        const SizedBox(height: 8),
        SourceFooter(countryCode: c.code),
        const SizedBox(height: 6),
        const Text(
          '※ 앱에 저장된 예시 정보로 오프라인에서도 볼 수 있습니다.\n'
          '   최신 여행경보 단계는 외교부 해외안전여행(0404.go.kr)에서 확인하세요.',
          style: TextStyle(fontSize: 12, color: Colors.black45),
        ),
      ],
    );
  }

  Widget _section(String title, List<String> lines) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: lines
                .map((l) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text('•  $l', style: const TextStyle(height: 1.4)),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _climateSection(CountryInfo c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('🌦️ 기후 정보'),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: c.climate
                .map(
                  (l) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text('•  $l', style: const TextStyle(height: 1.4)),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _weatherBanner(
      CountryInfo c, CountryWeather? weather, bool isLoading) {
    if (isLoading && weather == null) {
      return const SectionCard(
        child: Text(
          '실시간 날씨 정보를 불러오는 중입니다...',
          style: TextStyle(fontSize: 13, color: Colors.black54),
        ),
      );
    }

    if (weather == null) {
      return const SizedBox.shrink();
    }

    final cityKo = WeatherService.cityNameFor(c.code) ?? c.nameKo;

    return SectionCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              '🌤️ $cityKo 실시간 날씨 · ${weather.description}',
              style: const TextStyle(fontWeight: FontWeight.w700),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${weather.tempC}\u2103 (${weather.formattedTime})',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}