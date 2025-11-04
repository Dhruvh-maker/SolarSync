import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:solarsync/Services/supabase_config.dart';

class WeatherService {
  static const String _apiKey = 'ee2251b47843552ad77db492eda4b2f7';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  /// Fetch current weather data
  static Future<Map<String, dynamic>> getCurrentWeather(
    double latitude,
    double longitude,
  ) async {
    final url = Uri.parse(
      '$_baseUrl/weather?lat=$latitude&lon=$longitude&appid=$_apiKey&units=metric',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load weather data');
    }
  }

  /// Fetch solar radiation data (requires paid plan)
  static Future<double> getSolarIrradiance(
    double latitude,
    double longitude,
  ) async {
    final url = Uri.parse(
      '$_baseUrl/solar_radiation?lat=$latitude&lon=$longitude&appid=$_apiKey',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['irradiance'] as num).toDouble();
    } else {
      // Fallback: estimate from cloud cover and time
      final weather = await getCurrentWeather(latitude, longitude);
      return _estimateIrradiance(weather);
    }
  }

  /// Estimate irradiance from weather data
  static double _estimateIrradiance(Map<String, dynamic> weather) {
    final cloudCover = (weather['clouds']['all'] as num).toDouble();
    final hour = DateTime.now().hour;

    // Base irradiance based on time of day (simplified)
    double baseIrradiance = 0;
    if (hour >= 6 && hour <= 18) {
      // Peak at noon (12:00)
      final hoursFromNoon = (hour - 12).abs();
      baseIrradiance = 1000 * (1 - (hoursFromNoon / 6));
    }

    // Reduce by cloud cover
    final cloudFactor = 1 - (cloudCover / 100 * 0.75);

    return baseIrradiance * cloudFactor;
  }

  /// Save weather data to Supabase
  static Future<void> saveWeatherData(
    String panelId,
    double latitude,
    double longitude,
  ) async {
    final weather = await getCurrentWeather(latitude, longitude);
    final irradiance = await getSolarIrradiance(latitude, longitude);

    // Parse weather data
    final temp = (weather['main']['temp'] as num).toDouble();
    final humidity = (weather['main']['humidity'] as num).toDouble();
    final cloudCover = (weather['clouds']['all'] as num).toDouble();
    final windSpeed = (weather['wind']['speed'] as num).toDouble();
    final condition = weather['weather'][0]['description'] as String;

    final sunrise = DateTime.fromMillisecondsSinceEpoch(
      weather['sys']['sunrise'] * 1000,
    );
    final sunset = DateTime.fromMillisecondsSinceEpoch(
      weather['sys']['sunset'] * 1000,
    );

    // Insert into Supabase
    await SupabaseConfig.client.from('weather_data').insert({
      'panel_id': panelId,
      'temperature': temp,
      'humidity': humidity,
      'cloud_cover': cloudCover,
      'wind_speed': windSpeed,
      'weather_condition': condition,
      'sunrise': sunrise.toIso8601String(),
      'sunset': sunset.toIso8601String(),
      'timestamp': DateTime.now().toIso8601String(),
    });
  }
}
