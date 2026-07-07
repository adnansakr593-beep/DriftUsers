import 'package:equatable/equatable.dart';

class SavedLocation extends Equatable {
  final String id;
  final String name;
  final double lat;
  final double lng;
  final String address;

  const SavedLocation({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.address,
  });

  @override
  List<Object?> get props => [id, name, lat, lng, address];
}