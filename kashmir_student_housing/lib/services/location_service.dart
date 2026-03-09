import 'package:geolocator/geolocator.dart';

import '../core/constants/app_constants.dart';

class LocationService {
  Future<Position> getCurrentLocation() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw Exception('Location services are disabled.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception('Location permission is required to continue.');
    }

    return Geolocator.getCurrentPosition();
  }

  List<Map<String, dynamic>> computeDistancesForUniversities({
    required double propertyLat,
    required double propertyLng,
  }) {
    return AppConstants.universities.map((uni) {
      final meters = Geolocator.distanceBetween(
        propertyLat,
        propertyLng,
        uni.latitude,
        uni.longitude,
      );

      return {
        'university_id': uni.id,
        'distance_meters': meters.round(),
      };
    }).toList();
  }
}
