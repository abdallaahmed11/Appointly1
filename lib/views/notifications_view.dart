import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:Appointly/viewmodels/notifications_viewmodel.dart';
import 'package:Appointly/models/notification_model.dart';
import 'package:Appointly/shared/app_colors.dart';

class NotificationsView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NotificationsViewModel(),
      child: Consumer<NotificationsViewModel>(
        builder: (context, viewModel, child) {
          return DefaultTabController(
            length: 2,
            child: Scaffold(
              appBar: AppBar(
                title: Text('Notifications'),
                backgroundColor: kLightBackgroundColor,
                elevation: 1,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                actions: [
                  TextButton(
                    onPressed: viewModel.markAllAsRead,
                    child: Text(
                      'Mark all read',
                      style: TextStyle(color: kPrimaryColor),
                    ),
                  )
                ],
                bottom: TabBar(
                  indicatorColor: kPrimaryColor,
                  labelColor: kPrimaryColor,
                  unselectedLabelColor: Colors.grey[600],
                  tabs: [
                    Tab(text: 'Bookings'),
                    Tab(text: 'Offers'),
                  ],
                ),
              ),
              backgroundColor: kLightBackgroundColor,
              body: viewModel.isLoading
                  ? Center(child: CircularProgressIndicator(color: kPrimaryColor))
                  : TabBarView(
                children: [
                  _buildNotificationList(viewModel.bookingNotifications, viewModel),
                  _buildNotificationList(viewModel.offerNotifications, viewModel),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotificationList(List<NotificationModel> notifications, NotificationsViewModel viewModel) {
    if (notifications.isEmpty) {
      return Center(child: Text('No notifications in this category yet.'));
    }

    return ListView.separated(
      padding: EdgeInsets.all(16),
      itemCount: notifications.length,
      separatorBuilder: (context, index) => Divider(height: 1, thickness: 0.5),
      itemBuilder: (context, index) {
        final notification = notifications[index];
        return ListTile(
          contentPadding: EdgeInsets.symmetric(vertical: 12),
          title: Text(
            notification.title,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 4),
              Text(notification.body),
              SizedBox(height: 8),
              Text(
                viewModel.timeAgo(notification.timestamp),
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
          isThreeLine: true,
          onTap: () {
            print("Tapped on notification: ${notification.title}");
          },
        );
      },
    );
  }
}