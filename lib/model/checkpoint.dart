import 'package:latlong2/latlong.dart';

class Checkpoint {
  final String id;
  final String name;
  final String? description;

  // Location is REQUIRED: distance and progress are completed from it.
  final double latitude;
  final double longitude;

  final int order;

  bool isCompleted;
  DateTime? completedAt;

  final String? photoPath;
  final String? notes;

  Checkpoint({
    required this.id,
    required this.name,
    this.description = '',
    this.isCompleted = false,
    this.completedAt,
    required this.latitude,
    required this.longitude,
    this.photoPath,
    this.notes,
    required this.order,
  });

  // reates a LatLng object using the destination's coordinates.
  LatLng get latLng => LatLng(latitude, longitude);
}
