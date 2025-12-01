import 'package:flutter/material.dart';
import 'package:Appointly/services/db_service.dart';
import 'package:Appointly/viewmodels/provider_details_viewmodel.dart';

class ManageServicesViewModel extends ChangeNotifier {
  final DbService _dbService;
  final String providerId;
  List<ProviderServiceModel> _services = [];
  bool _isLoading = false;
  String? _errorMessage;
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final durationController = TextEditingController();
  // Getters
  bool get isLoading => _isLoading;
  List<ProviderServiceModel> get services => _services;
  String? get errorMessage => _errorMessage;
  ManageServicesViewModel(this._dbService, this.providerId) {
    fetchServices();
  }
  Future<void> fetchServices() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _services = await _dbService.getServicesForProvider(providerId);
    } catch (e) {
      _errorMessage = "Failed to load services.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  Future<void> addService() async {
    if (nameController.text.isEmpty || priceController.text.isEmpty || durationController.text.isEmpty) {
      _errorMessage = "Please fill all fields.";
      notifyListeners();
      return;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _dbService.addServiceToProvider(
        providerId: providerId,
        serviceName: nameController.text,
        price: priceController.text,
        duration: durationController.text,
      );
      nameController.clear();
      priceController.clear();
      durationController.clear();
      await fetchServices();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst("Exception: ", "");
    } finally {
      _isLoading = false;
    }
  }
  Future<void> deleteService(String serviceId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _dbService.deleteServiceFromProvider(providerId: providerId, serviceId: serviceId);
      await fetchServices();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst("Exception: ", "");
    } finally {
      _isLoading = false;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    durationController.dispose();
    super.dispose();
  }
}