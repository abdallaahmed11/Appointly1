import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:Appointly/viewmodels/rate_service_viewmodel.dart';
import 'package:Appointly/shared/app_colors.dart';
import 'package:Appointly/services/db_service.dart';
import 'package:Appointly/services/auth_service.dart';
void showRateServiceModal(BuildContext context, {
  required String bookingId,
  required String providerId,
  required String providerName,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) {
      return ChangeNotifierProvider(
        create: (ctx) => RateServiceViewModel(
          dbService: ctx.read<DbService>(),
          authService: ctx.read<AuthService>(),
          bookingId: bookingId,
          providerId: providerId,
          providerName: providerName,
        ),
        child: RateServiceModalContent(),
      );
      // ----------------------------
    },
  );
}
class RateServiceModalContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<RateServiceViewModel>(context);
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Rate Your Experience',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'How was your service at ${viewModel.providerName}?',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600]),
          ),
          SizedBox(height: 20),
          Center(
            child: StarRating(
              rating: viewModel.rating,
              onRatingChanged: (rating) => viewModel.setRating(rating),
            ),
          ),
          SizedBox(height: 20),
          TextField(
            controller: viewModel.reviewController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Write your review (optional)...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: kPrimaryColor),
              ),
            ),
          ),
          SizedBox(height: 12),
          if (viewModel.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text(
                viewModel.errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.red, fontSize: 14),
              ),
            ),

          //  "Submit Review"
          ElevatedButton(
            onPressed: viewModel.isLoading
                ? null
                : () async {
              bool success = await viewModel.submitReview();
              if (success && context.mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Thank you for your review!')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 14),
            ),
            child: viewModel.isLoading
                ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text('Submit Review', style: TextStyle(fontSize: 16)),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}

class StarRating extends StatelessWidget {
  final double rating;
  final ValueChanged<double> onRatingChanged;
  final int starCount;
  final Color color;

  StarRating({
    this.starCount = 5,
    this.rating = 0.0,
    required this.onRatingChanged,
    this.color = Colors.amber,
  });

  Widget buildStar(BuildContext context, int index) {
    Icon icon;
    if (index >= rating) {
      icon = Icon(Icons.star_border, color: Colors.grey[400]);
    } else if (index > rating - 1 && index < rating) {
      icon = Icon(Icons.star_half, color: color);
    } else {
      icon = Icon(Icons.star, color: color);
    }
    return InkResponse(
      onTap: () => onRatingChanged(index + 1.0),
      child: icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(starCount, (index) => buildStar(context, index)),
    );
  }
}