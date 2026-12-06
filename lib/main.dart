import 'package:flutter/material.dart';

import 'app/app_controller.dart';
import 'app/app_services.dart';
import 'app/koteyo_app.dart';
import 'data/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    final database = AppDatabase();
    await database.initialize();

    final controller = AppController(AppServices.create(database));
    await controller.load();

    runApp(KoteyoApp(controller: controller));
  } catch (error) {
    runApp(StartupErrorApp(error: error));
  }
}
