import 'package:equatable/equatable.dart';

class PlaceSuggestion extends Equatable {
  final String displayName;
  final String shortName;
  final double lat;
  final double lng;

  const PlaceSuggestion({
    required this.displayName,
    required this.shortName,
    required this.lat,
    required this.lng,
  });

  @override
  List<Object?> get props => [displayName, lat, lng];
}