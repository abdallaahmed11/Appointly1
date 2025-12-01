import 'package:flutter/material.dart';
import 'package:Appointly/services/db_service.dart';
import 'package:Appointly/services/auth_service.dart';

class AdminViewModel extends ChangeNotifier {
  final DbService _dbService;
  final AuthService _authService;

  bool _isAdmin = false;
  String _userRole = 'user'; // 'admin' or 'user'
  bool _isLoadingRole = true;

  // --- Getters ---
  bool get isAdmin => _isAdmin;
  String get userRole => _userRole;
  bool get isLoadingRole => _isLoadingRole;

  AdminViewModel(this._dbService, this._authService) {
    checkUserRole();
  }

  Future<void> checkUserRole() async {
    _isLoadingRole = true;
    notifyListeners();

    final userId = _authService.currentUser?.uid;

    if (userId != null) {
      final role = await _dbService.getUserRole(userId);
      _userRole = role ?? 'user';
      _isAdmin = (_userRole == 'admin');
    } else {
      _userRole = 'guest';
      _isAdmin = false;
    }

    _isLoadingRole = false;
    notifyListeners();
    print("AdminViewModel: User Role is: $_userRole (Admin: $_isAdmin)");
  }
}