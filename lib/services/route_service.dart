import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class RouteService {
  final String googleApiKey = "AIzaSyBjH0uJtE0YELjDUXGyegNvwxwZXbkH1lQ";

  Future<List<LatLng>> getRoute(LatLng start, LatLng end) async {
    final polylinePoints = PolylinePoints();
    List<LatLng> polylineCoordinates = [];

    final request = PolylineRequest(
      origin: PointLatLng(start.latitude, start.longitude),
      destination: PointLatLng(end.latitude, end.longitude),
      mode: TravelMode.driving,
    );

    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      request: request,
      googleApiKey: googleApiKey,
    );

    if (result.points.isNotEmpty) {
      for (var p in result.points) {
        polylineCoordinates.add(LatLng(p.latitude, p.longitude));
      }
    }

    return polylineCoordinates;
  }
}
