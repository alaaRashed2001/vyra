import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/app.dart';
import 'package:vyra/core/di/injection_container.dart';
import 'package:vyra/core/observers/app_bloc_observer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  Bloc.observer = AppBlocObserver();
  runApp(const VyraApp());
}


