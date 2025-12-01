import 'package:flutter/material.dart';
import 'package:Appointly/services/db_service.dart';
import 'package:Appointly/services/auth_service.dart';
import 'package:Appointly/models/quick_category.dart';
import 'package:Appointly/models/service_provider.dart';
import 'package:Appointly/models/top_rated_provider.dart';

class HomeViewModel extends ChangeNotifier {
  final DbService _dbService;
  final AuthService _authService;
  String _userName = "User";
  bool _isLoading = false;
  List<ServiceProvider> _servicesNearYou = [];
  List<QuickCategory> _quickCategories = [];
  List<TopRatedProvider> _topRatedProviders = [];
  String _selectedCity = "Cairo";
  final List<String> _availableCities = ["Cairo", "Alexandria", "Giza"];

  // --- Getters ---
  String get userName => _userName;
  bool get isLoading => _isLoading;
  List<ServiceProvider> get servicesNearYou => _servicesNearYou;
  List<QuickCategory> get quickCategories => _quickCategories;
  List<TopRatedProvider> get topRatedProviders => _topRatedProviders;
  String get selectedCity => _selectedCity;
  List<String> get availableCities => _availableCities;

  // --- Constructor ---
  HomeViewModel(this._dbService, this._authService) {
    fetchData();
  }

  // ---  (Actions) ---
  Future<void> fetchData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final String? userId = _authService.currentUser?.uid;
      String? fetchedName;
      if (userId != null) {
        fetchedName = await _dbService.getUserName(userId);
      }
      final results = await Future.wait([
        _dbService.getCategories(),
        _dbService.getServicesNearYou(city: _selectedCity),
        _dbService.getTopRatedProviders(city: _selectedCity),
      ]);
      _quickCategories = results[0] as List<QuickCategory>? ?? [];
      _servicesNearYou = results[1] as List<ServiceProvider>? ?? [];
      _topRatedProviders = results[2] as List<TopRatedProvider>? ?? [];
      _userName = fetchedName ?? "User";
      print("HomeViewModel: Data fetched for city: $_selectedCity");
      print("HomeViewModel: Found ${_topRatedProviders.length} top rated providers.");
    } catch (e) {
      print("Error fetching home data in ViewModel: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  void changeCity(String newCity) {
    if (_selectedCity != newCity) {
      _selectedCity = newCity;
      print("HomeViewModel: City changed to $_selectedCity");
      notifyListeners();
      fetchData();
    }
  }

}