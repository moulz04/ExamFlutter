class WeatherModel {
  final String name;
  final MainInfo main;
  final List<WeatherDescription> weather;
  final Coord coord;
  final Wind wind;

  WeatherModel({
    required this.name,
    required this.main,
    required this.weather,
    required this.coord,
    required this.wind,
  });

  String get description => weather.isNotEmpty ? weather[0].description : 'N/A';
  String get icon => weather.isNotEmpty ? weather[0].icon : '';
  double get temp => main.temp;
  double get tempCelsius => temp - 273.15;
}

class MainInfo {
  final double temp;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int pressure;
  final int humidity;

  MainInfo({
    required this.temp,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.pressure,
    required this.humidity,
  });
}

class WeatherDescription {
  final int id;
  final String main;
  final String description;
  final String icon;

  WeatherDescription({
    required this.id,
    required this.main,
    required this.description,
    required this.icon,
  });
}

class Coord {
  final double lon;
  final double lat;

  Coord({required this.lon, required this.lat});
}

class Wind {
  final double speed;
  final int deg;

  Wind({required this.speed, required this.deg});
}
