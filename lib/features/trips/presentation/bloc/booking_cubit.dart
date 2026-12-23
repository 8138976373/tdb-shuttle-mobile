import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/core/bloc/base_status.dart';
import 'package:tdb_shuttle_mobile/core/constants/storage_keys.dart';
import 'package:tdb_shuttle_mobile/core/storage/secure_local_storage.dart';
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
      fieldErrors:
          clearErrors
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
  BookingCubit(this._createBooking, {SecureLocalStorage? storage})
    : _storage = storage,
      super(const BookingState());

  final CreateBookingUseCase _createBooking;
  final SecureLocalStorage? _storage;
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
    final fingerprint = _fingerprint(
      tripId: tripId,
      pilgrimName: normalizedName,
      phone: normalizedPhone,
      seats: seats,
    );
    final attempts =
        await _storage?.readJson(StorageKeys.pendingBookingAttempts) ??
        <String, dynamic>{};
    var key = attempts[fingerprint]?.toString();
    if (key == null || key.isEmpty) {
      _keySequence++;
      key =
          'booking-${DateTime.now().microsecondsSinceEpoch}-$_keySequence-${Random.secure().nextInt(1 << 32)}';
      attempts[fingerprint] = key;
      await _storage?.writeJson(StorageKeys.pendingBookingAttempts, attempts);
    }
    _pendingFingerprint = fingerprint;
    final result = await _createBooking(
      CreateBookingParams(
        tripId: tripId,
        pilgrimName: normalizedName,
        phone: normalizedPhone,
        seats: seats,
        idempotencyKey: key,
      ),
    );

    if (result.isSuccess) {
      await _clearPersistedAttempt(fingerprint);
    }
    if (isClosed) {
      return;
    }

    result.when(
      onSuccess: (confirmation) {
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

  Future<void> cancelPendingAttempt({
    required String tripId,
    required String pilgrimName,
    required String phone,
    required int seats,
  }) async {
    final fingerprint = _fingerprint(
      tripId: tripId,
      pilgrimName: pilgrimName,
      phone: PhoneNormalizer.normalizeIndianMobile(phone),
      seats: seats,
    );
    await _clearPersistedAttempt(fingerprint);
    final previousFingerprint = _pendingFingerprint;
    if (previousFingerprint != null && previousFingerprint != fingerprint) {
      await _clearPersistedAttempt(previousFingerprint);
    }
    _pendingFingerprint = null;
  }

  String _fingerprint({
    required String tripId,
    required String pilgrimName,
    required String phone,
    required int seats,
  }) =>
      sha256
          .convert(
            utf8.encode(
              jsonEncode(<Object?>[tripId, pilgrimName.trim(), phone, seats]),
            ),
          )
          .toString();

  Future<void> _clearPersistedAttempt(String fingerprint) async {
    final storage = _storage;
    if (storage == null) return;
    final attempts = await storage.readJson(StorageKeys.pendingBookingAttempts);
    if (attempts == null || !attempts.containsKey(fingerprint)) return;
    attempts.remove(fingerprint);
    if (attempts.isEmpty) {
      await storage.delete(StorageKeys.pendingBookingAttempts);
    } else {
      await storage.writeJson(StorageKeys.pendingBookingAttempts, attempts);
    }
  }
}
