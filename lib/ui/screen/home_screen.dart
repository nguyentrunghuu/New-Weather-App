import 'package:flutter/material.dart';
import '../../data/weather_api_service.dart';
import '../widget/search_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherApiService api = WeatherApiService();

  bool _loading = false;
  String? _error;
  WeatherData? _weather;
  String _cityName = "Hà Nội";

  @override
  void initState() {
    super.initState();
    _loadWeatherFromCoords("Hà Nội", 21.03, 105.83);
  }

  Future<void> _loadWeatherFromCoords(String city, double lat, double lon) async {
    setState(() {
      _loading = true;
      _error = null;
      _cityName = city;
    });

    try {
      final data = await api.getWeather(lat, lon);
      setState(() => _weather = data);
    } catch (e) {
      setState(() => _error = "Không thể tải dữ liệu: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF36D1DC), Color(0xFF5B86E5)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          title: Text('Thời tiết - $_cityName'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
        ),
        body: SafeArea(
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    16,
                    12,
                    16,
                    16 + MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomSearchBar(
                          onCitySelected: (city, lat, lon) =>
                              _loadWeatherFromCoords(city, lat, lon),
                        ),
                        const SizedBox(height: 20),
                        if (_loading)
                          const CircularProgressIndicator(color: Colors.white),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 24),
                            child: Text(
                              _error!,
                              style: const TextStyle(color: Colors.white, fontSize: 18),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        if (!_loading && _error == null && _weather != null)
                          _WeatherContent(weather: _weather!),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _WeatherContent extends StatelessWidget {
  final WeatherData weather;
  const _WeatherContent({required this.weather});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 24),
        Text(
          '${weather.temperature.toStringAsFixed(1)}°C',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 56,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Cảm giác: ${weather.feelsLike.toStringAsFixed(1)}°C',
          style: const TextStyle(color: Colors.white70, fontSize: 18),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _StatCard(title: 'Độ ẩm', value: '${weather.humidity}%'),
            _StatCard(title: 'Gió', value: '${weather.windSpeed.toStringAsFixed(1)} km/h'),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          weather.isDay ? '🌞 Ban ngày' : '🌙 Ban đêm',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;

  const _StatCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
