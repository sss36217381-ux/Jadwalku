import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/time_helper.dart';
import '../../data/models/schedule_model.dart';
import '../providers/attendance_provider.dart';
import '../providers/schedule_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/attendance_celebration_dialog.dart';
import 'add_edit_schedule_screen.dart';

class ScheduleDetailScreen extends StatelessWidget {
  final String scheduleId;

  const ScheduleDetailScreen({
    super.key,
    required this.scheduleId,
  });

  @override
  Widget build(BuildContext context) {
    final scheduleProvider = context.watch<ScheduleProvider>();
    final settingsProvider = context.watch<SettingsProvider>();

    // Ambil jadwal terkini dari provider
    final scheduleIndex =
        scheduleProvider.allSchedules.indexWhere((s) => s.id == scheduleId);

    if (scheduleIndex == -1) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Jadwal')),
        body: const Center(child: Text('Jadwal tidak ditemukan')),
      );
    }

    final schedule = scheduleProvider.allSchedules[scheduleIndex];
    final color = AppColors.pastelPalette[
        schedule.colorIndex % AppColors.pastelPalette.length];
    final softColor = AppColors.pastelSoftPalette[
        schedule.colorIndex % AppColors.pastelSoftPalette.length];
    final dayName = TimeHelper.getDayName(schedule.dayOfWeek);

    AttendanceProvider? attendanceProvider;
    try {
      attendanceProvider = context.watch<AttendanceProvider>();
    } catch (_) {
      attendanceProvider = null;
    }
    final isCheckedIn =
        attendanceProvider?.isCheckedInToday(schedule.id) ?? false;
    final todayAttendance =
        attendanceProvider?.getTodayAttendance(schedule.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Jadwal'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
            tooltip: 'Edit Jadwal',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      AddEditScheduleScreen(scheduleToEdit: schedule),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded,
                color: AppColors.danger),
            tooltip: 'Hapus Jadwal',
            onPressed: () => _confirmDelete(context, schedule),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Banner Mata Kuliah
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withValues(alpha: 0.85)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Hari $dayName',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      schedule.courseName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      TimeHelper.formatRange(
                          schedule.startTime, schedule.endTime),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Rincian Informasi
              const Text(
                'Informasi Kelas',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    _buildDetailTile(
                      icon: Icons.meeting_room_rounded,
                      iconColor: color,
                      iconBg: softColor,
                      label: 'Ruangan / Lokasi',
                      value: schedule.room,
                    ),
                    const Divider(height: 1, indent: 64, color: Color(0xFFF1F5F9)),
                    _buildDetailTile(
                      icon: Icons.person_rounded,
                      iconColor: color,
                      iconBg: softColor,
                      label: 'Dosen Pengampu',
                      value: (schedule.lecturer != null &&
                              schedule.lecturer!.trim().isNotEmpty)
                          ? schedule.lecturer!
                          : 'Tidak ada informasi dosen',
                    ),
                    const Divider(height: 1, indent: 64, color: Color(0xFFF1F5F9)),
                    _buildDetailTile(
                      icon: Icons.access_time_filled_rounded,
                      iconColor: color,
                      iconBg: softColor,
                      label: 'Durasi Perkuliahan',
                      value: '${schedule.startTime} s.d. ${schedule.endTime} WIB',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Presensi Masuk Tepat Waktu & Poin Bintang Lima
              if (attendanceProvider != null) ...[
                const Text(
                  'Presensi & Poin Kedisiplinan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isCheckedIn
                          ? const Color(0xFFFCD34D)
                          : const Color(0xFFE2E8F0),
                      width: isCheckedIn ? 1.5 : 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isCheckedIn
                            ? const Color(0xFFF59E0B).withValues(alpha: 0.1)
                            : Colors.black.withValues(alpha: 0.02),
                        blurRadius: 12,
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
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isCheckedIn
                                  ? const Color(0xFFFEF3C7)
                                  : AppColors.primarySoft,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isCheckedIn
                                  ? Icons.stars_rounded
                                  : Icons.star_border_rounded,
                              color: isCheckedIn
                                  ? const Color(0xFFD97706)
                                  : AppColors.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isCheckedIn
                                      ? 'Presensi Hari Ini: Tepat Waktu'
                                      : 'Masuk Kuliah Tepat Waktu',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isCheckedIn
                                      ? 'Jam masuk: ${todayAttendance?.checkInTime ?? '-'} WIB'
                                      : 'Dapatkan 5 Bintang dan +100 Poin kedisiplinan',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (isCheckedIn) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: List.generate(
                                  5,
                                  (_) => const Icon(
                                    Icons.star_rounded,
                                    size: 20,
                                    color: Color(0xFFF59E0B),
                                  ),
                                ),
                              ),
                              Text(
                                '+${todayAttendance?.points ?? 100} POIN',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFB45309),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 0,
                            ),
                            onPressed: () async {
                              final provider = attendanceProvider;
                              if (provider == null) return;
                              final record = await provider.checkInOnTime(
                                schedule: schedule,
                                forceOnTime: true,
                              );
                              if (context.mounted) {
                                AttendanceCelebrationDialog.show(
                                  context,
                                  record: record,
                                  totalPoints: provider.totalPoints,
                                );
                              }
                            },
                            icon: const Icon(Icons.stars_rounded,
                                color: Colors.white, size: 20),
                            label: const Text(
                              'Masuk Tepat Waktu (Bintang 5)',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Pengaturan Notifikasi Jadwal Terkait
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: schedule.isNotificationEnabled
                            ? AppColors.primarySoft
                            : const Color(0xFFF3F4F6),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        schedule.isNotificationEnabled
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_off_rounded,
                        color: schedule.isNotificationEnabled
                            ? AppColors.primary
                            : AppColors.textMuted,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pengingat Kelas',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            schedule.isNotificationEnabled
                                ? 'Aktif (${settingsProvider.reminderOffset} menit sebelum mulai)'
                                : 'Pengingat dimatikan',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: schedule.isNotificationEnabled,
                      activeThumbColor: AppColors.primary,
                      onChanged: (val) {
                        scheduleProvider.toggleScheduleNotification(
                          schedule: schedule,
                          isEnabled: val,
                          reminderOffset: settingsProvider.reminderOffset,
                          globalNotificationEnabled:
                              settingsProvider.isEnabled,
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Tombol Tindakan
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        side: const BorderSide(color: AppColors.danger),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => _confirmDelete(context, schedule),
                      icon: const Icon(Icons.delete_outline_rounded, size: 20),
                      label: const Text('Hapus'),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                AddEditScheduleScreen(scheduleToEdit: schedule),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      label: const Text('Edit Jadwal'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailTile({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, ScheduleModel schedule) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: const Text('Hapus Jadwal?'),
          content: Text(
            'Apakah Anda yakin ingin menghapus jadwal mata kuliah "${schedule.courseName}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
              ),
              onPressed: () {
                Navigator.of(dialogCtx).pop(); // Tutup dialog
                context.read<ScheduleProvider>().deleteSchedule(schedule.id);
                Navigator.of(context).pop(); // Kembali ke daftar jadwal
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Jadwal "${schedule.courseName}" berhasil dihapus'),
                    backgroundColor: AppColors.textPrimary,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }
}
