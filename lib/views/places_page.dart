import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:proyectoflutter7/models/trackpoint.dart';
import 'package:proyectoflutter7/database_helper.dart';


class TrackPointsListScreen extends StatefulWidget {
  const TrackPointsListScreen({Key? key}) : super(key: key);

  @override
  State<TrackPointsListScreen> createState() => _TrackPointsListScreenState();
}

class _TrackPointsListScreenState extends State<TrackPointsListScreen> {
  List<TrackPoint> _trackPoints = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTrackPoints();
  }

  Future<void> _loadTrackPoints() async {
    setState(() => _isLoading = true);
    final trackPoints = await DatabaseHelper.instance.readAll();
    setState(() {
      _trackPoints = trackPoints;
      _isLoading = false;
    });
  }

  Future<void> _deleteTrackPoint(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar lugar'),
        content: const Text('¿Estás seguro de que deseas eliminar este lugar? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await DatabaseHelper.instance.delete(id);
      _loadTrackPoints();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lugar eliminado')),
        );
      }
    }
  }

  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis lugares'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTrackPoints,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _trackPoints.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.location_off,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No track points yet',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap on the map to add your first track point',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadTrackPoints,
                  child: ListView.builder(
                    itemCount: _trackPoints.length,
                    padding: const EdgeInsets.all(8),
                    itemBuilder: (context, index) {
                      final trackPoint = _trackPoints[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue,
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(
                            trackPoint.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (trackPoint.description.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  trackPoint.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on,
                                    size: 14,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      '${trackPoint.latitude.toStringAsFixed(6)}, ${trackPoint.longitude.toStringAsFixed(6)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star,
                                    size: 20,
                                    color: Colors.orange,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${trackPoint.score}'
                                        .split('.')
                                        .first,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: PopupMenuButton(
                            itemBuilder: (context) => [
                              // const PopupMenuItem(
                              //   value: 'view',
                              //   child: Row(
                              //     children: [
                              //       Icon(Icons.map, size: 20),
                              //       SizedBox(width: 8),
                              //       Text('View on Map'),
                              //     ],
                              //   ),
                              // ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, size: 20, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text(
                                      'Eliminar',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            onSelected: (value) {
                              if (value == 'delete') {
                                _deleteTrackPoint(trackPoint.id!);
                              } else if (value == 'view') {
                                // Navigate to map with this location
                                Navigator.pop(context, trackPoint);
                              }
                            },
                          ),
                          onTap: () {
                            // Show details dialog
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(trackPoint.name),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (trackPoint.description.isNotEmpty) ...[
                                      const Text(
                                        'Description:',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(trackPoint.description),
                                      const SizedBox(height: 16),
                                    ],
                                    const Text(
                                      'Coordenadas:',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Lat: ${trackPoint.latitude.toStringAsFixed(6)}\n'
                                      'Lng: ${trackPoint.longitude.toStringAsFixed(6)}',
                                    ),
                                    const SizedBox(height: 16),
                                    
                                    const SizedBox(height: 4),
                                    
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cerrar'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}