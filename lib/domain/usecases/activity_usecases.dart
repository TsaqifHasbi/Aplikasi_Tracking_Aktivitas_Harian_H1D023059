import '../entities/activity.dart';
import '../repositories/activity_repository.dart';

/// Get All Activities UseCase
class GetAllActivitiesUseCase {
  final ActivityRepository repository;

  GetAllActivitiesUseCase(this.repository);

  Future<List<Activity>> call() async {
    return await repository.getAllActivities();
  }
}

/// Get Today Activities UseCase
class GetTodayActivitiesUseCase {
  final ActivityRepository repository;

  GetTodayActivitiesUseCase(this.repository);

  Future<List<Activity>> call() async {
    return await repository.getTodayActivities();
  }
}

/// Get Activities By Date UseCase
class GetActivitiesByDateUseCase {
  final ActivityRepository repository;

  GetActivitiesByDateUseCase(this.repository);

  Future<List<Activity>> call(DateTime date) async {
    return await repository.getActivitiesByDate(date);
  }
}

/// Get Activities By Date Range UseCase
class GetActivitiesByDateRangeUseCase {
  final ActivityRepository repository;

  GetActivitiesByDateRangeUseCase(this.repository);

  Future<List<Activity>> call(DateTime start, DateTime end) async {
    return await repository.getActivitiesByDateRange(start, end);
  }
}

/// Add Activity UseCase
class AddActivityUseCase {
  final ActivityRepository repository;

  AddActivityUseCase(this.repository);

  Future<Activity> call(Activity activity) async {
    return await repository.addActivity(activity);
  }
}

/// Update Activity UseCase
class UpdateActivityUseCase {
  final ActivityRepository repository;

  UpdateActivityUseCase(this.repository);

  Future<Activity> call(Activity activity) async {
    return await repository.updateActivity(activity);
  }
}

/// Delete Activity UseCase
class DeleteActivityUseCase {
  final ActivityRepository repository;

  DeleteActivityUseCase(this.repository);

  Future<bool> call(String id) async {
    return await repository.deleteActivity(id);
  }
}

/// Complete Activity UseCase
class CompleteActivityUseCase {
  final ActivityRepository repository;

  CompleteActivityUseCase(this.repository);

  Future<Activity> call(String id, int durationInSeconds) async {
    return await repository.completeActivity(id, durationInSeconds);
  }
}

/// Get Duration By Category UseCase
class GetDurationByCategoryUseCase {
  final ActivityRepository repository;

  GetDurationByCategoryUseCase(this.repository);

  Future<Map<String, int>> call(DateTime start, DateTime end) async {
    return await repository.getDurationByCategory(start, end);
  }
}

/// Get Duration By Day UseCase
class GetDurationByDayUseCase {
  final ActivityRepository repository;

  GetDurationByDayUseCase(this.repository);

  Future<Map<DateTime, int>> call(DateTime start, DateTime end) async {
    return await repository.getDurationByDay(start, end);
  }
}
