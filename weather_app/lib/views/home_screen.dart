import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import '../theme_provider.dart'; // import ThemeProvider

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WeatherProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Weatherbit Firestore'),
        actions: [
          Row(
            children: [
              const Icon(Icons.light_mode),
              Switch(
                value: themeProvider.isDarkMode,
                onChanged: (value) {
                  themeProvider.toggleTheme(value);
                },
              ),
              const Icon(Icons.dark_mode),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Enter city',
                suffixIcon: IconButton(
                  icon: Icon(Icons.search),
                  onPressed: () {
                    provider.fetchWeather(_controller.text);
                  },
                ),
              ),
            ),
            SizedBox(height: 20),
            provider.loading
                ? CircularProgressIndicator()
                : provider.error != null
                    ? Text('Error: ${provider.error}')
                    : provider.weather != null
                        ? Column(
                            children: [
                              Text('City: ${provider.weather!['city_name']}'),
                              Text(
                                  'Temperature: ${provider.weather!['temp']} °C'),
                              Text(
                                  'Weather: ${provider.weather!['weather']['description']}'),
                            ],
                          )
                        : Text('Search a city'),
          ],
        ),
      ),
    );
  }
}
