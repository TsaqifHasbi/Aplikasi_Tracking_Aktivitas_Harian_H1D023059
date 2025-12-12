import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../utils/date_utils.dart';

/// Weekly Bar Chart Widget
/// Widget untuk menampilkan grafik bar mingguan

class WeeklyBarChartWidget extends StatelessWidget {
  final Map<DateTime, int> durationByDay;

  const WeeklyBarChartWidget({super.key, required this.durationByDay});

  @override
  Widget build(BuildContext context) {
    final last7Days = AppDateUtils.getLast7Days();
    final maxDuration = _getMaxDuration(last7Days);

    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Aktivitas Mingguan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Total durasi aktivitas per hari',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxDuration > 0 ? maxDuration * 1.2 : 3600,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (group) => AppColors.primaryDark,
                    tooltipRoundedRadius: 8,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final date = last7Days[group.x.toInt()];
                      final duration = rod.toY.toInt();
                      return BarTooltipItem(
                        '${AppDateUtils.formatDateShort(date)}\n${AppDateUtils.formatDurationReadable(duration)}',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < last7Days.length) {
                          final date = last7Days[index];
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              AppDateUtils.getDayName(date.weekday),
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                      reservedSize: 32,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        if (value == 0) return const SizedBox();
                        return Text(
                          AppDateUtils.formatDurationReadable(value.toInt()),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxDuration > 0 ? maxDuration / 4 : 900,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: AppColors.border,
                      strokeWidth: 1,
                      dashArray: [5, 5],
                    );
                  },
                ),
                borderData: FlBorderData(show: false),
                barGroups: _buildBarGroups(last7Days),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _getMaxDuration(List<DateTime> days) {
    double max = 0;
    for (final day in days) {
      final duration = _getDurationForDay(day).toDouble();
      if (duration > max) max = duration;
    }
    return max;
  }

  int _getDurationForDay(DateTime day) {
    for (final entry in durationByDay.entries) {
      if (AppDateUtils.isSameDay(entry.key, day)) {
        return entry.value;
      }
    }
    return 0;
  }

  List<BarChartGroupData> _buildBarGroups(List<DateTime> days) {
    return List.generate(days.length, (index) {
      final duration = _getDurationForDay(days[index]);
      final isToday = AppDateUtils.isSameDay(days[index], DateTime.now());

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: duration.toDouble(),
            color: isToday ? AppColors.primary : AppColors.primaryLight,
            width: 24,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(6),
            ),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: _getMaxDuration(days) > 0
                  ? _getMaxDuration(days) * 1.2
                  : 3600,
              color: AppColors.border.withOpacity(0.3),
            ),
          ),
        ],
      );
    });
  }
}
