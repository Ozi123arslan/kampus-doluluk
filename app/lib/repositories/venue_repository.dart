import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/seed_venues.dart';
import '../models/venue.dart';

/// Mekan verisinin nereden geldiğini bilen TEK yer.
/// ViewModel'ler Firestore'u görmez, sadece bu sınıfı kullanır.
class VenueRepository {
  VenueRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('venues');

  /// Mekan listesini canlı akış olarak verir: Firestore'da bir mekan
  /// değişirse (ör. yarı ömür) uygulama kendiliğinden güncellenir.
  Stream<List<Venue>> watchVenues() => _col.snapshots().map(
        (snap) => snap.docs.map((d) => Venue.fromMap(d.id, d.data())).toList(),
      );

  /// Koleksiyon boşsa 8 mekanı tek seferde yükler (ilk çalıştırmada).
  Future<void> seedIfEmpty() async {
    final existing = await _col.limit(1).get();
    if (existing.docs.isNotEmpty) return;
    final batch = _db.batch();
    for (final v in seedVenues) {
      batch.set(_col.doc(v.id), v.toMap());
    }
    await batch.commit();
  }
}
