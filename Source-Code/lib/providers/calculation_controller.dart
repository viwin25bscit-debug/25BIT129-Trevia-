import 'package:flutter/foundation.dart';

import '../models/calculation_record.dart';
import '../services/local_storage_service.dart';
import '../utils/rainwater_formula.dart';

/// Manages saved rainwater calculations, search/filtering, and persistence.
class CalculationController extends ChangeNotifier {
  CalculationController(this._storage) {
    _records = List<CalculationRecord>.from(_storage.loadCalculations());
  }

  final LocalStorageService _storage;

  late List<CalculationRecord> _records;
  String _searchQuery = '';
  RoofType? _roofFilter;

  List<CalculationRecord> get allRecords => List.unmodifiable(_records);

  String get searchQuery => _searchQuery;

  RoofType? get roofFilter => _roofFilter;

  CalculationRecord? get latestRecord => _records.isEmpty ? null : _records.first;

  double get averageAnnualHarvestLiters {
    if (_records.isEmpty) {
      return 0;
    }
    final total = _records.fold<double>(
      0,
      (sum, record) => sum + record.result.annualHarvestLiters,
    );
    return total / _records.length;
  }

  List<CalculationRecord> get filteredRecords {
    final query = _searchQuery.trim().toLowerCase();
    return _records.where((record) {
      final matchesRoof =
          _roofFilter == null || record.input.roofType == _roofFilter;
      final matchesQuery = query.isEmpty ||
          record.input.label.toLowerCase().contains(query) ||
          record.input.roofType.label.toLowerCase().contains(query);
      return matchesRoof && matchesQuery;
    }).toList();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) {
      return;
    }
    _searchQuery = query;
    notifyListeners();
  }

  void setRoofFilter(RoofType? roofType) {
    if (_roofFilter == roofType) {
      return;
    }
    _roofFilter = roofType;
    notifyListeners();
  }

  Future<CalculationRecord> addCalculation(CalculationInput input) async {
    final result = RainwaterFormula.calculate(input);
    final record = CalculationRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      input: input,
      result: result,
    );
    _records = [record, ..._records];
    notifyListeners();
    await _storage.saveCalculations(_records);
    return record;
  }

  Future<void> deleteCalculation(String id) async {
    _records = _records.where((record) => record.id != id).toList();
    notifyListeners();
    await _storage.saveCalculations(_records);
  }

  Future<void> clearAll() async {
    if (_records.isEmpty) {
      return;
    }
    _records = [];
    notifyListeners();
    await _storage.saveCalculations(_records);
  }
}
