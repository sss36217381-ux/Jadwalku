import 'package:flutter/material.dart';

/// Palet warna utama aplikasi JadwalKu sesuai spesifikasi desain UI/UX (Ungu Pastel)
class AppColors {
  // Primary Pastel Purple Palette
  static const Color primary = Color(0xFF8B5CF6); // Violet 500
  static const Color primaryDark = Color(0xFF6D28D9); // Violet 700
  static const Color primaryLight = Color(0xFFA78BFA); // Violet 400
  static const Color primarySoft = Color(0xFFEDE9FE); // Violet 100
  static const Color primarySurface = Color(0xFFF5F3FF); // Violet 50

  // Background & Surfaces
  static const Color background = Color(0xFFF8F9FE);
  static const Color cardSurface = Colors.white;
  static const Color inputBackground = Color(0xFFF3F4F6);

  // Text Colors
  static const Color textPrimary = Color(0xFF1E1B4B); // Deep Violet-Black
  static const Color textSecondary = Color(0xFF6B7280); // Neutral Gray
  static const Color textMuted = Color(0xFF9CA3AF); // Light Gray

  // Functional & Semantic Colors
  static const Color success = Color(0xFF10B981);
  static const Color successSoft = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerSoft = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoSoft = Color(0xFFDBEAFE);

  // Pastel Course Card Accent Colors (untuk variasi visual antar mata kuliah)
  static const List<Color> pastelPalette = [
    Color(0xFF8B5CF6), // Purple / Violet
    Color(0xFFEC4899), // Pink
    Color(0xFF3B82F6), // Blue
    Color(0xFF10B981), // Emerald
    Color(0xFFF59E0B), // Amber
    Color(0xFF06B6D4), // Cyan
    Color(0xFF84CC16), // Lime
  ];

  static const List<Color> pastelSoftPalette = [
    Color(0xFFEDE9FE), // Soft Purple
    Color(0xFFFCE7F3), // Soft Pink
    Color(0xFFDBEAFE), // Soft Blue
    Color(0xFFD1FAE5), // Soft Emerald
    Color(0xFFFEF3C7), // Soft Amber
    Color(0xFFCFFAFE), // Soft Cyan
    Color(0xFFECFCCB), // Soft Lime
  ];
}
