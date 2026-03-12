import 'package:flutter/material.dart';
import '../models/country_detail_model.dart';
import '../repositories/country_repository.dart';

/// Provider para el detalle de un país.
/// Los datos se obtienen a través de GraphQL API y se cachean en memoria.
class CountryDetailProvider extends ChangeNotifier {
  final CountryRepository _repository;

  final Map<String, CountryDetailModel> _cache = {};
  CountryDetailModel? _detail;
  bool _isLoading = false;
  String? _error;

  CountryDetailProvider(this._repository);

  CountryDetailModel? get countryDetail => _detail;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Consulta el detalle del país desde GraphQL API (con caché en memoria)
  Future<void> loadCountryDetail(String countryCode) async {
    // Si ya tenemos el dato en caché, mostrarlo instantáneamente
    if (_cache.containsKey(countryCode)) {
      _detail = _cache[countryCode];
      _error = null;
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    _detail = null;
    notifyListeners();
    try {
      _detail = await _repository.getCountryDetail(countryCode);
      if (_detail != null) _cache[countryCode] = _detail!;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
