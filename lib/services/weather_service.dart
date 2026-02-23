import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  static const String baseUrl = 'https://api.open-meteo.com/v1/forecast';

  Future<WeatherModel> fetchWeather(String cityName, double lat, double lon) async {
    try {
      final response = await http.get(Uri.parse(
          '$baseUrl?latitude=$lat&longitude=$lon&current_weather=true&hourly=temperature_2m,relative_humidity_2m,surface_pressure,wind_speed_10m'
      )).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final current = data['current_weather'];
        
        return WeatherModel(
          name: cityName,
          main: MainInfo(
            temp: (current['temperature'] as num).toDouble() + 273.15,
            feelsLike: (current['temperature'] as num).toDouble() + 273.15, 
            tempMin: (current['temperature'] as num).toDouble() + 271.15,
            tempMax: (current['temperature'] as num).toDouble() + 275.15,
            pressure: 1013,
            humidity: 50,
          ),
          weather: [
            WeatherDescription(
              id: current['weathercode'],
              main: _getWeatherMain(current['weathercode']),
              description: _getWeatherDescription(current['weathercode']),
              icon: _getWeatherIcon(current['weathercode']),
            )
          ],
          coord: Coord(lat: lat, lon: lon),
          wind: Wind(
            speed: (current['windspeed'] as num).toDouble(),
            deg: (current['winddirection'] as num).toInt(),
          ),
        );
      } else {
        throw Exception('Erreur serveur : ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur de connexion : $e');
    }
  }

  String _getWeatherMain(int code) {
    if (code == 0) return 'Clear';
    if (code <= 3) return 'Clouds';
    if (code <= 48) return 'Fog';
    if (code <= 67) return 'Rain';
    if (code <= 77) return 'Snow';
    if (code <= 82) return 'Rain';
    if (code <= 86) return 'Snow';
    if (code <= 99) return 'Thunderstorm';
    return 'Clear';
  }

  String _getWeatherDescription(int code) {
    switch (code) {
      case 0: return 'Ciel dégagé';
      case 1: return 'Principalement dégagé';
      case 2: return 'Partiellement nuageux';
      case 3: return 'Couvert';
      case 45: case 48: return 'Brouillard';
      case 51: case 53: case 55: return 'Bruine';
      case 61: case 63: case 65: return 'Pluie';
      case 71: case 73: case 75: return 'Neige';
      case 80: case 81: case 82: return 'Averses de pluie';
      case 95: case 96: case 99: return 'Orage';
      default: return 'Inconnu';
    }
  }

  String _getWeatherIcon(int code) {
    // Mapping Open-Meteo codes to OpenWeatherMap icons for the Hero image
    if (code == 0) return '01d';
    if (code <= 2) return '02d';
    if (code == 3) return '03d';
    if (code <= 48) return '50d';
    if (code <= 67) return '10d';
    if (code <= 77) return '13d';
    if (code <= 82) return '09d';
    if (code <= 86) return '13d';
    if (code <= 99) return '11d';
    return '01d';
  }
}
