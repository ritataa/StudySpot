// models/app_user.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final bool isAdmin;
  final DateTime createdAt;
  final List<String> favoriteSpots;
  final List<String> reportedSpots;
  final List<String> reportedReviews;

  AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.isAdmin = false,
    required this.createdAt,
    this.favoriteSpots = const [],
    this.reportedSpots = const [],
    this.reportedReviews = const [],
  });

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return AppUser(
      uid: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      photoUrl: data['photoUrl'],
      isAdmin: data['isAdmin'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      favoriteSpots: List<String>.from(data['favoriteSpots'] ?? []),
      reportedSpots: List<String>.from(data['reportedSpots'] ?? []),
      reportedReviews: List<String>.from(data['reportedReviews'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'isAdmin': isAdmin,
      'createdAt': Timestamp.fromDate(createdAt),
      'favoriteSpots': favoriteSpots,
      'reportedSpots': reportedSpots,
      'reportedReviews': reportedReviews,
    };
  }
}
