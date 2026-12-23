import '../models/venue.dart';

/// Kampüsteki 8 mekan kaydı (yemekhane alt ve üst kat ayrı).
/// Ekip hesabı, profildeki "Mekan verilerini yükle" ile bu listeyi Firestore'a
/// yazar. İlk açılışta internet yoksa da uygulama bu listeyi gösterir.
const _diningHours = ['11:30-14:30', '17:00-19:15'];

const seedVenues = <Venue>[
  Venue(
    id: 'hokka',
    name: 'Hokka Cafe',
    type: VenueType.cafe,
    photoAsset: 'assets/venues/hokka.jpg',
    lat: 41.026996,
    lng: 28.888347,
    halfLifeMin: 10,
    hasOutdoor: true,
  ),
  Venue(
    id: 'kayinti',
    name: 'Kayıntı Cafe',
    type: VenueType.cafe,
    photoAsset: 'assets/venues/kayinti.jpg',
    lat: 41.027152,
    lng: 28.888077,
    halfLifeMin: 10,
  ),
  Venue(
    id: 'buyuk_ev',
    name: 'Büyük Ev Cafe',
    type: VenueType.cafe,
    photoAsset: 'assets/venues/buyuk_ev.jpg',
    lat: 41.026593,
    lng: 28.888901,
    halfLifeMin: 10,
  ),
  Venue(
    id: 'yildiz_cafe',
    name: 'Yıldız Cafe',
    type: VenueType.cafe,
    photoAsset: 'assets/venues/yildiz_cafe.jpg',
    lat: 41.026179,
    lng: 28.891946,
    halfLifeMin: 10,
  ),
  Venue(
    id: 'yirmibirco',
    name: 'Yirmibirco',
    type: VenueType.cafe,
    photoAsset: 'assets/venues/yirmibirco.jpg',
    lat: 41.026663,
    lng: 28.888173,
    halfLifeMin: 10,
  ),
  Venue(
    id: 'dining_lower',
    name: 'Alt kat',
    type: VenueType.dining,
    group: 'YTÜ Yemekhane',
    photoAsset: 'assets/venues/yemekhane.jpg',
    lat: 41.026863,
    lng: 28.888250,
    radiusM: 80, // büyük bina
    halfLifeMin: 7,
    openingHours: _diningHours,
  ),
  Venue(
    id: 'dining_upper',
    name: 'Üst kat',
    type: VenueType.dining,
    group: 'YTÜ Yemekhane',
    photoAsset: 'assets/venues/yemekhane.jpg',
    lat: 41.026863,
    lng: 28.888250,
    radiusM: 80, // büyük bina
    halfLifeMin: 7,
    openingHours: _diningHours,
  ),
  Venue(
    id: 'gym',
    name: 'YTÜ Spor Salonu',
    type: VenueType.gym,
    photoAsset: 'assets/venues/spor_salonu.jpg',
    lat: 41.027594,
    lng: 28.886435,
    radiusM: 80, // büyük bina
    halfLifeMin: 20,
  ),
];
