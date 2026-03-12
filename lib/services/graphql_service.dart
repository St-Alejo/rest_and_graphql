import 'package:graphql_flutter/graphql_flutter.dart';

/// ============================================================
/// SERVICIO GRAPHQL
/// Envía una query declarativa al servidor y recibe SOLO
/// los campos solicitados. El cliente controla la forma
/// y cantidad de datos en la respuesta.
///
/// Diferencia clave vs REST:
///   REST  → GET /country/CO  → devuelve TODOS los campos
///   GraphQL → query { country(code:"CO") { name capital } }
///             → devuelve SOLO name y capital
/// ============================================================
class GraphQLService {
  late final GraphQLClient _client;

  GraphQLService() {
    final httpLink = HttpLink('https://countries.trevorblades.com/graphql');
    _client = GraphQLClient(
      link: httpLink,
      cache: GraphQLCache(store: InMemoryStore()),
    );
  }

  /// [GraphQL] Consulta el detalle de un país por su código ISO-2
  ///
  /// Query enviada:
  /// ```graphql
  /// query GetCountry($code: ID!) {
  ///   country(code: $code) {
  ///     name
  ///     capital
  ///     currency
  ///     languages { name }
  ///   }
  /// }
  /// ```
  Future<QueryResult> fetchCountryDetail(String countryCode) async {
    const String countryQuery = r'''
      query GetCountry($code: ID!) {
        country(code: $code) {
          name
          capital
          currency
          languages {
            name
          }
        }
      }
    ''';

    final options = QueryOptions(
      document: gql(countryQuery),
      variables: {'code': countryCode},
      fetchPolicy: FetchPolicy.cacheFirst,
    );

    final result = await _client.query(options);
    if (result.hasException) {
      throw Exception('Error GraphQL: ${result.exception}');
    }
    return result;
  }
}