import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:Appointly/viewmodels/time_selection_viewmodel.dart';
import 'package:Appointly/models/service_provider.dart';
import 'package:Appointly/viewmodels/provider_details_viewmodel.dart';
import 'package:Appointly/shared/app_colors.dart';
import 'package:Appointly/services/db_service.dart';

class TimeSelectionView extends StatelessWidget {
  final ServiceProvider provider;
  final ProviderServiceModel service;

  const TimeSelectionView({
    Key? key,
    required this.provider,
    required this.service,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => TimeSelectionViewModel(
        dbService: ctx.read<DbService>(),
        provider: provider,
        service: service,
      ),
      // ----------------------------------------
      child: Consumer<TimeSelectionViewModel>(
        builder: (context, viewModel, child) {
          return Scaffold(
            appBar: AppBar(
              title: Text('Select Date & Time'),
              backgroundColor: kLightBackgroundColor,
              elevation: 1,
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            backgroundColor: kLightBackgroundColor,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildDateSelector(context, viewModel),
                Divider(height: 1, thickness: 1),

                Expanded(
                  child: viewModel.isLoading
                      ? Center(child: CircularProgressIndicator(color: kPrimaryColor))
                      : viewModel.errorMessage != null && viewModel.availableTimes.isEmpty
                      ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        viewModel.errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                  )
                      : _buildTimeSlotsGrid(context, viewModel),
                ),
              ],
            ),
            bottomNavigationBar: viewModel.selectedTime != null
                ? Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: () => viewModel.confirmTime(context),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text('Confirm Time'),
              ),
            )
                : null,
          );
        },
      ),
    );
  }

  Widget _buildDateSelector(BuildContext context, TimeSelectionViewModel viewModel) {
    return Container(
      height: 90,
      color: Colors.white,
      padding: EdgeInsets.symmetric(vertical: 12),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 12),
        itemCount: viewModel.availableDates.length,
        itemBuilder: (context, index) {
          final date = viewModel.availableDates[index];
          final bool isSelected = viewModel.selectedDate != null &&
              date.year == viewModel.selectedDate!.year &&
              date.month == viewModel.selectedDate!.month &&
              date.day == viewModel.selectedDate!.day;

          return InkWell(
            onTap: () => viewModel.selectDate(date),
            child: Container(
              width: 65,
              margin: EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isSelected ? kPrimaryColor : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? kPrimaryColor : Colors.grey[300]!,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('EEE').format(date),
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected ? Colors.white : Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    DateFormat('d').format(date),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeSlotsGrid(BuildContext context, TimeSelectionViewModel viewModel) {
    if (viewModel.availableTimes.isEmpty && !viewModel.isLoading) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Text(
            viewModel.errorMessage ?? 'No available time slots for the selected date.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600]),
          ),
        ),
      );
    }

    return GridView.builder(
      padding: EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 2.5,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: viewModel.availableTimes.length,
      itemBuilder: (context, index) {
        final time = viewModel.availableTimes[index];
        final isSelected = viewModel.selectedTime == time;

        return OutlinedButton(
          onPressed: () => viewModel.selectTime(time),
          style: OutlinedButton.styleFrom(
            backgroundColor: isSelected ? kPrimaryColor.withOpacity(0.1) : Colors.white,
            foregroundColor: isSelected ? kPrimaryColor : Colors.black87,
            side: BorderSide(
              color: isSelected ? kPrimaryColor : Colors.grey[300]!,
              width: isSelected ? 1.5 : 1,
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: Text(time),
        );
      },
    );
  }
}