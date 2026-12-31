import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/calculation_record.dart';

/// Offline-first persistence wrapper around [SharedPreferences].
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(prefs);
  }

  List<CalculationRecord> loadCalculations() {
    final raw = _prefs.getString(AppConstants.calculationsStorageKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const [];
      }
      return decoded
          .whereType<Map<Object?, Object?>>()
          .map(
            (item) => CalculationRecord.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ),
          )
          .toList();
    } on FormatException {
      return const [];
    }
  }

  Future<void> saveCalculations(List<CalculationRecord> records) async {
    final encoded = jsonEncode(records.map((r) => r.toJson()).toList());
    await _prefs.setString(AppConstants.calculationsStorageKey, encoded);
  }

  ThemeMode loadThemeMode() {
    final raw = _prefs.getString(AppConstants.themeModeStorageKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    await _prefs.setString(AppConstants.themeModeStorageKey, mode.name);
  }

  AreaUnit loadAreaUnit() {
    final raw = _prefs.getString(AppConstants.areaUnitStorageKey);
    return AreaUnit.fromName(raw);
  }

  Future<void> saveAreaUnit(AreaUnit unit) async {
    await _prefs.setString(AppConstants.areaUnitStorageKey, unit.name);
  }

  bool loadOnboardingComplete() {
    return _prefs.getBool(AppConstants.onboardingCompleteStorageKey) ?? false;
  }

  Future<void> saveOnboardingComplete(bool completed) async {
    await _prefs.setBool(AppConstants.onboardingCompleteStorageKey, completed);
  }

  Set<String> loadFavouriteTreeIds() {
    final list = _prefs.getStringList(AppConstants.favouriteTreesStorageKey);
    return list == null ? <String>{} : list.toSet();
  }

  Future<void> saveFavouriteTreeIds(Set<String> ids) async {
    await _prefs.setStringList(
      AppConstants.favouriteTreesStorageKey,
      ids.toList(),
    );
  }
}
