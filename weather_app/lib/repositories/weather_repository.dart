import '../services/api_service.dart';
import '../services/firestore_service.dart';

class WeatherRepository {
  final ApiService apiService;
  final FirestoreService firestoreService;

  WeatherRepository({
    required this.apiService,
    required this.firestoreService,
  });

  /// Fetch current weather by city and cache it
  Future<Map<String, dynamic>> getWeatherByCity(String city) async {
    try {
      final weatherData = await apiService.fetchWeatherByCity(city);
      await firestoreService.saveWeather(city, weatherData);
      return weatherData;
    } catch (e) {
      // fallback to cache
      final snapshot = await firestoreService.getWeather(city).first;
      if (snapshot != null) return snapshot['weather'] as Map<String, dynamic>;
      rethrow;
    }
  }

  /// Fetch current weather by coordinates and cache as 'current_location'
  Future<Map<String, dynamic>> getWeatherByLocation(double lat, double lon) async {
    try {
      final weatherData = await apiService.fetchWeatherByLocation(lat, lon);
      await firestoreService.saveWeather('current_location', weatherData);
      return weatherData;
    } catch (e) {
      final snapshot = await firestoreService.getWeather('current_location').first;
      if (snapshot != null) return snapshot['weather'] as Map<String, dynamic>;
      rethrow;
    }
  }

  /// Get 7-day forecast by coordinates
  Future<List<Map<String, dynamic>>> getWeeklyForecastByLocation(double lat, double lon) async {
    final forecastData = await apiService.fetchWeeklyForecast(lat, lon);
    return forecastData;
  }

  /// Get 7-day forecast by city
  Future<List<Map<String, dynamic>>> getWeeklyForecastByCity(String city) async {
    final forecastData = await apiService.fetchWeeklyForecastByCity(city);
    return forecastData;
  }

  /// Stream cached weather docs from Firestore
  Stream<Map<String, dynamic>?> watchWeather(String city) {
    return firestoreService.getWeather(city);
  }
}
