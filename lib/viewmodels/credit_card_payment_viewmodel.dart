import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:Appointly/models/service_provider.dart';
import 'package:Appointly/viewmodels/provider_details_viewmodel.dart';
import 'package:Appointly/services/auth_service.dart';
import 'package:Appointly/services/db_service.dart';

DateTime combineDateAndTime(DateTime date, String timeString) {
  try {
    final format = DateFormat("h:mm a");
    final time = format.parse(timeString);
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  } catch(e){
    print("Error parsing time string '$timeString': $e");
    return DateTime(date.year, date.month, date.day);
  }
}

class CreditCardPaymentViewModel extends ChangeNotifier {
  final DbService _dbService;
  final AuthService _authService;
  final ServiceProvider provider;
  final ProviderServiceModel service;
  final DateTime selectedDate;
  final String selectedTime;
  final double totalPrice;
  final String? discountCode;
  final cardNumberController = TextEditingController();
  final expiryDateController = TextEditingController();
  final cvvController = TextEditingController();
  final cardHolderNameController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  // --- Getters ---
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  // --- Constructor ---
  CreditCardPaymentViewModel({
    required this.provider,
    required this.service,
    required this.selectedDate,
    required this.selectedTime,
    required this.totalPrice,
    this.discountCode,
    required DbService dbService,
    required AuthService authService,
  })  : _dbService = dbService,
        _authService = authService;
  // ---  (Actions) ---
  Future<bool> submitPayment() async {
    // 1. (Fake) data verification
    if (cardNumberController.text.isEmpty ||
        expiryDateController.text.isEmpty ||
        cvvController.text.isEmpty ||
        cardHolderNameController.text.isEmpty) {
      _errorMessage = "Please fill all card details.";
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.delayed(Duration(seconds: 3));
      print("Payment Simulation Successful!");
      final String? userId = _authService.currentUser?.uid;
      if (userId == null) throw Exception("User not logged in.");
      final DateTime bookingDateTime = combineDateAndTime(selectedDate, selectedTime);
      await _dbService.createBooking(
        userId: userId,
        providerId: provider.id,
        providerName: provider.name,
        serviceId: service.id,
        serviceName: service.name,
        dateTime: bookingDateTime,
        price: "\$${totalPrice.toStringAsFixed(2)}",
        notes: null,
        paymentMethod: "online_paid",
        discountCode: discountCode,
        status: 'upcoming',
      );

      print("Booking Saved to Firestore after successful payment!");
      _isLoading = false;
      notifyListeners();
      return true;

    } catch (e) {
      print("Error submitting payment: $e");
      _isLoading = false;
      _errorMessage = "An error occurred: ${e.toString().replaceFirst('Exception: ', '')}";
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    cardNumberController.dispose();
    expiryDateController.dispose();
    cvvController.dispose();
    cardHolderNameController.dispose();
    super.dispose();
  }
}