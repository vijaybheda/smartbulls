import 'dart:async';

import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smartbulls/app/app.dart';
import 'package:smartbulls/app/app_dependencies.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await FastCachedImageConfig.init(
    clearCacheAfter: const Duration(days: 7),
  );

  final deps = await AppDependencies.create();
  runApp(SmartBullsApp(deps: deps));
}