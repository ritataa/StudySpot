// screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../models/spot.dart';
import '../services/database_service.dart';
import '../services/location_service.dart';
import '../widgets/spot_card.dart';
import '../widgets/filter_bottom_sheet.dart';
import 'spot_detail_screen.dart';
import 'add_spot_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseService _databaseService = DatabaseService();
  final LocationService _locationService = LocationService();
  final TextEditingController _searchController = TextEditingController();
  
  List<StudySpot> _spots = [];
  List<StudySpot> _filteredSpots = [];
  Position? _userLocation;
  bool _isLoading = true;
  List<String> _selectedFilters = [];
  SpotType? _selectedType;
  bool? _isPaidFilter;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    _userLocation = await _locationService.getCurrentLocation();
    await _loadSpots();
  }

  Future<void> _loadSpots() async {
    setState(() => _isLoading = true);
    
    try {
      final spots = await _databaseService.getApprovedSpots(
        userLocation: _userLocation,
        filters: _selectedFilters,
        type: _selectedType,
        isPaid: _isPaidFilter,
      );
      
      setState(() {
        _spots = spots;
        _filteredSpots = spots;
        _isLoading = false;
      });
      _filterSpots();
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Errore nel caricamento degli spot')),
      );
    }
  }

  void _filterSpots() {
    setState(() {
      _filteredSpots = _spots.where((spot) {
        final nameMatch = spot.name.toLowerCase().contains(_searchQuery.toLowerCase());
        final addressMatch = spot.address.toLowerCase().contains(_searchQuery.toLowerCase());
        return nameMatch || addressMatch;
      }).toList();
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _filterSpots();
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterBottomSheet(
        selectedFilters: _selectedFilters,
        selectedType: _selectedType,
        isPaidFilter: _isPaidFilter,
        onApplyFilters: (filters, type, isPaid) {
          setState(() {
            _selectedFilters = filters;
            _selectedType = type;
            _isPaidFilter = isPaid;
          });
          _loadSpots();
          Navigator.pop(context);
        },
      ),
    );
  }

  void _onCategoryTap(SpotType type) {
    setState(() {
      _selectedType = _selectedType == type ? null : type;
    });
    _loadSpots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: RefreshIndicator(
        onRefresh: _loadSpots,
        color: const Color(0xFFFF6B6B),
        child: CustomScrollView(
          slivers: [
            // App Bar moderna
            SliverAppBar(
              expandedHeight: 120,
              floating: true,
              pinned: true,
              elevation: 0,
              backgroundColor: Colors.white,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(30),
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Saluto e posizione
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Ciao! 👋',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF1A1A2E),
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                    Text(
                                      'Trova il tuo posto studio ideale',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF6B6B).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Icon(
                                  Icons.notifications_outlined,
                                  color: const Color(0xFFFF6B6B),
                                  size: 24,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            
            // Barra di ricerca e filtri
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  children: [
                    // Barra di ricerca
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: _onSearchChanged,
                        decoration: InputDecoration(
                          hintText: 'Cerca per nome o indirizzo...',
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          prefixIcon: Icon(
                            Icons.search,
                            color: Colors.grey[400],
                          ),
                          suffixIcon: GestureDetector(
                            onTap: _showFilterBottomSheet,
                            child: Container(
                              margin: const EdgeInsets.all(8),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF6B6B),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Stack(
                                children: [
                                  const Icon(
                                    Icons.tune,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  if (_selectedFilters.isNotEmpty || 
                                      _selectedType != null || 
                                      _isPaidFilter != null)
                                    Positioned(
                                      right: 0,
                                      top: 0,
                                      child: Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: Colors.orange,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // Categorie orizzontali
                    SizedBox(
                      height: 100,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: SpotType.values.length,
                        itemBuilder: (context, index) {
                          final type = SpotType.values[index];
                          final isSelected = _selectedType == type;
                          
                          return GestureDetector(
                            onTap: () => _onCategoryTap(type),
                            child: Container(
                              margin: EdgeInsets.only(
                                left: index == 0 ? 0 : 12,
                                right: index == SpotType.values.length - 1 ? 0 : 0,
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: isSelected 
                                          ? const Color(0xFFFF6B6B)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.05),
                                          blurRadius: 10,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      _getCategoryIcon(type),
                                      color: isSelected 
                                          ? Colors.white 
                                          : const Color(0xFFFF6B6B),
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _getCategoryName(type),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: isSelected 
                                          ? FontWeight.w600 
                                          : FontWeight.w500,
                                      color: isSelected 
                                          ? const Color(0xFFFF6B6B) 
                                          : Colors.grey[600],
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Header sezione
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 30, 20, 20),
                child: Row(
                  children: [
                    Text(
                      'Spot nelle vicinanze',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1A1A2E),
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${_filteredSpots.length} spot',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Lista spot
            if (_isLoading)
              SliverToBoxAdapter(
                child: _buildLoadingShimmer(),
              )
            else if (_filteredSpots.isEmpty)
              SliverToBoxAdapter(
                child: _buildEmptyState(),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final spot = _filteredSpots[index];
                      final distance = _userLocation != null
                          ? _locationService.calculateDistance(
                              _userLocation!.latitude,
                              _userLocation!.longitude,
                              spot.location.latitude,
                              spot.location.longitude,
                            )
                          : null;
                      
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: SpotCard(
                          spot: spot,
                          distance: distance,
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
                        ),
                      );
                    },
                    childCount: _filteredSpots.length,
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF6B6B).withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddSpotScreen()),
            );
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          label: const Text(
            'Aggiungi Spot',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          icon: const Icon(
            Icons.add_location_alt,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(SpotType type) {
    switch (type) {
      case SpotType.library:
        return Icons.local_library;
      case SpotType.cafe:
        return Icons.local_cafe;
      case SpotType.park:
        return Icons.park;
      case SpotType.studyRoom:
        return Icons.meeting_room;
      case SpotType.coworking:
        return Icons.business_center;
      case SpotType.other:
        return Icons.place;
    }
  }

  String _getCategoryName(SpotType type) {
    switch (type) {
      case SpotType.library:
        return 'Biblioteca';
      case SpotType.cafe:
        return 'Bar/Caffè';
      case SpotType.park:
        return 'Parco';
      case SpotType.studyRoom:
        return 'Aula studio';
      case SpotType.coworking:
        return 'Coworking';
      case SpotType.other:
        return 'Altro';
    }
  }

  Widget _buildLoadingShimmer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        children: List.generate(
          3,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(
                height: 280,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B6B).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.search_off,
                size: 60,
                color: const Color(0xFFFF6B6B).withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _searchQuery.isNotEmpty 
                  ? 'Nessun risultato trovato'
                  : 'Nessuno spot nelle vicinanze',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A2E),
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Prova con una ricerca diversa'
                  : 'Sii il primo ad aggiungere uno spot nella tua zona!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            if (_searchQuery.isNotEmpty) ...[
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  _searchController.clear();
                  _onSearchChanged('');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B6B),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 15,
                  ),
                ),
                child: const Text(
                  'Cancella ricerca',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}