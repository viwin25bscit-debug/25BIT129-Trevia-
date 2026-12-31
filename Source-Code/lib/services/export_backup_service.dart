import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../models/community_post.dart';
import '../models/event_registration.dart';
import '../models/plantation_event.dart';
import '../models/plantation_record.dart';
import '../models/user_profile.dart';
import '../utils/formatters.dart';
import 'local_storage_service.dart';

/// Generated PDF report metadata and raw PDF 1.4 bytes.
class PdfExportResult {
  const PdfExportResult({
    required this.fileName,
    required this.bytes,
    required this.pageCount,
    required this.recordCount,
  });

  final String fileName;
  final Uint8List bytes;
  final int pageCount;
  final int recordCount;

  String get formattedSize {
    if (bytes.length < 1024) {
      return '${bytes.length} B';
    }
    return '${(bytes.length / 1024).toStringAsFixed(1)} KB';
  }
}

/// Summary counts parsed from a validated TREVIA backup payload.
class BackupSummary {
  const BackupSummary({
    required this.exportedAt,
    required this.recordsCount,
    required this.favouritesCount,
    required this.plannedSpeciesCount,
    required this.eventsCount,
    required this.registrationsCount,
    required this.postsCount,
  });

  final DateTime exportedAt;
  final int recordsCount;
  final int favouritesCount;
  final int plannedSpeciesCount;
  final int eventsCount;
  final int registrationsCount;
  final int postsCount;
}

/// Outcome of validating a JSON backup payload prior to restore.
class BackupValidationResult {
  const BackupValidationResult._({
    required this.isValid,
    this.errorMessage,
    this.summary,
    this.data,
  });

  const BackupValidationResult.invalid(String message)
      : this._(isValid: false, errorMessage: message);

  const BackupValidationResult.valid({
    required BackupSummary summary,
    required Map<String, Object?> data,
  }) : this._(isValid: true, summary: summary, data: data);

  final bool isValid;
  final String? errorMessage;
  final BackupSummary? summary;
  final Map<String, Object?>? data;
}

/// Pure-Dart service providing RFC-4180 CSV export, PDF 1.4 report generation,
/// and validated local JSON backup/restore.
abstract final class ExportBackupService {
  static const int currentSchemaVersion = 1;
  static const String appIdentifier = 'TREVIA';

  // --- CSV Export ---

  static String _escapeCsvField(String value) {
    final needsQuotes = value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuotes) {
      return value;
    }
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  /// Exports plantation records as RFC-4180 compliant CSV text.
  static String generatePlantationRecordsCsv(List<PlantationRecord> records) {
    final buffer = StringBuffer();
    buffer.writeln(
      'ID,Species,Quantity,Planted Date,Location,Growth Stage,Status,Height (cm),Notes,Last Updated',
    );
    for (final record in records) {
      final heightText = record.heightCm != null
          ? record.heightCm!.toStringAsFixed(record.heightCm! % 1 == 0 ? 0 : 1)
          : '';
      final row = [
        record.id,
        record.speciesName,
        '${record.quantity}',
        record.plantedDate.toIso8601String().split('T').first,
        record.location,
        record.growthStage.label,
        record.status.label,
        heightText,
        record.notes,
        (record.lastUpdated ?? record.plantedDate)
            .toIso8601String()
            .split('T')
            .first,
      ].map(_escapeCsvField).join(',');
      buffer.writeln(row);
    }
    return buffer.toString().trimRight();
  }

  // --- PDF 1.4 Report Export ---

  static String _pdfEscape(String input) {
    final ascii = input.runes
        .map((r) => (r >= 32 && r <= 126) ? String.fromCharCode(r) : '?')
        .join();
    return ascii
        .replaceAll('\\', '\\\\')
        .replaceAll('(', '\\(')
        .replaceAll(')', '\\)');
  }

  static String _truncate(String value, int maxLength) {
    if (value.length <= maxLength) {
      return value;
    }
    return '${value.substring(0, maxLength - 3)}...';
  }

