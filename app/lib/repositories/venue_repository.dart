import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/local_cache.dart';
import '../data/seed_venues.dart';
import '../models/venue.dart';

/// Mekan verisinin nereden geldiğini bilen TEK yer.
/// ViewModel'ler Firestore'u ve Hive'ı görmez, sadece bu sınıfı kullanır.
class VenueRepository {
  VenueRepository(this._db, this._cache);
  final FirebaseFirestore _db;
  final LocalCache _cache;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('venues');

  /// Önce telefondaki kayıtlı listeyi verir (ekran beklemeden açılsın),
  /// sonra Firestore'u canlı dinler ve her yeni listeyi telefona kaydeder.
  Stream<List<Venue>> watchVenues() async* {
    yield _cache.readVenues() ?? seedVenues;
    await for (final snap in _col.snapshots()) {
      if (snap.metadata.isFromCache || snap.docs.isEmpty) continue;
      final venues = snap.docs.map((d) => Venue.fromMap(d.id, d.data())).toList();
      await _cache.saveVenues(venues);
      yield venues;
    }
  }

  /// Koddaki mekan listesini Firestore'a yazar (koordinat güncellemek için).
  /// Firestore kuralları buna sadece ekip hesaplarında izin verir.
  Future<void> uploadSeedVenues() async {
    final batch = _db.batch();
    for (final v in seedVenues) {
      batch.set(_col.doc(v.id), v.toMap());
    }
    await batch.commit().timeout(const Duration(seconds: 10));
  }
}
