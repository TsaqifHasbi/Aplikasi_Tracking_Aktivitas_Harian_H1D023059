import 'package:flutter/material.dart';

/// App Colors
/// Berisi definisi warna yang digunakan di seluruh aplikasi

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF6366F1);
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color primaryDark = Color(0xFF4F46E5);

  // Secondary Colors
  static const Color secondary = Color(0xFF10B981);
  static const Color secondaryLight = Color(0xFF34D399);
  static const Color secondaryDark = Color(0xFF059669);

  // Neutral Colors
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);

  // Status Colors
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Chart Colors
  static const List<Color> chartColors = [
    Color(0xFF6366F1),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFFEF4444),
    Color(0xFF8B5CF6),
    Color(0xFF06B6D4),
    Color(0xFFEC4899),
    Color(0xFF84CC16),
  ];

  // Category Colors
  static const Map<String, Color> categoryColors = {
    'Olahraga': Color(0xFFEF4444),
    'Membaca': Color(0xFF3B82F6),
    'Belajar': Color(0xFF8B5CF6),
    'Beribadah': Color(0xFF10B981),
    'Bekerja': Color(0xFFF59E0B),
    'Istirahat': Color(0xFF06B6D4),
    'Hobi': Color(0xFFEC4899),
    'Lainnya': Color(0xFF64748B),
  };
}
