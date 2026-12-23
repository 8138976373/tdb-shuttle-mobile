import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/app.dart';
import 'package:tdb_shuttle_mobile/core/bloc/app_bloc_observer.dart';
import 'package:tdb_shuttle_mobile/core/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = const AppBlocObserver();
  await configureDependencies();
  runApp(const TdbShuttleApp());
}
