import 'package:drift_app/features/trips/data/models/ride_active_trip_model.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/safe_cubit.dart';
import '../../domain/usecases/watch_trip_history_usecase.dart';

part 'history_state.dart';

class HistoryCubit extends SafeCubit<HistoryState> {
  final WatchTripHistoryUseCase _watchTripHistoryUseCase;

  HistoryCubit({required WatchTripHistoryUseCase watchTripHistoryUseCase})
      : _watchTripHistoryUseCase = watchTripHistoryUseCase,
        super(const HistoryInitial());

  void startWatching(String userId) {
    if (userId.isEmpty) {
      emit(const HistoryError('Not authenticated'));
      return;
    }

    emit(const HistoryLoading());
    listenTo<dynamic>(
      'trip_history',
      _watchTripHistoryUseCase(userId),
      (result) {
        // With the repository fix, an empty account now correctly emits
        // Right([]) (HistoryLoaded([])) instead of the stream going
        // silent, so the UI can properly render the empty state instead
        // of hanging on the shimmer.
        result.fold(
          (failure) => emit(HistoryError(failure.message)),
          (trips) => emit(HistoryLoaded(trips)),
        );
      },
      onError: (error, stack) => emit(HistoryError(error.toString())),
    );
  }
}