import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/plantation_record.dart';
import 'package:rainwater_calculator/models/user_profile.dart';
import 'package:rainwater_calculator/services/export_backup_service.dart';
import 'package:rainwater_calculator/services/local_storage_service.dart';

void main() {
  test('CSV export produces RFC-4180 escaped output', () {
    final records = [
      PlantationRecord(
        id: 'rec-1',
        speciesName: 'Neem',
        quantity: 5,
        plantedDate: DateTime(2026, 12, 31),
        location: 'East Park, Gate 2',
        growthStage: GrowthStage.sapling,
        status: GrowthStatus.healthy,
        heightCm: 85,
        notes: 'Mulched "well" around stem',
      ),
    ];

    final csv = ExportBackupService.generatePlantationRecordsCsv(records);
    final lines = csv.split('\n');
    expect(lines.length, 2);
    expect(
      lines.first,
      'ID,Species,Quantity,Planted Date,Location,Growth Stage,Status,Height (cm),Notes,Last Updated',
    );
    expect(lines.last, contains('"East Park, Gate 2"'));
    expect(lines.last, contains('"Mulched ""well"" around stem"'));
  });

  test('PDF export generates valid PDF 1.4 bytes', () {
    final records = [
      PlantationRecord(
        id: 'rec-1',
        speciesName: 'Mango',
        quantity: 3,
        plantedDate: DateTime(2026, 12, 30),
        location: 'South Yard',
        growthStage: GrowthStage.sapling,
        status: GrowthStatus.growing,
      ),
    ];

    final result = ExportBackupService.generatePlantationReportPdf(
      records: records,
      profile: const UserProfile(name: 'Aarav'),
      generatedAt: DateTime(2026, 12, 31),
    );

    final text = latin1.decode(result.bytes);
    expect(text.startsWith('%PDF-1.4'), isTrue);
    expect(text.trimRight().endsWith('%%EOF'), isTrue);
    expect(result.pageCount, 1);
    expect(result.recordCount, 1);
    expect(text, contains('TREVIA - Plantation Report'));
  });

  test('Backup validation rejects bad payloads without mutating data', () {
    expect(ExportBackupService.validateBackupJson('').isValid, isFalse);
    expect(ExportBackupService.validateBackupJson('not json').isValid, isFalse);
    expect(
      ExportBackupService.validateBackupJson('{"app":"OTHER","schemaVersion":1,"data":{}}')
          .isValid,
      isFalse,
    );
    expect(
      ExportBackupService.validateBackupJson('{"app":"TREVIA","schemaVersion":99,"data":{}}')
          .isValid,
      isFalse,
    );
  });

  test('Safe local backup and restore round-trips all TREVIA data', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();

    await storage.savePlantationRecords([
      PlantationRecord(
        id: 'b-1',
        speciesName: 'Banyan',
        quantity: 2,
        plantedDate: DateTime(2026, 12, 15),
        location: 'Central Plaza',
        growthStage: GrowthStage.established,
        status: GrowthStatus.healthy,
      ),
    ]);
    await storage.saveFavouriteTreeIds({'banyan', 'neem'});
    await storage.saveUserProfile(const UserProfile(name: 'Meera Iyer'));

    final backupJson = ExportBackupService.createBackupJson(storage);

    // Wipe local data to simulate recovery.
    await storage.resetLocalData();
    expect(storage.loadPlantationRecords(), isEmpty);
    expect(storage.loadFavouriteTreeIds(), isEmpty);

    // Restore from backup snapshot.
    final result =
        await ExportBackupService.restoreFromBackupJson(storage, backupJson);
    expect(result.isValid, isTrue);
    expect(storage.loadPlantationRecords().length, 1);
    expect(storage.loadPlantationRecords().first.speciesName, 'Banyan');
    expect(storage.loadFavouriteTreeIds(), {'banyan', 'neem'});
    expect(storage.loadUserProfile().name, 'Meera Iyer');
  });
}
