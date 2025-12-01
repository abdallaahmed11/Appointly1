import 'package:flutter/material.dart';
import 'package:Appointly/services/auth_service.dart';
import 'package:Appointly/services/db_service.dart';
import 'package:easy_localization/easy_localization.dart';

class ProfileViewModel extends ChangeNotifier {
  final AuthService _authService;
  final DbService _dbService;

  // ---  (State) ---
  String _userName = "Loading...";
  String _userEmail = "";
  // String _selectedLanguage = "English";
  bool _notificationsEnabled = true;
  bool _isLoadingProfile = false;
  // --- Getters ---
  String get userName => _userName;
  String get userEmail => _userEmail;
  // String get selectedLanguage => _selectedLanguage;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get isLoadingProfile => _isLoadingProfile;
  // --- Constructor ---
  ProfileViewModel(this._authService, this._dbService) {
    loadUserProfile();
  }
  // ---  (Actions) ---
  Future<void> loadUserProfile() async {
    _isLoadingProfile = true;
    notifyListeners();
    try {
      final user = _authService.currentUser;
      if (user != null) {
        _userName = await _dbService.getUserName(user.uid) ?? "User";
        _userEmail = user.email ?? "";
      } else {
        _userName = "Guest";
        _userEmail = "";
      }
    } catch (e) {
      print("Error loading user profile in ViewModel: $e");
      _userName = "Error";
      _userEmail = "";
    } finally {
      _isLoadingProfile = false;
      notifyListeners();
    }
  }

  void changeLanguage(BuildContext context, String languageCode) {
    Locale newLocale = Locale(languageCode);

    context.setLocale(newLocale);

    print("Language changed to: $languageCode");

  }
  // **********************************

  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    print("Notifications set to: $value");
    notifyListeners();
  }

  Future<void> logout() async {
    print("Logging out...");
    try {
      await _authService.signOut();
      print("User signed out successfully.");
    } catch (e) {
      print("Error signing out: $e");
    }
  }
}