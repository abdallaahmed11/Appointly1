import 'package:flutter/material.dart';
import 'package:Appointly/services/db_service.dart';
import 'package:Appointly/services/auth_service.dart';

class RateServiceViewModel extends ChangeNotifier {
  final DbService _dbService;
  final AuthService _authService;
  final String bookingId;
  final String providerId;
  final String providerName;

  // ---  (State) ---
  double _rating = 0.0;
  final reviewController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  // --- Getters ---
  double get rating => _rating;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // --- Constructor ---
  RateServiceViewModel({
    required this.bookingId,
    required this.providerId,
    required this.providerName,
    required DbService dbService,
    required AuthService authService,
  })  : _dbService = dbService,
        _authService = authService;
  // -------------------------

  void setRating(double newRating) {
    if (_rating != newRating) {
      _rating = newRating;
      notifyListeners();
    }
  }

  Future<bool> submitReview() async {
    if (_rating == 0.0) {
      _errorMessage = "Please select a star rating.";
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final String? userId = _authService.currentUser?.uid;
      if (userId == null) throw Exception("User not logged in.");

      final String userName = await _dbService.getUserName(userId) ?? "Anonymous";
      await _dbService.submitReview(
        bookingId: bookingId,
        providerId: providerId,
        providerName: providerName,
        userId: userId,
        userName: userName,
        rating: _rating,
        reviewText: reviewController.text.trim(),
      );

      _isLoading = false;
      notifyListeners();
      return true;

    } catch (e) {
      _isLoading = false;
      _errorMessage = "Failed to submit review: ${e.toString().replaceFirst('Exception: ', '')}";
      notifyListeners();
      return false;
    }
  }
  // ---------------------------------

  @override
  void dispose() {
    reviewController.dispose();
    super.dispose();
  }
}