// screens/add_spot_screen.dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';
import '../models/spot.dart';
import '../models/spot_features.dart';
import '../services/database_service.dart';
import '../services/storage_service.dart';
import '../services/auth_service.dart';
import '../services/location_service.dart';
import '../config/api_keys.dart';

class AddSpotScreen extends StatefulWidget {
  const AddSpotScreen({Key? key}) : super(key: key);

  @override
  State<AddSpotScreen> createState() => _AddSpotScreenState();
}

class _AddSpotScreenState extends State<AddSpotScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _websiteController = TextEditingController();
  
  final DatabaseService _databaseService = DatabaseService();
  final StorageService _storageService = StorageService();
  final AuthService _authService = AuthService();
  final LocationService _locationService = LocationService();
  final ImagePicker _imagePicker = ImagePicker();
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  SpotType _selectedType = SpotType.other;
  List<String> _selectedFeatures = [];
  bool _isPaid = false;
  XFile? _mainImage;
  List<XFile> _additionalImages = [];
  GeoPoint? _selectedLocation;
  bool _isLoading = false;
  int _currentStep = 0;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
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
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pageController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  Future<void> _pickMainImage() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1080,
      maxHeight: 1080,
      imageQuality: 85,
    );
    
    if (image != null) {
      setState(() => _mainImage = image);
    }
  }

  Future<void> _pickAdditionalImages() async {
    final List<XFile> images = await _imagePicker.pickMultiImage(
      maxWidth: 1080,
      maxHeight: 1080,
      imageQuality: 85,
    );
    
    setState(() {
      _additionalImages.addAll(images);
      if (_additionalImages.length > 5) {
        _additionalImages = _additionalImages.sublist(0, 5);
      }
    });
  }

  void _removeAdditionalImage(int index) {
    setState(() {
      _additionalImages.removeAt(index);
    });
  }

  Future<void> _selectLocation(Prediction prediction) async {
    setState(() {
      _selectedLocation = GeoPoint(45.4642, 9.1900); // Milano
      _addressController.text = prediction.description ?? '';
    });
  }

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _canProceedFromStep(int step) {
    switch (step) {
      case 0:
        return _nameController.text.isNotEmpty && 
               _descriptionController.text.isNotEmpty &&
               _addressController.text.isNotEmpty &&
               _mainImage != null;
      case 1:
        return true; // Features are optional
      case 2:
        return true;
      default:
        return false;
    }
  }

  Future<void> _submitSpot() async {
    if (!_formKey.currentState!.validate()) return;
    if (_mainImage == null) {
      _showErrorSnackBar('Seleziona un\'immagine principale');
      return;
    }
    if (_selectedLocation == null) {
      _showErrorSnackBar('Seleziona una posizione');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = _authService.currentUser;
      if (user == null) throw Exception('Utente non autenticato');

      final mainImageUrl = await _storageService.uploadImage(
        File(_mainImage!.path),
        'spots/${DateTime.now().millisecondsSinceEpoch}_main.jpg',
      );

      List<String> additionalUrls = [];
      if (_additionalImages.isNotEmpty) {
        additionalUrls = await _storageService.uploadMultipleImages(
          _additionalImages,
          'spots/${DateTime.now().millisecondsSinceEpoch}',
        );
      }

      final spot = StudySpot(
        id: '',
        name: _nameController.text,
        address: _addressController.text,
        location: _selectedLocation!,
        mainImageUrl: mainImageUrl,
        additionalImages: additionalUrls,
        features: _selectedFeatures,
        description: _descriptionController.text,
        userId: user.uid,
        createdAt: DateTime.now(),
        type: _selectedType,
        isPaid: _isPaid,
        phone: _phoneController.text.isNotEmpty ? _phoneController.text : null,
        website: _websiteController.text.isNotEmpty ? _websiteController.text : null,
      );

      await _databaseService.addSpot(spot);

      _showSuccessDialog();
    } catch (e) {
      _showErrorSnackBar('Errore: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFFF6B6B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(32),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: Color(0xFF4CAF50),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Spot Inviato!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                fontFamily: 'Poppins',
                color: Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Il tuo spot è stato inviato per l\'approvazione. Riceverai una notifica quando sarà pubblicato.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close dialog
                  Navigator.of(context).pop(); // Go back to previous screen
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Perfetto!',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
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
            // Custom Header con progress
            _buildHeader(),
            
            // Content
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildBasicInfoStep(),
                      _buildFeaturesStep(),
                      _buildImagesStep(),
                    ],
                  ),
                ),
              ),
            ),
            
            // Navigation buttons
            _buildNavigationButtons(),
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
              const Spacer(),
              const Text(
                'Aggiungi Spot',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Poppins',
                  color: Color(0xFF1A1A2E),
                ),
              ),
              const Spacer(),
              const SizedBox(width: 40), // Balance space
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Progress indicator
          Row(
            children: [
              Expanded(child: _buildProgressStep(0, 'Info', 'Informazioni di base')),
              Container(width: 8, height: 2, color: Colors.grey[300]),
              Expanded(child: _buildProgressStep(1, 'Features', 'Caratteristiche')),
              Container(width: 8, height: 2, color: Colors.grey[300]),
              Expanded(child: _buildProgressStep(2, 'Media', 'Immagini')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressStep(int step, String title, String subtitle) {
    final isActive = step <= _currentStep;
    final isCurrent = step == _currentStep;
    
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFFFF6B6B) : Colors.grey[200],
            shape: BoxShape.circle,
            boxShadow: isCurrent ? [
              BoxShadow(
                color: const Color(0xFFFF6B6B).withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ] : null,
          ),
          child: Center(
            child: isActive && step < _currentStep
                ? const Icon(Icons.check, color: Colors.white, size: 20)
                : Text(
                    '${step + 1}',
                    style: TextStyle(
                      color: isActive ? Colors.white : Colors.grey[600],
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isActive ? const Color(0xFF1A1A2E) : Colors.grey[500],
          ),
        ),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildBasicInfoStep() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Step title
          const Text(
            'Informazioni di base',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              fontFamily: 'Poppins',
              color: Color(0xFF1A1A2E),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Iniziamo con le informazioni essenziali del tuo spot',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 32),
          
          // Immagine principale
          _buildMainImagePicker(),
          const SizedBox(height: 24),
          
          // Nome
          _buildModernTextField(
            controller: _nameController,
            label: 'Nome dello spot',
            hint: 'Es. Biblioteca Centrale',
            icon: Icons.location_on_outlined,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Inserisci il nome dello spot';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          
          // Tipo
          _buildTypeSelector(),
          const SizedBox(height: 20),
          
          // Indirizzo
          _buildAddressField(),
          const SizedBox(height: 20),
          
          // Descrizione
          _buildModernTextField(
            controller: _descriptionController,
            label: 'Descrizione',
            hint: 'Descrivi il tuo spot...',
            icon: Icons.description_outlined,
            maxLines: 4,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Inserisci una descrizione';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMainImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Immagine principale *',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A1A2E),
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _pickMainImage,
          child: Container(
            height: 200,
            decoration: BoxDecoration(
              color: _mainImage == null ? const Color(0xFFF8F9FA) : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _mainImage == null 
                    ? Colors.grey.withOpacity(0.3)
                    : const Color(0xFF4CAF50),
                width: 2,
              ),
              boxShadow: _mainImage != null ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ] : null,
            ),
            child: _mainImage == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF6B6B).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add_photo_alternate_outlined,
                          size: 40,
                          color: Color(0xFFFF6B6B),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Tocca per aggiungere',
                        style: TextStyle(
                          color: Color(0xFF1A1A2E),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Immagine principale del tuo spot',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  )
                : Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.file(
                          File(_mainImage!.path),
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.edit,
                            color: Color(0xFF1A1A2E),
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label + (validator != null ? ' *' : ''),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A1A2E),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: validator,
          style: const TextStyle(
            fontSize: 16,
            color: Color(0xFF1A1A2E),
          ),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: const Color(0xFFFF6B6B)),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey.withOpacity(0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFFF6B6B), width: 2),
            ),
            contentPadding: const EdgeInsets.all(20),
            hintStyle: TextStyle(color: Colors.grey[500]),
          ),
        ),
      ],
    );
  }

  Widget _buildTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tipo di spot *',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A1A2E),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
          ),
          child: DropdownButtonFormField<SpotType>(
            value: _selectedType,
            decoration: const InputDecoration(
              border: InputBorder.none,
              prefixIcon: Icon(Icons.category_outlined, color: Color(0xFFFF6B6B)),
            ),
            items: SpotType.values.map((type) {
              String label = _getTypeLabel(type);
              IconData typeIcon = _getTypeIcon(type);
              return DropdownMenuItem(
                value: type,
                child: Row(
                  children: [
                    Icon(typeIcon, size: 20, color: _getTypeColor(type)),
                    const SizedBox(width: 12),
                    Text(label),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) => setState(() => _selectedType = value!),
          ),
        ),
      ],
    );
  }

  Widget _buildAddressField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Indirizzo *',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A1A2E),
          ),
        ),
        const SizedBox(height: 12),
        GooglePlaceAutoCompleteTextField(
          textEditingController: _addressController,
          googleAPIKey: ApiKeys.googlePlacesApiKey,
          inputDecoration: InputDecoration(
            hintText: 'Cerca indirizzo...',
            prefixIcon: const Icon(Icons.search, color: Color(0xFFFF6B6B)),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey.withOpacity(0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFFF6B6B), width: 2),
            ),
            contentPadding: const EdgeInsets.all(20),
            hintStyle: TextStyle(color: Colors.grey[500]),
          ),
          debounceTime: 800,
          countries: ["it"],
          isLatLngRequired: true,
          getPlaceDetailWithLatLng: (prediction) => _selectLocation(prediction),
          itemClick: (prediction) {
            _addressController.text = prediction.description ?? "";
            _addressController.selection = TextSelection.fromPosition(
              TextPosition(offset: prediction.description?.length ?? 0),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFeaturesStep() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Caratteristiche',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            fontFamily: 'Poppins',
            color: Color(0xFF1A1A2E),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Seleziona le caratteristiche del tuo spot',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 32),
        
        // Pagamento
        _buildPaymentToggle(),
        const SizedBox(height: 24),
        
        // Features grid
        _buildFeaturesGrid(),
        const SizedBox(height: 32),
        
        // Contatti opzionali
        _buildContactSection(),
      ],
    );
  }

  Widget _buildPaymentToggle() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: (_isPaid ? const Color(0xFFFFA726) : const Color(0xFF4CAF50)).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _isPaid ? Icons.attach_money : Icons.free_breakfast,
              color: _isPaid ? const Color(0xFFFFA726) : const Color(0xFF4CAF50),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tipo di accesso',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isPaid ? 'A pagamento' : 'Gratuito',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _isPaid,
            onChanged: (value) => setState(() => _isPaid = value),
            activeColor: const Color(0xFFFF6B6B),
            inactiveThumbColor: const Color(0xFF4CAF50),
            inactiveTrackColor: const Color(0xFF4CAF50).withOpacity(0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Seleziona le caratteristiche',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E),
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: SpotFeatures.availableFeatures.length,
          itemBuilder: (context, index) {
            final feature = SpotFeatures.availableFeatures[index];
            final isSelected = _selectedFeatures.contains(feature['id']);
            
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isSelected) {
                    _selectedFeatures.remove(feature['id']);
                  } else {
                    _selectedFeatures.add(feature['id']);
                  }
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFFF6B6B) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected 
                        ? const Color(0xFFFF6B6B) 
                        : Colors.grey.withOpacity(0.2),
                    width: 2,
                  ),
                  boxShadow: isSelected ? [
                    BoxShadow(
                      color: const Color(0xFFFF6B6B).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ] : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _getFeatureIcon(feature['id']),
                      color: isSelected ? Colors.white : const Color(0xFFFF6B6B),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        feature['name'],
                        style: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF1A1A2E),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildContactSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Contatti (opzionali)',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E),
          ),
        ),
        const SizedBox(height: 16),
        _buildModernTextField(
          controller: _phoneController,
          label: 'Telefono',
          hint: '+39 123 456 789',
          icon: Icons.phone_outlined,
        ),
        const SizedBox(height: 16),
        _buildModernTextField(
          controller: _websiteController,
          label: 'Sito web',
          hint: 'https://esempio.com',
          icon: Icons.link_outlined,
        ),
      ],
    );
  }

  Widget _buildImagesStep() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Immagini aggiuntive',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            fontFamily: 'Poppins',
            color: Color(0xFF1A1A2E),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Aggiungi fino a 5 immagini per mostrare meglio il tuo spot',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 32),
        
        // Counter
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Immagini selezionate',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A2E),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B6B).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_additionalImages.length}/5',
                style: const TextStyle(
                  color: Color(0xFFFF6B6B),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        // Images grid
        _buildImagesGrid(),
      ],
    );
  }

  Widget _buildImagesGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: (_additionalImages.length < 5) 
          ? _additionalImages.length + 1 
          : _additionalImages.length,
      itemBuilder: (context, index) {
        if (index == _additionalImages.length && _additionalImages.length < 5) {
          // Add button
          return GestureDetector(
            onTap: _pickAdditionalImages,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFFF6B6B).withOpacity(0.3),
                  width: 2,
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B6B).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add_photo_alternate_outlined,
                      color: Color(0xFFFF6B6B),
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Aggiungi',
                    style: TextStyle(
                      color: Color(0xFFFF6B6B),
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          );
        } else {
          // Image item
          return Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.file(
                    File(_additionalImages[index].path),
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () => _removeAdditionalImage(index),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B6B),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          );
        }
      },
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: ElevatedButton(
                onPressed: _previousStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF8F9FA),
                  foregroundColor: const Color(0xFF1A1A2E),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.grey.withOpacity(0.2)),
                  ),
                ),
                child: const Text(
                  'Indietro',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 16),
          Expanded(
            flex: _currentStep == 0 ? 1 : 2,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF6B6B).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _isLoading 
                    ? null 
                    : (_currentStep == 2 ? _submitSpot : (_canProceedFromStep(_currentStep) ? _nextStep : null)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        _currentStep == 2 ? 'Pubblica Spot' : 'Continua',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods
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

  IconData _getTypeIcon(SpotType type) {
    switch (type) {
      case SpotType.library: return Icons.local_library;
      case SpotType.cafe: return Icons.local_cafe;
      case SpotType.park: return Icons.park;
      case SpotType.studyRoom: return Icons.meeting_room;
      case SpotType.coworking: return Icons.business_center;
      case SpotType.other: return Icons.place;
    }
  }

  Color _getTypeColor(SpotType type) {
    switch (type) {
      case SpotType.library: return const Color(0xFF4CAF50);
      case SpotType.cafe: return const Color(0xFF8D6E63);
      case SpotType.park: return const Color(0xFF66BB6A);
      case SpotType.studyRoom: return const Color(0xFF42A5F5);
      case SpotType.coworking: return const Color(0xFFAB47BC);
      case SpotType.other: return const Color(0xFF78909C);
    }
  }

  IconData _getFeatureIcon(String feature) {
    switch (feature.toLowerCase()) {
      case 'wifi': return Icons.wifi;
      case 'power_outlets': return Icons.power;
      case 'quiet': return Icons.volume_off;
      case 'parking': return Icons.local_parking;
      case 'food': return Icons.restaurant;
      case 'outdoor': return Icons.nature;
      case 'air_conditioning': return Icons.ac_unit;
      case 'heating': return Icons.whatshot;
      default: return Icons.check_circle;
    }
  }
}