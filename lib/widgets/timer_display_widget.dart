import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../utils/date_utils.dart';
import '../../utils/timer_utils.dart';

/// Timer Display Widget
/// Widget untuk menampilkan timer aktivitas

class TimerDisplayWidget extends StatelessWidget {
  final int elapsedSeconds;
  final TimerStatus status;
  final VoidCallback? onStart;
  final VoidCallback? onPause;
  final VoidCallback? onResume;
  final VoidCallback? onStop;
  final VoidCallback? onCancel;

  const TimerDisplayWidget({
    super.key,
    required this.elapsedSeconds,
    required this.status,
    this.onStart,
    this.onPause,
    this.onResume,
    this.onStop,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Timer Display
          Text(
            AppDateUtils.formatDuration(elapsedSeconds),
            style: const TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(height: 8),

          // Status Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: _getStatusColor().withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _getStatusColor()),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_getStatusIcon(), size: 16, color: _getStatusColor()),
                const SizedBox(width: 6),
                Text(
                  status.label,
                  style: TextStyle(
                    color: _getStatusColor(),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Control Buttons
          _buildControlButtons(),
        ],
      ),
    );
  }

  Widget _buildControlButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (status.isIdle || status.isFinished) ...[
          // Start button is handled by the parent (add activity dialog)
        ] else if (status.isRunning) ...[
          // Pause Button
          _buildCircleButton(
            icon: Icons.pause_rounded,
            color: AppColors.warning,
            onPressed: onPause,
          ),
          const SizedBox(width: 16),
          // Stop Button
          _buildCircleButton(
            icon: Icons.stop_rounded,
            color: AppColors.error,
            onPressed: onStop,
          ),
        ] else if (status.isPaused) ...[
          // Resume Button
          _buildCircleButton(
            icon: Icons.play_arrow_rounded,
            color: AppColors.success,
            onPressed: onResume,
          ),
          const SizedBox(width: 16),
          // Stop Button
          _buildCircleButton(
            icon: Icons.stop_rounded,
            color: AppColors.error,
            onPressed: onStop,
          ),
          const SizedBox(width: 16),
          // Cancel Button
          _buildCircleButton(
            icon: Icons.close_rounded,
            color: AppColors.textSecondary,
            onPressed: onCancel,
          ),
        ],
      ],
    );
  }

  Widget _buildCircleButton({
    required IconData icon,
    required Color color,
    VoidCallback? onPressed,
  }) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          child: Icon(icon, color: color, size: 28),
        ),
      ),
    );
  }

  Color _getStatusColor() {
    switch (status) {
      case TimerStatus.idle:
        return Colors.white70;
      case TimerStatus.running:
        return AppColors.success;
      case TimerStatus.paused:
        return AppColors.warning;
      case TimerStatus.finished:
        return Colors.white;
    }
  }

  IconData _getStatusIcon() {
    switch (status) {
      case TimerStatus.idle:
        return Icons.timer_outlined;
      case TimerStatus.running:
        return Icons.play_arrow_rounded;
      case TimerStatus.paused:
        return Icons.pause_rounded;
      case TimerStatus.finished:
        return Icons.check_circle_outline;
    }
  }
}
