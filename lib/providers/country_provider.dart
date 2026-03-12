import 'package:flutter/material.dart';
import '../models/country_model.dart';
import '../repositories/country_repository.dart';

/// Provider para la lista de países.
/// Los datos se obtienen a través de REST API.
class CountryProvider extends ChangeNotifier {
  final CountryRepository _repository;

  List<CountryModel> _allCountries = [];
  List<CountryModel> _filtered = [];
  bool _isLoading = false;
  String? _error;

  CountryProvider(this._repository);

  List<CountryModel> get countries => _filtered;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Carga todos los países desde REST API
  Future<void> loadCountries() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _allCountries = await _repository.getAllCountries();
      _filtered = List.from(_allCountries);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Filtra la lista en memoria (sin llamada adicional a la API)
  void searchCountries(String query) {
    if (query.isEmpty) {
      _filtered = List.from(_allCountries);
    } else {
      _filtered = _allCountries
          .where((c) => c.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }
}