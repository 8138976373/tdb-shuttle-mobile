import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/core/core.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/trip.dart';
import 'package:tdb_shuttle_mobile/features/trips/presentation/bloc/booking_cubit.dart';
import 'package:tdb_shuttle_mobile/l10n/generated/app_localizations.dart';

class BookingFormSheet extends StatefulWidget {
  const BookingFormSheet({
    required this.trip,
    required this.route,
    super.key,
    this.clock,
  });

  final Trip trip;
  final ShuttleRoute route;
  final DateTime Function()? clock;

  static Future<BookingConfirmation?> show(
    BuildContext context, {
    required Trip trip,
    required ShuttleRoute route,
    BookingCubit? cubit,
    DateTime Function()? clock,
  }) {
    final l10n = AppLocalizations.of(context);
    return AppBottomSheet.show<BookingConfirmation>(
      context,
      title: l10n.bookingTitle,
      child: BlocProvider<BookingCubit>(
        create: (_) => cubit ?? sl<BookingCubit>(),
        child: BookingFormSheet(trip: trip, route: route, clock: clock),
      ),
    );
  }

  @override
  State<BookingFormSheet> createState() => _BookingFormSheetState();
}

class _BookingFormSheetState extends State<BookingFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameKey = GlobalKey<FormFieldState<String>>();
  final _phoneKey = GlobalKey<FormFieldState<String>>();
  final _seatsKey = GlobalKey<FormFieldState<String>>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _seatsController = TextEditingController(text: '1');

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _seatsController.dispose();
    super.dispose();
  }

  String? _validateSeats(String? raw) {
    final normalized = DigitNormalizer.normalize(raw?.trim() ?? '');
    final l10n = AppLocalizations.of(context);
    if (normalized.isEmpty) {
      return l10n.enterSeatCount;
    }
    final count = int.tryParse(normalized);
    if (count == null || count < 1) {
      return l10n.minSeatsError;
    }
    if (count > widget.trip.remainingSeats) {
      return l10n.maxSeatsError(widget.trip.remainingSeats);
    }
    return null;
  }

  void _stepSeats(int delta) {
    final current =
        int.tryParse(DigitNormalizer.normalize(_seatsController.text.trim())) ??
        1;
    final next = (current + delta).clamp(1, widget.trip.remainingSeats);
    _seatsController.text = '$next';
    _seatsKey.currentState?.didChange('$next');
    _seatsKey.currentState?.validate();
    setState(() {});
  }

  void _submit() {
    final now = (widget.clock ?? DateTime.now)();
    if (widget.trip.isFull || widget.trip.hasDeparted(now)) {
      AppSnackbar.showError(
        context,
        AppLocalizations.of(context).tripNoLongerBookable,
      );
      Navigator.of(context).pop();
      return;
    }

    final valid = FormFocusCoordinator.validateAndFocusFirstInvalid(
      _formKey,
      fieldKeys: <GlobalKey<FormFieldState<dynamic>>>[
        _nameKey,
        _phoneKey,
        _seatsKey,
      ],
    );
    if (!valid) {
      return;
    }

    final seats = int.parse(
      DigitNormalizer.normalize(_seatsController.text.trim()),
    );
    context.dismissKeyboard();
    context.read<BookingCubit>().submit(
      tripId: widget.trip.id,
      pilgrimName: _nameController.text,
      phone: _phoneController.text,
      seats: seats,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final timeLabel = DateTimeUtil.formatTime12h(
      widget.trip.departureTime,
      locale: locale,
    );

    return BlocConsumer<BookingCubit, BookingState>(
      listener: (context, state) {
        if (state.status.isSuccess && state.confirmation != null) {
          FocusScope.of(context).unfocus();
          Navigator.of(context).pop(state.confirmation);
        } else if (state.status.isFailure) {
          unawaited(
            SemanticsService.sendAnnouncement(
              View.of(context),
              state.errorMessage ?? l10n.bookingFailedAnnouncement,
              Directionality.of(context),
            ),
          );
        }
      },
      builder: (context, state) {
        final currentSeats =
            int.tryParse(
              DigitNormalizer.normalize(_seatsController.text.trim()),
            ) ??
            0;

        return SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(DesignTokens.spaceMd),
                  margin: const EdgeInsets.only(bottom: DesignTokens.spaceLg),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                    border: Border.all(
                      color: colors.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.directions_bus_rounded, color: colors.primary),
                      const SizedBox(width: DesignTokens.spaceSm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              _bookingRouteName(widget.route.id, l10n),
                              style: context.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${DateTimeUtil.formatShort(widget.trip.departureTime, locale: locale)} · $timeLabel IST • ${widget.trip.coachCode}',
                              style: context.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(
                            DesignTokens.radiusPill,
                          ),
                        ),
                        child: Text(
                          l10n.seatsLeft(widget.trip.remainingSeats),
                          style: TextStyle(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (state.status.isFailure && state.errorMessage != null)
                  Semantics(
                    liveRegion: true,
                    label: state.errorMessage ?? l10n.bookingFailedAnnouncement,
                    child: AppErrorBanner(
                      message: state.errorMessage ?? l10n.bookingSubmitError,
                    ),
                  ),
                if (state.status.isFailure)
                  TextButton(
                    key: const ValueKey<String>('discard_booking_attempt_btn'),
                    onPressed: () async {
                      final seats = int.tryParse(
                        DigitNormalizer.normalize(_seatsController.text.trim()),
                      );
                      if (seats != null) {
                        await context.read<BookingCubit>().cancelPendingAttempt(
                          tripId: widget.trip.id,
                          pilgrimName: _nameController.text,
                          phone: _phoneController.text,
                          seats: seats,
                        );
                      }
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    child: Text(l10n.discardBookingAttempt),
                  ),
                AppTextField(
                  key: const ValueKey<String>('booking_name_field'),
                  fieldKey: _nameKey,
                  label: l10n.pilgrimName,
                  labelIcon: Icons.person_outline_rounded,
                  hintText: l10n.fullNameHint,
                  controller: _nameController,
                  autofillHints: const <String>[AutofillHints.name],
                  serverErrorText: state.fieldError('pilgrimName'),
                  onChanged:
                      (_) => context.read<BookingCubit>().clearFieldError(
                        'pilgrimName',
                      ),
                  validator:
                      (v) => AppValidators.requiredText(
                        v,
                        message: l10n.tripNameRequired,
                        minLength: 2,
                        maxLength: 80,
                      ),
                ),
                AppTextField(
                  key: const ValueKey<String>('booking_phone_field'),
                  fieldKey: _phoneKey,
                  label: l10n.phoneNumber,
                  labelIcon: Icons.phone_outlined,
                  hintText: l10n.mobileNumberHint,
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  autofillHints: const <String>[AutofillHints.telephoneNumber],
                  serverErrorText: state.fieldError('phone'),
                  onChanged:
                      (_) =>
                          context.read<BookingCubit>().clearFieldError('phone'),
                  validator:
                      (v) => AppValidators.indianPhone(
                        v,
                        requiredMessage: l10n.phoneRequired,
                        invalidMessage: l10n.phoneInvalid,
                      ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: AppTextField(
                        key: const ValueKey<String>('booking_seats_field'),
                        fieldKey: _seatsKey,
                        label: l10n.seatCount(widget.trip.remainingSeats),
                        labelIcon: Icons.event_seat_outlined,
                        hintText: l10n.seatCountHint(
                          widget.trip.remainingSeats,
                        ),
                        controller: _seatsController,
                        keyboardType: TextInputType.number,
                        serverErrorText: state.fieldError('seats'),
                        onChanged: (_) {
                          context.read<BookingCubit>().clearFieldError('seats');
                          setState(() {});
                        },
                        onSubmitted: _submit,
                        validator: _validateSeats,
                      ),
                    ),
                    const SizedBox(width: DesignTokens.spaceSm),
                    Padding(
                      padding: const EdgeInsets.only(top: 22),
                      child: Row(
                        children: <Widget>[
                          IconButton.outlined(
                            key: const ValueKey<String>('seats_decrement_btn'),
                            onPressed:
                                state.status.isSubmitting || currentSeats <= 1
                                    ? null
                                    : () => _stepSeats(-1),
                            tooltip: l10n.decreaseSeats,
                            icon: const Icon(Icons.remove_rounded, size: 18),
                          ),
                          const SizedBox(width: 4),
                          IconButton.outlined(
                            key: const ValueKey<String>('seats_increment_btn'),
                            onPressed:
                                state.status.isSubmitting ||
                                        currentSeats >=
                                            widget.trip.remainingSeats
                                    ? null
                                    : () => _stepSeats(1),
                            tooltip: l10n.increaseSeats,
                            icon: const Icon(Icons.add_rounded, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: DesignTokens.spaceSm),
                if (state.status.isSubmitting)
                  const Padding(
                    padding: EdgeInsets.only(bottom: DesignTokens.spaceSm),
                    child: AppShimmer(
                      key: ValueKey<String>('booking_submit_shimmer'),
                      child: AppSkeletonBox(
                        height: 6,
                        borderRadius: DesignTokens.radiusPill,
                      ),
                    ),
                  ),
                AppButton(
                  key: const ValueKey<String>('confirm_booking_btn'),
                  label:
                      state.status.isSubmitting
                          ? l10n.reserveSeats
                          : l10n.confirmBooking,
                  icon: Icons.check_circle_outline_rounded,
                  isLoading: state.status.isSubmitting,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

String _bookingRouteName(String routeId, AppLocalizations l10n) =>
    switch (routeId) {
      'NLK-PMB' => l10n.routeNilakkalPamba,
      'PMB-NLK' => l10n.routePambaNilakkal,
      'CNG-PMB' => l10n.routeChengannurPamba,
      _ => routeId,
    };
