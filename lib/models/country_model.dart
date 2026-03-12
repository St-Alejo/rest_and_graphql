/// Modelo para los datos de un país obtenido mediante REST API
/// Fuente: https://restcountries.com/v3.1/all
class CountryModel {
  final String name;
  final String flagUrl;
  final String capital;
  final String region;
  final int population;
  final String cca2;       // Código ISO-2 usado para consultar GraphQL
  final double latitude;
  final double longitude;

  CountryModel({
    required this.name,
    required this.flagUrl,
    required this.capital,
    required this.region,
    required this.population,
    required this.cca2,
    required this.latitude,
    required this.longitude,
  });

  /// Parsea el JSON devuelto por la REST API de restcountries
  factory CountryModel.fromJson(Map<String, dynamic> json) {
    final latlng = (json['latlng'] as List<dynamic>?) ?? [0.0, 0.0];
    return CountryModel(
      name: json['name']?['common'] ?? 'Desconocido',
      flagUrl: json['flags']?['png'] ?? '',
      capital: (json['capital'] as List<dynamic>?)?.firstOrNull?.toString() ?? 'N/A',
      region: json['region']?.toString() ?? 'N/A',
      population: (json['population'] ?? 0) as int,
      cca2: json['cca2']?.toString() ?? '',
      latitude: (latlng.isNotEmpty ? latlng[0] : 0.0).toDouble(),
      longitude: (latlng.length > 1 ? latlng[1] : 0.0).toDouble(),
    );
  }
}