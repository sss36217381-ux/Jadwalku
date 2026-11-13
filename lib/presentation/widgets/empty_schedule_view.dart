import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class EmptyScheduleView extends StatelessWidget {
  final String dayName;
  final VoidCallback onAddSchedule;

  const EmptyScheduleView({
    super.key,
    required this.dayName,
    required this.onAddSchedule,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.calendar_today_rounded,
                size: 46,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Tidak Ada Kuliah di Hari $dayName',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Belum ada jadwal yang ditambahkan untuk hari ini. Tambahkan jadwal kuliah agar kamu tidak ketinggalan kelas.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onAddSchedule,
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Tambah Jadwal Sekarang'),
            ),
          ],
        ),
      ),
    );
  }
}
