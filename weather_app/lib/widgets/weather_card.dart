import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import 'package:cached_network_image/cached_network_image.dart';

class WeatherCard extends StatelessWidget {
  final Weather weather;

  WeatherCard({required this.weather});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(16),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(weather.cityName, style: TextStyle(fontSize: 24)),
            SizedBox(height: 8),
            CachedNetworkImage(
              imageUrl: 'http://openweathermap.org/img/wn/${weather.icon}@2x.png',
              width: 100,
              height: 100,
            ),
            Text("${weather.temp} °C"),
            Text("Humidity: ${weather.humidity}%"),
            Text("Wind: ${weather.windSpeed} m/s"),
            Text(weather.description),
          ],
        ),
      ),
    );
  }
}
