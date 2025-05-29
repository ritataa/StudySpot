// models/spot_features.dart
class SpotFeatures {
  static const List<Map<String, dynamic>> availableFeatures = [
    {'id': 'wifi', 'name': 'Wi-Fi', 'icon': 'wifi'},
    {'id': 'quiet', 'name': 'Silenzioso', 'icon': 'volume_off'},
    {'id': 'free', 'name': 'Gratuito', 'icon': 'money_off'},
    {'id': 'paid', 'name': 'A pagamento', 'icon': 'payment'},
    {'id': 'power_outlets', 'name': 'Prese elettriche', 'icon': 'power'},
    {'id': 'food', 'name': 'Cibo disponibile', 'icon': 'restaurant'},
    {'id': 'drinks', 'name': 'Bevande', 'icon': 'local_cafe'},
    {'id': 'parking', 'name': 'Parcheggio', 'icon': 'local_parking'},
    {'id': 'accessible', 'name': 'Accessibile', 'icon': 'accessible'},
    {'id': 'outdoor', 'name': 'All\'aperto', 'icon': 'park'},
    {'id': 'indoor', 'name': 'Al chiuso', 'icon': 'home'},
    {'id': 'h24', 'name': '24 ore', 'icon': 'access_time'},
    {'id': 'booking_required', 'name': 'Prenotazione richiesta', 'icon': 'event'},
    {'id': 'group_study', 'name': 'Studio di gruppo', 'icon': 'groups'},
    {'id': 'individual_study', 'name': 'Studio individuale', 'icon': 'person'},
    {'id': 'printing', 'name': 'Stampa disponibile', 'icon': 'print'},
    {'id': 'lockers', 'name': 'Armadietti', 'icon': 'lock'},
    {'id': 'air_conditioning', 'name': 'Aria condizionata', 'icon': 'ac_unit'},
    {'id': 'heating', 'name': 'Riscaldamento', 'icon': 'whatshot'},
  ];

  static String getFeatureName(String featureId) {
    final feature = availableFeatures.firstWhere(
      (f) => f['id'] == featureId,
      orElse: () => {'name': featureId},
    );
    return feature['name'];
  }

  static String getFeatureIcon(String featureId) {
    final feature = availableFeatures.firstWhere(
      (f) => f['id'] == featureId,
      orElse: () => {'icon': 'help_outline'},
    );
    return feature['icon'];
  }
}