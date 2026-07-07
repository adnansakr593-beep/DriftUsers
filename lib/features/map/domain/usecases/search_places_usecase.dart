import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/place_suggestion.dart';
import '../repositories/geocoding_repository.dart';

class SearchPlacesUseCase {
  final GeocodingRepository _repository;
  SearchPlacesUseCase(this._repository);

  Future<Either<Failure, List<PlaceSuggestion>>> call(String query) =>
      _repository.searchPlaces(query);
}