import 'package:flutter/material.dart';
import 'package:weather_icons/weather_icons.dart';
import 'package:intl/intl.dart';
import 'package:liquid_glass_ui/liquid_glass_ui.dart';

class WeeklyForecast extends StatelessWidget {
  final List<Map<String, dynamic>> forecast;

  const WeeklyForecast({super.key, required this.forecast});

  IconData _getWeatherIcon(String description) {
    description = description.toLowerCase();
    if (description.contains('cloud')) return WeatherIcons.cloud;
    if (description.contains('rain')) return WeatherIcons.rain;
    if (description.contains('clear')) return WeatherIcons.day_sunny;
    if (description.contains('snow')) return WeatherIcons.snow;
    if (description.contains('storm')) return WeatherIcons.thunderstorm;
    return WeatherIcons.cloudy;
  }

  String _getDayLabel(String dateString, int index) {
    try {
      final today = DateTime.now();
      final date = DateTime.parse(dateString).toLocal();
      final difference = date
          .difference(DateTime(today.year, today.month, today.day))
          .inDays;

      if (difference == 0) return "Today";
      if (difference == 1) return "Tomorrow";
      return DateFormat('EEEE').format(date);
    } catch (_) {
      if (index == 0) return "Today";
      if (index == 1) return "Tomorrow";
      return "Day ${index + 1}";
    }
  }

  List<Map<String, dynamic>> _uniqueDailyForecasts() {
    final Map<String, Map<String, dynamic>> uniqueDays = {};
    for (var day in forecast) {
      final dateKey = day['datetime']?.toString().split('T').first ?? '';
      if (!uniqueDays.containsKey(dateKey)) {
        uniqueDays[dateKey] = day;
      }
    }
    return uniqueDays.values.toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredForecast = _uniqueDailyForecasts();
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final cardWidth = isMobile ? screenWidth * 0.35 : 150.0;
    final fontScale = isMobile ? 0.9 : 1.0;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: SizedBox(
        height: isMobile ? 180 : 200,
        child: ListView.builder(
          physics: const BouncingScrollPhysics(),
          scrollDirection: Axis.horizontal,
          itemCount: filteredForecast.length,
          itemBuilder: (context, index) {
            final day = filteredForecast[index];
            final dateString = day['datetime'].toString();
            final temp = day['temp']?.toString() ?? "--";
            final description = day['weather']?['description'] ?? "Unknown";
            final icon = _getWeatherIcon(description);
            final dayLabel = _getDayLabel(dateString, index);

            return TweenAnimationBuilder(
              duration: Duration(milliseconds: 400 + (index * 120)),
              tween: Tween<double>(begin: 0, end: 1),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, (1 - value) * 30),
                    child: child,
                  ),
                );
              },
              child: Container(
                width: cardWidth,
                margin:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                child: LiquidGlassContainer(
                  blur: 15,
                   borderRadius: BorderRadius.circular(16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? Colors.white.withOpacity(0.05)
                          : Colors.white.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            dayLabel,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16 * fontScale,
                              color: isDarkMode ? Colors.white : Colors.black87,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 6),
                        BoxedIcon(
                          icon,
                          size: isMobile ? 40 : 48,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                        const SizedBox(height: 6),
                        Flexible(
                          child: Text(
                            '$temp°C',
                            style: TextStyle(
                              fontSize: 18 * fontScale,
                              fontWeight: FontWeight.w600,
                              color: isDarkMode ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Flexible(
                          child: Text(
                            description,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12 * fontScale,
                              color:
                                  isDarkMode ? Colors.white70 : Colors.grey[800],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
