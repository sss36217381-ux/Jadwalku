import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/time_helper.dart';
import '../../data/models/schedule_model.dart';
import '../providers/attendance_provider.dart';
import 'attendance_celebration_dialog.dart';

class ScheduleCard extends StatelessWidget {
  final ScheduleModel schedule;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool>? onNotificationToggle;

  const ScheduleCard({
    super.key,
    required this.schedule,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    this.onNotificationToggle,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.pastelPalette[
        schedule.colorIndex % AppColors.pastelPalette.length];
    final softColor = AppColors.pastelSoftPalette[
        schedule.colorIndex % AppColors.pastelSoftPalette.length];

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

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEAEFF5), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Indikator Warna / Icon Waktu
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: softColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.book_rounded,
                      color: color,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Detail Jadwal
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nama Mata Kuliah
                      Text(
                        schedule.courseName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),

                      // Jam Kuliah
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 15,
                            color: color,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            TimeHelper.formatRange(
                                schedule.startTime, schedule.endTime),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Ruangan & Dosen
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          // Chip Ruangan
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.meeting_room_outlined,
                                  size: 13,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  schedule.room,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Dosen
                          if (schedule.lecturer != null &&
                              schedule.lecturer!.trim().isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.person_outline_rounded,
                                    size: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 4),
                                  ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(maxWidth: 130),
                                    child: Text(
                                      schedule.lecturer!,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textSecondary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),

                      // Status Presensi Masuk Tepat Waktu & Bintang Lima
                      if (attendanceProvider != null) ...[
                        const SizedBox(height: 8),
                        if (isCheckedIn)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: const Color(0xFFFCD34D)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star_rounded,
                                    size: 15, color: Color(0xFFD97706)),
                                const SizedBox(width: 4),
                                Text(
                                  'Bintang 5 • Tepat Waktu (+${todayAttendance?.points ?? 100} Poin)',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFB45309),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          InkWell(
                            onTap: () async {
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
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.primarySoft,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: AppColors.primaryLight
                                        .withValues(alpha: 0.5)),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.stars_rounded,
                                      size: 15, color: AppColors.primary),
                                  SizedBox(width: 5),
                                  Text(
                                    'Masuk Tepat Waktu (Bintang 5)',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),

                // Tombol Menu Tindakan (Edit/Hapus) & Status Lonceng Notifikasi
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PopupMenuButton<String>(
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        color: AppColors.textMuted,
                        size: 20,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      onSelected: (value) {
                        if (value == 'edit') {
                          onEdit();
                        } else if (value == 'delete') {
                          onDelete();
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined,
                                  size: 18, color: AppColors.primary),
                              SizedBox(width: 10),
                              Text('Edit Jadwal'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline_rounded,
                                  size: 18, color: AppColors.danger),
                              SizedBox(width: 10),
                              Text('Hapus Jadwal',
                                  style: TextStyle(color: AppColors.danger)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(
                        schedule.isNotificationEnabled
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_off_outlined,
                        size: 20,
                        color: schedule.isNotificationEnabled
                            ? AppColors.primary
                            : AppColors.textMuted,
                      ),
                      tooltip: schedule.isNotificationEnabled
                          ? 'Notifikasi Aktif'
                          : 'Notifikasi Nonaktif',
                      onPressed: () {
                        if (onNotificationToggle != null) {
                          onNotificationToggle!(
                              !schedule.isNotificationEnabled);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
