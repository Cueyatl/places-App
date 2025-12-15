import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart'; // Needed for LatLng
import 'package:geolocator/geolocator.dart';

abstract class MapBuilderBase {

  Widget buildMap({
    required Function(GoogleMapController) onMapCreated,
    required Function(LatLng) onTap,
    required Set<Marker> markers,
     Set<Polyline>? polylines,
    required LatLng initialPosition,
  });
}


class LocationService {
  LatLng currentPosition = const LatLng(20.527102, -100.8116);
  final Set<Marker> markers = {};
  Future<LatLng?> determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }

    if (permission == LocationPermission.deniedForever) return null;

    Position pos = await Geolocator.getCurrentPosition();
    return LatLng(pos.latitude, pos.longitude);
  }
}
