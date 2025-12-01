import 'package:flutter/material.dart';
import 'package:Appointly/models/review_model.dart';
import 'package:Appointly/services/db_service.dart';
import 'package:Appointly/services/auth_service.dart';

class ReviewsViewModel extends ChangeNotifier {
  final DbService _dbService;
  final AuthService _authService;
  // ---  (State) ---
  bool _isLoading = false;
  List<ReviewModel> _userReviews = [];
  String? _errorMessage;
  // --- Getters ---
  bool get isLoading => _isLoading;
  List<ReviewModel> get userReviews => _userReviews;
  String? get errorMessage => _errorMessage;
  // --- Constructor ---
  ReviewsViewModel(this._dbService, this._authService) {
    fetchUserReviews();
  }
  // ---  (Actions) ---
  Future<void> fetchUserReviews() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final String? userId = _authService.currentUser?.uid;
      if (userId == null) {
        throw Exception("User not logged in.");
      }
      _userReviews = await _dbService.getReviewsByUser(userId);

    } catch (e) {
      print("Error fetching user reviews: $e");
      _errorMessage = "Could not load your reviews.";
      _userReviews = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

}