import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class RestService {
  Future<List<dynamic>> fetchAllCountries() async {
    // Usamos endpoint por región para evitar timeout con los 250 países
    const urls = [
      'https://restcountries.com/v3.1/all?fields=name,flags,capital,region,population,cca2,latlng',
      'https://restcountries.com/v3.1/region/americas?fields=name,flags,capital,region,population,cca2,latlng',
    ];

    for (final url in urls) {
      try {
        final response = await http
            .get(
          Uri.parse(url),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        )
            .timeout(const Duration(seconds: 20));

        if (response.statusCode == 200) {
          final data = json.decode(response.body) as List<dynamic>;
          return data;
        }
      } on TimeoutException {
        continue;
      } catch (e) {
        continue;
      }
    }

    throw Exception('No se pudo conectar a la API. Verifica tu conexión.');
  }

  Future<Map<String, dynamic>> fetchWeather(double lat, double lng) async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
          '?latitude=$lat'
          '&longitude=$lng'
          '&current_weather=true'
          '&daily=temperature_2m_max,temperature_2m_min,weathercode'
          '&timezone=auto'
          '&forecast_days=5',
    );
    try {
      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      }
      throw Exception('Error REST ${response.statusCode}');
    } on TimeoutException {
      throw Exception('⏱️ Tiempo agotado al obtener clima.');
    } catch (e) {
      throw Exception('Error de red (clima): $e');
    }
  }
}