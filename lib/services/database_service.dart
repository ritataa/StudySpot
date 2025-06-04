// services/database_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../models/spot.dart';
import '../models/review.dart';
import '../models/app_user.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Spots
  Future<List<StudySpot>> getApprovedSpots({
    Position? userLocation,
    List<String>? filters,
    SpotType? type,
    bool? isPaid,
  }) async {
    Query query = _firestore
        .collection('spots')
        .where('isApproved', isEqualTo: true);

    if (type != null) {
      query = query.where('type', isEqualTo: type.toString().split('.').last);
    }

    if (isPaid != null) {
      query = query.where('isPaid', isEqualTo: isPaid);
    }

    final snapshot = await query.get();
    List<StudySpot> spots = snapshot.docs
        .map((doc) => StudySpot.fromFirestore(doc))
        .toList();

    // Filtra per features
    if (filters != null && filters.isNotEmpty) {
      spots = spots.where((spot) {
        return filters.every((filter) => spot.features.contains(filter));
      }).toList();
    }

    // Ordina per distanza se la posizione è disponibile
    if (userLocation != null) {
      spots.sort((a, b) {
        double distanceA = Geolocator.distanceBetween(
          userLocation.latitude,
          userLocation.longitude,
          a.location.latitude,
          a.location.longitude,
        );
        double distanceB = Geolocator.distanceBetween(
          userLocation.latitude,
          userLocation.longitude,
          b.location.latitude,
          b.location.longitude,
        );
        return distanceA.compareTo(distanceB);
      });
    }

    return spots;
  }

  Future<void> addSpot(StudySpot spot) async {
    await _firestore.collection('spots').add(spot.toFirestore());
  }

  Future<void> updateSpot(String spotId, Map<String, dynamic> data) async {
    await _firestore.collection('spots').doc(spotId).update(data);
  }

  Future<void> deleteSpot(String spotId) async {
    await _firestore.collection('spots').doc(spotId).delete();
  }

  Stream<StudySpot> getSpotStream(String spotId) {
    return _firestore
        .collection('spots')
        .doc(spotId)
        .snapshots()
        .map((doc) => StudySpot.fromFirestore(doc));
  }

  // Reviews
  Future<List<Review>> getSpotReviews(String spotId) async {
    final snapshot = await _firestore
        .collection('reviews')
        .where('spotId', isEqualTo: spotId)
        .where('isHidden', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => Review.fromFirestore(doc)).toList();
  }

  Future<void> addReview(Review review) async {
    final batch = _firestore.batch();
    
    // Aggiungi recensione
    final reviewRef = _firestore.collection('reviews').doc();
    batch.set(reviewRef, review.toFirestore());
    
    // Aggiorna statistiche spot
    final spotRef = _firestore.collection('spots').doc(review.spotId);
    final spotDoc = await spotRef.get();
    final spotData = spotDoc.data() as Map<String, dynamic>;
    
    final currentRating = (spotData['averageRating'] ?? 0.0).toDouble();
    final currentCount = spotData['reviewCount'] ?? 0;
    
    final newCount = currentCount + 1;
    final newRating = ((currentRating * currentCount) + review.rating) / newCount;
    
    batch.update(spotRef, {
      'averageRating': newRating,
      'reviewCount': newCount,
    });
    
    await batch.commit();
  }

  Future<void> reportReview(String reviewId, String userId) async {
    await _firestore.collection('reviews').doc(reviewId).update({
      'reportedBy': FieldValue.arrayUnion([userId]),
    });
  }

  Future<void> reportSpot(String spotId, String userId) async {
    await _firestore.collection('spots').doc(spotId).update({
      'reportedBy': FieldValue.arrayUnion([userId]),
    });
  }

  // Admin
  Future<List<StudySpot>> getPendingSpots() async {
    final snapshot = await _firestore
        .collection('spots')
        .where('isApproved', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => StudySpot.fromFirestore(doc)).toList();
  }

  Future<void> approveSpot(String spotId) async {
    await _firestore.collection('spots').doc(spotId).update({
      'isApproved': true,
    });
  }

  Future<List<Review>> getReportedReviews() async {
    final snapshot = await _firestore.collection('reviews').get();

    return snapshot.docs
        .map((doc) => Review.fromFirestore(doc))
        .where((review) => review.reportedBy.isNotEmpty)
        .toList();
  }

  Future<void> hideReview(String reviewId) async {
    await _firestore.collection('reviews').doc(reviewId).update({
      'isHidden': true,
    });
  }

  // Users
  Future<void> toggleFavorite(String userId, String spotId) async {
    final userRef = _firestore.collection('users').doc(userId);
    final userDoc = await userRef.get();
    final userData = userDoc.data() as Map<String, dynamic>;
    
    List<String> favorites = List<String>.from(userData['favoriteSpots'] ?? []);
    
    if (favorites.contains(spotId)) {
      favorites.remove(spotId);
    } else {
      favorites.add(spotId);
    }
    
    await userRef.update({'favoriteSpots': favorites});
  }

  Future<List<StudySpot>> getFavoriteSpots(String userId) async {
    final userDoc = await _firestore.collection('users').doc(userId).get();
    final userData = userDoc.data() as Map<String, dynamic>;
    
    List<String> favoriteIds = List<String>.from(userData['favoriteSpots'] ?? []);
    if (favoriteIds.isEmpty) return [];
    
    final snapshot = await _firestore
        .collection('spots')
        .where(FieldPath.documentId, whereIn: favoriteIds)
        .get();
    
    return snapshot.docs.map((doc) => StudySpot.fromFirestore(doc)).toList();
  }
}