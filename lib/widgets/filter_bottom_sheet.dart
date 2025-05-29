// widgets/filter_bottom_sheet.dart
import 'package:flutter/material.dart';
import '../models/spot.dart';
import '../models/spot_features.dart';

class FilterBottomSheet extends StatefulWidget {
  final List<String> selectedFilters;
  final SpotType? selectedType;
  final bool? isPaidFilter;
  final Function(List<String>, SpotType?, bool?) onApplyFilters;

  const FilterBottomSheet({
    Key? key,
    required this.selectedFilters,
    this.selectedType,
    this.isPaidFilter,
    required this.onApplyFilters,
  }) : super(key: key);

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late List<String> _tempFilters;
  SpotType? _tempType;
  bool? _tempIsPaid;

  @override
  void initState() {
    super.initState();
    _tempFilters = List.from(widget.selectedFilters);
    _tempType = widget.selectedType;
    _tempIsPaid = widget.isPaidFilter;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Filtri',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _tempFilters.clear();
                      _tempType = null;
                      _tempIsPaid = null;
                    });
                  },
                  child: const Text('Resetta'),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                // Tipo di spot
                Text(
                  'Tipo di spot',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildTypeChip(null, 'Tutti'),
                    ...SpotType.values.map((type) {
                      return _buildTypeChip(type, _getTypeName(type));
                    }).toList(),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Pagamento
                Text(
                  'Costo',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildPaymentChip(null, 'Tutti'),
                    const SizedBox(width: 8),
                    _buildPaymentChip(false, 'Gratuito'),
                    const SizedBox(width: 8),
                    _buildPaymentChip(true, 'A pagamento'),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Caratteristiche
                Text(
                  'Caratteristiche',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: SpotFeatures.availableFeatures.map((feature) {
                    final isSelected = _tempFilters.contains(feature['id']);
                    return FilterChip(
                      label: Text(feature['name']),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _tempFilters.add(feature['id']);
                          } else {
                            _tempFilters.remove(feature['id']);
                          }
                        });
                      },
                      selectedColor: const Color(0xFFE8F5FF),
                      checkmarkColor: const Color(0xFF1976D2),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
          // Bottom actions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Annulla'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onApplyFilters(_tempFilters, _tempType, _tempIsPaid);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6B6B),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Applica'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeChip(SpotType? type, String label) {
    final isSelected = _tempType == type;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _tempType = selected ? type : null;
        });
      },
      selectedColor: const Color(0xFFFF6B6B),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
      ),
    );
  }

  Widget _buildPaymentChip(bool? isPaid, String label) {
    final isSelected = _tempIsPaid == isPaid;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _tempIsPaid = selected ? isPaid : null;
        });
      },
      selectedColor: const Color(0xFF4CAF50),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
      ),
    );
  }

  String _getTypeName(SpotType type) {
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
}