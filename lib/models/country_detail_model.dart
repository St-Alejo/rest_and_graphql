/// Modelo para el detalle de un país obtenido mediante GraphQL API
/// Fuente: https://countries.trevorblades.com/graphql
///
/// VENTAJA GraphQL: solo pedimos los campos que necesitamos
/// (name, capital, currency, languages). Con REST recibiríamos
/// TODOS los campos disponibles del recurso.
class CountryDetailModel {
  final String name;
  final String capital;
  final String currency;
  final List<String> languages;

  CountryDetailModel({
    required this.name,
    required this.capital,
    required this.currency,
    required this.languages,
  });

  /// Parsea la respuesta del endpoint GraphQL
  factory CountryDetailModel.fromGraphQL(Map<String, dynamic> data) {
    final country = data['country'] as Map<String, dynamic>? ?? {};
    final langs = country['languages'] as List<dynamic>? ?? [];
    return CountryDetailModel(
      name: country['name']?.toString() ?? 'Desconocido',
      capital: country['capital']?.toString() ?? 'N/A',
      currency: country['currency']?.toString() ?? 'N/A',
      languages: langs
          .map((l) => (l as Map<String, dynamic>)['name']?.toString() ?? '')
          .where((s) => s.isNotEmpty)
          .toList(),
    );
  }
}