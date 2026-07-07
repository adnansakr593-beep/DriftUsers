import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/geocoding_repository.dart';

class ReverseGeocodeUseCase {
  final GeocodingRepository _repository;
  ReverseGeocodeUseCase(this._repository);

  Future<Either<Failure, String>> call(double lat, double lng) =>
      _repository.reverseGeocode(lat, lng);
}