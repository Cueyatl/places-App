import 'package:flutter/material.dart';
//import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
//import 'package:proyectoflutter7/src/splash_page.dart';
import 'package:proyectoflutter7/maps/map_builder_base.dart';

class MapBuilderAndroid implements MapBuilderBase {
  @override
  Widget buildMap({
    required Function(GoogleMapController) onMapCreated,
    required Function(LatLng) onTap,
    required Set<Marker> markers,
    Set<Polyline>? polylines,
    required LatLng initialPosition,
  }){
    return GoogleMap(initialCameraPosition: CameraPosition(
      target: initialPosition,
      zoom: 14,
    ),
    markers: markers,
    
    myLocationButtonEnabled: true,
    onMapCreated: onMapCreated,
    onTap: onTap,
    );
  }
}