import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/time_helper.dart';
import '../../data/models/schedule_model.dart';
import '../providers/schedule_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/custom_text_field.dart';
import 'schedule_success_screen.dart';

class AddEditScheduleScreen extends StatefulWidget {
  final ScheduleModel? scheduleToEdit;
  final int defaultDayOfWeek;

  const AddEditScheduleScreen({
    super.key,
    this.scheduleToEdit,
    this.defaultDayOfWeek = 1,
  });

  bool get isEditMode => scheduleToEdit != null;

  @override
  State<AddEditScheduleScreen> createState() => _AddEditScheduleScreenState();
}

class _AddEditScheduleScreenState extends State<AddEditScheduleScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _courseNameController;
  late TextEditingController _lecturerController;
  late TextEditingController _roomController;

  late int _selectedDay;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late bool _isNotificationEnabled;
  late int _selectedColorIndex;

  @override
  void initState() {
    super.initState();
    final edit = widget.scheduleToEdit;

    _courseNameController =
        TextEditingController(text: edit != null ? edit.courseName : '');
    _lecturerController =
        TextEditingController(text: edit != null ? (edit.lecturer ?? '') : '');
    _roomController =
        TextEditingController(text: edit != null ? edit.room : '');

    _selectedDay = edit != null ? edit.dayOfWeek : widget.defaultDayOfWeek;
    _startTime = edit != null
        ? TimeHelper.parseTimeOfDay(edit.startTime)
        : const TimeOfDay(hour: 8, minute: 0);
    _endTime = edit != null
        ? TimeHelper.parseTimeOfDay(edit.endTime)
        : const TimeOfDay(hour: 10, minute: 30);
    _isNotificationEnabled = edit != null ? edit.isNotificationEnabled : true;
    _selectedColorIndex = edit != null ? edit.colorIndex : 0;
  }

  @override
  void dispose() {
    _courseNameController.dispose();
    _lecturerController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                primary: AppColors.primary,
                onPrimary: Colors.white,
                onSurface: AppColors.textPrimary,
              ),
            ),
            child: child!,
          ),
        );
      },
    );
    if (picked != null) {
      setState(() {
        _startTime = picked;
      });
    }
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _endTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                primary: AppColors.primary,
                onPrimary: Colors.white,
                onSurface: AppColors.textPrimary,
              ),
            ),
            child: child!,
          ),
        );
      },
    );
    if (picked != null) {
      setState(() {
        _endTime = picked;
      });
    }
  }

  void _saveSchedule() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validasi waktu mulai harus sebelum waktu selesai
    if (!TimeHelper.isStartBeforeEnd(_startTime, _endTime)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jam mulai harus lebih awal daripada jam selesai.'),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final scheduleProvider = context.read<ScheduleProvider>();
    final settingsProvider = context.read<SettingsProvider>();

    final formattedStart = TimeHelper.formatTimeOfDay(_startTime);
    final formattedEnd = TimeHelper.formatTimeOfDay(_endTime);

    if (widget.isEditMode) {
      final updatedSchedule = widget.scheduleToEdit!.copyWith(
        courseName: _courseNameController.text.trim(),
        dayOfWeek: _selectedDay,
        startTime: formattedStart,
        endTime: formattedEnd,
        lecturer: _lecturerController.text.trim().isEmpty
            ? null
            : _lecturerController.text.trim(),
        room: _roomController.text.trim(),
        isNotificationEnabled: _isNotificationEnabled,
        colorIndex: _selectedColorIndex,
      );

      await scheduleProvider.updateSchedule(
        schedule: updatedSchedule,
        reminderOffset: settingsProvider.reminderOffset,
        globalNotificationEnabled: settingsProvider.isEnabled,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Perubahan jadwal berhasil disimpan!'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pop();
      }
    } else {
      final newSchedule = ScheduleModel(
        id: const Uuid().v4(),
        courseName: _courseNameController.text.trim(),
        dayOfWeek: _selectedDay,
        startTime: formattedStart,
        endTime: formattedEnd,
        lecturer: _lecturerController.text.trim().isEmpty
            ? null
            : _lecturerController.text.trim(),
        room: _roomController.text.trim(),
        isNotificationEnabled: _isNotificationEnabled,
        colorIndex: _selectedColorIndex,
      );

      await scheduleProvider.addSchedule(
        schedule: newSchedule,
        reminderOffset: settingsProvider.reminderOffset,
        globalNotificationEnabled: settingsProvider.isEnabled,
      );

      // Pilih hari jadwal yang baru agar langsung terlihat di Home
      scheduleProvider.selectDay(_selectedDay);

      if (mounted) {
        // Navigasi ke Halaman Berhasil Menambahkan Jadwal (Sesuai Desain UI/UX 2.9)
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => ScheduleSuccessScreen(savedSchedule: newSchedule),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isEditMode ? 'Edit Jadwal' : 'Tambah Jadwal Kuliah';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Input Nama Mata Kuliah
                CustomTextField(
                  controller: _courseNameController,
                  label: 'Nama Mata Kuliah *',
                  hint: 'Misal: Pemrograman Mobile',
                  prefixIcon: Icons.menu_book_rounded,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama mata kuliah tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Pilihan Hari
                const Text(
                  'Hari Kuliah *',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(7, (index) {
                    final day = index + 1;
                    final isSelected = _selectedDay == day;
                    final dayName = TimeHelper.getDayName(day);

                    return ChoiceChip(
                      label: Text(dayName),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedDay = day);
                        }
                      },
                    );
                  }),
                ),
                const SizedBox(height: 20),

                // Waktu Mulai & Selesai
                const Text(
                  'Jam Perkuliahan *',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // Jam Mulai
                    Expanded(
                      child: InkWell(
                        onTap: _pickStartTime,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: const Color(0xFFE2E8F0), width: 1.2),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.access_time_rounded,
                                  color: AppColors.primary, size: 20),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Mulai',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textMuted)),
                                  Text(
                                    TimeHelper.formatTimeOfDay(_startTime),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Jam Selesai
                    Expanded(
                      child: InkWell(
                        onTap: _pickEndTime,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: const Color(0xFFE2E8F0), width: 1.2),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.timer_off_outlined,
                                  color: AppColors.primary, size: 20),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Selesai',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textMuted)),
                                  Text(
                                    TimeHelper.formatTimeOfDay(_endTime),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Ruangan Kuliah
                CustomTextField(
                  controller: _roomController,
                  label: 'Ruangan Kelas *',
                  hint: 'Misal: Lab Komputer 3 atau Ruang 204',
                  prefixIcon: Icons.meeting_room_rounded,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ruangan tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Nama Dosen Pengampu
                CustomTextField(
                  controller: _lecturerController,
                  label: 'Nama Dosen Pengampu (Opsional)',
                  hint: 'Misal: Dr. Ahmad Fauzi, M.Kom',
                  prefixIcon: Icons.person_rounded,
                ),
                const SizedBox(height: 20),

                // Pilihan Warna Pastel Card
                const Text(
                  'Warna Aksen Kartu',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(AppColors.pastelPalette.length, (i) {
                    final isSelected = _selectedColorIndex == i;
                    final color = AppColors.pastelPalette[i];

                    return GestureDetector(
                      onTap: () => setState(() => _selectedColorIndex = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? Colors.white : Colors.transparent,
                            width: 2.5,
                          ),
                          boxShadow: [
                            if (isSelected)
                              BoxShadow(
                                color: color.withValues(alpha: 0.5),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                          ],
                        ),
                        child: isSelected
                            ? const Icon(Icons.check,
                                size: 20, color: Colors.white)
                            : null,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 20),

                // Switch Notifikasi
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: const Color(0xFFE2E8F0), width: 1.2),
                  ),
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Aktifkan Notifikasi Pengingat',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    subtitle: const Text(
                      'Kirim pengingat sebelum kuliah dimulai',
                      style: TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppColors.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.notifications_active_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    value: _isNotificationEnabled,
                    activeThumbColor: AppColors.primary,
                    onChanged: (val) {
                      setState(() => _isNotificationEnabled = val);
                    },
                  ),
                ),
                const SizedBox(height: 32),

                // Tombol Simpan
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _saveSchedule,
                    child: Text(
                      widget.isEditMode
                          ? 'Perbarui Jadwal'
                          : 'Simpan Jadwal Kuliah',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
