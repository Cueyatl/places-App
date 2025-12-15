import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:proyectoflutter7/maps/map_builder_base.dart';


class MapBuilderDesktop implements MapBuilderBase {
  @override
  Widget buildMap({
    required Function(GoogleMapController) onMapCreated,
    required Function(LatLng) onTap,
    required Set<Marker> markers,
     Set<Polyline>? polylines,
    required LatLng initialPosition,
  }) 
  {
    
    return GoogleMap(
      onMapCreated:  onMapCreated,
      initialCameraPosition: CameraPosition(
        target: initialPosition,
        zoom: 14,
      ),
      markers: markers,
      
      onTap: onTap,
    );
  }
}
