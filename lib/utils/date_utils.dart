import 'package:intl/intl.dart';

/// Date Utilities
/// Helper functions untuk format tanggal dan waktu

class AppDateUtils {
  /// Format tanggal ke string readable (contoh: "11 Desember 2025")
  static String formatDate(DateTime date) {
    return DateFormat('dd MMMM yyyy', 'id_ID').format(date);
  }

  /// Format tanggal pendek (contoh: "11 Des")
  static String formatDateShort(DateTime date) {
    return DateFormat('dd MMM', 'id_ID').format(date);
  }

  /// Format waktu (contoh: "14:30")
  static String formatTime(DateTime time) {
    return DateFormat('HH:mm').format(time);
  }

  /// Format durasi dari detik ke string (contoh: "01:30:45")
  static String formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  /// Format durasi ke string readable (contoh: "1j 30m")
  static String formatDurationReadable(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;

    if (hours > 0 && minutes > 0) {
      return '${hours}j ${minutes}m';
    } else if (hours > 0) {
      return '${hours}j';
    } else if (minutes > 0) {
      return '${minutes}m';
    } else {
      return '${seconds}d';
    }
  }

  /// Cek apakah tanggal sama (tanpa waktu)
  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  /// Dapatkan awal hari
  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Dapatkan akhir hari
  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59);
  }

  /// Dapatkan awal minggu (Senin)
  static DateTime startOfWeek(DateTime date) {
    final daysToSubtract = date.weekday - 1;
    return startOfDay(date.subtract(Duration(days: daysToSubtract)));
  }

  /// Dapatkan akhir minggu (Minggu)
  static DateTime endOfWeek(DateTime date) {
    final daysToAdd = 7 - date.weekday;
    return endOfDay(date.add(Duration(days: daysToAdd)));
  }

  /// Dapatkan nama hari
  static String getDayName(int weekday) {
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return days[weekday - 1];
  }

  /// Dapatkan list 7 hari terakhir
  static List<DateTime> getLast7Days() {
    final today = DateTime.now();
    return List.generate(7, (index) {
      return startOfDay(today.subtract(Duration(days: 6 - index)));
    });
  }

  /// Dapatkan awal bulan
  static DateTime startOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  /// Dapatkan akhir bulan
  static DateTime endOfMonth(DateTime date) {
    return DateTime(date.year, date.month + 1, 0, 23, 59, 59);
  }

  /// Dapatkan nama bulan
  static String getMonthName(int month) {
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

  /// Dapatkan nama bulan pendek
  static String getMonthNameShort(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return months[month - 1];
  }

  /// Format tanggal dengan hari (contoh: "Senin, 11 Des")
  static String formatDateWithDay(DateTime date) {
    final dayName = getDayNameFull(date.weekday);
    return '$dayName, ${DateFormat('dd MMM', 'id_ID').format(date)}';
  }

  /// Dapatkan nama hari lengkap
  static String getDayNameFull(int weekday) {
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    return days[weekday - 1];
  }

  /// Cek apakah tanggal adalah hari ini
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return isSameDay(date, now);
  }

  /// Cek apakah tanggal adalah kemarin
  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return isSameDay(date, yesterday);
  }

  /// Cek apakah tanggal dalam minggu ini
  static bool isThisWeek(DateTime date) {
    final now = DateTime.now();
    final startWeek = startOfWeek(now);
    final endWeek = endOfWeek(now);
    return date.isAfter(startWeek.subtract(const Duration(seconds: 1))) &&
        date.isBefore(endWeek.add(const Duration(seconds: 1)));
  }

  /// Cek apakah tanggal dalam bulan ini
  static bool isThisMonth(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month;
  }

  /// Format label tanggal untuk grouping
  static String getDateGroupLabel(DateTime date) {
    if (isToday(date)) {
      return 'Hari Ini';
    } else if (isYesterday(date)) {
      return 'Kemarin';
    } else {
      return formatDateWithDay(date);
    }
  }
}
