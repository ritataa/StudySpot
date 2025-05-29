import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../config/api_keys.dart';

class StorageService {
  // ImgBB API - GRATUITO!
  static const String _imgbbBaseUrl = 'https://api.imgbb.com/1/upload';

  Future<String> uploadImage(File file, String path) async {
    try {
      // Converte l'immagine in base64
      List<int> imageBytes = await file.readAsBytes();
      String base64Image = base64Encode(imageBytes);

      // Crea la richiesta multipart
      var request = http.MultipartRequest('POST', Uri.parse(_imgbbBaseUrl));
      request.fields['key'] = ApiKeys.imgbbApiKey;
      request.fields['image'] = base64Image;
      request.fields['name'] = path.split('/').last.split('.').first;

      // Invia la richiesta
      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var jsonData = json.decode(responseData);

      if (response.statusCode == 200 && jsonData['success']) {
        return jsonData['data']['url'];
      } else {
        throw Exception('Errore upload ImgBB: ${jsonData['error']['message']}');
      }
    } catch (e) {
      throw Exception('Errore durante il caricamento dell\'immagine: $e');
    }
  }

  Future<List<String>> uploadMultipleImages(
    List<XFile> files,
    String basePath,
  ) async {
    List<String> urls = [];
    
    for (int i = 0; i < files.length; i++) {
      try {
        final file = File(files[i].path);
        final path = '${basePath}_image_$i';
        final url = await uploadImage(file, path);
        urls.add(url);
      } catch (e) {
        print('Errore upload immagine $i: $e');
        // Continua con le altre immagini anche se una fallisce
      }
    }
    
    return urls;
  }

  Future<void> deleteImage(String imageUrl) async {
    // ImgBB non supporta la cancellazione via API nella versione gratuita
    // Le immagini rimangono sul loro server
    print('Nota: ImgBB gratuito non supporta la cancellazione delle immagini');
  }
}

// ALTERNATIVE STORAGE SERVICES:

/* 
// CLOUDINARY (25GB gratis/mese)
class CloudinaryStorageService {
  static const String _cloudName = 'YOUR_CLOUD_NAME';
  static const String _uploadPreset = 'YOUR_UPLOAD_PRESET';
  
  Future<String> uploadImage(File file, String path) async {
    var request = http.MultipartRequest(
      'POST', 
      Uri.parse('https://api.cloudinary.com/v1_1/$_cloudName/image/upload')
    );
    
    request.fields['upload_preset'] = _uploadPreset;
    request.fields['public_id'] = path;
    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    
    var response = await request.send();
    var responseData = await response.stream.bytesToString();
    var jsonData = json.decode(responseData);
    
    if (response.statusCode == 200) {
      return jsonData['secure_url'];
    } else {
      throw Exception('Errore Cloudinary: ${jsonData['error']['message']}');
    }
  }
}
*/

/* 
// SUPABASE STORAGE (1GB gratis/mese)
class SupabaseStorageService {
  static const String _supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String _supabaseKey = 'YOUR_SUPABASE_ANON_KEY';
  static const String _bucketName = 'images';
  
  Future<String> uploadImage(File file, String path) async {
    final bytes = await file.readAsBytes();
    
    var request = http.Request(
      'POST',
      Uri.parse('$_supabaseUrl/storage/v1/object/$_bucketName/$path'),
    );
    
    request.headers.addAll({
      'Authorization': 'Bearer $_supabaseKey',
      'Content-Type': 'image/jpeg',
    });
    
    request.bodyBytes = bytes;
    
    var response = await request.send();
    
    if (response.statusCode == 200) {
      return '$_supabaseUrl/storage/v1/object/public/$_bucketName/$path';
    } else {
      var errorData = await response.stream.bytesToString();
      throw Exception('Errore Supabase: $errorData');
    }
  }
}
*/