import 'package:cloud_firestore/cloud_firestore.dart';

import 'occupancy.dart';

/// Firestore'daki `reports` koleksiyonunun bir kaydı:
/// "şu kullanıcı, şu mekan için, şu an, şu seviyeyi bildirdi".
class Report {
  const Report({
    required this.id,
    required this.venueId,
    required this.userId,
    required this.level,
    required this.createdAt,
  });

  final String id;
  final String venueId;
  final String userId;
  final OccupancyLevel level;
  final DateTime createdAt;

  /// Firestore'dan gelen belgeyi Dart nesnesine çevirir.
  factory Report.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final ts = data['createdAt'];
    return Report(
      id: doc.id,
      venueId: data['venueId'] as String,
      userId: data['userId'] as String,
      level: OccupancyLevel.fromValue((data['level'] as num).toInt()),
      // Sunucu saati henüz yazılmadıysa (yeni gönderilmiş bildirim) şimdiki zaman.
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }

  /// Dart nesnesini Firestore'a yazılacak haritaya çevirir.
  Map<String, dynamic> toFirestore() => {
    'venueId': venueId,
    'userId': userId,
    'level': level.value,
    // Saati telefondan değil sunucudan alıyoruz: telefonların saati yanlış olabilir.
    'createdAt': FieldValue.serverTimestamp(),
  };

  /// Hive'a (telefona) kaydederken ve oradan okurken kullanılan biçim.
  Map<String, dynamic> toJson() => {
    'id': id,
    'venueId': venueId,
    'userId': userId,
    'level': level.value,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Report.fromJson(Map<String, dynamic> json) => Report(
    id: json['id'] as String,
    venueId: json['venueId'] as String,
    userId: json['userId'] as String,
    level: OccupancyLevel.fromValue(json['level'] as int),
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
