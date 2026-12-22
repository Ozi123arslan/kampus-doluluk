import 'package:geolocator/geolocator.dart';

/// Konum alınamadığında kullanıcıya gösterilecek sebep.
class LocationException implements Exception {
  const LocationException(this.message);
  final String message;
}

/// Telefonun GPS'iyle konuşan TEK yer.
class LocationService {
  /// Önce konum açık mı ve izin var mı bakar, sonra konumu canlı akış olarak verir.
  Stream<Position> watchPosition() async* {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException('Telefonun konumu kapalı. Açıp tekrar dene.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException('Bildirim için konum izni gerekiyor.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException('Konum izni kapalı. Telefon ayarlarından izin ver.');
    }
    yield* Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5, // en az 5 metre hareket edince güncelle
      ),
    );
  }

  /// İki nokta arasındaki kuş uçuşu uzaklık (metre).
  double distanceMeters(double lat1, double lng1, double lat2, double lng2) =>
      Geolocator.distanceBetween(lat1, lng1, lat2, lng2);
}
