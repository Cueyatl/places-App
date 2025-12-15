import "package:flutter/material.dart";
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:proyectoflutter7/src/widgets/map_builder_factory.dart';
 import 'package:proyectoflutter7/maps/map_builder_base.dart';
// import 'widgets/desktop_service.dart';
// import 'widgets/web_service.dart';


/*
IMPORTANTE: 24/11/2025
INVESTIGAR COMO INTEGRAR GOOGLE_MAPS_FLUTTER_WEB EN ESTA APP
*/

// Clase iniciadora
//Movido a web service y a map builder temporal
// abstract class MapBuilderBase {
//   Widget buildMap({
//     required Function onMapCreated,
//     required Function onTap,
//     required Set markers,
//     required Set polylines,
//     required LatLng initialCameraPosition,
//   });
// }

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

//Mover logica a otro documento?

class _SplashPageState extends State<SplashPage> {
GoogleMapController? _mapController;
 late final MapBuilderBase mapBuilder;
//20.527102, -100.8116
LatLng _currentPosition = const LatLng(20.527102, -100.8116);
final Set<Marker> _markers = {};

//ControllerForMap
  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }
//What to do on tap
    void _onTap(LatLng coordinates) {
    _currentPosition = coordinates;
  }
  @override
  void initState(){
    super.initState();
    _determinePosition();
    mapBuilder= MapBuilderFactory.create();
  }

  // Obtener ubicación actual del usuario
  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Comprobar que el GPS está activo
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled){
      return;
    }

  // Permisos
  permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied){
    permission == await Geolocator.requestPermission();
    if (permission == LocationPermission.denied){
      return;
    }
  }
  if (permission == LocationPermission.deniedForever){
    return;
  }
  // Obtener posición
  Position position = await Geolocator.getCurrentPosition();

  setState(() {
    _currentPosition = LatLng(position.latitude, position.longitude);
  });
}


@override
 Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Google Maps en Flutter"),
        backgroundColor: Colors.teal,
        centerTitle: true,
      ),
      
      body:
        mapBuilder.buildMap
        (onMapCreated: _onMapCreated, 
        onTap: _onTap,
         markers: _markers,
        //polylines: _polylines,
        initialPosition: _currentPosition,
        )
,
        
        
      // floatingActionButton: FloatingActionButton(
      //   backgroundColor: Colors.teal,
      //   onPressed: _determinePosition,
      //   child: const Icon(Icons.my_location),
      // ),
    );
  }
}
