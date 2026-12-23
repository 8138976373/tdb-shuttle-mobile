import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/core/bloc/base_status.dart';
import 'package:tdb_shuttle_mobile/core/utils/phone_normalizer.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/usecases/create_booking_usecase.dart';

class BookingState extends Equatable {
  const BookingState({
    this.status = SubmitStatus.idle,
    this.confirmation,
    this.errorMessage,
    this.fieldErrors = const <String, List<String>>{},
  });

  final SubmitStatus status;
  final BookingConfirmation? confirmation;
  final String? errorMessage;
  final Map<String, List<String>> fieldErrors;

  String? fieldError(String key) {
    final list = fieldErrors[key];
    return (list == null || list.isEmpty) ? null : list.first;
  }

  BookingState copyWith({
    SubmitStatus? status,
    BookingConfirmation? confirmation,
    String? errorMessage,
    Map<String, List<String>>? fieldErrors,
    bool clearErrors = false,
  }) {
    return BookingState(
      status: status ?? this.status,
      confirmation: confirmation ?? this.confirmation,
      errorMessage: clearErrors ? null : (errorMessage ?? this.errorMessage),
      fieldErrors: clearErrors
          ? const <String, List<String>>{}
          : (fieldErrors ?? this.fieldErrors),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    confirmation,
    errorMessage,
    fieldErrors,
  ];
}

class BookingCubit extends Cubit<BookingState> {
  BookingCubit(this._createBooking) : super(const BookingState());

  final CreateBookingUseCase _createBooking;
  String? _pendingKey;
  String? _pendingFingerprint;
  int _keySequence = 0;

  void clearFieldError(String field) {
    if (!state.fieldErrors.containsKey(field)) {
      return;
    }
    final next = Map<String, List<String>>.from(state.fieldErrors)
      ..remove(field);
    emit(state.copyWith(fieldErrors: next));
  }

  Future<void> submit({
    required String tripId,
    required String pilgrimName,
    required String phone,
    required int seats,
  }) async {
    if (state.status.isSubmitting) {
      return;
    }
    emit(state.copyWith(status: SubmitStatus.submitting, clearErrors: true));

    final normalizedPhone = PhoneNormalizer.normalizeIndianMobile(phone);
    final normalizedName = pilgrimName.trim();
    final fingerprint = '$tripId|$normalizedName|$normalizedPhone|$seats';
    if (_pendingFingerprint != fingerprint) {
      _keySequence++;
      _pendingFingerprint = fingerprint;
      _pendingKey = 'booking-${DateTime.now().microsecondsSinceEpoch}-$_keySequence';
    }
    final result = await _createBooking(
      CreateBookingParams(
        tripId: tripId,
        pilgrimName: normalizedName,
        phone: normalizedPhone,
        seats: seats,
        idempotencyKey: _pendingKey!,
      ),
    );

    if (isClosed) {
      return;
    }

    result.when(
      onSuccess: (confirmation) {
        _pendingKey = null;
        _pendingFingerprint = null;
        emit(
          state.copyWith(
            status: SubmitStatus.success,
            confirmation: confirmation,
            clearErrors: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            status: SubmitStatus.failure,
            errorMessage: failure.message,
            fieldErrors: failure.fieldErrors,
          ),
        );
      },
    );
  }
}