  /// Generates a valid multi-page PDF 1.4 report of plantation records.
  static PdfExportResult generatePlantationReportPdf({
    required List<PlantationRecord> records,
    UserProfile profile = const UserProfile(),
    DateTime? generatedAt,
  }) {
    final now = generatedAt ?? DateTime.now();
    final totalTrees =
        records.fold<int>(0, (sum, record) => sum + record.quantity);
    final healthyTrees = records
        .where((r) => r.status == GrowthStatus.healthy)
        .fold<int>(0, (sum, r) => sum + r.quantity);

    final lines = <String>[
      'TREVIA - Plantation Report',
      'Generated: ${Formatters.shortDate(now)} | Member: ${profile.name}',
      'Total Records: ${records.length} | Total Trees: $totalTrees | Healthy: $healthyTrees',
      '--------------------------------------------------------------------',
    ];

    if (records.isEmpty) {
      lines.add('No plantation records saved yet.');
    } else {
      lines.add('Species            Qty  Date         Status           Location');
      lines.add('--------------------------------------------------------------------');
      for (final record in records) {
        final species = _truncate(record.speciesName, 17).padRight(18);
        final qty = '${record.quantity}'.padRight(4);
        final date = Formatters.shortDate(record.plantedDate).padRight(12);
        final status = _truncate(record.status.label, 15).padRight(16);
        final loc = _truncate(record.location, 24);
        lines.add('$species $qty $date $status $loc');
        if (record.notes.trim().isNotEmpty) {
          lines.add('   Notes: ${_truncate(record.notes.trim(), 62)}');
        }
      }
    }

    const linesPerPage = 44;
    final pages = <List<String>>[];
    for (var i = 0; i < lines.length; i += linesPerPage) {
      final end =
          (i + linesPerPage < lines.length) ? i + linesPerPage : lines.length;
      pages.add(lines.sublist(i, end));
    }

    final objects = <String>[];
    // 1: Catalog, 2: Pages, 3: Font (Helvetica)
    final pageIds = <int>[];
    final contentIds = <int>[];
    var nextId = 4;
    for (var i = 0; i < pages.length; i++) {
      pageIds.add(nextId++);
      contentIds.add(nextId++);
    }

    objects.add('1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n');
    final kids = pageIds.map((id) => '$id 0 R').join(' ');
    objects.add(
      '2 0 obj\n<< /Type /Pages /Kids [$kids] /Count ${pages.length} >>\nendobj\n',
    );
    objects.add(
      '3 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Courier >>\nendobj\n',
    );

    for (var i = 0; i < pages.length; i++) {
      final pageLines = pages[i];
      final streamBuf = StringBuffer()
        ..writeln('BT')
        ..writeln('/F1 9 Tf')
        ..writeln('40 752 Td')
        ..writeln('14 TL');
      for (var lineIdx = 0; lineIdx < pageLines.length; lineIdx++) {
        final escaped = _pdfEscape(pageLines[lineIdx]);
        if (lineIdx == 0) {
          streamBuf.writeln('($escaped) Tj');
        } else {
          streamBuf.writeln('T* ($escaped) Tj');
        }
      }
      streamBuf.writeln('ET');
      final stream = streamBuf.toString();
      final streamBytes = latin1.encode(stream);

      objects.add(
        '${pageIds[i]} 0 obj\n'
        '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] '
        '/Resources << /Font << /F1 3 0 R >> >> '
        '/Contents ${contentIds[i]} 0 R >>\nendobj\n',
      );
      objects.add(
        '${contentIds[i]} 0 obj\n'
        '<< /Length ${streamBytes.length} >>\nstream\n$stream\nendstream\nendobj\n',
      );
    }

    final pdfBuf = StringBuffer()..write('%PDF-1.4\n');
    final offsets = <int>[0];
    for (final obj in objects) {
      offsets.add(pdfBuf.length);
      pdfBuf.write(obj);
    }
    final xrefOffset = pdfBuf.length;
    pdfBuf.writeln('xref');
    pdfBuf.writeln('0 ${objects.length + 1}');
    pdfBuf.writeln('0000000000 65535 f ');
    for (var i = 1; i < offsets.length; i++) {
      pdfBuf.writeln('${offsets[i].toString().padLeft(10, '0')} 00000 n ');
    }
    pdfBuf.writeln('trailer');
    pdfBuf.writeln('<< /Size ${objects.length + 1} /Root 1 0 R >>');
    pdfBuf.writeln('startxref');
    pdfBuf.writeln('$xrefOffset');
    pdfBuf.write('%%EOF');

    final bytes = Uint8List.fromList(latin1.encode(pdfBuf.toString()));
    return PdfExportResult(
      fileName: 'trevia-plantation-report.pdf',
      bytes: bytes,
      pageCount: pages.length,
      recordCount: records.length,
    );
  }

