import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';
import '../models/forecast_model.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';
  final String apiKey;

  WeatherService(this.apiKey);

  Future<WeatherData> getCurrentWeather(String cityName) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/weather?q=$cityName&appid=$apiKey&units=metric'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return WeatherData.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('City "$cityName" not found. Please check the spelling.');
      } else if (response.statusCode == 401) {
        throw Exception('Invalid API key. Please check your API key.');
      } else if (response.statusCode == 429) {
        throw Exception('Too many requests. Please try again later.');
      } else {
        throw Exception('Unable to fetch weather data. Please try again.');
      }
    } catch (e) {
      // Handle network errors
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Failed host lookup') ||
          e.toString().contains('Network is unreachable')) {
        throw Exception('No internet connection. Please connect to the internet and try again.');
      } else if (e.toString().contains('TimeoutException')) {
        throw Exception('Request timeout. Please check your connection and try again.');
      } else {
        throw Exception('Unable to fetch weather data. Please try again.');
      }
    }
  }

  Future<ForecastResponse> getForecast(String cityName) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/forecast?q=$cityName&appid=$apiKey&units=metric'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return ForecastResponse.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('City "$cityName" not found. Please check the spelling.');
      } else if (response.statusCode == 401) {
        throw Exception('Invalid API key. Please check your API key.');
      } else {
        throw Exception('Unable to fetch forecast data. Please try again.');
      }
    } catch (e) {
      // Handle network errors
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Failed host lookup') ||
          e.toString().contains('Network is unreachable')) {
        throw Exception('No internet connection. Please connect to the internet and try again.');
      } else if (e.toString().contains('TimeoutException')) {
        throw Exception('Request timeout. Please check your connection and try again.');
      } else {
        throw Exception('Unable to fetch forecast data. Please try again.');
      }
    }
  }
}