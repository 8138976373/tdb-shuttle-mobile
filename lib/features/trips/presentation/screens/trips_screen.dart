import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tdb_shuttle_mobile/core/core.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/features/trips/domain/entities/trip.dart';
import 'package:tdb_shuttle_mobile/features/trips/presentation/bloc/booking_cubit.dart';
import 'package:tdb_shuttle_mobile/features/trips/presentation/bloc/trip_list_bloc.dart';
import 'package:tdb_shuttle_mobile/features/trips/presentation/widgets/booking_form_sheet.dart';
import 'package:tdb_shuttle_mobile/l10n/generated/app_localizations.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key, this.clock, this.bookingCubitFactory});

  final DateTime Function()? clock;
  final BookingCubit Function()? bookingCubitFactory;

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  final ScrollController _scrollController = ScrollController();
  final FocusNode _departuresHeadingFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _departuresHeadingFocusNode.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 160) {
      context.read<TripListBloc>().add(const TripListNextPageRequested());
    }
  }

  DateTime _now() => (widget.clock ?? DateTime.now)();

  Future<void> _pickDate(BuildContext context, DateTime current) async {
    final picked = await showCommonDatePicker(context, initialDate: current);
    if (picked != null && context.mounted) {
      context.read<TripListBloc>().add(TripDateSelected(picked));
    }
  }

  Future<void> _openBookingSheet(
    BuildContext context, {
    required Trip trip,
    required ShuttleRoute route,
  }) async {
    final confirmation = await BookingFormSheet.show(
      context,
      trip: trip,
      route: route,
      cubit: widget.bookingCubitFactory?.call(),
      clock: widget.clock,
    );
    if (confirmation != null && context.mounted) {
      context.read<TripListBloc>().add(
        TripUpdatedAfterBooking(confirmation.updatedTrip),
      );
      AppSnackbar.showSuccess(
        context,
        AppLocalizations.of(context).bookingSuccess(
          confirmation.booking.pilgrimName,
          confirmation.booking.seats,
        ),
      );
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          AppLocalizations.of(context).bookingSuccess(
            confirmation.booking.pilgrimName,
            confirmation.booking.seats,
          ),
          Directionality.of(context),
        ),
      );
      _departuresHeadingFocusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Container(
      decoration: BoxDecoration(
        gradient:
            isDark
                ? DesignTokens.pageBackgroundDark
                : DesignTokens.pageBackgroundLight,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: BlocBuilder<TripListBloc, TripListState>(
            builder: (context, state) {
              return PopScope<void>(
                canPop: !state.canGoBackSelection,
                onPopInvokedWithResult: (didPop, _) {
                  if (!didPop) {
                    context.read<TripListBloc>().add(
                      const TripPreviousSelectionRequested(),
                    );
                  }
                },
                child: CustomScrollView(
                  controller: _scrollController,
                  slivers: <Widget>[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _TopCapsuleBar(
                              isDark: isDark,
                              canGoBack: state.canGoBackSelection,
                              onBack:
                                  () => context.read<TripListBloc>().add(
                                    const TripPreviousSelectionRequested(),
                                  ),
                            ),
                            const SizedBox(height: 18),
                            const _EditorialHeadline(),
                            const SizedBox(height: 10),
                            Text(
                              AppLocalizations.of(context).tripsIntro,
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: context.colors.onSurfaceVariant,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 20),
                            _RouteDateSearchPill(
                              selectedRoute: state.selectedRoute,
                              selectedDate: state.selectedDate,
                              onTapDate:
                                  () => _pickDate(context, state.selectedDate),
                            ),
                            const SizedBox(height: 18),
                            if (state.routes.isNotEmpty)
                              _RouteSelectorCards(
                                routes: state.routes,
                                selectedRouteId: state.selectedRouteId,
                                onSelect:
                                    (id) => context.read<TripListBloc>().add(
                                      TripRouteSelected(id),
                                    ),
                              )
                            else if (state.status.isLoading ||
                                state.status.isInitial)
                              const _RouteChipsShimmer(),
                            const SizedBox(height: 18),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Focus(
                                    focusNode: _departuresHeadingFocusNode,
                                    child: Semantics(
                                      header: true,
                                      child: Text(
                                        AppLocalizations.of(
                                          context,
                                        ).departureSection(
                                          DateTimeUtil.formatShort(
                                            state.selectedDate,
                                            locale:
                                                Localizations.localeOf(
                                                  context,
                                                ).toLanguageTag(),
                                          ),
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        style: context.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (state.status.isSuccess) ...<Widget>[
                                  const SizedBox(width: 8),
                                  Text(
                                    AppLocalizations.of(context).tripCount(
                                      state.trips.length,
                                      state.totalTrips,
                                    ),
                                    style: context.textTheme.labelMedium
                                        ?.copyWith(
                                          color:
                                              context.colors.onSurfaceVariant,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                      sliver: _buildTripsSliver(context, state),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTripsSliver(BuildContext context, TripListState state) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    if (state.status.isLoading || state.status.isInitial) {
      return SliverList(
        delegate: SliverChildListDelegate(<Widget>[
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              l10n.loadingTrips,
              key: const ValueKey<String>('trips_loading_label'),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          const _TripCardShimmer(),
          const _TripCardShimmer(),
          const _TripCardShimmer(),
        ]),
      );
    }

    if (state.status.isFailure) {
      return SliverToBoxAdapter(
        child: Container(
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
          ),
          child: ErrorState(
            title: l10n.tripsLoadFailed,
            message: state.errorMessage ?? l10n.networkErrorMessage,
            onRetry:
                () => context.read<TripListBloc>().add(
                  const TripListRetryRequested(),
                ),
          ),
        ),
      );
    }

    if (state.trips.isEmpty) {
      return SliverToBoxAdapter(
        child: Container(
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
          ),
          child: EmptyState(
            icon: Icons.directions_bus_outlined,
            title: l10n.noTrips,
            subtitle: l10n.noTripsForDate(
              DateTimeUtil.formatShort(state.selectedDate, locale: locale),
            ),
            actionLabel: l10n.pickAnotherDate,
            onAction: () => _pickDate(context, state.selectedDate),
          ),
        ),
      );
    }

    final route = state.selectedRoute;
    final now = _now();
    final showFooter = state.hasNextPage || state.loadMoreError != null;

    return SliverList.builder(
      itemCount: state.trips.length + (showFooter ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= state.trips.length) {
          if (state.isLoadingMore) {
            return const _TripCardShimmer();
          }
          if (state.loadMoreError != null) {
            return Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AppErrorBanner(message: state.loadMoreError!),
                  AppButton(
                    label: l10n.retryTripsPage,
                    variant: AppButtonVariant.outline,
                    onPressed:
                        () => context.read<TripListBloc>().add(
                          const TripListNextPageRequested(),
                        ),
                  ),
                ],
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.only(top: 4),
            child: AppButton(
              key: const ValueKey<String>('load_more_trips_btn'),
              label: l10n.loadMoreTrips,
              variant: AppButtonVariant.outline,
              onPressed:
                  () => context.read<TripListBloc>().add(
                    const TripListNextPageRequested(),
                  ),
            ),
          );
        }

        final trip = state.trips[index];
        return _TripDepartureCard(
          trip: trip,
          route: route,
          now: now,
          onBook:
              route == null
                  ? null
                  : () => _openBookingSheet(context, trip: trip, route: route),
        );
      },
    );
  }
}

class _TopCapsuleBar extends StatelessWidget {
  const _TopCapsuleBar({
    required this.isDark,
    this.canGoBack = false,
    this.onBack,
  });

  final bool isDark;
  final bool canGoBack;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        if (canGoBack)
          IconButton(
            key: const ValueKey<String>('selection_back_btn'),
            tooltip: l10n.previousSelection,
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: onBack,
          ),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    l10n.fixedSchedule,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: colors.secondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: l10n.myBookings,
          key: const ValueKey<String>('my_bookings_btn'),
          icon: const Icon(Icons.confirmation_number_outlined),
          onPressed: () {
            context.push(AppRoutes.bookings).then((_) {
              if (context.mounted) {
                context.read<TripListBloc>().add(
                  const TripListRetryRequested(),
                );
              }
            });
          },
        ),
        IconButton(
          key: const ValueKey<String>('language_picker_btn'),
          tooltip: l10n.selectLanguage,
          icon: const Icon(Icons.language_rounded),
          onPressed:
              () =>
                  LanguagePickerSheet.show(context, title: l10n.selectLanguage),
        ),
        IconButton(
          tooltip: l10n.toggleTheme,
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
          onPressed: () => context.read<ThemeCubit>().toggleLightDark(),
        ),
      ],
    );
  }
}

class _EditorialHeadline extends StatelessWidget {
  const _EditorialHeadline();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final baseStyle = context.textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w900,
      height: 1.12,
      letterSpacing: -0.6,
      color: colors.onSurface,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(AppLocalizations.of(context).homeHeadlineStart, style: baseStyle),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  AppLocalizations.of(context).homeHeadlineMiddle,
                  style: baseStyle?.copyWith(color: colors.primary),
                ),
                Container(
                  height: 3.5,
                  width: 108,
                  margin: const EdgeInsets.only(top: 1),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
            Text(
              AppLocalizations.of(context).homeHeadlineEnd,
              style: baseStyle,
            ),
          ],
        ),
      ],
    );
  }
}

