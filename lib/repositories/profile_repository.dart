import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/profile.dart';

class ProfileRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<Profile> _cache = [];
  bool _isLoaded = false;

  // Lần đầu gọi sẽ load Firestore
  // Các lần sau trả cache → tránh tốn Firestore reads
  Future<List<Profile>> getProfiles() async {
    if (_isLoaded) return _cache;

    final snapshot = await _db.collection('profiles').get();

    _cache = snapshot.docs.map((doc) {
      final data = doc.data();
      return Profile.fromFirestore(doc.id, data);
    }).toList();

    _isLoaded = true;
    return _cache;
  }

  // Force reload khi cần
  Future<List<Profile>> refresh() async {
    final snapshot = await _db.collection('profiles').get();

    _cache = snapshot.docs.map((doc) {
      final data = doc.data();
      return Profile.fromFirestore(doc.id, data);
    }).toList();

    _isLoaded = true;
    return _cache;
  }

  // Clear cache nếu cần reset
  void clearCache() {
    _cache = [];
    _isLoaded = false;
  }
}
