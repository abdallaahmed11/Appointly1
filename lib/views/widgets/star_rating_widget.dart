import 'package:flutter/material.dart';

class StarRating extends StatelessWidget {
  final double rating;
  final ValueChanged<double>? onRatingChanged;
  final int starCount;
  final Color color;
  final double size;

  StarRating({
    this.starCount = 5,
    this.rating = 0.0,
    this.onRatingChanged,
    this.color = Colors.amber,
    this.size = 24.0,
  });

  Widget buildStar(BuildContext context, int index) {
    Icon icon;
    if (index >= rating) {
      icon = Icon(Icons.star_border, color: Colors.grey[400], size: size);
    } else if (index > rating - 1 && index < rating) {
      icon = Icon(Icons.star_half, color: color, size: size);
    } else {
      icon = Icon(Icons.star, color: color, size: size);
    }

    if (onRatingChanged != null) {
      return InkResponse(
        onTap: () => onRatingChanged!(index + 1.0),
        child: icon,
      );
    }

    return icon;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(starCount, (index) => buildStar(context, index)),
    );
  }
}