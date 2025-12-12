import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/activity.dart';
import '../../domain/usecases/activity_usecases.dart';
import '../../utils/timer_utils.dart';

/// Activity Provider
/// State management untuk aktivitas menggunakan Provider

class ActivityProvider extends ChangeNotifier {
  final GetTodayActivitiesUseCase _getTodayActivitiesUseCase;
  final GetActivitiesByDateUseCase _getActivitiesByDateUseCase;
  final GetActivitiesByDateRangeUseCase _getActivitiesByDateRangeUseCase;
  final AddActivityUseCase _addActivityUseCase;
  final UpdateActivityUseCase _updateActivityUseCase;
  final DeleteActivityUseCase _deleteActivityUseCase;
  final CompleteActivityUseCase _completeActivityUseCase;
  final GetDurationByCategoryUseCase _getDurationByCategoryUseCase;
  final GetDurationByDayUseCase _getDurationByDayUseCase;

  ActivityProvider({
    required GetTodayActivitiesUseCase getTodayActivitiesUseCase,
    required GetActivitiesByDateUseCase getActivitiesByDateUseCase,
    required GetActivitiesByDateRangeUseCase getActivitiesByDateRangeUseCase,
    required AddActivityUseCase addActivityUseCase,
    required UpdateActivityUseCase updateActivityUseCase,
    required DeleteActivityUseCase deleteActivityUseCase,
    required CompleteActivityUseCase completeActivityUseCase,
    required GetDurationByCategoryUseCase getDurationByCategoryUseCase,
    required GetDurationByDayUseCase getDurationByDayUseCase,
  }) : _getTodayActivitiesUseCase = getTodayActivitiesUseCase,
       _getActivitiesByDateUseCase = getActivitiesByDateUseCase,
       _getActivitiesByDateRangeUseCase = getActivitiesByDateRangeUseCase,
       _addActivityUseCase = addActivityUseCase,
       _updateActivityUseCase = updateActivityUseCase,
       _deleteActivityUseCase = deleteActivityUseCase,
       _completeActivityUseCase = completeActivityUseCase,
       _getDurationByCategoryUseCase = getDurationByCategoryUseCase,
       _getDurationByDayUseCase = getDurationByDayUseCase;

  // State
  List<Activity> _todayActivities = [];
  List<Activity> _historyActivities = [];
  List<Activity> _allActivities = [];
  Map<String, int> _durationByCategory = {};
  Map<DateTime, int> _durationByDay = {};
  bool _isLoading = false;
  String? _errorMessage;
  DateTime _selectedDate = DateTime.now();
  String _selectedPeriod = 'week'; // 'week', 'month', atau nama bulan

  // Timer State
  Activity? _currentActivity;
  TimerStatus _timerStatus = TimerStatus.idle;
  int _elapsedSeconds = 0;
  Timer? _timer;

  // Getters
  List<Activity> get todayActivities => _todayActivities;
  List<Activity> get historyActivities => _historyActivities;
  List<Activity> get allActivities => _allActivities;
  Map<String, int> get durationByCategory => _durationByCategory;
  Map<DateTime, int> get durationByDay => _durationByDay;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime get selectedDate => _selectedDate;
  String get selectedPeriod => _selectedPeriod;
  Activity? get currentActivity => _currentActivity;
  TimerStatus get timerStatus => _timerStatus;
  int get elapsedSeconds => _elapsedSeconds;

  // Computed getters
  List<Activity> get completedTodayActivities =>
      _todayActivities.where((a) => a.isCompleted).toList();

  int get totalTodayDuration => completedTodayActivities.fold(
    0,
    (sum, activity) => sum + activity.durationInSeconds,
  );

  /// Load aktivitas hari ini
  Future<void> loadTodayActivities() async {
    _setLoading(true);
    try {
      _todayActivities = await _getTodayActivitiesUseCase();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Gagal memuat aktivitas: $e';
    } finally {
      _setLoading(false);
    }
  }

  /// Load aktivitas berdasarkan tanggal
  Future<void> loadActivitiesByDate(DateTime date) async {
    _selectedDate = date;
    _setLoading(true);
    try {
      _historyActivities = await _getActivitiesByDateUseCase(date);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Gagal memuat riwayat: $e';
    } finally {
      _setLoading(false);
    }
  }

  /// Load aktivitas berdasarkan periode
  Future<void> loadActivitiesByPeriod(String period) async {
    _selectedPeriod = period;
    _setLoading(true);
    try {
      final now = DateTime.now();
      DateTime start;
      DateTime end = DateTime(now.year, now.month, now.day, 23, 59, 59);

      if (period == 'week') {
        // Minggu ini (dari Senin)
        final daysToSubtract = now.weekday - 1;
        start = DateTime(now.year, now.month, now.day - daysToSubtract);
      } else if (period == 'month') {
        // Bulan ini
        start = DateTime(now.year, now.month, 1);
      } else {
        // Bulan tertentu (format: "2025-11" untuk November 2025)
        final parts = period.split('-');
        final year = int.parse(parts[0]);
        final month = int.parse(parts[1]);
        start = DateTime(year, month, 1);
        end = DateTime(year, month + 1, 0, 23, 59, 59);
      }

      _allActivities = await _getActivitiesByDateRangeUseCase(start, end);
      // Sort dari terbaru ke terlama
      _allActivities.sort((a, b) => b.startTime.compareTo(a.startTime));
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Gagal memuat riwayat: $e';
    } finally {
      _setLoading(false);
    }
  }

  /// Refresh riwayat dengan periode yang sama
  Future<void> refreshHistory() async {
    await loadActivitiesByPeriod(_selectedPeriod);
  }

