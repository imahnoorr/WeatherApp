# Flutter Weather App

A beautiful and responsive weather application built with Flutter that displays current weather and 3-day forecasts for any city worldwide.

## Features

- 🌤️ Search weather by city name
- 📱 Current weather display (temperature, description, humidity, wind speed)
- 📅 3-day weather forecast
- 💾 Local storage for last searched city
- 🎨 Beautiful, mobile-optimized UI
- ⚡ Error handling for network issues and invalid cities
- 🔄 Loading states and smooth animations

## Setup Instructions

### Prerequisites

- Flutter SDK (version 3.0.0 or higher)
- Dart SDK
- OpenWeatherMap API key

### 1. Get API Key

1. Go to [OpenWeatherMap](https://openweathermap.org/api)
2. Create a free account
3. Navigate to API Keys section
4. Copy your default API key or generate a new one

### run instructions:
flutter pub get
flutter run 


### where to place the api key:
paste the Api key in lib/main.dart on line:
const String apiKey = 'Your_api_key';
