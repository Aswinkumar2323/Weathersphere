class Weather {
  final String cityName;
  final double temp;
  final int humidity;
  final double windSpeed;
  final String description;
  final String icon;

  Weather({
    required this.cityName,
    required this.temp,
    required this.humidity,
    required this.windSpeed,
    required this.description,
    required this.icon,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: json['name'],
      temp: json['main']['temp'].toDouble(),
      humidity: json['main']['humidity'],
      windSpeed: json['wind']['speed'].toDouble(),
      description: json['weather'][0]['description'],
      icon: json['weather'][0]['icon'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'cityName': cityName,
      'temp': temp,
      'humidity': humidity,
      'windSpeed': windSpeed,
      'description': description,
      'icon': icon,
    };
  }
}
