import 'dart:convert';
import 'package:http/http.dart' as http;

/// ApiService for Weatherbit (hard-coded API key)
class ApiService {
  final String baseUrl = 'https://api.weatherbit.io/v2.0';
  final String apiKey = '23fa2fe6835947cfb5c95748da6cc3c3';

  /// Fetch current weather by city name
  Future<Map<String, dynamic>> fetchWeatherByCity(String city) async {
    final url = Uri.parse('$baseUrl/current?city=$city&key=$apiKey&units=M');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['data'][0] as Map<String, dynamic>;
    } else {
      throw Exception('Failed to fetch weather: ${response.body}');
    }
  }

  /// Fetch current weather by lat/lon
  Future<Map<String, dynamic>> fetchWeatherByLocation(double lat, double lon) async {
    final url = Uri.parse('$baseUrl/current?lat=$lat&lon=$lon&key=$apiKey&units=M');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['data'][0] as Map<String, dynamic>;
    } else {
      throw Exception('Failed to fetch weather by location: ${response.body}');
    }
  }

  /// Fetch 7-day forecast by lat/lon
  Future<List<Map<String, dynamic>>> fetchWeeklyForecast(double lat, double lon) async {
    final url = Uri.parse('$baseUrl/forecast/daily?lat=$lat&lon=$lon&days=7&key=$apiKey&units=M');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return List<Map<String, dynamic>>.from(data['data']);
    } else {
      throw Exception('Failed to fetch 7-day forecast: ${response.body}');
    }
  }

  /// Fetch 7-day forecast by city name
  Future<List<Map<String, dynamic>>> fetchWeeklyForecastByCity(String city) async {
    final url = Uri.parse('$baseUrl/forecast/daily?city=$city&days=7&key=$apiKey&units=M');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return List<Map<String, dynamic>>.from(data['data']);
    } else {
      throw Exception('Failed to fetch forecast by city: ${response.body}');
    }
  }
}
