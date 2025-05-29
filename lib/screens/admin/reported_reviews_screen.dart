// screens/admin/reported_reviews_screen.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../models/review.dart';
import '../../services/database_service.dart';

class ReportedReviewsScreen extends StatefulWidget {
  const ReportedReviewsScreen({Key? key}) : super(key: key);

  @override
  State<ReportedReviewsScreen> createState() => _ReportedReviewsScreenState();
}

class _ReportedReviewsScreenState extends State<ReportedReviewsScreen> {
  final DatabaseService _databaseService = DatabaseService();
  List<Review> _reportedReviews = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReportedReviews();
  }

  Future<void> _loadReportedReviews() async {
    setState(() => _isLoading = true);
    
    try {
      final reviews = await _databaseService.getReportedReviews();
      setState(() {
        _reportedReviews = reviews;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _hideReview(String reviewId) async {
    try {
      await _databaseService.hideReview(reviewId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recensione nascosta'),
          backgroundColor: Colors.orange,
        ),
      );
      _loadReportedReviews();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Errore: $e')),
      );
    }
  }

  Future<void> _dismissReport(Review review) async {
    // Rimuovi il report mantenendo la recensione visibile
    // Implementa la logica per rimuovere i report
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Segnalazione ignorata'),
        backgroundColor: Colors.green,
      ),
    );
    _loadReportedReviews();
  }

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('dd/MM/yyyy HH:mm', 'it_IT');
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Recensioni segnalate'),
        backgroundColor: const Color(0xFF1A1A2E),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _reportedReviews.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Nessuna recensione segnalata',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _reportedReviews.length,
                  itemBuilder: (context, index) {
                    final review = _reportedReviews[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header con info segnalazione
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.warning,
                                    color: Colors.red,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Segnalata da ${review.reportedBy.length} utenti',
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            
                            // Info recensore
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: Colors.grey[300],
                                  backgroundImage: review.userPhotoUrl != null
                                      ? CachedNetworkImageProvider(
                                          review.userPhotoUrl!)
                                      : null,
                                  child: review.userPhotoUrl == null
                                      ? Text(
                                          review.userName
                                              .substring(0, 1)
                                              .toUpperCase(),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        review.userName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        dateFormatter.format(review.createdAt),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Rating
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      color: Colors.amber,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      review.rating.toStringAsFixed(1),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            
                            // Commento
                            if (review.comment != null &&
                                review.comment!.isNotEmpty) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  review.comment!,
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    height: 1.4,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                            
                            // Azioni
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => _dismissReport(review),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.green,
                                      side: const BorderSide(
                                        color: Colors.green,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text('Ignora segnalazione'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => _hideReview(review.id),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text('Nascondi recensione'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}