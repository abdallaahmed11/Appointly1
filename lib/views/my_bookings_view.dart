import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:Appointly/viewmodels/my_bookings_viewmodel.dart';
import 'package:Appointly/models/booking_model.dart';
import 'package:Appointly/shared/app_colors.dart';
import 'package:intl/intl.dart';
import 'package:Appointly/views/widgets/rate_service_modal.dart';
import 'package:Appointly/views/provider_details_view.dart';


class MyBookingsView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<MyBookingsViewModel>(
      builder: (context, viewModel, child) {
        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              title: Text('My Bookings'),
              backgroundColor: kLightBackgroundColor,
              elevation: 1,
              bottom: TabBar(
                indicatorColor: kPrimaryColor,
                labelColor: kPrimaryColor,
                unselectedLabelColor: Colors.grey[600],
                tabs: const [
                  Tab(text: 'Upcoming'),
                  Tab(text: 'Completed'),
                  Tab(text: 'Cancelled'),
                ],
              ),
            ),
            backgroundColor: kLightBackgroundColor,
            body: viewModel.isLoading
                ? Center(child: CircularProgressIndicator(color: kPrimaryColor))
                : viewModel.errorMessage != null
                ? Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, color: Colors.red[700], size: 40),
                    SizedBox(height: 10),
                    Text(
                      viewModel.errorMessage!,
                      style: TextStyle(color: Colors.red[700]),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: viewModel.fetchBookings,
                      child: Text("Retry"),
                    )
                  ],
                ),
              ),
            )
                : TabBarView(
              children: [
                _buildBookingList(context, viewModel.upcomingBookings, viewModel),
                _buildBookingList(context, viewModel.completedBookings, viewModel),
                _buildBookingList(context, viewModel.cancelledBookings, viewModel),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBookingList(BuildContext context, List<BookingModel> bookings, MyBookingsViewModel viewModel) {
    if (bookings.isEmpty) {
      return Center(
          child: Text(
            'No bookings found in this category.',
            style: TextStyle(color: Colors.grey[600]),
          ));
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return _buildBookingCard(context, booking, viewModel);
      },
    );
  }

  Widget _buildBookingCard(BuildContext context, BookingModel booking, MyBookingsViewModel viewModel) {
    final formattedDate = DateFormat('EEE, d MMM').format(booking.dateTime);
    final formattedTime = DateFormat('h:mm a').format(booking.dateTime);

    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    booking.providerName,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: 8),
                if (booking.status == 'upcoming')
                  _buildStatusBadge('Confirmed', Colors.green),
                if (booking.status == 'cancelled')
                  _buildStatusBadge('Cancelled', Colors.red),
                if (booking.status == 'completed')
                  _buildStatusBadge('Completed', Colors.blue),
                if (booking.status == 'rated')
                  _buildStatusBadge('Rated', Colors.grey),
              ],
            ),
            SizedBox(height: 4),
            Text(
              booking.serviceName,
              style: TextStyle(color: Colors.grey[700]),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                SizedBox(width: 8),
                Text(formattedDate),
                SizedBox(width: 16),
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                SizedBox(width: 8),
                Text(formattedTime),
              ],
            ),
            SizedBox(height: 12),
            Divider(),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  booking.price,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: kPrimaryColor),
                ),
                _buildActionButtons(context, booking, viewModel),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, BookingModel booking, MyBookingsViewModel viewModel) {

    if (booking.status == 'upcoming') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          OutlinedButton(
            onPressed: () {  },
            child: Text('Reschedule'),
          ),
          SizedBox(width: 8),
          OutlinedButton(
            onPressed: () {
              viewModel.cancelBooking(booking.id);
            },
            child: Text('Cancel'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red[700],
              side: BorderSide(color: Colors.red[200]!),
            ),
          ),
        ],
      );
    }

    else if (booking.status == 'completed') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          OutlinedButton(
            onPressed: () {
              showRateServiceModal(
                context,
                bookingId: booking.id,
                providerId: booking.providerId,
                providerName: booking.providerName,
              );
            },
            child: Text('Rate Service'),
          ),
          SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {
              viewModel.bookAgain(context, booking);
            },
            child: Text('Book Again'),
          ),
        ],
      );
    }
    else if (booking.status == 'cancelled' || booking.status == 'rated') {
      return ElevatedButton(
        onPressed: () {
          viewModel.bookAgain(context, booking);
        },
        child: Text('Book Again'),
      );
    }

    else {
      return SizedBox.shrink();
    }
  }

  Widget _buildStatusBadge(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
            color: color, fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }
}