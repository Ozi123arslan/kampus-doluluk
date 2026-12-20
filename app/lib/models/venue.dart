/// Mekan türleri; liste ekranındaki filtre çipleri bunlara göre çalışır.
enum VenueType { cafe, dining, gym }

/// Firestore'daki `venues` koleksiyonunun bir kaydı.
class Venue {
  const Venue({
    required this.id,
    required this.name,
    required this.type,
    this.group,
    required this.photoAsset,
    required this.lat,
    required this.lng,
    this.radiusM = 120,
    required this.halfLifeMin,
    this.hasOutdoor = false,
    this.openingHours = const [],
  });

  final String id;
  final String name;
  final VenueType type;

  /// Aynı kartta gösterilen mekanlar için ortak ad (yemekhane alt/üst kat).
  final String? group;

  final String photoAsset;
  final double lat;
  final double lng;
  final double radiusM; // bildirim için mekana en fazla kaç metre uzak olunabilir
  final double halfLifeMin; // doluluk formülündeki yarı ömür (dakika)
  final bool hasOutdoor; // açık alanı var mı (hava durumu uyarısı için)

  /// "11:30-14:30" biçiminde saat aralıkları. Boşsa her zaman açık kabul edilir.
  final List<String> openingHours;

  factory Venue.fromMap(String id, Map<String, dynamic> data) => Venue(
        id: id,
        name: data['name'] as String,
        type: VenueType.values.byName(data['type'] as String),
        group: data['group'] as String?,
        photoAsset: data['photoAsset'] as String? ?? '',
        lat: (data['lat'] as num).toDouble(),
        lng: (data['lng'] as num).toDouble(),
        radiusM: (data['radiusM'] as num?)?.toDouble() ?? 120,
        halfLifeMin: (data['halfLifeMin'] as num).toDouble(),
        hasOutdoor: data['hasOutdoor'] as bool? ?? false,
        openingHours: List<String>.from(data['openingHours'] as List? ?? []),
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'type': type.name,
        'group': group,
        'photoAsset': photoAsset,
        'lat': lat,
        'lng': lng,
        'radiusM': radiusM,
        'halfLifeMin': halfLifeMin,
        'hasOutdoor': hasOutdoor,
        'openingHours': openingHours,
      };
}
