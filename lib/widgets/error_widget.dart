import 'package:flutter/material.dart';

class WeatherErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const WeatherErrorWidget({
    Key? key,
    required this.message,
    required this.onRetry,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Determine icon and title based on error type
    IconData icon;
    String title;
    Color color;

    if (message.toLowerCase().contains('no internet') ||
        message.toLowerCase().contains('connection')) {
      icon = Icons.wifi_off;
      title = 'No Internet Connection';
      color = Colors.orange;
    } else if (message.toLowerCase().contains('city not found')) {
      icon = Icons.location_off;
      title = 'City Not Found';
      color = Colors.red;
    } else if (message.toLowerCase().contains('api key')) {
      icon = Icons.vpn_key;
      title = 'API Key Error';
      color = Colors.red;
    } else if (message.toLowerCase().contains('timeout')) {
      icon = Icons.timer_off;
      title = 'Request Timeout';
      color = Colors.orange;
    } else {
      icon = Icons.error_outline;
      title = 'Something Went Wrong';
      color = Colors.red;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 64,
                color: color,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.8),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}