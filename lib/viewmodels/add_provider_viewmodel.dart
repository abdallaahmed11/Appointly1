import 'package:flutter/material.dart';
import 'package:Appointly/services/db_service.dart';

class AddProviderViewModel extends ChangeNotifier {
  final DbService _dbService;

  final nameController = TextEditingController();
  final categoryController = TextEditingController();
  final cityController = TextEditingController();
  final imageUrlController = TextEditingController();
  final priceIndicatorController = TextEditingController();
  final distanceController = TextEditingController();

  bool _isSaving = false;
  String? _errorMessage;

  // Getters
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  AddProviderViewModel(this._dbService);

  Future<bool> saveProvider() async {
    if (nameController.text.isEmpty || categoryController.text.isEmpty || cityController.text.isEmpty) {
      _errorMessage = "Name, Category, and City are required.";
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _dbService.addServiceProvider(
        name: nameController.text.trim(),
        category: categoryController.text.trim(),
        city: cityController.text.trim(),
        imageUrl: imageUrlController.text.trim(),
        priceIndicator: priceIndicatorController.text.trim(),
        distance: distanceController.text.trim(),
      );

      _isSaving = false;
      notifyListeners();
      return true;

    } catch (e) {
      _isSaving = false;
      _errorMessage = e.toString().replaceFirst("Exception: ", "");
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    categoryController.dispose();
    cityController.dispose();
    imageUrlController.dispose();
    priceIndicatorController.dispose();
    distanceController.dispose();
    super.dispose();
  }
}