import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  bool highContrast = false;
  bool ttsEnabled = false;
  int optionsCount = 3;
  int maxNumber = 10;

  SharedPreferences? _prefs;

  SettingsModel() {
    _load();
  }

  Future<void> _load() async {
    _prefs = await SharedPreferences.getInstance();
    highContrast = _prefs?.getBool('highContrast') ?? false;
    ttsEnabled = _prefs?.getBool('ttsEnabled') ?? false;
    optionsCount = _prefs?.getInt('optionsCount') ?? 3;
    maxNumber = _prefs?.getInt('maxNumber') ?? 10;
    notifyListeners();
  }

  void setHighContrast(bool value) {
    highContrast = value;
    _prefs?.setBool('highContrast', value);
    notifyListeners();
  }

  void setTtsEnabled(bool value) {
    ttsEnabled = value;
    _prefs?.setBool('ttsEnabled', value);
    notifyListeners();
  }

  void setOptionsCount(int value) {
    optionsCount = value.clamp(2, 4);
    _prefs?.setInt('optionsCount', optionsCount);
    notifyListeners();
  }

  void setMaxNumber(int value) {
    maxNumber = value.clamp(5, 20);
    _prefs?.setInt('maxNumber', maxNumber);
    notifyListeners();
  }
}

class StatsModel extends ChangeNotifier {
  int attempts = 0;
  int correct = 0;

  void record({required bool success}) {
    attempts++;
    if (success) correct++;
    notifyListeners();
  }

  void reset() {
    attempts = 0;
    correct = 0;
    notifyListeners();
  }
}
