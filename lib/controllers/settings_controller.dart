import 'package:flutter/material.dart';

import '../persistence/repositories/settings_repository.dart';

class SettingsController extends ChangeNotifier {
  SettingsController({required SettingsRepository repository})
      : _repository = repository;

  final SettingsRepository _repository;

  ThemeMode _themeMode = ThemeMode.light;
  String _currency = 'TRY';
  bool _isLoaded = false;

  ThemeMode get themeMode => _themeMode;
  String get currency => _currency;
  bool get isLoaded => _isLoaded;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> load() async {
    final rawMode = await _repository.getValue('theme_mode');
    _themeMode = rawMode == 'dark' ? ThemeMode.dark : ThemeMode.light;

    final rawCurrency = await _repository.getValue('currency');
    _currency = rawCurrency ?? 'TRY';

    _isLoaded = true;
    notifyListeners();
  }

  Future<void> updateTheme(bool useDarkMode) async {
    _themeMode = useDarkMode ? ThemeMode.dark : ThemeMode.light;
    await _repository.setValue('theme_mode', useDarkMode ? 'dark' : 'light');
    notifyListeners();
  }

  Future<void> updateCurrency(String newCurrency) async {
    _currency = newCurrency;
    await _repository.setValue('currency', newCurrency);
    notifyListeners();
  }
}
