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

class _AddSpotScreenState extends State<AddSpotScreen> {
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
  
  SpotType _selectedType = SpotType.other;
  List<String> _selectedFeatures = [];
  bool _isPaid = false;
  XFile? _mainImage;
  List<XFile> _additionalImages = [];
  GeoPoint? _selectedLocation;
  bool _isLoading = false;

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
    // Qui dovresti implementare la logica per ottenere le coordinate
    // dalla prediction usando Google Places API
    // Per ora uso coordinate di esempio
    setState(() {
      _selectedLocation = GeoPoint(45.4642, 9.1900); // Milano
      _addressController.text = prediction.description ?? '';
    });
  }

  Future<void> _submitSpot() async {
    if (!_formKey.currentState!.validate()) return;
    if (_mainImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleziona un\'immagine principale')),
      );
      return;
    }
    if (_selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleziona una posizione')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = _authService.currentUser;
      if (user == null) throw Exception('Utente non autenticato');

      // Upload immagini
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

      // Crea spot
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

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Spot inviato per approvazione!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Errore: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Aggiungi Spot',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1A1A2E),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Immagine principale
            Text(
              'Immagine principale *',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickMainImage,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _mainImage == null ? Colors.grey[400]! : Colors.green,
                    width: 2,
                  ),
                ),
                child: _mainImage == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate,
                              size: 48, color: Colors.grey[600]),
                          const SizedBox(height: 8),
                          Text(
                            'Tocca per aggiungere',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(
                          File(_mainImage!.path),
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 24),

            // Nome
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Nome dello spot *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Inserisci il nome dello spot';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Tipo
            DropdownButtonFormField<SpotType>(
              value: _selectedType,
              decoration: InputDecoration(
                labelText: 'Tipo di spot *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              items: SpotType.values.map((type) {
                String label = '';
                switch (type) {
                  case SpotType.library:
                    label = 'Biblioteca';
                    break;
                  case SpotType.cafe:
                    label = 'Bar/Caffè';
                    break;
                  case SpotType.park:
                    label = 'Parco';
                    break;
                  case SpotType.studyRoom:
                    label = 'Aula studio';
                    break;
                  case SpotType.coworking:
                    label = 'Coworking';
                    break;
                  case SpotType.other:
                    label = 'Altro';
                    break;
                }
                return DropdownMenuItem(value: type, child: Text(label));
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedType = value!);
              },
            ),
            const SizedBox(height: 16),

            // Indirizzo
            GooglePlaceAutoCompleteTextField(
              textEditingController: _addressController,
              googleAPIKey: ApiKeys.googlePlacesApiKey,
              inputDecoration: InputDecoration(
                labelText: 'Indirizzo *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
                suffixIcon: const Icon(Icons.search),
              ),
              debounceTime: 800,
              countries: ["it"],
              isLatLngRequired: true,
              getPlaceDetailWithLatLng: (prediction) {
                _selectLocation(prediction);
              },
              itemClick: (prediction) {
                _addressController.text = prediction.description ?? "";
                _addressController.selection = TextSelection.fromPosition(
                  TextPosition(offset: prediction.description?.length ?? 0),
                );
              },
            ),
            const SizedBox(height: 16),

            // Descrizione
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Descrizione *',
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Inserisci una descrizione';
                }
                return null;
              },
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
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('A pagamento'),
                    value: _isPaid,
                    onChanged: (value) {
                      setState(() => _isPaid = value);
                    },
                    activeColor: const Color(0xFFFF6B6B),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: SpotFeatures.availableFeatures.map((feature) {
                        final isSelected = _selectedFeatures.contains(feature['id']);
                        return FilterChip(
                          label: Text(feature['name']),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedFeatures.add(feature['id']);
                              } else {
                                _selectedFeatures.remove(feature['id']);
                              }
                            });
                          },
                          selectedColor: const Color(0xFFE8F5FF),
                          checkmarkColor: const Color(0xFF1976D2),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Contatti opzionali
            Text(
              'Contatti (opzionali)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Telefono',
                prefixIcon: const Icon(Icons.phone),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _websiteController,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: 'Sito web',
                prefixIcon: const Icon(Icons.link),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 24),

            // Immagini aggiuntive
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Immagini aggiuntive',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                Text(
                  '${_additionalImages.length}/5',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 100,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  if (_additionalImages.length < 5)
                    GestureDetector(
                      onTap: _pickAdditionalImages,
                      child: Container(
                        width: 100,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[400]!),
                        ),
                        child: Icon(
                          Icons.add_photo_alternate,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  ..._additionalImages.asMap().entries.map((entry) {
                    return Stack(
                      children: [
                        Container(
                          width: 100,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              File(entry.value.path),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 12,
                          child: GestureDetector(
                            onTap: () => _removeAdditionalImage(entry.key),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Submit button
            ElevatedButton(
              onPressed: _isLoading ? null : _submitSpot,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B6B),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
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
                  : const Text(
                      'Invia per approvazione',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _websiteController.dispose();
    super.dispose();
  }
}