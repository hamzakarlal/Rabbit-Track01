import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});
  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final _city = TextEditingController();
  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _weather;

  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    _city.text = p.getString('farm_weather_city') ?? 'Lahore';
    await _fetch();
  }
  Future<void> _fetch() async {
    final city = _city.text.trim();
    if (city.isEmpty) return;
    setState(() { _loading = true; _error = null; });
    try {
      final geo = await http.get(Uri.https('geocoding-api.open-meteo.com', '/v1/search', {'name': city, 'count': '1', 'language': 'en', 'format': 'json'})).timeout(const Duration(seconds: 12));
      if (geo.statusCode != 200) throw Exception('Location service unavailable');
      final locations = (jsonDecode(geo.body)['results'] as List?) ?? [];
      if (locations.isEmpty) throw Exception('City not found. Check the spelling and try again.');
      final place = locations.first as Map<String, dynamic>;
      final response = await http.get(Uri.https('api.open-meteo.com', '/v1/forecast', {'latitude': '${place['latitude']}', 'longitude': '${place['longitude']}', 'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,wind_speed_10m', 'timezone': 'auto'})).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) throw Exception('Weather service unavailable');
      final current = jsonDecode(response.body)['current'] as Map<String, dynamic>;
      final prefs = await SharedPreferences.getInstance(); await prefs.setString('farm_weather_city', city);
      if (mounted) setState(() { _weather = {...current, 'place': '${place['name']}, ${place['country'] ?? ''}'}; _loading = false; });
    } catch (e) { if (mounted) setState(() { _error = e.toString().replaceFirst('Exception: ', ''); _loading = false; }); }
  }
  @override
  void dispose() { _city.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Farm Weather')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Check current conditions near your farm. Weather is provided by Open-Meteo.', style: TextStyle(fontSize: 15)),
      const SizedBox(height: 18),
      Row(children: [Expanded(child: TextField(controller: _city, textInputAction: TextInputAction.search, onSubmitted: (_) => _fetch(), decoration: const InputDecoration(labelText: 'City', prefixIcon: Icon(Icons.location_city)))), const SizedBox(width: 8), IconButton.filled(onPressed: _loading ? null : _fetch, icon: const Icon(Icons.search))]),
      const SizedBox(height: 20),
      if (_loading) const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator())),
      if (_error != null) Card(child: Padding(padding: const EdgeInsets.all(16), child: Text('Unable to load weather: $_error'))),
      if (_weather case final w?) Card(child: Padding(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${w['place']}', style: Theme.of(context).textTheme.titleLarge),
        Text('${w['temperature_2m']} °C', style: Theme.of(context).textTheme.displayMedium),
        Text('Feels like ${w['apparent_temperature']} °C'),
        const Divider(height: 28),
        Text('Humidity: ${w['relative_humidity_2m']}%'),
        Text('Wind speed: ${w['wind_speed_10m']} km/h'),
      ]))),
      const SizedBox(height: 12),
      const Text('Current conditions are informational and may change. Check local guidance for animal care decisions.'),
    ]),
  );
}
