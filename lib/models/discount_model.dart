import 'package:cloud_firestore/cloud_firestore.dart';

class DiscountModel {
  final String id;
  final double discountPercentage;
  final bool isActive;

  DiscountModel({
    required this.id,
    required this.discountPercentage,
    required this.isActive,
  });

// A function to convert Firestore data to the model
  factory DiscountModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>? ?? {};

    return DiscountModel(
      id: doc.id,
      discountPercentage: (data['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      isActive: data['isActive'] ?? false,
    );
  }
}