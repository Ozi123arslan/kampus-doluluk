import '../models/venue.dart';

/// Kampüsteki 8 mekan kaydı (yemekhane alt ve üst kat ayrı).
/// Ekip hesabı, profildeki "Mekan verilerini yükle" ile bu listeyi Firestore'a
/// yazar. İlk açılışta internet yoksa da uygulama bu listeyi gösterir.
///
/// TODO(konum): Enlem/boylamlar şimdilik kampüsün yaklaşık merkezi.
/// Google Haritalar'da mekana uzun basınca çıkan sayıları lat/lng'ye yaz.
const _lat = 41.0258;
const _lng = 28.8890;
const _diningHours = ['11:30-14:30', '17:00-19:15'];

const seedVenues = <Venue>[
  Venue(
    id: 'hokka',
    name: 'Hokka Cafe',
    type: VenueType.cafe,
    photoAsset: 'assets/venues/hokka.jpg',
    lat: _lat,
    lng: _lng,
    halfLifeMin: 10,
    hasOutdoor: true,
  ),
  Venue(
    id: 'kayinti',
    name: 'Kayıntı Cafe',
    type: VenueType.cafe,
    photoAsset: 'assets/venues/kayinti.jpg',
    lat: _lat,
    lng: _lng,
    halfLifeMin: 10,
  ),
  Venue(
    id: 'buyuk_ev',
    name: 'Büyük Ev Cafe',
    type: VenueType.cafe,
    photoAsset: 'assets/venues/buyuk_ev.jpg',
    lat: _lat,
    lng: _lng,
    halfLifeMin: 10,
  ),
  Venue(
    id: 'yildiz_cafe',
    name: 'Yıldız Cafe',
    type: VenueType.cafe,
    photoAsset: 'assets/venues/yildiz_cafe.jpg',
    lat: _lat,
    lng: _lng,
    halfLifeMin: 10,
  ),
  Venue(
    id: 'yirmibirco',
    name: 'Yirmibirco',
    type: VenueType.cafe,
    photoAsset: 'assets/venues/yirmibirco.jpg',
    lat: _lat,
    lng: _lng,
    halfLifeMin: 10,
  ),
  Venue(
    id: 'dining_lower',
    name: 'Alt kat',
    type: VenueType.dining,
    group: 'YTÜ Yemekhane',
    photoAsset: 'assets/venues/yemekhane.jpg',
    lat: _lat,
    lng: _lng,
    halfLifeMin: 7,
    openingHours: _diningHours,
  ),
  Venue(
    id: 'dining_upper',
    name: 'Üst kat',
    type: VenueType.dining,
    group: 'YTÜ Yemekhane',
    photoAsset: 'assets/venues/yemekhane.jpg',
    lat: _lat,
    lng: _lng,
    halfLifeMin: 7,
    openingHours: _diningHours,
  ),
  Venue(
    id: 'gym',
    name: 'YTÜ Spor Salonu',
    type: VenueType.gym,
    photoAsset: 'assets/venues/spor_salonu.jpg',
    lat: _lat,
    lng: _lng,
    halfLifeMin: 20,
  ),
];
