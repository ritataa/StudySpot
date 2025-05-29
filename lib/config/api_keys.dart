// config/api_keys.dart
class ApiKeys {
  // Google Maps API Keys
  static const String googleMapsAndroidApiKey = 'AIzaSyDq5gmmWgD5JU5-MA2O-dRA10Q1_0c_S6g';
  static const String googleMapsIosApiKey = 'AIzaSyDq5gmmWgD5JU5-MA2O-dRA10Q1_0c_S6g';
  static const String googlePlacesApiKey = 'AIzaSyDq5gmmWgD5JU5-MA2O-dRA10Q1_0c_S6g';
  
  // ImgBB API Key (GRATUITO!)
  static const String imgbbApiKey = 'c82ff06f05596345f09a7e1115a7fae2';
  
  // Get the appropriate Google Maps API key based on platform
  static String get googleMapsApiKey {
    // This will be handled by the platform-specific configuration
    // Android: AndroidManifest.xml
    // iOS: Info.plist
    return '';
  }
}

// ISTRUZIONI PER CONFIGURARE LE API KEYS:
//
// === GOOGLE MAPS & PLACES ===
// 1. Vai su Google Cloud Console (https://console.cloud.google.com)
// 2. Crea un nuovo progetto o seleziona quello esistente
// 3. Abilita le seguenti APIs:
//    - Maps SDK for Android
//    - Maps SDK for iOS
//    - Places API
//    - Geocoding API
// 4. Vai su "Credentials" e crea una nuova API Key per ogni piattaforma
// 5. Configura le restrizioni:
//    - Android: aggiungi il package name "it.studyspot"
//    - iOS: aggiungi il bundle ID "it.studyspot"
// 6. Sostituisci i valori sopra con le tue API keys reali
//
// === IMGBB (STORAGE GRATUITO) ===
// 1. Vai su https://api.imgbb.com/
// 2. Registrati gratuitamente
// 3. Ottieni la tua API key
// 4. Sostituisci 'YOUR_IMGBB_API_KEY' con la tua chiave
// 5. VANTAGGI: Completamente gratuito, nessun limite di storage!
//
// === ALTERNATIVE GRATUITE ===
// - Cloudinary: 25GB/mese gratis
// - Supabase: 1GB/mese gratis
// - Uploadcare: 3GB/mese gratis 