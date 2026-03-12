import '../models/weather_model.dart';
import '../services/rest_service.dart';

/// Repositorio de clima.
/// Usa REST API de Open-Meteo para obtener datos meteorológicos.
class WeatherRepository {
  final RestService _restService;

  WeatherRepository(this._restService);

  // ──────────────── REST: datos climáticos ────────────────
  Future<WeatherModel> getWeather(double lat, double lng) async {
    final data = await _restService.fetchWeather(lat, lng);
    return WeatherModel.fromJson(data);
  }
}