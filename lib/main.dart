import 'package:flutter/material.dart';

import 'app/app_controllers.dart';
import 'app/tracker_app.dart';
import 'controllers/settings_controller.dart';
import 'controllers/tracker_controller.dart';
import 'persistence/database/app_database.dart';
import 'persistence/repositories/settings_repository.dart';
import 'persistence/repositories/transaction_repository.dart';
import 'persistence/repositories/debt_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = AppDatabase();
  final transactionRepository = TransactionRepository(database);
  final debtRepository = DebtRepository(database);
  final settingsRepository = SettingsRepository(database);

  final trackerController = TrackerController(
    transactionRepository: transactionRepository,
    debtRepository: debtRepository,
  );
  final settingsController = SettingsController(repository: settingsRepository);

  await settingsController.load();
  await trackerController.loadData();

  runApp(
    AppControllers(
      trackerController: trackerController,
      settingsController: settingsController,
      child: TrackerApp(settingsController: settingsController),
    ),
  );
}
