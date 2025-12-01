import 'package:flutter/material.dart';
import 'package:Appointly/services/auth_service.dart';
import 'package:Appointly/services/db_service.dart';

class UpdateProfileViewModel extends ChangeNotifier {
  final AuthService _authService;
  final DbService _dbService;
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final cityController = TextEditingController();
  final bioController = TextEditingController();
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;
  String _userEmail = "";
  // --- Getters ---
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String get userEmail => _userEmail;
  UpdateProfileViewModel(this._authService, this._dbService) {
    loadCurrentUserData();
  }
  Future<void> loadCurrentUserData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final String? userId = _authService.currentUser?.uid;
      if (userId == null) throw Exception("User not logged in.");

      _userEmail = _authService.currentUser?.email ?? "No Email";
      final Map<String, dynamic>? userProfile = await _dbService.getUserProfile(userId);
      if (userProfile != null) {
        nameController.text = userProfile['name'] ?? '';
        phoneController.text = userProfile['phone'] ?? '';
        cityController.text = userProfile['city'] ?? '';
        bioController.text = userProfile['bio'] ?? '';
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst("Exception: ", "");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  Future<bool> saveChanges() async {
    if (nameController.text.trim().isEmpty) {
      _errorMessage = "Name cannot be empty.";
      notifyListeners();
      return false;
    }
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final String? userId = _authService.currentUser?.uid;
      if (userId == null) throw Exception("User not logged in.");

      await _dbService.updateUserProfile(
        userId,
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
        city: cityController.text.trim(),
        bio: bioController.text.trim(),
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
    phoneController.dispose();
    cityController.dispose();
    bioController.dispose();
    super.dispose();
  }
}