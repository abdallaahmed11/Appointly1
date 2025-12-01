import 'package:flutter/material.dart';
import 'package:Appointly/models/service_provider.dart';
import 'package:Appointly/services/db_service.dart';
import 'package:Appointly/views/time_selection_view.dart';
import 'package:Appointly/models/review_model.dart';

class ProviderServiceModel {
  final String id;
  final String name;
  final String price;
  final String duration;
  ProviderServiceModel({
    required this.id,
    required this.name,
    required this.price,
    required this.duration,
  });
}
class ProviderDetailsViewModel extends ChangeNotifier {
  final DbService _dbService;
  final ServiceProvider provider;

  // ---  (State) ---
  bool _isLoading = true;
  List<ProviderServiceModel> _services = [];
  List<ReviewModel> _reviews = [];
  ProviderServiceModel? _selectedService;
  String? _errorMessage;

  // --- Getters ---
  bool get isLoading => _isLoading;
  List<ProviderServiceModel> get services => _services;
  List<ReviewModel> get reviews => _reviews;
  ProviderServiceModel? get selectedService => _selectedService;
  String? get errorMessage => _errorMessage;

  // --- Constructor ---
  ProviderDetailsViewModel(this._dbService, this.provider) {
    fetchProviderDetails();
  }
  // ---  (Actions) ---
  Future<void> fetchProviderDetails() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _dbService.getServicesForProvider(provider.id),
        _dbService.getReviewsForProvider(provider.id),
      ]);
      _services = results[0] as List<ProviderServiceModel>;
      _reviews = results[1] as List<ReviewModel>;

      print("ProviderDetailsViewModel: Fetched ${_services.length} services and ${_reviews.length} reviews.");

    } catch (e) {
      print("Error fetching provider details in ViewModel: $e");
      _errorMessage = "Could not load provider details.";
      _services = [];
      _reviews = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  // **********************************

  void selectService(ProviderServiceModel service) {
    _selectedService = service;
    notifyListeners();
  }
  void proceedToBooking(BuildContext context) {
    if (_selectedService != null) {
      print("Proceeding to book: ${provider.name} - ${_selectedService!.name}");
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => TimeSelectionView(
            provider: provider,
            service: _selectedService!,
          ),
          settings: const RouteSettings(name: '/time-selection'),
        ),
      );
    }
  }
}