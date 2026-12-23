import 'package:latlong2/latlong.dart';

class Destination {
  final String id;
  final String name;
  final String province;
  final double latitude;
  final double longitude;

  final double elevationMeters;

  Destination({
    required this.id,
    required this.name,
    required this.province,
    required this.latitude,
    required this.longitude,

    this.elevationMeters = 0,
  });

  // represent a geopraphic location on Earth have tow value (lat and long)
  LatLng get latLng => LatLng(latitude, longitude);
}
