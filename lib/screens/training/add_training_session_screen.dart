import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/attendance_controller.dart';
import '../../database/member_dao.dart';
import '../../models/member.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/loading_indicator.dart';

class AddTrainingSessionScreen extends StatefulWidget {
  const AddTrainingSessionScreen({super.key});

  @override
  State<AddTrainingSessionScreen> createState() =>
      _AddTrainingSessionScreenState();
}

class _AddTrainingSessionScreenState
    extends State<AddTrainingSessionScreen> {
  final _ctrl      = Get.find<AttendanceController>();
  final _memberDao = MemberDao.instance;

  List<MemberModel> _members  = [];
  bool _loadingMembers        = true;

  Map<String, dynamic>? _selectedCoach;
  MemberModel?           _selectedMember;
  DateTime               _sessionDate = DateTime.now();
  TimeOfDay?             _startTime;
  TimeOfDay?             _endTime;
  final _notesCtr            = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ctrl.loadCoaches();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    final members = await _memberDao.getAll(activeOnly: true);
    setState(() {
      _members        = members;
      _loadingMembers = false;
    });
  }

  @override
  void dispose() {
    _notesCtr.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context:     context,
      initialDate: _sessionDate,
      firstDate:   DateTime.now(),
      lastDate:    DateTime.now().add(const Duration(days: 90)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary, onPrimary: Colors.black,
            surface: AppColors.surface, onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _sessionDate = picked);
  }

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context:     context,
      initialTime: TimeOfDay.now(),
      builder:     (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary, onPrimary: Colors.black,
            surface: AppColors.surface, onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        if (isStart) _startTime = picked;
        else          _endTime   = picked;
      });
    }
  }

  String _formatTime(TimeOfDay? t) {
    if (t == null) return 'Select';
    final h   = t.hour.toString().padLeft(2, '0');
    final m   = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _submit() async {
    if (_selectedCoach == null) {
      Get.snackbar('Error', 'Please select a coach',
          backgroundColor: AppColors.error.withOpacity(0.9),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16));
      return;
    }
    if (_selectedMember == null) {
      Get.snackbar('Error', 'Please select a member',
          backgroundColor: AppColors.error.withOpacity(0.9),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16));
      return;
    }

    final success = await _ctrl.addSession(
      coachId:     _selectedCoach!['id'] as int,
      memberId:    _selectedMember!.id!,
      sessionDate: _sessionDate,
      startTime:   _startTime != null ? _formatTime(_startTime) : null,
      endTime:     _endTime   != null ? _formatTime(_endTime)   : null,
      notes:       _notesCtr.text.trim().isEmpty
          ? null : _notesCtr.text.trim(),
    );
    if (success) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Schedule Session'),
      body: _loadingMembers
          ? const LoadingIndicator()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Select Coach', Icons.sports_rounded),
                  const SizedBox(height: 12),
                  _buildCoachSelector(),
                  const SizedBox(height: 24),

                  _sectionTitle('Select Member', Icons.person_rounded),
                  const SizedBox(height: 12),
                  _buildMemberDropdown(),
                  const SizedBox(height: 24),

                  _sectionTitle('Session Details',
                      Icons.calendar_today_rounded),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color:        AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.surfaceBorder),
                      ),
                      child: Row(children: [
                        const Icon(Icons.calendar_today_rounded,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 12),
                        Text(AppFormatters.formatDate(_sessionDate),
                            style: const TextStyle(
                                fontSize:   14,
                                fontWeight: FontWeight.w600,
                                color:      AppColors.textPrimary)),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _timePicker('Start', _startTime, true)),
                      const SizedBox(width: 12),
                      Expanded(child: _timePicker('End', _endTime, false)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _notesCtr,
                    maxLines:   3,
                    style: const TextStyle(
                        color: AppColors.textPrimary, fontSize: 14),
                    decoration: const InputDecoration(
                      labelText:  'Session Notes (optional)',
                      prefixIcon: Icon(Icons.notes_rounded),
                    ),
                  ),
                  const SizedBox(height: 32),

                  Obx(() => CustomButton(
                        label:     'Schedule Session',
                        icon:      Icons.fitness_center_rounded,
                        isLoading: _ctrl.isSaving.value,
                        onPressed: _submit,
                      )),
                  const SizedBox(height: 12),
                  CustomButton(
                    label:   'Cancel',
                    variant: ButtonVariant.ghost,
                    onPressed: Get.back,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildCoachSelector() {
    return Obx(() {
      final coaches = _ctrl.coaches;
      if (coaches.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color:        AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(12),
            border:       Border.all(color: AppColors.surfaceBorder),
          ),
          child: const Text('No coaches available',
              style: TextStyle(color: AppColors.textHint, fontSize: 14)),
        );
      }
      return Column(
        children: coaches.map((c) {
          final isSelected = _selectedCoach?['id'] == c['id'];
          return GestureDetector(
            onTap: () => setState(() => _selectedCoach = c),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin:   const EdgeInsets.only(bottom: 8),
              padding:  const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.accent.withOpacity(0.1)
                    : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? AppColors.accent : AppColors.surfaceBorder,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius:          20,
                    backgroundColor: AppColors.accent.withOpacity(0.12),
                    child: Text(
                      AppFormatters.initials(
                          c['full_name'] as String? ?? '?'),
                      style: const TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                          fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c['full_name'] as String? ?? '—',
                            style: TextStyle(
                                fontSize:   13,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? AppColors.accent
                                    : AppColors.textPrimary)),
                        Text(c['specialization'] as String? ?? 'General',
                            style: const TextStyle(
                                fontSize: 11,
                                color:    AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  if (isSelected)
                    const Icon(Icons.check_circle_rounded,
                        color: AppColors.accent, size: 18),
                ],
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  Widget _buildMemberDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color:        AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: AppColors.surfaceBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<MemberModel>(
          value:         _selectedMember,
          isExpanded:    true,
          dropdownColor: AppColors.surfaceLight,
          hint: const Text('Select member',
              style: TextStyle(color: AppColors.textHint, fontSize: 14)),
          style: const TextStyle(
              color: AppColors.textPrimary, fontSize: 14),
          items: _members.map((m) => DropdownMenuItem(
                value: m,
                child: Text(
                    '${m.fullName} (${m.membershipNumber})',
                    overflow: TextOverflow.ellipsis),
              )).toList(),
          onChanged: (m) => setState(() => _selectedMember = m),
        ),
      ),
    );
  }

  Widget _timePicker(String label, TimeOfDay? time, bool isStart) {
    return GestureDetector(
      onTap: () => _pickTime(isStart),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: time != null
              ? AppColors.primary.withOpacity(0.08)
              : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: time != null
                ? AppColors.primary.withOpacity(0.4)
                : AppColors.surfaceBorder,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.access_time_rounded,
                size: 16,
                color: time != null
                    ? AppColors.primary : AppColors.textHint),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 10,
                        color: time != null
                            ? AppColors.primary : AppColors.textHint)),
                Text(_formatTime(time),
                    style: TextStyle(
                        fontSize:   13,
                        fontWeight: FontWeight.w700,
                        color: time != null
                            ? AppColors.primary
                            : AppColors.textHint)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) => Row(
    children: [
      Icon(icon, color: AppColors.primary, size: 18),
      const SizedBox(width: 8),
      Text(title,
          style: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w700,
              color: AppColors.textPrimary)),
    ],
  );
}
