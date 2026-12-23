import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tdb_shuttle_mobile/core/di/injection.dart';
import 'package:tdb_shuttle_mobile/core/router/app_routes.dart';
import 'package:tdb_shuttle_mobile/core/router/deep_link_parser.dart';
import 'package:tdb_shuttle_mobile/features/trips/presentation/bloc/trip_list_bloc.dart';
import 'package:tdb_shuttle_mobile/features/trips/presentation/screens/my_bookings_screen.dart';
import 'package:tdb_shuttle_mobile/features/trips/presentation/screens/trips_screen.dart';

class AppRouter {
  AppRouter({TripListBloc? tripListBloc})
    : _tripListBloc = tripListBloc ?? sl<TripListBloc>();

  final TripListBloc _tripListBloc;

  late final GoRouter router = GoRouter(
    restorationScopeId: 'tdb_shuttle_router',
    initialLocation: AppRoutes.trips,
    redirect: (context, state) {
      // Normalize incoming `tdbshuttle://trips?routes=...&date=...` where
      // scheme/host carries `trips` and path is empty or `/`.
      final uri = state.uri;
      if (uri.scheme.toLowerCase() == 'tdbshuttle' ||
          uri.host.toLowerCase() == 'trips') {
        final query = uri.hasQuery ? '?${uri.query}' : '';
        return '${AppRoutes.trips}$query';
      }
      if (uri.path == AppRoutes.home) {
        final query = uri.hasQuery ? '?${uri.query}' : '';
        return '${AppRoutes.trips}$query';
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.trips,
        name: AppRoutes.tripsName,
        builder: (context, state) {
          final target = DeepLinkParser.parse(state.uri);
          return BlocProvider<TripListBloc>.value(
            value: _tripListBloc,
            child: _DeepLinkTripsHost(target: target),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.bookings,
        builder: (context, state) => const MyBookingsScreen(),
      ),
    ],
  );
}

class _DeepLinkTripsHost extends StatefulWidget {
  const _DeepLinkTripsHost({this.target});

  final TripDeepLinkTarget? target;

  @override
  State<_DeepLinkTripsHost> createState() => _DeepLinkTripsHostState();
}

class _DeepLinkTripsHostState extends State<_DeepLinkTripsHost> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _dispatchInitialOrDeepLink();
  }

  @override
  void didUpdateWidget(covariant _DeepLinkTripsHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.target != null && widget.target != oldWidget.target) {
      context.read<TripListBloc>().add(TripDeepLinkOpened(widget.target!));
    }
  }

  void _dispatchInitialOrDeepLink() {
    final bloc = context.read<TripListBloc>();
    if (!_initialized) {
      _initialized = true;
      if (bloc.state.status.isInitial) {
        bloc.add(TripListStarted(deepLink: widget.target));
      } else if (widget.target != null) {
        bloc.add(TripDeepLinkOpened(widget.target!));
      }
    }
  }

  @override
  Widget build(BuildContext context) => const TripsScreen();
}
