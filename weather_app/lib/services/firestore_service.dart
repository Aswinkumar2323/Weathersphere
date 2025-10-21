import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final _firestore = FirebaseFirestore.instance;

  Future<void> saveWeather(String city, Map<String, dynamic> weatherData) async {
    await _firestore.collection('weather_cache').doc(city).set({
      'city': city,
      'weather': weatherData,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<Map<String, dynamic>?> getWeather(String city) {
    return _firestore
        .collection('weather_cache')
        .doc(city)
        .snapshots()
        .map((doc) => doc.data());
  }
}