  /// Dapatkan aktivitas yang sudah di-group per tanggal
  Map<DateTime, List<Activity>> get activitiesGroupedByDate {
    final Map<DateTime, List<Activity>> grouped = {};
    for (final activity in _allActivities) {
      final dateKey = DateTime(
        activity.startTime.year,
        activity.startTime.month,
        activity.startTime.day,
      );
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(activity);
    }
    // Sort keys dari terbaru ke terlama
    final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    return Map.fromEntries(sortedKeys.map((k) => MapEntry(k, grouped[k]!)));
  }

  /// Dapatkan daftar bulan yang tersedia untuk filter (hanya bulan yang ada aktivitas)
  Future<List<Map<String, dynamic>>> getAvailableMonthsWithData() async {
    final now = DateTime.now();
    final List<Map<String, dynamic>> months = [];

    // Cek 12 bulan terakhir
    for (int i = 1; i <= 12; i++) {
      final date = DateTime(now.year, now.month - i, 1);
      final endDate = DateTime(date.year, date.month + 1, 0, 23, 59, 59);

      // Cek apakah ada aktivitas di bulan ini
      try {
        final activities = await _getActivitiesByDateRangeUseCase(
          date,
          endDate,
        );
        if (activities.isNotEmpty) {
          months.add({
            'value': '${date.year}-${date.month.toString().padLeft(2, '0')}',
            'label': _getMonthName(date.month),
            'count': activities.length,
          });
        }
      } catch (_) {}
    }
    return months;
  }

  /// Dapatkan daftar bulan yang tersedia untuk filter (sync version)
  List<Map<String, dynamic>> getAvailableMonths() {
    final now = DateTime.now();
    final List<Map<String, dynamic>> months = [];

    // Tambahkan 6 bulan terakhir
    for (int i = 0; i < 6; i++) {
      final date = DateTime(now.year, now.month - i, 1);
      if (i == 0) continue; // Skip bulan ini (sudah ada opsi "Bulan Ini")
      months.add({
        'value': '${date.year}-${date.month.toString().padLeft(2, '0')}',
        'label': _getMonthName(date.month),
      });
    }
    return months;
  }

  String _getMonthName(int month) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return months[month - 1];
  }

  /// Load statistik mingguan
  Future<void> loadWeeklyStats() async {
    _setLoading(true);
    try {
      final now = DateTime.now();
      final weekAgo = now.subtract(const Duration(days: 6));
      final start = DateTime(weekAgo.year, weekAgo.month, weekAgo.day);
      final end = DateTime(now.year, now.month, now.day, 23, 59, 59);

      _durationByCategory = await _getDurationByCategoryUseCase(start, end);
      _durationByDay = await _getDurationByDayUseCase(start, end);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Gagal memuat statistik: $e';
    } finally {
      _setLoading(false);
    }
  }

  /// Tambah aktivitas baru dan mulai timer
  Future<void> startNewActivity(String name, String category) async {
    if (_timerStatus.isRunning) {
      _errorMessage = 'Aktivitas lain sedang berjalan';
      notifyListeners();
      return;
    }

    try {
      final activity = Activity(
        id: const Uuid().v4(),
        name: name,
        category: category,
        startTime: DateTime.now(),
        createdAt: DateTime.now(),
      );

      _currentActivity = await _addActivityUseCase(activity);
      _startTimer();
      await loadTodayActivities();
    } catch (e) {
      _errorMessage = 'Gagal memulai aktivitas: $e';
      notifyListeners();
    }
  }

  /// Mulai timer
  void _startTimer() {
    _timerStatus = TimerStatus.running;
    _elapsedSeconds = 0;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsedSeconds++;
      notifyListeners();
    });
    notifyListeners();
  }

  /// Pause timer
  void pauseTimer() {
    if (_timerStatus.isRunning) {
      _timer?.cancel();
      _timerStatus = TimerStatus.paused;
      notifyListeners();
    }
  }

  /// Resume timer
  void resumeTimer() {
    if (_timerStatus.isPaused) {
      _timerStatus = TimerStatus.running;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        _elapsedSeconds++;
        notifyListeners();
      });
      notifyListeners();
    }
  }

  /// Stop timer dan selesaikan aktivitas
  Future<void> stopTimer() async {
    if (_currentActivity == null) return;

    _timer?.cancel();
    _timerStatus = TimerStatus.finished;

    try {
      await _completeActivityUseCase(_currentActivity!.id, _elapsedSeconds);
      await loadTodayActivities();

      // Reset timer state
      _currentActivity = null;
      _elapsedSeconds = 0;
      _timerStatus = TimerStatus.idle;
    } catch (e) {
      _errorMessage = 'Gagal menyimpan aktivitas: $e';
    }
    notifyListeners();
  }

  /// Batalkan aktivitas yang sedang berjalan
  Future<void> cancelActivity() async {
    if (_currentActivity == null) return;

    _timer?.cancel();

    try {
      await _deleteActivityUseCase(_currentActivity!.id);
      await loadTodayActivities();
    } catch (e) {
      _errorMessage = 'Gagal membatalkan aktivitas: $e';
    }

    _currentActivity = null;
    _elapsedSeconds = 0;
    _timerStatus = TimerStatus.idle;
    notifyListeners();
  }

  /// Hapus aktivitas
  Future<void> deleteActivity(String id) async {
    try {
      await _deleteActivityUseCase(id);
      await loadTodayActivities();
      await loadWeeklyStats();
    } catch (e) {
      _errorMessage = 'Gagal menghapus aktivitas: $e';
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
