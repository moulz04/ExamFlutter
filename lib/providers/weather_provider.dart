import 'dart:async';
import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class WeatherProvider with ChangeNotifier {
  final WeatherService _weatherService = WeatherService();

  final List<Map<String, dynamic>> cities = [
    {"name": "Dakar", "lat": 14.7167, "lon": -17.4677},
    {"name": "Fatick", "lat": 14.3333, "lon": -16.4167},
    {"name": "Saint-Louis", "lat": 16.0179, "lon": -16.4896},
    {"name": "Kaffrine", "lat": 14.1059, "lon": -15.5508},
    {"name": "Louga", "lat": 15.6186, "lon": -16.2243},
  ];

  List<WeatherModel> _weatherData = [];
  List<WeatherModel> get weatherData => _weatherData;

  double _progress = 0.0;
  double get progress => _progress;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _loadingMessage = "Nous téléchargeons les données…";
  String get loadingMessage => _loadingMessage;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _shouldCancel = false;

  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  Future<void> fetchWeatherForAllCities() async {
    if (_isLoading) return;
    
    _isLoading = true;
    _progress = 0.0;
    _weatherData = [];
    _errorMessage = null;
    _loadingMessage = "Initialisation…";
    _shouldCancel = false;
    notifyListeners();

    // Timer for messages remains as it's separate
    final messages = [
      "Connexion au satellite…",
      "Analyse des données en cours…",
      "Calcul des températures réelles…",
      "Génération du tableau final…",
    ];
    int messageIndex = 0;
    Timer messageTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_isLoading) {
        messageIndex = (messageIndex + 1) % messages.length;
        _loadingMessage = messages[messageIndex];
        notifyListeners();
      } else {
        timer.cancel();
      }
    });

    try {
      for (int i = 0; i < cities.length; i++) {
        if (_shouldCancel) return;
        
        final city = cities[i];
        
        // Update message for current city
        _loadingMessage = "Analyse : ${city['name']}...";
        notifyListeners();

        // One smooth jump of 5% to show we're starting this city
        _progress += 0.05;
        _progress = _progress.clamp(0.0, 1.0);
        notifyListeners();

        try {
          // Real API call with double protection (service timeout + here)
          final data = await _weatherService.fetchWeather(
            city['name'], 
            city['lat'], 
            city['lon']
          ).timeout(const Duration(seconds: 12));
          
          _weatherData.add(data);
        } catch (e) {
          debugPrint("Error for ${city['name']}: $e");
          _weatherData.add(_createFallbackWeather(city['name'], city['lat'], city['lon']));
        }

        // Finish the 20% block for this city (1/5 = 0.2)
        // We are at cityStart + 0.05. We want to reach (i+1)/5.
        _progress = (i + 1) / cities.length;
        _progress = _progress.clamp(0.0, 1.0);
        notifyListeners();
        
        // Small pause to let the user see the progress
        await Future.delayed(const Duration(milliseconds: 300));
      }
      
      _progress = 1.0;
      _loadingMessage = "Terminé !";
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 500));
      
    } catch (e) {
      if (_weatherData.isEmpty) {
        _errorMessage = "Impossible de récupérer les données. Vérifiez votre connexion internet.";
      } else {
        _errorMessage = "Une erreur technique est survenue.";
      }
      debugPrint("Fatal error: $e");
    } finally {
      // If we finished the loop but all cities are fallback
      bool allFailed = _weatherData.every((w) => w.description == "Veuillez vérifier votre connexion");
      if (allFailed && _weatherData.isNotEmpty) {
        _errorMessage = "Aucune donnée n'a pu être chargée. Vérifiez votre connexion.";
      }
      
      _isLoading = false;
      messageTimer.cancel();
      notifyListeners();
    }
  }

  WeatherModel _createFallbackWeather(String name, double lat, double lon) {
    return WeatherModel(
      name: name,
      main: MainInfo(temp: 293.15, feelsLike: 293.15, tempMin: 291.15, tempMax: 295.15, pressure: 1013, humidity: 50),
      weather: [WeatherDescription(id: 800, main: "N/A", description: "Veuillez vérifier votre connexion", icon: "50d")],
      coord: Coord(lat: lat, lon: lon),
      wind: Wind(speed: 0.0, deg: 0),
    );
  }

  void reset() {
    _progress = 0.0;
    _weatherData = [];
    _errorMessage = null;
    _isLoading = false;
    _shouldCancel = false;
    notifyListeners();
  }

  void cancelLoading() {
    _shouldCancel = true;
    _isLoading = false;
    _progress = 0.0;
    _weatherData = [];
    notifyListeners();
  }
}
