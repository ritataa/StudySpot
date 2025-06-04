#!/bin/bash

# Script per aggiornare le API Keys di Google
if [ $# -ne 3 ]; then
    echo "❌ Uso: ./update_keys.sh [ANDROID_KEY] [IOS_KEY] [PLACES_KEY]"
    echo ""
    echo "Esempio:"
    echo "./update_keys.sh AIzaSyXXX-android AIzaSyYYY-ios AIzaSyZZZ-places"
    exit 1
fi

ANDROID_KEY=$1
IOS_KEY=$2
PLACES_KEY=$3

echo "🔄 Aggiornamento API Keys di Google..."
echo ""
echo "📱 Android Key: $ANDROID_KEY"
echo "🍎 iOS Key: $IOS_KEY"
echo "🌐 Places Key: $PLACES_KEY"
echo ""

# Backup dei file originali
echo "💾 Creando backup..."
cp lib/config/api_keys.dart lib/config/api_keys.dart.backup
cp android/app/src/main/AndroidManifest.xml android/app/src/main/AndroidManifest.xml.backup

# Aggiorna api_keys.dart
echo "📝 Aggiornando lib/config/api_keys.dart..."
sed -i "s/static const String googleMapsAndroidApiKey = '.*';/static const String googleMapsAndroidApiKey = '$ANDROID_KEY';/" lib/config/api_keys.dart
sed -i "s/static const String googleMapsIosApiKey = '.*';/static const String googleMapsIosApiKey = '$IOS_KEY';/" lib/config/api_keys.dart
sed -i "s/static const String googlePlacesApiKey = '.*';/static const String googlePlacesApiKey = '$PLACES_KEY';/" lib/config/api_keys.dart

# Aggiorna AndroidManifest.xml
echo "📝 Aggiornando android/app/src/main/AndroidManifest.xml..."
sed -i "s/android:value=\".*\" \/>/android:value=\"$ANDROID_KEY\" \/>/" android/app/src/main/AndroidManifest.xml

echo ""
echo "✅ API Keys aggiornate con successo!"
echo ""
echo "🧹 Pulisco cache Flutter..."
flutter clean
flutter pub get

echo ""
echo "🎉 Aggiornamento completato!"
echo ""
echo "📱 Per testare:"
echo "   flutter run"
echo ""
echo "🔍 Verifica che le mappe funzionino correttamente"
echo "💾 I backup sono salvati come: *.backup" 