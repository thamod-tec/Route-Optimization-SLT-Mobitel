import 'package:geolocator/geolocator.dart';

class LocationRoute {
  final String name;
  final double latitude;
  final double longitude;
  double? distance; // distance in meters

  LocationRoute({
    required this.name,
    required this.latitude,
    required this.longitude,
  });
}

class LocationService {
  // Sample list of routes with coordinates
  static final List<LocationRoute> routes = [
    LocationRoute(name: 'JOB001', latitude: 6.9271, longitude: 79.8612),
    LocationRoute(name: 'JOB002', latitude: 7.2906, longitude: 80.6337),
    LocationRoute(name: 'JOB003', latitude: 6.0535, longitude: 80.221),
    LocationRoute(name: 'JOB004', latitude: 5.9549, longitude: 80.555),
    LocationRoute(name: 'JOB005', latitude: 7.2083, longitude: 79.8358),
    LocationRoute(name: 'JOB006', latitude: 7.4863, longitude: 80.3647),
    LocationRoute(name: 'JOB007', latitude: 8.3114, longitude: 80.4037),
    LocationRoute(name: 'JOB008', latitude: 9.6615, longitude: 80.0255),
    LocationRoute(name: 'JOB009', latitude: 8.5711, longitude: 81.2335),
    LocationRoute(name: 'JOB010', latitude: 6.6828, longitude: 80.4037),
  ];

  Future<Position?> getCurrentLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever ||
        permission == LocationPermission.denied) {
      return null;
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  double calculateDistance(
      double startLat, double startLng, double endLat, double endLng) {
    return Geolocator.distanceBetween(
        startLat, startLng, endLat, endLng); // meters
  }

  /// Find the closest location from current position
  /// Returns the nearest LocationRoute and prints it to console
  Future<LocationRoute?> findClosestLocation() async {
    final currentPosition = await getCurrentLocation();

    if (currentPosition == null) {
      print('❌ Could not get current location');
      return null;
    }

    // Calculate distances for all routes
    for (var route in routes) {
      route.distance = calculateDistance(
        currentPosition.latitude,
        currentPosition.longitude,
        route.latitude,
        route.longitude,
      );
    }

    // Find the closest route
    LocationRoute? closest;
    double minDistance = double.infinity;

    for (var route in routes) {
      if (route.distance! < minDistance) {
        minDistance = route.distance!;
        closest = route;
      }
    }

    // Print results to console
    print(
        '📍 Current Location: (${currentPosition.latitude}, ${currentPosition.longitude})');
    print('\n📊 All Routes and Distances:');
    for (var route in routes) {
      print('  ${route.name}: ${route.distance?.toStringAsFixed(2)} meters');
    }

    if (closest != null) {
      print('\n✅ Closest Location: ${closest.name}');
      print(
          '   Latitude: ${closest.latitude}, Longitude: ${closest.longitude}');
      print(
          '   Distance: ${closest.distance?.toStringAsFixed(2)} meters (${(closest.distance! / 1000).toStringAsFixed(2)} km)');
    }

    return closest;
  }
}
