import 'package:equatable/equatable.dart';

import '../../../../core/utils/safe_cubit.dart';
import '../../domain/entities/saved_location.dart';
import '../../domain/usecases/add_location_usecase.dart';
import '../../domain/usecases/delete_location_usecase.dart';
import '../../domain/usecases/update_location_usecase.dart';
import '../../domain/usecases/watch_locations_usecase.dart';

part 'saved_locations_state.dart';

class SavedLocationsCubit extends SafeCubit<SavedLocationsState> {
  final AddLocationUseCase _addLocationUseCase;
  final DeleteLocationUseCase _deleteLocationUseCase;
  final UpdateLocationUseCase _updateLocationUseCase;
  final WatchLocationsUseCase _watchLocationsUseCase;

  SavedLocationsCubit({
    required AddLocationUseCase addLocationUseCase,
    required DeleteLocationUseCase deleteLocationUseCase,
    required UpdateLocationUseCase updateLocationUseCase,
    required WatchLocationsUseCase watchLocationsUseCase,
  })  : _addLocationUseCase = addLocationUseCase,
        _deleteLocationUseCase = deleteLocationUseCase,
        _updateLocationUseCase = updateLocationUseCase,
        _watchLocationsUseCase = watchLocationsUseCase,
        super(SavedLocationsInitial());

  void startWatching(String userId) {
    listenTo<dynamic>(
      'saved_locations',
      _watchLocationsUseCase(userId),
      (result) {
        result.fold(
          (failure) => emit(SavedLocationsError(failure.message)),
          (locations) => emit(SavedLocationsLoaded(locations)),
        );
      },
    );
  }

  Future<void> add(String userId, SavedLocation location) async {
    final result = await _addLocationUseCase(userId, location);
    result.fold(
      (failure) => emit(SavedLocationsError(failure.message)),
      (_) {},
    );
  }

  Future<void> update(String userId, SavedLocation location) async {
    final result = await _updateLocationUseCase(userId, location);
    result.fold(
      (failure) => emit(SavedLocationsError(failure.message)),
      (_) {},
    );
  }

  Future<void> delete(String userId, String id) async {
    final result = await _deleteLocationUseCase(userId, id);
    result.fold(
      (failure) => emit(SavedLocationsError(failure.message)),
      (_) {},
    );
  }
}