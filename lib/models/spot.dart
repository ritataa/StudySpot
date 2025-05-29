// models/spot.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class StudySpot {
  final String id;
  final String name;
  final String address;
  final GeoPoint location;
  final String mainImageUrl;
  final List<String> additionalImages;
  final List<String> features;
  final String description;
  final String userId;
  final DateTime createdAt;
  final bool isApproved;
  final double averageRating;
  final int reviewCount;
  final SpotType type;
  final bool isPaid;
  final String? website;
  final String? phone;
  final Map<String, String>? openingHours;

  StudySpot({
    required this.id,
    required this.name,
    required this.address,
    required this.location,
    required this.mainImageUrl,
    this.additionalImages = const [],
    required this.features,
    required this.description,
    required this.userId,
    required this.createdAt,
    this.isApproved = false,
    this.averageRating = 0.0,
    this.reviewCount = 0,
    required this.type,
    this.isPaid = false,
    this.website,
    this.phone,
    this.openingHours,
  });

  factory StudySpot.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return StudySpot(
      id: doc.id,
      name: data['name'] ?? '',
      address: data['address'] ?? '',
      location: data['location'] ?? GeoPoint(0, 0),
      mainImageUrl: data['mainImageUrl'] ?? '',
      additionalImages: List<String>.from(data['additionalImages'] ?? []),
      features: List<String>.from(data['features'] ?? []),
      description: data['description'] ?? '',
      userId: data['userId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      isApproved: data['isApproved'] ?? false,
      averageRating: (data['averageRating'] ?? 0.0).toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
      type: SpotType.values.firstWhere(
        (e) => e.toString() == 'SpotType.${data['type']}',
        orElse: () => SpotType.other,
      ),
      isPaid: data['isPaid'] ?? false,
      website: data['website'],
      phone: data['phone'],
      openingHours: data['openingHours'] != null 
        ? Map<String, String>.from(data['openingHours'])
        : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'address': address,
      'location': location,
      'mainImageUrl': mainImageUrl,
      'additionalImages': additionalImages,
      'features': features,
      'description': description,
      'userId': userId,
      'createdAt': Timestamp.fromDate(createdAt),
      'isApproved': isApproved,
      'averageRating': averageRating,
      'reviewCount': reviewCount,
      'type': type.toString().split('.').last,
      'isPaid': isPaid,
      'website': website,
      'phone': phone,
      'openingHours': openingHours,
    };
  }
}

enum SpotType {
  library,
  cafe,
  park,
  studyRoom,
  coworking,
  other,
}
