import 'package:flutter/material.dart';
import 'package:Appointly/models/notification_model.dart';
class NotificationsViewModel extends ChangeNotifier {
  bool _isLoading = false;
  List<NotificationModel> _allNotifications = [];
  bool get isLoading => _isLoading;
  List<NotificationModel> get bookingNotifications =>
      _allNotifications.where((n) => n.type == NotificationType.booking).toList();
  List<NotificationModel> get offerNotifications =>
      _allNotifications.where((n) => n.type == NotificationType.offer).toList();
  NotificationsViewModel() {
    fetchNotifications();
  }
  Future<void> fetchNotifications() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(Duration(seconds: 1));
    _allNotifications = [
      // Booking Notifications
      NotificationModel(
        id: 'b1', type: NotificationType.booking,
        title: 'Booking Confirmed',
        body: "Your appointment at Sam's Barbershop is confirmed for Thu, 23 Oct at 2:00 PM",
        timestamp: DateTime.now().subtract(Duration(hours: 2)),
      ),
      NotificationModel(
        id: 'b2', type: NotificationType.booking,
        title: 'Upcoming Appointment',
        body: "Reminder. You have an appointment tomorrow at Elite Auto Wash at 10:00 AM",
        timestamp: DateTime.now().subtract(Duration(hours: 5)),
      ),
      NotificationModel(
        id: 'b3', type: NotificationType.booking,
        title: 'Service Completed', // [cite: 171]
        body: "Your service at Sparkle Cleaners is complete. Rate your experience!",
        timestamp: DateTime.now().subtract(Duration(days: 1)),
      ),
      // Offer Notifications
      NotificationModel(
        id: 'o1', type: NotificationType.offer,
        title: 'Welcome Offer! 30% OFF',
        body: "Get 30% off on your first booking. Use code: WELCOME30",
        timestamp: DateTime.now(),
      ),
      NotificationModel(
        id: 'o2', type: NotificationType.offer,
        title: 'Weekend Special 15% OFF', // [cite: 181]
        body: "Book any service this weekend and get 15% off!",
        timestamp: DateTime.now().subtract(Duration(hours: 3)),
      ),
      NotificationModel(
        id: 'o3', type: NotificationType.offer,
        title: 'Refer a Friend 20% OFF', // [cite: 184]
        body: "Invite friends and both get 20% off your next booking!",
        timestamp: DateTime.now().subtract(Duration(days: 2)),
      ),
    ];

    _isLoading = false;
    notifyListeners();
  }

  void markAllAsRead() {
    print("Marking all notifications as read...");
  }

  String timeAgo(DateTime timestamp) {
    final difference = DateTime.now().difference(timestamp);
    if (difference.inDays > 1) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays == 1) {
      return '1 day ago';
    } else if (difference.inHours > 1) {
      return '${difference.inHours} hours ago';
    } else if (difference.inHours == 1) {
      return '1 hour ago';
    } else if (difference.inMinutes > 1) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }
}