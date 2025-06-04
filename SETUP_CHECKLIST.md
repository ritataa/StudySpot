# 📋 Setup Checklist - StudySpot

Utilizza questa checklist per configurare correttamente il progetto:

## ✅ File Creati Automaticamente

- [x] `lib/firebase_options.dart` (con placeholder)
- [x] `android/app/google-services.json` (con placeholder)
- [x] `ios/Runner/GoogleService-Info.plist` (con placeholder)
- [x] `lib/config/api_keys.dart` (con placeholder)
- [x] Cartelle assets: `assets/images/`, `assets/animations/`, `assets/icons/`, `assets/fonts/`
- [x] Permessi Android in `AndroidManifest.xml`
- [x] Permessi iOS in `Info.plist`
- [x] Configurazioni Gradle per Firebase

## 🔥 Firebase Setup

### 1. Crea Progetto Firebase
- [x] Vai su [Firebase Console](https://console.firebase.google.com)
- [x] Crea nuovo progetto: `studyspot-2616b`
- [ ] Abilita Analytics (opzionale)

### 2. Configura Authentication
- [ ] Vai su Authentication > Sign-in method
- [ ] Abilita "Email/password"

### 3. Configura Firestore
- [ ] Vai su Firestore Database
- [ ] Crea database in modalità test
- [ ] Configura regole di sicurezza (vedi README.md)

### 4. Configura Storage
- [ ] Vai su Storage
- [ ] Inizializza Storage
- [ ] Configura regole per upload immagini

### 5. Aggiungi App Android
- [x] Vai su Project Settings > General
- [x] Clicca "Add app" > Android
- [x] Package name: `it.studyspot`
- [x] Scarica `google-services.json`
- [x] Sostituisci il file placeholder in `android/app/google-services.json`

### 6. Aggiungi App iOS
- [x] Vai su Project Settings > General
- [x] Clicca "Add app" > iOS
- [x] Bundle ID: `it.studyspot`
- [x] Scarica `GoogleService-Info.plist`
- [x] Sostituisci il file placeholder in `ios/Runner/GoogleService-Info.plist`

### 7. Genera firebase_options.dart
- [ ] Installa Firebase CLI: `npm install -g firebase-tools`
- [ ] Login: `firebase login`
- [ ] Installa FlutterFire CLI: `dart pub global activate flutterfire_cli`
- [ ] Esegui: `flutterfire configure --project=studyspot-2616b`
- [x] Sostituisci il file generato con quello aggiornato

## 🗺️ Google Cloud Setup

### 1. Crea/Seleziona Progetto Google Cloud
- [ ] Vai su [Google Cloud Console](https://console.cloud.google.com)
- [ ] Seleziona progetto: `studyspot-2616b`

### 2. Abilita APIs
- [ ] Vai su APIs & Services > Library
- [ ] Cerca e abilita:
  - [ ] Maps SDK for Android
  - [ ] Maps SDK for iOS
  - [ ] Places API
  - [ ] Geocoding API

### 3. Crea Credentials
- [ ] Vai su APIs & Services > Credentials
- [ ] Crea API Key per Android:
  - [ ] Application restrictions: Android apps
  - [ ] Package name: `it.studyspot`
  - [ ] SHA-1: aggiungi fingerprint (opzionale per development)
- [ ] Crea API Key per iOS:
  - [ ] Application restrictions: iOS apps
  - [ ] Bundle ID: `it.studyspot`
- [ ] Crea API Key per Places (senza restrizioni o web)

### 4. Aggiorna Configurazioni
- [ ] Sostituisci in `lib/config/api_keys.dart`:
  ```dart
  static const String googleMapsAndroidApiKey = 'TUA_API_KEY_ANDROID';
  static const String googleMapsIosApiKey = 'TUA_API_KEY_IOS';
  static const String googlePlacesApiKey = 'TUA_API_KEY_PLACES';
  ```
- [ ] Sostituisci in `android/app/src/main/AndroidManifest.xml`:
  ```xml
  android:value="TUA_API_KEY_ANDROID"
  ```

## 📁 Assets Setup

### Font Poppins
- [ ] Scarica font da [Google Fonts](https://fonts.google.com/specimen/Poppins)
- [ ] Aggiungi in `assets/fonts/`:
  - [ ] `Poppins-Regular.ttf`
  - [ ] `Poppins-Medium.ttf`
  - [ ] `Poppins-SemiBold.ttf`
  - [ ] `Poppins-Bold.ttf`

### Immagini (opzionale)
- [ ] Aggiungi logo/icone in `assets/images/`
- [ ] Aggiungi animazioni Lottie in `assets/animations/`

## 🧪 Test Setup

- [ ] Esegui `flutter clean`
- [ ] Esegui `flutter pub get`
- [ ] Esegui `flutter doctor` (risolvi eventuali issues)
- [ ] Test Android: `flutter run` (dispositivo/emulatore Android)
- [ ] Test iOS: `flutter run` (dispositivo/simulatore iOS)
- [ ] Test funzionalità:
  - [ ] Registrazione utente
  - [ ] Login
  - [ ] Visualizzazione mappa
  - [ ] Aggiunta nuovo spot
  - [ ] Upload immagine

## 🚀 Deploy Setup (Opzionale)

### Android
- [ ] Genera keystore per release
- [ ] Configura signing in `android/app/build.gradle`
- [ ] Build release: `flutter build apk --release`

### iOS
- [ ] Configura Team e Bundle ID in Xcode
- [ ] Configura signing certificates
- [ ] Build release: `flutter build ios --release`

## 🔧 Configurazioni Avanzate (Opzionale)

- [ ] Cambia Bundle ID da `com.example.studyspot` al tuo
- [ ] Personalizza colori e tema in `lib/main.dart`
- [ ] Configura push notifications (Firebase Messaging)
- [ ] Configura crash reporting (Firebase Crashlytics)
- [ ] Configura analytics personalizzate

---

## ❗ Issues Comuni

**"Unable to load asset" errore:**
- Verifica che i font siano nella cartella corretta
- Esegui `flutter clean` e `flutter pub get`

**"API key not found" errore:**
- Controlla che le API siano abilitate in Google Cloud
- Verifica che le API key siano corrette nei file

**Firebase errori:**
- Controlla che i file di configurazione siano presenti
- Verifica che il package/bundle ID sia corretto

**Gradle sync failed:**
- Controlla connessione internet
- Esegui `flutter clean`
- Verifica versione Android Gradle Plugin

---

Una volta completata tutta la checklist, il progetto dovrebbe essere pronto per l'uso! 🎉 