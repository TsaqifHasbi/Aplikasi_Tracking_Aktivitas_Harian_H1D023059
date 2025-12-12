/// Activity Entity
/// Representasi entitas aktivitas dalam domain layer

class Activity {
  final String id;
  final String name;
  final String category;
  final int durationInSeconds;
  final DateTime startTime;
  final DateTime? endTime;
  final DateTime createdAt;
  final bool isCompleted;

  Activity({
    required this.id,
    required this.name,
    required this.category,
    this.durationInSeconds = 0,
    required this.startTime,
    this.endTime,
    required this.createdAt,
    this.isCompleted = false,
  });

  /// Copy with untuk immutable update
  Activity copyWith({
    String? id,
    String? name,
    String? category,
    int? durationInSeconds,
    DateTime? startTime,
    DateTime? endTime,
    DateTime? createdAt,
    bool? isCompleted,
  }) {
    return Activity(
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

  @override
  String toString() {
    return 'Activity(id: $id, name: $name, category: $category, duration: $durationInSeconds, completed: $isCompleted)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Activity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