  // --- Safe Local Backup & Restore ---

  static String createBackupJson(LocalStorageService storage) {
    final records = storage.loadPlantationRecords();
    final favourites = storage.loadFavouriteTreeIds().toList()..sort();
    final quantities = storage.loadPlantingQuantities();
    final events = storage.loadPlantationEvents();
    final registrations = storage.loadEventRegistrations();
    final posts = storage.loadCommunityPosts();
    final profile = storage.loadUserProfile();

    final payload = <String, Object?>{
      'schemaVersion': currentSchemaVersion,
      'app': appIdentifier,
      'exportedAt': DateTime.now().toIso8601String(),
      'data': <String, Object?>{
        'plantationRecords': records.map((r) => r.toJson()).toList(),
        'favouriteTreeIds': favourites,
        'plantingQuantities': quantities,
        'plantationEvents': events.map((e) => e.toJson()).toList(),
        'eventRegistrations': registrations.map((r) => r.toJson()).toList(),
        'communityPosts': posts.map((p) => p.toJson()).toList(),
        'userProfile': profile.toJson(),
        'settings': <String, Object?>{
          'themeMode': storage.loadThemeMode().name,
          'notificationsEnabled': storage.loadNotificationsEnabled(),
          'eventReminders': storage.loadEventReminders(),
          'wateringReminders': storage.loadWateringReminders(),
          'language': storage.loadAppLanguage(),
        },
      },
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Validates backup JSON structure without mutating any local data.
  static BackupValidationResult validateBackupJson(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return const BackupValidationResult.invalid('Backup JSON is empty.');
    }

    Object? decoded;
    try {
      decoded = jsonDecode(trimmed);
    } on FormatException {
      return const BackupValidationResult.invalid(
        'Invalid JSON format. Please check the pasted backup text.',
      );
    }

    if (decoded is! Map) {
      return const BackupValidationResult.invalid(
        'Backup root must be a JSON object.',
      );
    }

    final app = decoded['app'];
    if (app != appIdentifier) {
      return const BackupValidationResult.invalid(
        'Unrecognized backup file (expected app: "TREVIA").',
      );
    }

    final version = decoded['schemaVersion'];
    if (version is! int || version > currentSchemaVersion || version < 1) {
      return const BackupValidationResult.invalid(
        'Unsupported backup schema version.',
      );
    }

    final dataRaw = decoded['data'];
    if (dataRaw is! Map) {
      return const BackupValidationResult.invalid(
        'Backup is missing required "data" section.',
      );
    }

    final data = dataRaw.map((k, v) => MapEntry(k.toString(), v));
    final exportedAt =
        DateTime.tryParse((decoded['exportedAt'] as String?) ?? '') ??
            DateTime.now();

    final summary = BackupSummary(
      exportedAt: exportedAt,
      recordsCount: (data['plantationRecords'] as List?)?.length ?? 0,
      favouritesCount: (data['favouriteTreeIds'] as List?)?.length ?? 0,
      plannedSpeciesCount: (data['plantingQuantities'] as Map?)?.length ?? 0,
      eventsCount: (data['plantationEvents'] as List?)?.length ?? 0,
      registrationsCount: (data['eventRegistrations'] as List?)?.length ?? 0,
      postsCount: (data['communityPosts'] as List?)?.length ?? 0,
    );

    return BackupValidationResult.valid(summary: summary, data: data);
  }

  /// Validates [raw] backup JSON first, then restores all sections locally.
  static Future<BackupValidationResult> restoreFromBackupJson(
    LocalStorageService storage,
    String raw,
  ) async {
    final validation = validateBackupJson(raw);
    if (!validation.isValid || validation.data == null) {
      return validation;
    }

    final data = validation.data!;

    final recordsRaw = data['plantationRecords'];
    if (recordsRaw is List) {
      final records = recordsRaw
          .whereType<Map<Object?, Object?>>()
          .map(
            (m) => PlantationRecord.fromJson(
              m.map((k, v) => MapEntry(k.toString(), v)),
            ),
          )
          .toList();
      await storage.savePlantationRecords(records);
    }

    final favsRaw = data['favouriteTreeIds'];
    if (favsRaw is List) {
      await storage.saveFavouriteTreeIds(
        favsRaw.whereType<String>().toSet(),
      );
    }

    final qtyRaw = data['plantingQuantities'];
    if (qtyRaw is Map) {
      final quantities = <String, int>{};
      qtyRaw.forEach((k, v) {
        if (k is String && v is num && v.toInt() > 0) {
          quantities[k] = v.toInt();
        }
      });
      await storage.savePlantingQuantities(quantities);
    }

    final eventsRaw = data['plantationEvents'];
    if (eventsRaw is List) {
      final events = eventsRaw
          .whereType<Map<Object?, Object?>>()
          .map(
            (m) => PlantationEvent.fromJson(
              m.map((k, v) => MapEntry(k.toString(), v)),
            ),
          )
          .toList();
      await storage.savePlantationEvents(events);
    }

    final regsRaw = data['eventRegistrations'];
    if (regsRaw is List) {
      final regs = regsRaw
          .whereType<Map<Object?, Object?>>()
          .map(
            (m) => EventRegistration.fromJson(
              m.map((k, v) => MapEntry(k.toString(), v)),
            ),
          )
          .toList();
      await storage.saveEventRegistrations(regs);
      await storage.saveJoinedEventIds(regs.map((r) => r.eventId).toSet());
    }

    final postsRaw = data['communityPosts'];
    if (postsRaw is List) {
      final posts = postsRaw
          .whereType<Map<Object?, Object?>>()
          .map(
            (m) => CommunityPost.fromJson(
              m.map((k, v) => MapEntry(k.toString(), v)),
            ),
          )
          .toList();
      await storage.saveCommunityPosts(posts);
    }

    final profileRaw = data['userProfile'];
    if (profileRaw is Map) {
      await storage.saveUserProfile(
        UserProfile.fromJson(
          profileRaw.map((k, v) => MapEntry(k.toString(), v)),
        ),
      );
    }

    final settingsRaw = data['settings'];
    if (settingsRaw is Map) {
      final themeName = settingsRaw['themeMode'] as String?;
      if (themeName != null) {
        final mode = switch (themeName) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        };
        await storage.saveThemeMode(mode);
      }
      if (settingsRaw['notificationsEnabled'] is bool) {
        await storage.saveNotificationsEnabled(
          settingsRaw['notificationsEnabled'] as bool,
        );
      }
      if (settingsRaw['eventReminders'] is bool) {
        await storage.saveEventReminders(
          settingsRaw['eventReminders'] as bool,
        );
      }
      if (settingsRaw['wateringReminders'] is bool) {
        await storage.saveWateringReminders(
          settingsRaw['wateringReminders'] as bool,
        );
      }
      if (settingsRaw['language'] is String) {
        await storage.saveAppLanguage(settingsRaw['language'] as String);
      }
    }

    return validation;
  }
}
