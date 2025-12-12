import 'package:sqflite/sqflite.dart';
import '../../core/constants/app_constants.dart';
import '../models/activity_model.dart';
import 'database_helper.dart';

/// Activity Local Data Source
/// Implementasi akses data lokal untuk aktivitas

class ActivityLocalDataSource {
  final DatabaseHelper _databaseHelper;

  ActivityLocalDataSource(this._databaseHelper);

  Future<Database> get _db => _databaseHelper.database;

  /// Insert aktivitas baru
  Future<ActivityModel> insertActivity(ActivityModel activity) async {
    final db = await _db;
    await db.insert(
      AppConstants.activityTable,
      activity.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return activity;
  }

  /// Update aktivitas
  Future<ActivityModel> updateActivity(ActivityModel activity) async {
    final db = await _db;
    await db.update(
      AppConstants.activityTable,
      activity.toMap(),
      where: 'id = ?',
      whereArgs: [activity.id],
    );
    return activity;
  }

  /// Delete aktivitas
  Future<bool> deleteActivity(String id) async {
    final db = await _db;
    final result = await db.delete(
      AppConstants.activityTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    return result > 0;
  }

  /// Get aktivitas by ID
  Future<ActivityModel?> getActivityById(String id) async {
    final db = await _db;
    final results = await db.query(
      AppConstants.activityTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (results.isEmpty) return null;
    return ActivityModel.fromMap(results.first);
  }

  /// Get semua aktivitas
  Future<List<ActivityModel>> getAllActivities() async {
    final db = await _db;
    final results = await db.query(
      AppConstants.activityTable,
      orderBy: 'created_at DESC',
    );

    return results.map((map) => ActivityModel.fromMap(map)).toList();
  }

  /// Get aktivitas berdasarkan rentang waktu
  Future<List<ActivityModel>> getActivitiesByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await _db;
    final results = await db.query(
      AppConstants.activityTable,
      where: 'start_time >= ? AND start_time <= ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'start_time DESC',
    );

    return results.map((map) => ActivityModel.fromMap(map)).toList();
  }

  /// Get aktivitas hari ini
  Future<List<ActivityModel>> getTodayActivities() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    return await getActivitiesByDateRange(startOfDay, endOfDay);
  }

  /// Get total durasi per kategori
  Future<Map<String, int>> getDurationByCategory(
    DateTime start,
    DateTime end,
  ) async {
    final db = await _db;
    final results = await db.rawQuery(
      '''
      SELECT category, SUM(duration_in_seconds) as total_duration
      FROM ${AppConstants.activityTable}
      WHERE start_time >= ? AND start_time <= ? AND is_completed = 1
      GROUP BY category
    ''',
      [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
    );

    final Map<String, int> durationByCategory = {};
    for (final row in results) {
      final category = row['category'] as String;
      final duration = row['total_duration'] as int? ?? 0;
      durationByCategory[category] = duration;
    }

    return durationByCategory;
  }

  /// Get total durasi per hari
  Future<Map<DateTime, int>> getDurationByDay(
    DateTime start,
    DateTime end,
  ) async {
    final activities = await getActivitiesByDateRange(start, end);

    final Map<DateTime, int> durationByDay = {};
    for (final activity in activities) {
      if (!activity.isCompleted) continue;

      final dayKey = DateTime(
        activity.startTime.year,
        activity.startTime.month,
        activity.startTime.day,
      );

      durationByDay[dayKey] =
          (durationByDay[dayKey] ?? 0) + activity.durationInSeconds;
    }

    return durationByDay;
  }
}
