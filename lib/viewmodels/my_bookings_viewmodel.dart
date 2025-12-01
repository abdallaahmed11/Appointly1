import 'package:flutter/material.dart';
import 'package:Appointly/models/booking_model.dart';
import 'package:Appointly/models/service_provider.dart';
import 'package:Appointly/services/db_service.dart';
import 'package:Appointly/services/auth_service.dart';
import 'package:Appointly/views/provider_details_view.dart';

class MyBookingsViewModel extends ChangeNotifier {
  final DbService _dbService;
  final AuthService _authService;
  // ---  (State) ---
  bool _isLoading = false;
  bool _isCancelling = false;
  bool _isBookingAgain = false;
  List<BookingModel> _allBookings = [];
  String? _errorMessage;
  // --- Getters ---
  bool get isLoading => _isLoading;
  bool get isCancelling => _isCancelling;
  bool get isBookingAgain => _isBookingAgain;
  String? get errorMessage => _errorMessage;
  List<BookingModel> get upcomingBookings =>
      _allBookings.where((b) => b.status == 'upcoming').toList();
  List<BookingModel> get completedBookings =>
      _allBookings.where((b) => b.status == 'completed' || b.status == 'rated').toList();
  List<BookingModel> get cancelledBookings =>
      _allBookings.where((b) => b.status == 'cancelled').toList();
  // --- Constructor ---
  MyBookingsViewModel(this._dbService, this._authService) {
    fetchBookings();
  }
  // ---  (Actions) ---
  Future<void> fetchBookings() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final String? userId = _authService.currentUser?.uid;
      if (userId == null) throw Exception("User not logged in.");
      _allBookings = await _dbService.getUserBookings(userId);
    } catch (e) {
      print("Error fetching bookings in ViewModel: $e");
      _errorMessage = "Could not load your bookings.";
      _allBookings = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  Future<void> cancelBooking(String bookingId) async {
    _isCancelling = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _dbService.updateBookingStatus(bookingId, 'cancelled');
      await fetchBookings();

    } catch(e){
      print("Error cancelling booking: $e");
      _errorMessage = "Could not cancel booking.";
      notifyListeners();
    } finally {
      _isCancelling = false;
      if (isLoading) notifyListeners();
    }
  }
  Future<void> bookAgain(BuildContext context, BookingModel booking) async {
    _isBookingAgain = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final ServiceProvider? provider = await _dbService.getProviderById(booking.providerId);
      if (provider != null && context.mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ProviderDetailsView(provider: provider),
            settings: const RouteSettings(name: '/provider-details'),
          ),
        );
      } else if (provider == null) {
        throw Exception("This provider is no longer available.");
      }

    } catch (e) {
      print("Error during Book Again: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      _isBookingAgain = false;
      notifyListeners();
    }
  }
// **********************************
}