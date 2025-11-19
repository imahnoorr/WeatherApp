import 'dart:convert';

class ForecastData {
  final DateTime date;
  final double minTemp;
  final double maxTemp;
  final String description;
  final String iconCode;

  ForecastData({
    required this.date,
    required this.minTemp,
    required this.maxTemp,
    required this.description,
    required this.iconCode,
  });

  factory ForecastData.fromJson(Map<String, dynamic> json) {
    return ForecastData(
      date: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
      minTemp: (json['main']['temp_min'] as num).toDouble(),
      maxTemp: (json['main']['temp_max'] as num).toDouble(),
      description: json['weather'][0]['description'],
      iconCode: json['weather'][0]['icon'],
    );
  }
}

class ForecastResponse {
  final List<ForecastData> forecastList;

  ForecastResponse({required this.forecastList});

  factory ForecastResponse.fromJson(Map<String, dynamic> json) {
    List<ForecastData> forecasts = [];

    // Take unique days from the forecast list (API returns 3-hour intervals)
    Map<String, ForecastData> dailyForecasts = {};

    for (var item in json['list']) {
      final forecast = ForecastData.fromJson(item);
      final dateKey = '${forecast.date.year}-${forecast.date.month}-${forecast.date.day}';

      // Only add if we don't have this day yet, or update min/max temps
      if (!dailyForecasts.containsKey(dateKey)) {
        dailyForecasts[dateKey] = forecast;
      } else {
        final existing = dailyForecasts[dateKey]!;
        // Update min temperature if current is lower
        if (forecast.minTemp < existing.minTemp) {
          dailyForecasts[dateKey] = ForecastData(
            date: existing.date,
            minTemp: forecast.minTemp,
            maxTemp: existing.maxTemp,
            description: existing.description,
            iconCode: existing.iconCode,
          );
        }
        // Update max temperature if current is higher
        if (forecast.maxTemp > existing.maxTemp) {
          dailyForecasts[dateKey] = ForecastData(
            date: existing.date,
            minTemp: existing.minTemp,
            maxTemp: forecast.maxTemp,
            description: existing.description,
            iconCode: existing.iconCode,
          );
        }
      }
    }

    // Convert to list, sort by date, and take first 3 days
    forecasts = dailyForecasts.values.toList();
    forecasts.sort((a, b) => a.date.compareTo(b.date));

    return ForecastResponse(
      forecastList: forecasts.length >= 3 ? forecasts.sublist(0, 3) : forecasts,
    );
  }
}