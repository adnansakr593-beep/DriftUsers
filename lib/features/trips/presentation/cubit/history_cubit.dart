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
    emit(const HistoryLoading());
    listenTo<dynamic>(
      'trip_history',
      _watchTripHistoryUseCase(userId),
      (result) {
        result.fold(
          (failure) => emit(HistoryError(failure.message)),
          (trips) => emit(HistoryLoaded(trips)),
        );
      },
    );
  }
}