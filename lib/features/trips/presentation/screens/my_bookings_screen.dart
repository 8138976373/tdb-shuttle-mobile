import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tdb_shuttle_mobile/core/core.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/trips/presentation/bloc/my_bookings_cubit.dart';
import 'package:tdb_shuttle_mobile/l10n/generated/app_localizations.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key, this.clock});

  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final l10n = AppLocalizations.of(context);
    return BlocProvider<MyBookingsCubit>(
      create: (_) => sl<MyBookingsCubit>(param1: clock)..load(),
      child: Container(
        decoration: BoxDecoration(
          gradient:
              isDark
                  ? DesignTokens.pageBackgroundDark
                  : DesignTokens.pageBackgroundLight,
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: BlocConsumer<MyBookingsCubit, MyBookingsState>(
              listener: (context, state) {
                if (state.errorMessage != null) {
                  final message =
                      state.status.isFailure
                          ? l10n.couldNotLoadBookings
                          : l10n.cancellationFailed;
                  AppSnackbar.showError(context, message);
                  unawaited(
                    SemanticsService.sendAnnouncement(
                      View.of(context),
                      message,
                      Directionality.of(context),
                    ),
                  );
                }
              },
              builder: (context, state) {
                return CustomScrollView(
                  slivers: <Widget>[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _BookingsHeader(onBack: () => context.pop()),
                            const SizedBox(height: 24),
                            Text(
                              l10n.bookingsHeadline,
                              style: context.textTheme.headlineMedium?.copyWith(
                                color: context.colors.primary,
                                fontWeight: FontWeight.w900,
                                height: 1.08,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.bookingsSubtitle,
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: context.colors.onSurfaceVariant,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (state.status.isLoading && state.bookings.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (state.status.isFailure && state.bookings.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: ErrorState(
                              title: l10n.couldNotLoadBookings,
                              message:
                                  state.errorMessage ??
                                  l10n.networkErrorMessage,
                              onRetry:
                                  () => context.read<MyBookingsCubit>().load(),
                            ),
                          ),
                        ),
                      )
                    else if (state.bookings.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: _EmptyBookingsState(),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                        sliver: SliverList.separated(
                          itemCount: state.bookings.length,
                          separatorBuilder:
                              (_, _) => const SizedBox(height: 14),
                          itemBuilder:
                              (context, index) => _BookingCard(
                                booking: state.bookings[index],
                                now: (clock ?? DateTime.now)(),
                              ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _BookingsHeader extends StatelessWidget {
  const _BookingsHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: <Widget>[
        IconButton(
          key: const ValueKey<String>('my_bookings_back_btn'),
          tooltip: AppLocalizations.of(context).backToTrips,
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.confirmation_number_outlined, color: colors.primary),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    '${AppLocalizations.of(context).myBookings} · TDB',
                    softWrap: true,
                    style: context.textTheme.titleSmall?.copyWith(
                      color: colors.secondary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyBookingsState extends StatelessWidget {
  const _EmptyBookingsState();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.confirmation_number_outlined,
              size: 42,
              color: colors.primary,
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context).noBookingsTitle,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              AppLocalizations.of(context).noBookingsSubtitle,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.now});

  final Booking booking;
  final DateTime now;

  bool get _departed {
    final departure = booking.departureTime;
    if (departure == null) return false;
    return !departure.isAfter(now);
  }

  Future<void> _confirmCancellation(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(l10n.cancelBooking),
            content: Text(l10n.cancelBookingConfirmation),
            actions: <Widget>[
              TextButton(
                key: const ValueKey<String>('keep_booking_btn'),
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(l10n.keepBooking),
              ),
              FilledButton(
                key: const ValueKey<String>('confirm_cancel_booking_btn'),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(l10n.cancelBooking),
              ),
            ],
          ),
    );
    if ((confirmed ?? false) && context.mounted) {
      await context.read<MyBookingsCubit>().cancel(booking);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final date = booking.tripDate;
    final departure = booking.departureTime;
    final departed = _departed;
    final canCancel = !booking.isCancelled && !departed;
    final statusColor =
        booking.isCancelled ? colors.onSurfaceVariant : colors.secondary;
    final time =
        departure == null
            ? l10n.timeUnavailable
            : '${DateTimeUtil.formatTime12h(departure, locale: Localizations.localeOf(context).toLanguageTag())} IST';

    return Container(
      key: ValueKey<String>('booking_card_${booking.id}'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 8,
            children: <Widget>[
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width - 80,
                ),
                child: Text(
                  booking.routeName,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Semantics(
                liveRegion: true,
                label:
                    booking.isCancelled
                        ? l10n.cancelledStatus
                        : l10n.confirmedStatus,
                child: ExcludeSemantics(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(
                        DesignTokens.radiusMd,
                      ),
                      border: Border.all(color: statusColor, width: 1.1),
                    ),
                    child: Text(
                      booking.isCancelled
                          ? l10n.cancelledStatus
                          : l10n.confirmedStatus,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _BookingDetailRow(
            icon: Icons.event_available_outlined,
            text: l10n.departureLabel(
              date == null
                  ? l10n.dateUnavailable
                  : DateTimeUtil.formatShort(
                    date,
                    locale: Localizations.localeOf(context).toLanguageTag(),
                  ),
              time,
            ),
          ),
          const SizedBox(height: 8),
          _BookingDetailRow(
            icon: Icons.event_seat_outlined,
            text: l10n.seatsAndBookingId(booking.seats, booking.id),
          ),
          if (departed && !booking.isCancelled) ...<Widget>[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
              ),
              child: Text(
                l10n.departedCancellationReason,
                style: TextStyle(
                  color: colors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          if (canCancel) ...<Widget>[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: ValueKey<String>('cancel_booking_${booking.id}'),
                onPressed: () => _confirmCancellation(context),
                icon: const Icon(Icons.cancel_outlined),
                label: Text(l10n.cancelBooking),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BookingDetailRow extends StatelessWidget {
  const _BookingDetailRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 18, color: context.colors.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: context.textTheme.bodyMedium)),
      ],
    );
  }
}
