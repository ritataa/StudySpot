# StudySpot 📚

App per trovare luoghi di studio per studenti universitari

## 🚀 Setup del Progetto

### Prerequisiti
- Flutter SDK (>=3.0.0)
- Android Studio / Xcode
- Account Firebase
- Account Google Cloud Platform

### 1. 🔥 Configurazione Firebase

1. Vai su [Firebase Console](https://console.firebase.google.com)
2. Crea un nuovo progetto o usa uno esistente: `studyspot-2616b`
3. Aggiungi app Android e iOS al progetto
4. Scarica i file di configurazione:
   - `google-services.json` per Android → `android/app/`
   - `GoogleService-Info.plist` per iOS → `ios/Runner/`
5. **IMPORTANTE**: Sostituisci i valori placeholder nei file:
   - `lib/firebase_options.dart`
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist`

#### Servizi Firebase da abilitare:
- Authentication (Email/Password)
- Firestore Database
- Storage
- Analytics (opzionale)

### 2. 🗺️ Configurazione Google Maps & Places

1. Vai su [Google Cloud Console](https://console.cloud.google.com)
2. Seleziona il progetto: `studyspot-2616b`
3. Abilita le seguenti APIs:
   - Maps SDK for Android
   - Maps SDK for iOS
   - Places API
   - Geocoding API

4. Crea le API Keys:
   - Una per Android (con restrizione package: `it.studyspot`)
   - Una per iOS (con restrizione bundle: `it.studyspot`)
   - Una per Places API

5. Aggiorna i seguenti file con le tue API keys:
   ```dart
   // lib/config/api_keys.dart
   static const String googleMapsAndroidApiKey = 'TUA_API_KEY_ANDROID';
   static const String googleMapsIosApiKey = 'TUA_API_KEY_IOS';
   static const String googlePlacesApiKey = 'TUA_API_KEY_PLACES';
   ```

   ```xml
   <!-- android/app/src/main/AndroidManifest.xml -->
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="TUA_API_KEY_ANDROID" />
   ```

### 3. 📁 Assets e Font

Aggiungi i font Poppins nella cartella `assets/fonts/`:
- `Poppins-Regular.ttf`
- `Poppins-Medium.ttf`
- `Poppins-SemiBold.ttf`
- `Poppins-Bold.ttf`

Puoi scaricarli da [Google Fonts](https://fonts.google.com/specimen/Poppins)

### 4. 🏃‍♂️ Installazione

```bash
# Clone del progetto (se necessario)
# git clone <repository-url>

# Entra nella directory del progetto
cd studyspot

# Installa le dipendenze
flutter pub get

# Verifica che tutto sia configurato correttamente
flutter doctor

# Avvia l'app
flutter run
```

### 5. 🔧 Configurazioni Aggiuntive

#### Android
Le seguenti permissions sono già configurate:
- `INTERNET`
- `ACCESS_FINE_LOCATION`
- `ACCESS_COARSE_LOCATION`
- `CAMERA`
- `READ_EXTERNAL_STORAGE`
- `WRITE_EXTERNAL_STORAGE`

#### iOS
I seguenti permessi sono già configurati:
- Accesso alla posizione
- Accesso alla fotocamera
- Accesso alla galleria foto

### 6. 🗃️ Struttura Database Firestore

La app utilizza le seguenti collections:

```
users/
  - uid
  - email
  - displayName
  - isAdmin
  - favoriteSpots[]
  - createdAt

spots/
  - name
  - address
  - location (GeoPoint)
  - mainImageUrl
  - additionalImages[]
  - features[]
  - description
  - type
  - isPaid
  - isApproved
  - userId
  - createdAt
  - averageRating
  - reviewCount

reviews/
  - spotId
  - userId
  - rating
  - comment
  - createdAt
```

### 7. 🔐 Sicurezza Firestore Rules

Configura le regole di sicurezza in Firebase:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Spots can be read by anyone, written by authenticated users
    match /spots/{spotId} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    
    // Reviews can be read by anyone, written by authenticated users
    match /reviews/{reviewId} {
      allow read: if true;
      allow write: if request.auth != null;
    }
  }
}
```

### 8. 🎨 Personalizzazione

- **Colori**: Modifica i colori in `lib/main.dart`
- **Logo**: Sostituisci le icone in `android/app/src/main/res/` e `ios/Runner/Assets.xcassets/`
- **Bundle ID**: Cambia `it.studyspot` con il tuo bundle ID se necessario

### 🚨 Troubleshooting

**Errore: "Unable to load asset"**
- Verifica che i font siano nella cartella `assets/fonts/`
- Controlla che il path in `pubspec.yaml` sia corretto

**Errore: "API key not found"**
- Verifica che tutte le API key siano configurate correttamente
- Controlla che le APIs siano abilitate in Google Cloud Console

**Errore Firebase**
- Verifica che i file `google-services.json` e `GoogleService-Info.plist` siano presenti
- Controlla che i valori in `firebase_options.dart` siano corretti

## 📱 Funzionalità

- ✅ Autenticazione utenti
- ✅ Aggiunta luoghi di studio
- ✅ Visualizzazione su mappa
- ✅ Sistema di recensioni
- ✅ Filtri e ricerca
- ✅ Gestione preferiti
- ✅ Pannello admin
- ✅ Upload immagini

## 🛠️ Tecnologie Utilizzate

- Flutter & Dart
- Firebase (Auth, Firestore, Storage)
- Google Maps API
- Google Places API
- Provider (State Management)

---

**Nota**: Ricorda di sostituire tutti i valori placeholder con le tue configurazioni reali prima di utilizzare l'app in produzione!
