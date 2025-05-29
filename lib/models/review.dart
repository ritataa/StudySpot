// models/review.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Review {
  final String id;
  final String spotId;
  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final double rating;
  final String? comment;
  final DateTime createdAt;
  final List<String> reportedBy;
  final bool isHidden;

  Review({
    required this.id,
    required this.spotId,
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
    required this.rating,
    this.comment,
    required this.createdAt,
    this.reportedBy = const [],
    this.isHidden = false,
  });

  factory Review.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Review(
      id: doc.id,
      spotId: data['spotId'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userPhotoUrl: data['userPhotoUrl'],
      rating: (data['rating'] ?? 0.0).toDouble(),
      comment: data['comment'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      reportedBy: List<String>.from(data['reportedBy'] ?? []),
      isHidden: data['isHidden'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'spotId': spotId,
      'userId': userId,
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'rating': rating,
      'comment': comment,
      'createdAt': Timestamp.fromDate(createdAt),
      'reportedBy': reportedBy,
      'isHidden': isHidden,
    };
  }
}