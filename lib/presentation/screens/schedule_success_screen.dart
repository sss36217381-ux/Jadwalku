import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/time_helper.dart';
import '../../data/models/schedule_model.dart';
import 'add_edit_schedule_screen.dart';

class ScheduleSuccessScreen extends StatelessWidget {
  final ScheduleModel savedSchedule;

  const ScheduleSuccessScreen({
    super.key,
    required this.savedSchedule,
  });

  @override
  Widget build(BuildContext context) {
    final dayName = TimeHelper.getDayName(savedSchedule.dayOfWeek);
    final color = AppColors.pastelPalette[
        savedSchedule.colorIndex % AppColors.pastelPalette.length];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon Centang Sukses dengan Animasi Soft Circle
                Container(
                  width: 90,
                  height: 90,
                  decoration: const BoxDecoration(
                    color: AppColors.successSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 56,
                      color: AppColors.success,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Judul Berhasil
                const Text(
                  'Jadwal Berhasil Disimpan!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                const Text(
                  'Jadwal perkuliahan telah tersimpan di JadwalKu dan pengingat telah disiapkan sesuai preferensimu.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),

                // Kartu Ringkasan Jadwal yang Ditambahkan
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              savedSchedule.courseName,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24, color: Color(0xFFF1F5F9)),
                      _buildInfoRow(
                        Icons.calendar_today_rounded,
                        'Hari',
                        dayName,
                      ),
                      const SizedBox(height: 10),
                      _buildInfoRow(
                        Icons.access_time_rounded,
                        'Jam',
                        TimeHelper.formatRange(
                            savedSchedule.startTime, savedSchedule.endTime),
                      ),
                      const SizedBox(height: 10),
                      _buildInfoRow(
                        Icons.meeting_room_rounded,
                        'Ruangan',
                        savedSchedule.room,
                      ),
                      if (savedSchedule.lecturer != null &&
                          savedSchedule.lecturer!.trim().isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _buildInfoRow(
                          Icons.person_rounded,
                          'Dosen',
                          savedSchedule.lecturer!,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Tombol "Lihat Jadwal"
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text(
                      'Lihat Jadwal Kuliah',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Tombol "Tambah Jadwal Lainnya"
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => AddEditScheduleScreen(
                            defaultDayOfWeek: savedSchedule.dayOfWeek,
                          ),
                        ),
                      );
                    },
                    child: const Text('Tambah Jadwal Lainnya'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
