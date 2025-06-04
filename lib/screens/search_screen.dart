import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../models/spot.dart';
import '../models/spot_features.dart';
import '../services/database_service.dart';
import '../widgets/spot_card.dart';
import 'spot_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final DatabaseService _databaseService = DatabaseService();
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  List<StudySpot> _allSpots = [];
  List<StudySpot> _filteredSpots = [];
  List<String> _selectedFeatures = [];
  SpotType? _selectedType;
  bool? _isPaidFilter;
  bool _isLoading = true;
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadSpots();
    _searchController.addListener(_performSearch);
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSpots() async {
    setState(() => _isLoading = true);
    
    try {
      final spots = await _databaseService.getAllApprovedSpots();
      setState(() {
        _allSpots = spots;
        _filteredSpots = spots;
        _isLoading = false;
      });
      _animationController.forward();
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _performSearch() {
    final query = _searchController.text.toLowerCase();
    
    setState(() {
      _filteredSpots = _allSpots.where((spot) {
        // Filtro per testo
        final matchesText = query.isEmpty ||
            spot.name.toLowerCase().contains(query) ||
            spot.address.toLowerCase().contains(query) ||
            spot.description.toLowerCase().contains(query);
        
        // Filtro per tipo
        final matchesType = _selectedType == null || spot.type == _selectedType;
        
        // Filtro per pagamento
        final matchesPaid = _isPaidFilter == null || spot.isPaid == _isPaidFilter;
        
        // Filtro per features
        final matchesFeatures = _selectedFeatures.isEmpty ||
            _selectedFeatures.every((feature) => spot.features.contains(feature));
        
        return matchesText && matchesType && matchesPaid && matchesFeatures;
      }).toList();
    });
  }

  void _clearFilters() {
    setState(() {
      _selectedFeatures.clear();
      _selectedType = null;
      _isPaidFilter = null;
      _searchController.clear();
    });
    _performSearch();
  }

  void _navigateToSpotDetail(StudySpot spot) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            SpotDetailScreen(spotId: spot.id),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            if (_showFilters) _buildFiltersSection(),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top bar
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Color(0xFF1A1A2E),
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF42A5F5).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.search,
                  color: Color(0xFF42A5F5),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cerca Spot',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Poppins',
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    Text(
                      'Trova il posto perfetto',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Search bar
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.withOpacity(0.2)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF1A1A2E),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Cerca per nome, indirizzo...',
                      hintStyle: TextStyle(color: Colors.grey[500]),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF42A5F5),
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear();
                                _performSearch();
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () {
                  setState(() => _showFilters = !_showFilters);
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _showFilters ? const Color(0xFFFF6B6B) : const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _showFilters 
                          ? const Color(0xFFFF6B6B) 
                          : Colors.grey.withOpacity(0.2),
                    ),
                  ),
                  child: Icon(
                    Icons.tune,
                    color: _showFilters ? Colors.white : const Color(0xFF1A1A2E),
                  ),
                ),
              ),
            ],
          ),
          
          // Results count
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                '${_filteredSpots.length} spot trovati',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              if (_hasActiveFilters())
                GestureDetector(
                  onTap: _clearFilters,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B6B).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Rimuovi filtri',
                      style: TextStyle(
                        color: Color(0xFFFF6B6B),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersSection() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0x1A000000)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tipo di spot
          const Text(
            'Tipo di spot',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A2E),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFilterChip(
                label: 'Tutti',
                isSelected: _selectedType == null,
                onTap: () {
                  setState(() => _selectedType = null);
                  _performSearch();
                },
              ),
              ...SpotType.values.map((type) => _buildFilterChip(
                label: _getTypeLabel(type),
                isSelected: _selectedType == type,
                onTap: () {
                  setState(() => _selectedType = _selectedType == type ? null : type);
                  _performSearch();
                },
              )).toList(),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Pagamento
          const Text(
            'Accesso',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A2E),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildFilterChip(
                  label: 'Gratuito',
                  isSelected: _isPaidFilter == false,
                  onTap: () {
                    setState(() => _isPaidFilter = _isPaidFilter == false ? null : false);
                    _performSearch();
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildFilterChip(
                  label: 'A pagamento',
                  isSelected: _isPaidFilter == true,
                  onTap: () {
                    setState(() => _isPaidFilter = _isPaidFilter == true ? null : true);
                    _performSearch();
                  },
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Caratteristiche
          const Text(
            'Caratteristiche',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A2E),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: SpotFeatures.availableFeatures.map((feature) {
              final isSelected = _selectedFeatures.contains(feature['id']);
              return _buildFilterChip(
                label: feature['name'],
                isSelected: isSelected,
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      _selectedFeatures.remove(feature['id']);
                    } else {
                      _selectedFeatures.add(feature['id']);
                    }
                  });
                  _performSearch();
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFF6B6B) : const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected 
                ? const Color(0xFFFF6B6B) 
                : Colors.grey.withOpacity(0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF1A1A2E),
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_filteredSpots.isEmpty) {
      return _buildEmptyState();
    }

    return _buildResultsList();
  }

  Widget _buildLoadingState() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 1,
          childAspectRatio: 3.2,
          mainAxisSpacing: 16,
        ),
        itemCount: 8,
        itemBuilder: (context, index) {
          return Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: const Color(0xFF42A5F5).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.search_off,
                    size: 60,
                    color: const Color(0xFF42A5F5).withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  'Nessun risultato',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Poppins',
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _searchController.text.isNotEmpty
                      ? 'Nessun spot trovato per "${_searchController.text}"'
                      : 'Prova a modificare i filtri di ricerca',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
                if (_hasActiveFilters()) ...[
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: _clearFilters,
                    icon: const Icon(Icons.clear_all, color: Colors.white),
                    label: const Text(
                      'Rimuovi filtri',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6B6B),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultsList() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 1,
              childAspectRatio: 3.2,
              mainAxisSpacing: 16,
            ),
            itemCount: _filteredSpots.length,
            itemBuilder: (context, index) {
              final spot = _filteredSpots[index];
              return AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  final animationValue = Curves.easeOutCubic.transform(
                    (_animationController.value - (index * 0.05)).clamp(0.0, 1.0),
                  );
                  return Transform.translate(
                    offset: Offset(0, 30 * (1 - animationValue)),
                    child: Opacity(
                      opacity: animationValue,
                      child: GestureDetector(
                        onTap: () => _navigateToSpotDetail(spot),
                        child: SpotCard(
                          spot: spot,
                          onTap: () => _navigateToSpotDetail(spot),
                          heroTag: 'search_${spot.id}',
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  bool _hasActiveFilters() {
    return _selectedType != null ||
           _isPaidFilter != null ||
           _selectedFeatures.isNotEmpty ||
           _searchController.text.isNotEmpty;
  }

  String _getTypeLabel(SpotType type) {
    switch (type) {
      case SpotType.library: return 'Biblioteca';
      case SpotType.cafe: return 'Bar/Caffè';
      case SpotType.park: return 'Parco';
      case SpotType.studyRoom: return 'Aula studio';
      case SpotType.coworking: return 'Coworking';
      case SpotType.other: return 'Altro';
    }
  }
} 