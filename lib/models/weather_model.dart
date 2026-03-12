/// Modelo para los datos climáticos obtenidos mediante REST API
/// Fuente: https://api.open-meteo.com
class WeatherModel {
  final double temperature;
  final double windspeed;
  final int weatherCode;
  final List<DailyForecast> forecast;

  WeatherModel({
    required this.temperature,
    required this.windspeed,
    required this.weatherCode,
    required this.forecast,
  });

  /// Descripción legible según código WMO (World Meteorological Organization)
  String get weatherDescription {
    if (weatherCode == 0) return 'Cielo despejado ☀️';
    if (weatherCode <= 3) return 'Parcialmente nublado ⛅';
    if (weatherCode <= 48) return 'Niebla 🌫️';
    if (weatherCode <= 55) return 'Llovizna 🌦️';
    if (weatherCode <= 65) return 'Lluvia 🌧️';
    if (weatherCode <= 75) return 'Nieve ❄️';
    if (weatherCode <= 82) return 'Chubascos 🌦️';
    if (weatherCode <= 99) return 'Tormenta ⛈️';
    return 'Desconocido 🌡️';
  }

  /// Parsea la respuesta de la REST API de Open-Meteo
  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final current = json['current_weather'] as Map<String, dynamic>? ?? {};
    final daily = json['daily'] as Map<String, dynamic>? ?? {};

    final dates = (daily['time'] as List<dynamic>?) ?? [];
    final maxTemps = (daily['temperature_2m_max'] as List<dynamic>?) ?? [];
    final minTemps = (daily['temperature_2m_min'] as List<dynamic>?) ?? [];
    final codes = (daily['weathercode'] as List<dynamic>?) ?? [];

    final forecast = List.generate(dates.length, (i) {
      return DailyForecast(
        date: dates[i]?.toString() ?? '',
        maxTemp: (i < maxTemps.length ? maxTemps[i] : 0.0).toDouble(),
        minTemp: (i < minTemps.length ? minTemps[i] : 0.0).toDouble(),
        weatherCode: (i < codes.length ? codes[i] : 0).toInt(),
      );
    });

    return WeatherModel(
      temperature: (current['temperature'] ?? 0.0).toDouble(),
      windspeed: (current['windspeed'] ?? 0.0).toDouble(),
      weatherCode: (current['weathercode'] ?? 0).toInt(),
      forecast: forecast,
    );
  }
}

/// Pronóstico diario dentro de WeatherModel
class DailyForecast {
  final String date;
  final double maxTemp;
  final double minTemp;
  final int weatherCode;

  DailyForecast({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.weatherCode,
  });

  String get weatherEmoji {
    if (weatherCode == 0) return '☀️';
    if (weatherCode <= 3) return '⛅';
    if (weatherCode <= 48) return '🌫️';
    if (weatherCode <= 65) return '🌧️';
    if (weatherCode <= 75) return '❄️';
    if (weatherCode <= 82) return '🌦️';
    return '⛈️';
  }
}