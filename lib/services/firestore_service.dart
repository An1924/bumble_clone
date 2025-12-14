import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/profile.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<Profile>> getProfiles() async {
    try {
      final snapshot = await _db.collection('profiles').get();

      return snapshot.docs.map((doc) {
        final data = doc.data();

        return Profile.fromFirestore(doc.id, data);
      }).toList();
    } catch (e) {
      print('Error fetching profiles: $e');
      return [];
    }
  }
}
