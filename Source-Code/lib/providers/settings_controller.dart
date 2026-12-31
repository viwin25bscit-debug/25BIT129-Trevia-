import 'package:material_ui/material_ui.dart';

import '../models/calculation_record.dart';
import '../services/local_storage_service.dart';

/// Manages persisted user preferences (theme mode and default area unit).
class SettingsController extends ChangeNotifier {
  SettingsController(this._storage) {
    _themeMode = _storage.loadThemeMode();
    _areaUnit = _storage.loadAreaUnit();
  }

  final LocalStorageService _storage;

  late ThemeMode _themeMode;
  late AreaUnit _areaUnit;

  ThemeMode get themeMode => _themeMode;

  AreaUnit get areaUnit => _areaUnit;

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) {
      return;
    }
    _themeMode = mode;
    notifyListeners();
    await _storage.saveThemeMode(mode);
  }

  Future<void> setAreaUnit(AreaUnit unit) async {
    if (_areaUnit == unit) {
      return;
    }
    _areaUnit = unit;
    notifyListeners();
    await _storage.saveAreaUnit(unit);
  }
}
