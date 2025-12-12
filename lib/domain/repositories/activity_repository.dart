import '../entities/activity.dart';

/// Activity Repository Interface
/// Abstraksi untuk data access layer

abstract class ActivityRepository {
  /// Mendapatkan semua aktivitas
  Future<List<Activity>> getAllActivities();

  /// Mendapatkan aktivitas berdasarkan ID
  Future<Activity?> getActivityById(String id);

  /// Mendapatkan aktivitas berdasarkan tanggal
  Future<List<Activity>> getActivitiesByDate(DateTime date);

  /// Mendapatkan aktivitas dalam rentang tanggal
  Future<List<Activity>> getActivitiesByDateRange(DateTime start, DateTime end);

  /// Mendapatkan aktivitas hari ini
  Future<List<Activity>> getTodayActivities();

  /// Menambah aktivitas baru
  Future<Activity> addActivity(Activity activity);

  /// Mengupdate aktivitas
  Future<Activity> updateActivity(Activity activity);

  /// Menghapus aktivitas
  Future<bool> deleteActivity(String id);

  /// Menyelesaikan aktivitas (set duration & isCompleted)
  Future<Activity> completeActivity(String id, int durationInSeconds);

  /// Mendapatkan total durasi per kategori dalam rentang tanggal
  Future<Map<String, int>> getDurationByCategory(DateTime start, DateTime end);

  /// Mendapatkan total durasi per hari dalam rentang tanggal
  Future<Map<DateTime, int>> getDurationByDay(DateTime start, DateTime end);
}
