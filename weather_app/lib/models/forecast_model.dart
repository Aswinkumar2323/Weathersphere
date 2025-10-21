class Forecast {
  final List<dynamic> hourly;
  final List<dynamic> daily;

  Forecast({required this.hourly, required this.daily});

  factory Forecast.fromJson(Map<String, dynamic> json) {
    return Forecast(
      hourly: json['hourly'],
      daily: json['daily'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'hourly': hourly,
      'daily': daily,
    };
  }
}
