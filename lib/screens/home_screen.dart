import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../services/weather_service.dart';
import '../widgets/weather_card.dart';
import '../widgets/forecast_card.dart';
import '../widgets/error_widget.dart';

class HomeScreen extends StatefulWidget {
  final WeatherService weatherService;

  const HomeScreen({Key? key, required this.weatherService}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  WeatherData? _currentWeather;
  ForecastResponse? _forecast;
  bool _isLoading = false;
  String _errorMessage = '';
  bool _hasError = false;

  // Dynamic gradient based on weather condition
  List<Color> get _gradientColors {
    if (_currentWeather == null) {
      return const [Color(0xFF667eea), Color(0xFF764ba2)];
    }

    final temp = _currentWeather!.temperature;
    final description = _currentWeather!.description.toLowerCase();

    if (description.contains('rain') || description.contains('drizzle')) {
      return const [Color(0xFF4da0ff), Color(0xFF5d7aff)]; // Blue for rain
    } else if (description.contains('cloud')) {
      return const [Color(0xFFa8c0ff), Color(0xFF3f4c6b)]; // Grey for clouds
    } else if (description.contains('snow')) {
      return const [Color(0xFFe6e9f0), Color(0xFFeef1f5)]; // White for snow
    } else if (temp > 30) {
      return const [Color(0xFFf5576c), Color(0xFFf093fb)]; // Red for hot
    } else if (temp > 20) {
      return const [Color(0xFF4facfe), Color(0xFF00f2fe)]; // Light blue for warm
    } else {
      return const [Color(0xFF667eea), Color(0xFF764ba2)]; // Purple default
    }
  }

  @override
  void initState() {
    super.initState();
    _loadLastSearchedCity();
  }

  Future<void> _loadLastSearchedCity() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastCity = prefs.getString('lastCity');
      if (lastCity != null && lastCity.isNotEmpty) {
        _searchController.text = lastCity;
        _searchWeather(lastCity);
      }
    } catch (e) {
      print('Error loading last city: $e');
    }
  }

  Future<void> _saveLastSearchedCity(String city) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('lastCity', city);
    } catch (e) {
      print('Error saving last city: $e');
    }
  }

  Future<void> _searchWeather(String cityName) async {
    if (cityName.isEmpty) return;

    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = '';
    });

    try {
      final weather = await widget.weatherService.getCurrentWeather(cityName);
      final forecast = await widget.weatherService.getForecast(cityName);

      await _saveLastSearchedCity(cityName);

      setState(() {
        _currentWeather = weather;
        _forecast = forecast;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = e.toString();
        _currentWeather = null;
        _forecast = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text(
          'Weather Pro',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _gradientColors,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _buildSearchBar(),
              const SizedBox(height: 20),
              _buildContent(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Search city... (e.g., London, Tokyo)',
          hintStyle: const TextStyle(color: Colors.white70),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          suffixIcon: Container(
            margin: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: IconButton(
              icon: const Icon(Icons.search, color: Colors.blue),
              onPressed: () => _searchWeather(_searchController.text),
            ),
          ),
        ),
        onSubmitted: (value) => _searchWeather(value),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: Colors.white),
              const SizedBox(height: 20),
              const Text(
                'Fetching weather data...',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    if (_hasError) {
      return Expanded(
        child: WeatherErrorWidget(
          message: _errorMessage,
          onRetry: () => _searchWeather(_searchController.text),
        ),
      );
    }

    if (_currentWeather == null) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search, size: 80, color: Colors.white.withOpacity(0.7)),
              const SizedBox(height: 20),
              Text(
                'Discover Weather',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Search for any city to see current\nweather and forecast',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.8),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          children: [
            WeatherCard(weather: _currentWeather!),
            const SizedBox(height: 25),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Text(
                '3-DAY FORECAST',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white.withOpacity(0.9),
                  letterSpacing: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            ..._forecast!.forecastList.map((forecast) =>
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ForecastCard(forecast: forecast),
                ),
            ),
          ],
        ),
      ),
    );
  }
}