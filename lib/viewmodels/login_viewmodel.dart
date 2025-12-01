import 'package:flutter/material.dart';
import 'package:Appointly/services/auth_service.dart';

class LoginViewModel extends ChangeNotifier {
  final AuthService _authService;
  bool _isLoading = false;
  String? _errorMessage;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  //  Constructor
  LoginViewModel(this._authService);
  Future<bool> login() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.signIn(
        emailController.text,
        passwordController.text,
      );
      _isLoading = false;
      notifyListeners();
      return true;

    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}