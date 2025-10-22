import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherData {
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final bool isDay;

  WeatherData({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.isDay,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      temperature: json["current"]["temperature_2m"].toDouble(),
      feelsLike: json["current"]["apparent_temperature"].toDouble(),
      humidity: json["current"]["relative_humidity_2m"].toInt(),
      windSpeed: json["current"]["wind_speed_10m"].toDouble(),
      isDay: json["current"]["is_day"] == 1,
    );
  }
}

class WeatherApiService {
  Future<WeatherData> getWeather(double lat, double lon) async {
    final url =
        'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon'
        '&current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,is_day'
        '&timezone=auto';

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      return WeatherData.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Lỗi tải dữ liệu thời tiết (${response.statusCode})");
    }
  }
}
