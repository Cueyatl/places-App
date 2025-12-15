import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:proyectoflutter7/models/trackpoint.dart';
import 'package:proyectoflutter7/database_helper.dart';


class TrackPointForm extends StatefulWidget {
  
  const TrackPointForm({super.key, required this.latitude, required this.longitude});
  final double latitude;
  final double longitude;

  @override
  State<TrackPointForm> createState() => _TrackPointFormState();
}

class _TrackPointFormState extends State<TrackPointForm> {
  final _formKey = GlobalKey<FormState>();

  String name = '';
  String description = '';
  int score = 3;
  double? latitude;
  double? longitude;

  void _save() async {
   
    _formKey.currentState!.save();

    final trackPoint = TrackPoint(
      name: name,
      description: description,
      latitude: widget.latitude,
      longitude: widget.longitude,
      score: score,
      createdAt: DateTime.now(),
    );

    await DatabaseHelper.instance.create(trackPoint);

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar nuevo lugar')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Required' : null,
                onSaved: (v) => name = v!,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Descripción'),
                onSaved: (v) => description = v ?? '',
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<int>(
                value: score,
                decoration: const InputDecoration(labelText: 'Calificación'),
                items: List.generate(
                  5,
                  (i) => DropdownMenuItem(
                    value: i + 1,
                    child: Text('${i + 1}'),
                  ),
                ),
                onChanged: (v) => setState(() => score = v!),
              ),

              const SizedBox(height: 16),


              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _save,
                child: const Text('Guardar nuevo lugar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
