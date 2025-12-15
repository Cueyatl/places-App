import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:proyectoflutter7/views/places_page.dart';
import 'package:proyectoflutter7/views/test.dart';

import 'package:proyectoflutter7/views/trackpoint_form.dart';
import 'package:proyectoflutter7/maps/position.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key}) : super(key: key);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late GoogleMapController mapController;

  Set<Marker> markers = {};
  bool _loadingMap = true;

  CameraPosition? _initialPosition;
  LatLng? _selectedLatLng;

  @override
  void initState() {
    super.initState();
    _loadInitialPosition();
  }

  Future<void> _loadInitialPosition() async {
    final latLng = await getCurrentLatLng();
    setState(() {
      _initialPosition = CameraPosition(target: latLng, zoom: 16);
      _loadingMap = false;
    });
  }

  void _updateMarker(LatLng position) {
    setState(() {
      _selectedLatLng = position;
      markers = {
        Marker(
          markerId: const MarkerId('selected_location'),
          position: position,
          draggable: true,
          onDragEnd: _updateMarker,
        ),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingMap) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      
      body: SafeArea(
        child: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: _initialPosition!,
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              zoomControlsEnabled: false,
              markers: markers,
              onMapCreated: (controller) {
                mapController = controller;
              },
              onTap: _updateMarker,
            ),
          Positioned(
          bottom: 16,
          right: 16,
          child: SafeArea(
            child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 56,
            height: 56,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TrackPointsListScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Icon(Icons.list),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: 56,
            height: 56,
            child: ElevatedButton(
              onPressed: _selectedLatLng == null
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TrackPointForm(
                            latitude: _selectedLatLng!.latitude,
                            longitude: _selectedLatLng!.longitude,
                          ),
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Icon(Icons.add_location),
            ),
          ),
        ],
            ),
          ),
        ),
          ],
        ),
      ),
    );
  }
}
