import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

// Assuming you have the DatabaseHelper and TrackPoint model imported
// import 'database_helper.dart';

class TrackPointFormCard extends StatefulWidget {
  final LatLng? currentPosition;
  final VoidCallback onSaved;
  final VoidCallback? onCancel;

  const TrackPointFormCard({
    super.key,
    this.currentPosition,
    required this.onSaved,
    this.onCancel,
  });

  @override
  State<TrackPointFormCard> createState() => _TrackPointFormCardState();
}

class _TrackPointFormCardState extends State<TrackPointFormCard>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  int _selectedScore = 3;
  bool _isExpanded = false;
  bool _isSaving = false;
  late AnimationController _animationController;
  late Animation<double> _heightAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _heightAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  Future<void> _saveTrackPoint() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (widget.currentPosition == null) {
      _showSnackBar('No se pudo obtener la ubicación actual', isError: true);
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      // Create track point
      final trackPoint = TrackPoint(
        name: _nameController.text.trim(),
        latitude: widget.currentPosition!.latitude,
        longitude: widget.currentPosition!.longitude,
        score: _selectedScore,
      );

      // Save to database
      await DatabaseHelper.instance.create(trackPoint);

      // Show success message
      _showSnackBar('¡Punto guardado exitosamente!');

      // Clear form
      _nameController.clear();
      setState(() {
        _selectedScore = 3;
        _isExpanded = false;
      });
      _animationController.reverse();

      // Notify parent
      widget.onSaved();
    } catch (e) {
      _showSnackBar('Error al guardar: $e', isError: true);
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? Theme.of(context).colorScheme.error
            : Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 280, left: 16, right: 16),
      ),
    );
  }

  Widget _buildScoreButton(int score) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSelected = _selectedScore == score;

    return InkWell(
      onTap: () => setState(() => _selectedScore = score),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: isSelected ? colors.primary : colors.surface,
          border: Border.all(
            color: isSelected ? colors.primary : colors.outline,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.star,
              color: isSelected ? colors.onPrimary : colors.primary,
              size: 20,
            ),
            Text(
              '$score',
              style: theme.textTheme.labelSmall?.copyWith(
                color: isSelected ? colors.onPrimary : colors.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Positioned(
      bottom: 100,
      left: 16,
      right: 16,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        child: Card(
          elevation: 8,
          shadowColor: colors.shadow.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header - Always visible
              InkWell(
                onTap: _toggleExpanded,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.add_location_alt,
                          color: colors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Guardar Punto',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              _isExpanded
                                  ? 'Completa la información'
                                  : 'Toca para agregar un nuevo punto',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurface.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        _isExpanded
                            ? Icons.keyboard_arrow_down
                            : Icons.keyboard_arrow_up,
                        color: colors.onSurface.withOpacity(0.6),
                      ),
                    ],
                  ),
                ),
              ),

              // Form - Expandable
              if (_isExpanded) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name field
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: 'Nombre del lugar',
                            hintText: 'Ej: Mi restaurante favorito',
                            prefixIcon: Icon(
                              Icons.location_on,
                              color: colors.primary,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: colors.surface,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Por favor ingresa un nombre';
                            }
                            if (value.trim().length < 3) {
                              return 'El nombre debe tener al menos 3 caracteres';
                            }
                            return null;
                          },
                          textCapitalization: TextCapitalization.words,
                          enabled: !_isSaving,
                        ),
                        const SizedBox(height: 20),

                        // Score selection
                        Text(
                          'Calificación',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(
                            5,
                            (index) => _buildScoreButton(index + 1),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Coordinates info
                        if (widget.currentPosition != null)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: colors.surfaceVariant.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: colors.outline.withOpacity(0.2),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.my_location,
                                  size: 16,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Lat: ${widget.currentPosition!.latitude.toStringAsFixed(6)}, '
                                    'Lng: ${widget.currentPosition!.longitude.toStringAsFixed(6)}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 16),

                        // Action buttons
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _isSaving
                                    ? null
                                    : () {
                                        _nameController.clear();
                                        setState(() {
                                          _selectedScore = 3;
                                        });
                                        if (widget.onCancel != null) {
                                          widget.onCancel!();
                                        }
                                        _toggleExpanded();
                                      },
                                icon: const Icon(Icons.close),
                                label: const Text('Cancelar'),
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: FilledButton.icon(
                                onPressed: _isSaving ? null : _saveTrackPoint,
                                icon: _isSaving
                                    ? SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            colors.onPrimary,
                                          ),
                                        ),
                                      )
                                    : const Icon(Icons.save),
                                label: Text(
                                  _isSaving ? 'Guardando...' : 'Guardar',
                                ),
                                style: FilledButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// Mock classes for the example (remove these and use your actual implementations)
class TrackPoint {
  final int? id;
  final String name;
  final double latitude;
  final double longitude;
  final int score;
  final DateTime createdAt;

  TrackPoint({
    this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.score,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  DatabaseHelper._init();

  Future<TrackPoint> create(TrackPoint trackPoint) async {
    // Simulated database save
    await Future.delayed(const Duration(milliseconds: 500));
    return trackPoint;
  }
}