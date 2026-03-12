import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../repositories/weather_repository.dart';

/// Provider para el clima.
/// Los datos se obtienen a través de la REST API de Open-Meteo y se cachean en memoria.
class WeatherProvider extends ChangeNotifier {
  final WeatherRepository _repository;

  final Map<String, WeatherModel> _cache = {};
  WeatherModel? _weather;
  bool _isLoading = false;
  String? _error;

  WeatherProvider(this._repository);

  WeatherModel? get weather => _weather;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Carga el clima para las coordenadas indicadas mediante REST API (con caché)
  Future<void> loadWeather(double lat, double lng) async {
    final key = '${lat.toStringAsFixed(2)},${lng.toStringAsFixed(2)}';

    // Si ya tenemos el dato en caché, mostrarlo instantáneamente
    if (_cache.containsKey(key)) {
      _weather = _cache[key];
      _error = null;
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    _weather = null;
    notifyListeners();
    try {
      _weather = await _repository.getWeather(lat, lng);
      if (_weather != null) _cache[key] = _weather!;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
