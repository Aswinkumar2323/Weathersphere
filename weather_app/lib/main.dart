import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:weather_icons/weather_icons.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'views/home_screen.dart';
import 'theme_provider.dart';
import 'services/api_service.dart';
import 'repositories/weather_repository.dart';
import 'services/firestore_service.dart';
import 'widgets/weekly_forecast.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const WeatherApp(),
    ),
  );
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'WeatherSphere',
          debugShowCheckedModeBanner: false,
          themeMode: themeProvider.themeMode,
          theme: MyThemes.lightTheme,
          darkTheme: MyThemes.darkTheme,
          home: const WeatherHome(),
        );
      },
    );
  }
}

class WeatherHome extends StatefulWidget {
  const WeatherHome({super.key});

  @override
  State<WeatherHome> createState() => _WeatherHomeState();
}

class _WeatherHomeState extends State<WeatherHome> {
  final TextEditingController _controller = TextEditingController();
  final repository = WeatherRepository(
    apiService: ApiService(),
    firestoreService: FirestoreService(),
  );

  Map<String, dynamic>? weatherData;
  List<Map<String, dynamic>>? weeklyForecast;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchWeatherByLocation();
  }

  Future<void> _fetchWeatherByLocation() async {
    setState(() => isLoading = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw Exception('Location services are disabled.');

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied.');
        }
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied.');
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final data = await repository.getWeatherByLocation(
        position.latitude,
        position.longitude,
      );

      final forecast = await repository.getWeeklyForecastByLocation(
        position.latitude,
        position.longitude,
      );

      setState(() {
        weatherData = data;
        weeklyForecast = forecast;
      });
    } catch (e) {
      debugPrint('❌ Error fetching location weather: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _fetchWeatherByCity() async {
    if (_controller.text.trim().isEmpty) return;
    setState(() => isLoading = true);

    try {
      final data = await repository.getWeatherByCity(_controller.text.trim());
      final forecast =
          await repository.getWeeklyForecastByCity(_controller.text.trim());

      setState(() {
        weatherData = data;
        weeklyForecast = forecast;
      });
    } catch (e) {
      debugPrint('❌ Error fetching city weather: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  IconData _getWeatherIcon(String description) {
    description = description.toLowerCase();
    if (description.contains('cloud')) return WeatherIcons.cloud;
    if (description.contains('rain')) return WeatherIcons.rain;
    if (description.contains('clear')) return WeatherIcons.day_sunny;
    if (description.contains('snow')) return WeatherIcons.snow;
    if (description.contains('storm')) return WeatherIcons.thunderstorm;
    return WeatherIcons.cloudy;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Weather App"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _fetchWeatherByLocation,
          ),
          Row(
            children: [
              const Icon(Icons.light_mode, size: 18),
              Switch(
                value: themeProvider.isDarkMode,
                onChanged: (value) {
                  themeProvider.toggleTheme(value);
                },
              ),
              const Icon(Icons.dark_mode, size: 18),
              const SizedBox(width: 8),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Search city...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _fetchWeatherByCity,
                ),
              ),
              onSubmitted: (_) => _fetchWeatherByCity(),
            ),
            const SizedBox(height: 20),
            if (isLoading)
              const Expanded(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (weatherData != null)
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          BoxedIcon(
                            _getWeatherIcon(
                              weatherData!['weather']['description'],
                            ),
                            size: 64,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '${weatherData!['city_name']}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${weatherData!['temp']}°C',
                            style: const TextStyle(fontSize: 40),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            weatherData!['weather']['description'],
                            style: const TextStyle(fontSize: 20),
                          ),
                          const SizedBox(height: 20),
                          if (weeklyForecast != null)
                            WeeklyForecast(forecast: weeklyForecast!),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              const Expanded(
                child: Center(child: Text('No weather data yet')),
              ),
          ],
        ),
      ),
    );
  }
}
