import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/core/bloc/base_status.dart';
import 'package:tdb_shuttle_mobile/core/usecases/usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/cancel_booking_usecase.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/get_bookings_usecase.dart';

class MyBookingsState extends Equatable {
  const MyBookingsState({
    this.status = LoadStatus.initial,
    this.bookings = const [],
    this.errorMessage,
  });
  final LoadStatus status;
  final List<Booking> bookings;
  final String? errorMessage;
  @override
  List<Object?> get props => [status, bookings, errorMessage];
}

class MyBookingsCubit extends Cubit<MyBookingsState> {
  MyBookingsCubit(
    this._getBookings,
    this._cancelBooking, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(const MyBookingsState());
  final GetBookingsUseCase _getBookings;
  final CancelBookingUseCase _cancelBooking;
  final DateTime Function() _clock;

  Future<void> load() async {
    emit(MyBookingsState(status: LoadStatus.loading, bookings: state.bookings));
    final result = await _getBookings(const NoParams());
    if (isClosed) return;
    result.when(
      onSuccess:
          (bookings) => emit(
            MyBookingsState(status: LoadStatus.success, bookings: bookings),
          ),
      onFailure:
          (failure) => emit(
            MyBookingsState(
              status: LoadStatus.failure,
              bookings: state.bookings,
              errorMessage: failure.message,
            ),
          ),
    );
  }

  Future<void> cancel(Booking booking) async {
    if (booking.isCancelled ||
        booking.departureTime == null ||
        _hasDeparted(booking.departureTime!)) {
      return;
    }
    final previous = state.bookings;
    final optimistic =
        previous
            .map(
              (item) =>
                  item.id == booking.id
                      ? item.copyWith(status: 'cancelled')
                      : item,
            )
            .toList();
    emit(MyBookingsState(status: LoadStatus.success, bookings: optimistic));
    final result = await _cancelBooking(booking.id);
    if (isClosed) return;
    result.when(
      onSuccess:
          (response) => emit(
            MyBookingsState(
              status: LoadStatus.success,
              bookings:
                  state.bookings
                      .map(
                        (item) =>
                            item.id == booking.id ? response.booking : item,
                      )
                      .toList(),
            ),
          ),
      onFailure:
          (failure) => emit(
            MyBookingsState(
              status: LoadStatus.success,
              bookings: previous,
              errorMessage: failure.message,
            ),
          ),
    );
  }

  bool _hasDeparted(DateTime departure) {
    return !departure.isAfter(_clock());
  }
}
