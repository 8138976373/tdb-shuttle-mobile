import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tdb_shuttle_mobile/core/di/injection.dart';
import 'package:tdb_shuttle_mobile/core/router/app_routes.dart';
import 'package:tdb_shuttle_mobile/features/shell/presentation/bloc/shell_bloc.dart';
import 'package:tdb_shuttle_mobile/features/shell/presentation/screens/shell_home_screen.dart';

class AppRouter {
  AppRouter();

  late final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.home,
        name: AppRoutes.homeName,
        builder: (context, state) => BlocProvider<ShellBloc>(
          create: (_) => sl<ShellBloc>()..add(const ShellPingRequested()),
          child: const ShellHomeScreen(),
        ),
      ),
    ],
  );
}
