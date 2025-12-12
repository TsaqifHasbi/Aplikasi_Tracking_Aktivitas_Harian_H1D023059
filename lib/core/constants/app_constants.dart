/// App Constants
/// Berisi konstanta-konstanta yang digunakan di seluruh aplikasi

class AppConstants {
  // App Info
  static const String appName = 'Daily Activity Tracker';
  static const String appVersion = '1.0.0';

  // Database
  static const String databaseName = 'activity_tracker.db';
  static const int databaseVersion = 1;

  // Table Names
  static const String activityTable = 'activities';

  // Default Categories
  static const List<String> defaultCategories = [
    'Olahraga',
    'Membaca',
    'Belajar',
    'Beribadah',
    'Bekerja',
    'Istirahat',
    'Hobi',
    'Lainnya',
  ];
}
