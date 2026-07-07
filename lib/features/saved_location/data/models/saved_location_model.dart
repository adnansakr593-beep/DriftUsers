import '../../domain/entities/saved_location.dart';

class SavedLocationModel extends SavedLocation {
  const SavedLocationModel({
    required super.id,
    required super.name,
    required super.lat,
    required super.lng,
    required super.address,
  });

  factory SavedLocationModel.fromFirestore(
      String id, Map<String, dynamic> map) {
    return SavedLocationModel(
      id: id,
      name: map['name'] as String? ?? '',
      lat: (map['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (map['lng'] as num?)?.toDouble() ?? 0.0,
      address: map['address'] as String? ?? '',
    );
  }

  factory SavedLocationModel.fromDomain(SavedLocation loc) =>
      SavedLocationModel(
        id: loc.id,
        name: loc.name,
        lat: loc.lat,
        lng: loc.lng,
        address: loc.address,
      );

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'lat': lat,
        'lng': lng,
        'address': address,
      };
}