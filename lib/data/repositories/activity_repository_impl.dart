import '../../domain/entities/activity.dart';
import '../../domain/repositories/activity_repository.dart';
import '../../utils/date_utils.dart';
import '../datasources/activity_local_datasource.dart';
import '../models/activity_model.dart';

/// Activity Repository Implementation
/// Implementasi konkret dari ActivityRepository interface

class ActivityRepositoryImpl implements ActivityRepository {
  final ActivityLocalDataSource _localDataSource;

  ActivityRepositoryImpl(this._localDataSource);

  @override
  Future<List<Activity>> getAllActivities() async {
    final models = await _localDataSource.getAllActivities();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<Activity?> getActivityById(String id) async {
    final model = await _localDataSource.getActivityById(id);
    return model?.toEntity();
  }

  @override
  Future<List<Activity>> getActivitiesByDate(DateTime date) async {
    final start = AppDateUtils.startOfDay(date);
    final end = AppDateUtils.endOfDay(date);
    final models = await _localDataSource.getActivitiesByDateRange(start, end);
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<Activity>> getActivitiesByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final models = await _localDataSource.getActivitiesByDateRange(start, end);
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<Activity>> getTodayActivities() async {
    final models = await _localDataSource.getTodayActivities();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<Activity> addActivity(Activity activity) async {
    final model = ActivityModel.fromEntity(activity);
    final result = await _localDataSource.insertActivity(model);
    return result.toEntity();
  }

  @override
  Future<Activity> updateActivity(Activity activity) async {
    final model = ActivityModel.fromEntity(activity);
    final result = await _localDataSource.updateActivity(model);
    return result.toEntity();
  }

  @override
  Future<bool> deleteActivity(String id) async {
    return await _localDataSource.deleteActivity(id);
  }

  @override
  Future<Activity> completeActivity(String id, int durationInSeconds) async {
    final existingModel = await _localDataSource.getActivityById(id);
    if (existingModel == null) {
      throw Exception('Activity not found');
    }

    final updatedModel = existingModel.copyWith(
      durationInSeconds: durationInSeconds,
      endTime: DateTime.now(),
      isCompleted: true,
    );

    final result = await _localDataSource.updateActivity(updatedModel);
    return result.toEntity();
  }

  @override
  Future<Map<String, int>> getDurationByCategory(
    DateTime start,
    DateTime end,
  ) async {
    return await _localDataSource.getDurationByCategory(start, end);
  }

  @override
  Future<Map<DateTime, int>> getDurationByDay(
    DateTime start,
    DateTime end,
  ) async {
    return await _localDataSource.getDurationByDay(start, end);
  }
}
