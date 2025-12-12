import '../../domain/entities/activity.dart';

/// Activity Model
/// Model untuk data layer dengan konversi ke/dari Map (database)

class ActivityModel extends Activity {
  ActivityModel({
    required super.id,
    required super.name,
    required super.category,
    super.durationInSeconds,
    required super.startTime,
    super.endTime,
    required super.createdAt,
    super.isCompleted,
  });

  /// Konversi dari Entity ke Model
  factory ActivityModel.fromEntity(Activity entity) {
    return ActivityModel(
      id: entity.id,
      name: entity.name,
      category: entity.category,
      durationInSeconds: entity.durationInSeconds,
      startTime: entity.startTime,
      endTime: entity.endTime,
      createdAt: entity.createdAt,
      isCompleted: entity.isCompleted,
    );
  }

  /// Konversi dari Map (database) ke Model
  factory ActivityModel.fromMap(Map<String, dynamic> map) {
    return ActivityModel(
      id: map['id'] as String,
      name: map['name'] as String,
      category: map['category'] as String,
      durationInSeconds: map['duration_in_seconds'] as int? ?? 0,
      startTime: DateTime.fromMillisecondsSinceEpoch(map['start_time'] as int),
      endTime: map['end_time'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['end_time'] as int)
          : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      isCompleted: (map['is_completed'] as int) == 1,
    );
  }

  /// Konversi ke Map (untuk database)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'duration_in_seconds': durationInSeconds,
      'start_time': startTime.millisecondsSinceEpoch,
      'end_time': endTime?.millisecondsSinceEpoch,
      'created_at': createdAt.millisecondsSinceEpoch,
      'is_completed': isCompleted ? 1 : 0,
    };
  }

  /// Konversi ke Entity
  Activity toEntity() {
    return Activity(
      id: id,
      name: name,
      category: category,
      durationInSeconds: durationInSeconds,
      startTime: startTime,
      endTime: endTime,
      createdAt: createdAt,
      isCompleted: isCompleted,
    );
  }

  /// Copy with override
  @override
  ActivityModel copyWith({
    String? id,
    String? name,
    String? category,
    int? durationInSeconds,
    DateTime? startTime,
    DateTime? endTime,
    DateTime? createdAt,
    bool? isCompleted,
  }) {
    return ActivityModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      durationInSeconds: durationInSeconds ?? this.durationInSeconds,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      createdAt: createdAt ?? this.createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
