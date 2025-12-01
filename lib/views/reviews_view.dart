import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:Appointly/viewmodels/reviews_viewmodel.dart';
import 'package:Appointly/models/review_model.dart';
import 'package:Appointly/shared/app_colors.dart';
import 'package:Appointly/views/widgets/star_rating_widget.dart';

class ReviewsView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ReviewsViewModel>();
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('My Reviews'),
        backgroundColor: kLightBackgroundColor,
        elevation: 1,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.black54),
            onPressed: viewModel.fetchUserReviews,
          ),
        ],
      ),
      backgroundColor: kLightBackgroundColor,
      body: _buildBody(context, viewModel),
    );
  }
  Widget _buildBody(BuildContext context, ReviewsViewModel viewModel) {
    if (viewModel.isLoading) {
      return Center(child: CircularProgressIndicator(color: kPrimaryColor));
    }
    if (viewModel.errorMessage != null) {
      return Center(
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
                onPressed: viewModel.fetchUserReviews,
                child: Text("Retry"),
              )
            ],
          ),
        ),
      );
    }

    if (viewModel.userReviews.isEmpty) {
      return Center(
        child: Text(
          'You have not written any reviews yet.',
          style: TextStyle(color: Colors.grey[600]),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: viewModel.userReviews.length,
      itemBuilder: (context, index) {
        final review = viewModel.userReviews[index];
        return _buildReviewCard(context, review);
      },
    );
  }
  Widget _buildReviewCard(BuildContext context, ReviewModel review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                review.providerName,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                DateFormat('d MMM yyyy').format(review.createdAt),
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
          SizedBox(height: 6),

          StarRating(
            rating: review.rating,
            size: 16,
          ),

          SizedBox(height: 10),
          if (review.reviewText.isNotEmpty)
            Text(
              review.reviewText,
              style: TextStyle(color: Colors.black87, fontSize: 14, fontStyle: FontStyle.italic),
            )
          else
            Text(
              '(No comment left)',
              style: TextStyle(color: Colors.grey[500], fontSize: 14, fontStyle: FontStyle.italic),
            ),
        ],
      ),
    );
  }

}