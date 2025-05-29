// screens/admin/pending_spots_screen.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/spot.dart';
import '../../services/database_service.dart';
import '../spot_detail_screen.dart';

class PendingSpotsScreen extends StatefulWidget {
  const PendingSpotsScreen({Key? key}) : super(key: key);

  @override
  State<PendingSpotsScreen> createState() => _PendingSpotsScreenState();
}

class _PendingSpotsScreenState extends State<PendingSpotsScreen> {
  final DatabaseService _databaseService = DatabaseService();
  List<StudySpot> _pendingSpots = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPendingSpots();
  }

  Future<void> _loadPendingSpots() async {
    setState(() => _isLoading = true);
    
    try {
      final spots = await _databaseService.getPendingSpots();
      setState(() {
        _pendingSpots = spots;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _approveSpot(String spotId) async {
    try {
      await _databaseService.approveSpot(spotId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Spot approvato!'),
          backgroundColor: Colors.green,
        ),
      );
      _loadPendingSpots();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Errore: $e')),
      );
    }
  }

  Future<void> _rejectSpot(String spotId) async {
    try {
      await _databaseService.deleteSpot(spotId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Spot rifiutato'),
          backgroundColor: Colors.orange,
        ),
      );
      _loadPendingSpots();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Errore: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Spot in attesa'),
        backgroundColor: const Color(0xFF1A1A2E),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _pendingSpots.isEmpty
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
                        'Nessuno spot in attesa',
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
                  itemCount: _pendingSpots.length,
                  itemBuilder: (context, index) {
                    final spot = _pendingSpots[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SpotDetailScreen(
                                spotId: spot.id,
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(16),
                              ),
                              child: CachedNetworkImage(
                                imageUrl: spot.mainImageUrl,
                                height: 200,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    spot.name,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    spot.address,
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    spot.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () => _rejectSpot(spot.id),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: Colors.red,
                                            side: const BorderSide(
                                              color: Colors.red,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                          child: const Text('Rifiuta'),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () => _approveSpot(spot.id),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xFF4CAF50),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                          child: const Text('Approva'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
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
}