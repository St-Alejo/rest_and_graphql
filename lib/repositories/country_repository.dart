import 'package:flutter/foundation.dart';
import '../models/country_model.dart';
import '../models/country_detail_model.dart';
import '../services/rest_service.dart';
import '../services/graphql_service.dart';

/// Repositorio de países.
/// Abstrae qué API usa cada operación:
///   - Lista completa  → REST API
///   - Detalle         → GraphQL API
class CountryRepository {
  final RestService _restService;
  final GraphQLService _graphQLService;

  CountryRepository(this._restService, this._graphQLService);

  // ──────────────── REST: lista de países ────────────────
  Future<List<CountryModel>> getAllCountries() async {
    final data = await _restService.fetchAllCountries();
    // Parsing y sort en un isolate para no bloquear la UI
    return compute(_parseAndSortCountries, data);
  }

  // ──────────────── GraphQL: detalle del país ────────────────
  Future<CountryDetailModel> getCountryDetail(String countryCode) async {
    final result = await _graphQLService.fetchCountryDetail(countryCode);
    return CountryDetailModel.fromGraphQL(
      result.data as Map<String, dynamic>,
    );
  }
}

/// Top-level para poder pasarse a compute()
List<CountryModel> _parseAndSortCountries(List<dynamic> data) {
  final countries = data
      .map((json) {
        try {
          return CountryModel.fromJson(json as Map<String, dynamic>);
        } catch (_) {
          return null;
        }
      })
      .whereType<CountryModel>()
      .toList();
  countries.sort((a, b) => a.name.compareTo(b.name));
  return countries;
}
