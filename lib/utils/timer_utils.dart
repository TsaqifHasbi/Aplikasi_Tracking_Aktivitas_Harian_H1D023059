/// Timer Status Enum
/// Status timer aktivitas

enum TimerStatus {
  idle, // Belum dimulai
  running, // Sedang berjalan
  paused, // Dijeda
  finished, // Selesai
}

/// Extension untuk TimerStatus
extension TimerStatusExtension on TimerStatus {
  String get label {
    switch (this) {
      case TimerStatus.idle:
        return 'Siap';
      case TimerStatus.running:
        return 'Berjalan';
      case TimerStatus.paused:
        return 'Dijeda';
      case TimerStatus.finished:
        return 'Selesai';
    }
  }

  bool get isRunning => this == TimerStatus.running;
  bool get isPaused => this == TimerStatus.paused;
  bool get isIdle => this == TimerStatus.idle;
  bool get isFinished => this == TimerStatus.finished;
}
