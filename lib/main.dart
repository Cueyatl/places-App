import 'package:flutter/material.dart';
import 'package:proyectoflutter7/views/map_track_page.dart';
//import 'package:proyectoflutter7/widgets/track_point_form_card.dart';
import 'package:proyectoflutter7/views/test.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MapScreen(),
      routes: {
        
         '/test': (context) => Test(),
      },
    );
  }
}
