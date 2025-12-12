import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../utils/date_utils.dart';
import '../providers/activity_provider.dart';
import '../../widgets/activity_card_widget.dart';

/// History Page
/// Halaman untuk menampilkan riwayat aktivitas dengan filter periode

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  List<Map<String, dynamic>> _availablePeriods = [];
  int _currentPeriodIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initPeriods();
    });
  }

  Future<void> _initPeriods() async {
    final provider = context.read<ActivityProvider>();

    // Buat list periode
    _availablePeriods = [
      {'value': 'week', 'label': 'Minggu Ini'},
      {'value': 'month', 'label': 'Bulan Ini'},
    ];

    // Ambil bulan-bulan yang punya data
    final monthsWithData = await provider.getAvailableMonthsWithData();
    _availablePeriods.addAll(monthsWithData);

    setState(() {});

    // Load data untuk periode pertama
    if (_availablePeriods.isNotEmpty) {
      provider.loadActivitiesByPeriod(_availablePeriods[0]['value']);
    }
  }

  void _previousPeriod() {
    if (_currentPeriodIndex < _availablePeriods.length - 1) {
      setState(() => _currentPeriodIndex++);
      _loadCurrentPeriod();
    }
  }

  void _nextPeriod() {
    if (_currentPeriodIndex > 0) {
      setState(() => _currentPeriodIndex--);
      _loadCurrentPeriod();
    }
  }

  void _loadCurrentPeriod() {
    if (_availablePeriods.isEmpty) return;
    final period = _availablePeriods[_currentPeriodIndex]['value'];
    context.read<ActivityProvider>().loadActivitiesByPeriod(period);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Aktivitas'),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCurrentPeriod,
          ),
        ],
      ),
      body: Consumer<ActivityProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              // Period Slider
              _buildPeriodSlider(),

              // Summary
              _buildSummary(provider),

              // Activity List Grouped by Date
              Expanded(
                child: provider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : provider.allActivities.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: provider.refreshHistory,
                        child: _buildGroupedList(provider),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPeriodSlider() {
    if (_availablePeriods.isEmpty) {
      return const SizedBox(height: 60);
    }

    final currentPeriod = _availablePeriods[_currentPeriodIndex];
    final canGoNext = _currentPeriodIndex > 0;
    final canGoPrevious = _currentPeriodIndex < _availablePeriods.length - 1;

    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          IconButton(
            onPressed: canGoPrevious ? _previousPeriod : null,
            icon: const Icon(Icons.chevron_left),
            color: canGoPrevious ? AppColors.primary : AppColors.textSecondary,
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.calendar_today,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    currentPeriod['label'],
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: canGoNext ? _nextPeriod : null,
            icon: const Icon(Icons.chevron_right),
            color: canGoNext ? AppColors.primary : AppColors.textSecondary,
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(ActivityProvider provider) {
    final completedActivities = provider.allActivities
        .where((a) => a.isCompleted)
        .toList();
    final totalDuration = completedActivities.fold(
      0,
      (sum, a) => sum + a.durationInSeconds,
    );

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.secondary, AppColors.secondaryDark],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Total Aktivitas', '${completedActivities.length}'),
          Container(width: 1, height: 40, color: Colors.white30),
          _buildStatItem(
            'Total Durasi',
            AppDateUtils.formatDurationReadable(totalDuration),
          ),
          Container(width: 1, height: 40, color: Colors.white30),
          _buildStatItem(
            'Hari Aktif',
            '${provider.activitiesGroupedByDate.keys.length}',
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildGroupedList(ActivityProvider provider) {
    final groupedActivities = provider.activitiesGroupedByDate;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: groupedActivities.keys.length,
      itemBuilder: (context, index) {
        final date = groupedActivities.keys.elementAt(index);
        final activities = groupedActivities[date]!;
        final completedCount = activities.where((a) => a.isCompleted).length;
        final totalDuration = activities
            .where((a) => a.isCompleted)
            .fold(0, (sum, a) => sum + a.durationInSeconds);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Header
            Container(
              margin: const EdgeInsets.only(top: 16, bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        _getDateIcon(date),
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        AppDateUtils.getDateGroupLabel(date),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$completedCount aktivitas',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          AppDateUtils.formatDurationReadable(totalDuration),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Activities for this date (dari terbaru ke terlama)
            ...activities.map(
              (activity) => ActivityCardWidget(
                activity: activity,
                onDelete: () => _confirmDelete(
                  context,
                  context.read<ActivityProvider>(),
                  activity.id,
                ),
              ),
            ),

            // Separator
            // if (index < groupedActivities.keys.length - 1)
            //   const Divider(height: 24, thickness: 1),
          ],
        );
      },
    );
  }

  IconData _getDateIcon(DateTime date) {
    if (AppDateUtils.isToday(date)) {
      return Icons.today;
    } else if (AppDateUtils.isYesterday(date)) {
      return Icons.history;
    } else {
      return Icons.calendar_today;
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 80,
            color: AppColors.textSecondary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'Tidak ada aktivitas',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Text(
            'Geser ke periode lain atau mulai aktivitas baru',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    ActivityProvider provider,
    String id,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Aktivitas'),
        content: const Text('Apakah Anda yakin ingin menghapus aktivitas ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.deleteActivity(id);
              provider.refreshHistory();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
