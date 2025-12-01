import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:Appointly/models/service_provider.dart';
import 'package:Appointly/viewmodels/provider_details_viewmodel.dart';
import 'package:Appointly/views/booking_payment_view.dart';
import 'package:Appointly/services/db_service.dart';
class TimeSelectionViewModel extends ChangeNotifier {
  final DbService _dbService;
  final ServiceProvider provider;
  final ProviderServiceModel service;

  // --- State ---
  bool _isLoading = true;
  List<DateTime> _availableDates = [];
  List<String> _availableTimes = [];
  DateTime? _selectedDate;
  String? _selectedTime;
  String? _errorMessage;
  // --- (Getters) ---
  bool get isLoading => _isLoading;
  List<DateTime> get availableDates => _availableDates;
  List<String> get availableTimes => _availableTimes;
  DateTime? get selectedDate => _selectedDate;
  String? get selectedTime => _selectedTime;
  String? get errorMessage => _errorMessage;
  // --- Constructor ---
  TimeSelectionViewModel({
    required DbService dbService,
    required this.provider,
    required this.service,
  }) : _dbService = dbService {
    _generateMockDates();
    if (_availableDates.isNotEmpty) {
      selectDate(_availableDates.first);
    } else {
      _isLoading = false;
    }
  }
  void _generateMockDates() {
    final now = DateTime.now();
    _availableDates = List.generate(7, (index) => now.add(Duration(days: index)));
  }

  List<String> _generateAllPossibleSlots(DateTime date) {
    List<String> slots = [];
    DateTime startTime = DateTime(date.year, date.month, date.day, 9, 0); // 9:00 AM
    DateTime endTime = DateTime(date.year, date.month, date.day, 17, 0); // 5:00 PM
    DateTime now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      if (now.isAfter(startTime)) {
        int minutesToAdd = 30 - now.minute % 30;
        startTime = now.add(Duration(minutes: minutesToAdd));
        startTime = DateTime(date.year, date.month, date.day, startTime.hour, startTime.minute);
      }
    }

    while (startTime.isBefore(endTime)) {
      slots.add(DateFormat('h:mm a').format(startTime));
      startTime = startTime.add(Duration(minutes: 30));
    }
    return slots;
  }
  Future<void> _fetchAvailableTimesFor(DateTime date) async {
    _isLoading = true;
    _availableTimes = [];
    _selectedTime = null;
    _errorMessage = null;
    notifyListeners();

    try {
      List<String> bookedSlots =
      await _dbService.getBookedTimeSlots(provider.id, date);
      List<String> allSlots = _generateAllPossibleSlots(date);
      _availableTimes = allSlots.where((slot) {
        return !bookedSlots.contains(slot);
      }).toList();
      if (_availableTimes.isEmpty) {
        _errorMessage = "No available slots for this day.";
      }

    } catch (e) {
      print("Error fetching available times: $e");
      _errorMessage = "Could not load time slots.";
      _availableTimes = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  void selectDate(DateTime date) {
    if (_selectedDate == null ||
        _selectedDate!.day != date.day ||
        _selectedDate!.month != date.month ||
        _selectedDate!.year != date.year) {
      _selectedDate = date;
      _fetchAvailableTimesFor(date);
    }
  }
  void selectTime(String time) {
    _selectedTime = time;
    notifyListeners();
  }
  void confirmTime(BuildContext context) {
    if (_selectedDate != null && _selectedTime != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => BookingPaymentView(
            provider: provider,
            service: service,
            selectedDate: _selectedDate!,
            selectedTime: _selectedTime!,
          ),
          settings: RouteSettings(name: '/booking-payment'),
        ),
      );
    }
  }
}