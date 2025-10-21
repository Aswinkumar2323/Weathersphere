import 'package:flutter/material.dart';
import '../repositories/weather_repository.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherRepository repository;

  WeatherProvider({required this.repository});

  Map<String, dynamic>? _weather;
  bool _loading = false;
  String? _error;

  Map<String, dynamic>? get weather => _weather;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchWeather(String city) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _weather = await repository.getWeatherByCity(city);
    } catch (e) {
      _error = e.toString();
    }

    _loading = false;
    notifyListeners();
  }

  void watchWeather(String city) {
    repository.watchWeather(city).listen((data) {
      _weather = data;
      notifyListeners();
    });
  }
}