class _RouteDateSearchPill extends StatelessWidget {
  const _RouteDateSearchPill({
    required this.selectedRoute,
    required this.selectedDate,
    required this.onTapDate,
  });

  final ShuttleRoute? selectedRoute;
  final DateTime selectedDate;
  final VoidCallback onTapDate;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: l10n.selectTravelDate(
        DateTimeUtil.formatShort(selectedDate, locale: locale),
      ),
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
        child: InkWell(
          key: const ValueKey<String>('date_picker_pill'),
          borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
          onTap: onTapDate,
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 12, 12, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.calendar_month_rounded, color: colors.primary),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        selectedRoute == null
                            ? l10n.selectRouteLabel(l10n.fixedSchedule)
                            : _routeDisplayName(selectedRoute!, l10n),
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateTimeUtil.formatShort(selectedDate, locale: locale),
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.north_east_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteSelectorCards extends StatelessWidget {
  const _RouteSelectorCards({
    required this.routes,
    required this.selectedRouteId,
    required this.onSelect,
  });

  final List<ShuttleRoute> routes;
  final String? selectedRouteId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List<Widget>.generate(routes.length, (index) {
          final route = routes[index];
          final isSelected = route.id == selectedRouteId;
          final icon = switch (index % 3) {
            0 => Icons.landscape_rounded,
            1 => Icons.sync_alt_rounded,
            _ => Icons.train_rounded,
          };

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Semantics(
              button: true,
              selected: isSelected,
              label: l10n.selectRouteLabel(_routeDisplayName(route, l10n)),
              excludeSemantics: true,
              child: InkWell(
                key: ValueKey<String>('route_chip_${route.id}'),
                borderRadius: BorderRadius.circular(20),
                onTap: () => onSelect(route.id),
                child: AnimatedContainer(
                  duration: DesignTokens.animFast,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color:
                        isSelected
                            ? colors.primaryContainer
                            : colors.surface.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color:
                          isSelected
                              ? colors.primary.withValues(alpha: 0.55)
                              : colors.outline,
                      width: isSelected ? 1.4 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        icon,
                        size: 22,
                        color:
                            isSelected
                                ? colors.primary
                                : colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _routeDisplayName(route, l10n),
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: isSelected ? colors.primary : colors.onSurface,
                        ),
                      ),
                      Text(
                        _routeDisplayTag(route, l10n),
                        style: TextStyle(
                          fontSize: 11.5,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _TripDepartureCard extends StatelessWidget {
  const _TripDepartureCard({
    required this.trip,
    required this.route,
    required this.now,
    required this.onBook,
  });

  final Trip trip;
  final ShuttleRoute? route;
  final DateTime now;
  final VoidCallback? onBook;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final departed = trip.hasDeparted(now);
    final full = trip.isFull;
    final bookable = trip.canBook(now);
    final useStackedAction = MediaQuery.textScalerOf(context).scale(14) >= 21;

    final (String badgeText, Color badgeBg, Color badgeFg) =
        departed
            ? (
              l10n.departedSeats(trip.remainingSeats),
              const Color(0xFFE5E7EB),
              const Color(0xFF4B5563),
            )
            : full
            ? (l10n.fullSeats, const Color(0xFFFEE2E2), const Color(0xFFB91C1C))
            : (
              l10n.remainingSeats(trip.remainingSeats),
              const Color(0xFFD9F3E4),
              const Color(0xFF0F6E45),
            );

    final tripDetails = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          '${DateTimeUtil.formatTime12h(trip.departureTime, locale: Localizations.localeOf(context).toLanguageTag())} IST',
          style: context.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          route != null
              ? _routeOriginDestination(route!, l10n)
              : l10n.shuttleDeparture,
          style: context.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
    final bookingButton = AppButton(
      key: ValueKey<String>('trip_book_btn_${trip.id}'),
      label:
          departed
              ? l10n.departedStatus
              : full
              ? l10n.tripFull
              : l10n.bookSeats,
      fullWidth: false,
      variant: bookable ? AppButtonVariant.primary : AppButtonVariant.outline,
      onPressed: bookable ? onBook : null,
    );

    return Container(
      key: ValueKey<String>('trip_card_${trip.id}'),
      margin: const EdgeInsets.only(bottom: 14),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(
                      DesignTokens.radiusPill,
                    ),
                  ),
                  child: Text(
                    '${trip.coachCode} · ${route == null ? l10n.shuttleDeparture : _routeDisplayTag(route!, l10n)}',
                    softWrap: true,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: colors.secondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  key: ValueKey<String>('trip_seats_badge_${trip.id}'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(
                      DesignTokens.radiusPill,
                    ),
                  ),
                  child: Text(
                    badgeText,
                    softWrap: true,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: badgeFg,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (useStackedAction) ...<Widget>[
            tripDetails,
            const SizedBox(height: 10),
            Align(alignment: Alignment.centerRight, child: bookingButton),
          ] else
            Row(
              children: <Widget>[Expanded(child: tripDetails), bookingButton],
            ),
        ],
      ),
    );
  }
}

String _routeDisplayName(ShuttleRoute route, AppLocalizations l10n) =>
    switch (route.id) {
      'NLK-PMB' => l10n.routeNilakkalPamba,
      'PMB-NLK' => l10n.routePambaNilakkal,
      'CNG-PMB' => l10n.routeChengannurPamba,
      _ => route.name,
    };

String _routeDisplayTag(ShuttleRoute route, AppLocalizations l10n) {
  final tag = switch (route.id) {
    'NLK-PMB' => l10n.routeBaseShuttle,
    'PMB-NLK' => l10n.routeReturnShuttle,
    'CNG-PMB' => l10n.routeRailExpress,
    _ => route.tag,
  };
  return '${route.id} · $tag';
}

String _routeOriginDestination(
  ShuttleRoute route,
  AppLocalizations l10n,
) => switch (route.id) {
  'NLK-PMB' => '${l10n.tripOriginNilakkal} → ${l10n.tripDestinationPamba}',
  'PMB-NLK' => '${l10n.tripOriginPamba} → ${l10n.tripDestinationNilakkal}',
  'CNG-PMB' => '${l10n.tripOriginChengannur} → ${l10n.tripDestinationPamba}',
  _ => '${route.origin} → ${route.destination}',
};

class _RouteChipsShimmer extends StatelessWidget {
  const _RouteChipsShimmer();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppShimmer(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Row(
          children: List<Widget>.generate(3, (index) {
            return Container(
              width: 144,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AppSkeletonBox(height: 22, width: 22, borderRadius: 8),
                  SizedBox(height: 10),
                  AppSkeletonBox(height: 14, width: 104, borderRadius: 6),
                  SizedBox(height: 6),
                  AppSkeletonBox(height: 11, width: 68, borderRadius: 6),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _TripCardShimmer extends StatelessWidget {
  const _TripCardShimmer();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
      ),
      child: const AppShimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                AppSkeletonBox(
                  height: 24,
                  width: 116,
                  borderRadius: DesignTokens.radiusPill,
                ),
                AppSkeletonBox(
                  height: 24,
                  width: 126,
                  borderRadius: DesignTokens.radiusPill,
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      AppSkeletonBox(height: 26, width: 112, borderRadius: 8),
                      SizedBox(height: 8),
                      AppSkeletonBox(height: 13, width: 168, borderRadius: 6),
                    ],
                  ),
                ),
                SizedBox(width: 12),
                AppSkeletonBox(
                  height: DesignTokens.minTapTarget,
                  width: 112,
                  borderRadius: DesignTokens.radiusPill,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
