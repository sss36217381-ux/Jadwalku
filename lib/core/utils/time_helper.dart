import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

class TimeHelper {
  /// Format TimeOfDay ke format string "HH:mm" (24 jam)
  static String formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Parse string "HH:mm" ke objek TimeOfDay
  static TimeOfDay parseTimeOfDay(String timeString) {
    try {
      final parts = timeString.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0].trim());
        final minute = int.parse(parts[1].trim());
        return TimeOfDay(hour: hour, minute: minute);
      }
    } catch (_) {}
    return const TimeOfDay(hour: 8, minute: 0);
  }

  /// Menghasilkan format tampilan waktu: "08:00 - 10:30 WIB"
  static String formatRange(String start, String end) {
    return '$start - $end WIB';
  }

  /// Mendapatkan nomor hari saat ini (1 = Senin s.d. 7 = Minggu)
  static int get currentDayOfWeek {
    final weekday = DateTime.now().weekday; // 1 = Monday, 7 = Sunday
    return weekday;
  }

  /// Mendapatkan nama hari dari nomor (1-7)
  static String getDayName(int dayOfWeek) {
    return AppConstants.dayNames[dayOfWeek] ?? 'Senin';
  }

  /// Mendapatkan singkatan nama hari (1-7)
  static String getDayShortName(int dayOfWeek) {
    return AppConstants.dayShortNames[dayOfWeek] ?? 'Sen';
  }

  /// Konversi TimeOfDay ke total menit sejak tengah malam (untuk sorting & validasi)
  static int timeToMinutes(TimeOfDay time) {
    return time.hour * 60 + time.minute;
  }

  /// Cek apakah waktu mulai lebih kecil dari waktu selesai
  static bool isStartBeforeEnd(TimeOfDay start, TimeOfDay end) {
    return timeToMinutes(start) < timeToMinutes(end);
  }
}
