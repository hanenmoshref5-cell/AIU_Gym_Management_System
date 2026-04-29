import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mapfinallproject/models/attendance.dart';
import '../../controllers/attendance_controller.dart';
import '../../config/routes.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_drawer.dart';
import '../../widgets/loading_indicator.dart';

class CheckInOutScreen extends StatefulWidget {
  const CheckInOutScreen({super.key});

  @override
  State<CheckInOutScreen> createState() => _CheckInOutScreenState();
}

class _CheckInOutScreenState extends State<CheckInOutScreen>
    with SingleTickerProviderStateMixin {
  late final AttendanceController _ctrl;
  final _numberCtr = TextEditingController();
  late AnimationController _pulseCtrl;
  late Animation<double>   _pulseAnim;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<AttendanceController>()) {
      Get.put(AttendanceController());
    }
    _ctrl = Get.find<AttendanceController>();
    _ctrl.loadTodayAttendance();
    _ctrl.loadStats();
    _ctrl.loadNotifications();

    _pulseCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _numberCtr.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _process() async {
    await _ctrl.processCheckInOut(_numberCtr.text.trim());
    _numberCtr.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const CustomDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildStatsRow(),
                    const SizedBox(height: 24),
                    _buildCheckInCard(),
                    const SizedBox(height: 20),
                    _buildLastActionCard(),
                    const SizedBox(height: 20),
                    _buildNotificationsSection(),
                    const SizedBox(height: 20),
                    _buildTodayList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color:  AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.surfaceBorder)),
      ),
      child: Row(
        children: [
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu_rounded,
                  color: AppColors.textPrimary),
              onPressed: () => Scaffold.of(ctx).openDrawer(),
            ),
          ),
          const Expanded(
            child: Text('Attendance',
                style: TextStyle(
                    fontSize:   20,
                    fontWeight: FontWeight.w800,
                    color:      AppColors.textPrimary)),
          ),
          TextButton.icon(
            onPressed: () => Get.toNamed(AppRoutes.attendanceHistory),
            icon: const Icon(Icons.history_rounded,
                color: AppColors.primary, size: 18),
            label: const Text('History',
                style: TextStyle(
                    color: AppColors.primary, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  // ── Stats Row ─────────────────────────────────────────────────
  Widget _buildStatsRow() {
    return Obx(() {
      final stats = _ctrl.attendanceStats;
      return Row(
        children: [
          _statChip(Icons.today_rounded,
              '${stats['today'] ?? 0}', 'Today',
              AppColors.primary),
          const SizedBox(width: 10),
          _statChip(Icons.date_range_rounded,
              '${stats['week'] ?? 0}', 'This Week',
              AppColors.accent),
          const SizedBox(width: 10),
          _statChip(Icons.calendar_month_rounded,
              '${stats['month'] ?? 0}', 'This Month',
              AppColors.success),
        ],
      );
    });
  }

  Widget _statChip(IconData icon, String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color:        AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border:       Border.all(color: AppColors.surfaceBorder),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(
                    fontSize:   20,
                    fontWeight: FontWeight.w800,
                    color:      AppColors.textPrimary)),
            Text(label,
                style: const TextStyle(
                    fontSize: 10, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  // ── Check In Card ─────────────────────────────────────────────
  Widget _buildCheckInCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient:     AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color:      AppColors.primary.withOpacity(0.3),
            blurRadius: 20,
            offset:     const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Pulse icon
          ScaleTransition(
            scale: _pulseAnim,
            child: Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                color:  Colors.black.withOpacity(0.15),
                shape:  BoxShape.circle,
              ),
              child: const Icon(Icons.fingerprint_rounded,
                  color: Colors.black, size: 36),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Check In / Check Out',
              style: TextStyle(
                  fontSize:   18,
                  fontWeight: FontWeight.w800,
                  color:      Colors.black)),
          const SizedBox(height: 4),
          const Text('Enter membership number below',
              style: TextStyle(fontSize: 13, color: Colors.black54)),
          const SizedBox(height: 20),

          // Input
          Container(
            decoration: BoxDecoration(
              color:        Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller:     _numberCtr,
              textAlign:      TextAlign.center,
              textCapitalization: TextCapitalization.characters,
              style: const TextStyle(
                  fontSize:   18,
                  fontWeight: FontWeight.w700,
                  color:      Colors.black,
                  letterSpacing: 2),
              onSubmitted: (_) => _process(),
              decoration: InputDecoration(
                hintText:  'GYM-001',
                hintStyle: TextStyle(
                    color: Colors.black.withOpacity(0.4),
                    fontSize: 16,
                    letterSpacing: 1),
                filled:      false,
                border:      InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Process Button
          Obx(() => SizedBox(
                width:  double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _ctrl.isCheckingIn.value ? null : _process,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: _ctrl.isCheckingIn.value
                      ? const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary))
                      : const Icon(Icons.how_to_reg_rounded, size: 20),
                  label: Text(
                    _ctrl.isCheckingIn.value ? 'Processing...' : 'Process',
                    style: const TextStyle(
                        fontSize:   15,
                        fontWeight: FontWeight.w700),
                  ),
                ),
              )),
        ],
      ),
    );
  }

  // ── Last Action Card ──────────────────────────────────────────
  Widget _buildLastActionCard() {
    return Obx(() {
      final member = _ctrl.lastCheckedMember.value;
      if (member == null) return const SizedBox.shrink();

      final action  = member['action'] as String? ?? '';
      final isIn    = action == 'check_in';
      final isDenied= action == 'denied';
      final color   = isDenied
          ? AppColors.error
          : isIn ? AppColors.success : AppColors.accent;
      final icon    = isDenied
          ? Icons.block_rounded
          : isIn ? Icons.login_rounded : Icons.logout_rounded;
      final label   = isDenied
          ? 'ACCESS DENIED'
          : isIn ? 'CHECKED IN' : 'CHECKED OUT';

      return AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        padding:  const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:        AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.4), width: 2),
        ),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius:          28,
              backgroundColor: color.withOpacity(0.12),
              backgroundImage: member['photo_path'] != null
                  ? FileImage(File(member['photo_path'] as String))
                  : null,
              child: member['photo_path'] == null
                  ? Text(
                      AppFormatters.initials(
                          member['full_name'] as String? ?? '?'),
                      style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w700,
                          fontSize: 16))
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(member['full_name'] as String? ?? '—',
                      style: const TextStyle(
                          fontSize:   15,
                          fontWeight: FontWeight.w700,
                          color:      AppColors.textPrimary)),
                  Text(
                    member['membership_number'] as String? ?? '—',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                  if (isDenied)
                    Text(member['reason'] as String? ?? '',
                        style: TextStyle(
                            fontSize: 11, color: color)),
                  if (!isDenied && member['membership_type_name'] != null)
                    Text(member['membership_type_name'] as String,
                        style: const TextStyle(
                            fontSize: 11,
                            color:    AppColors.textHint)),
                ],
              ),
            ),
            Column(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color:  color.withOpacity(0.12),
                    shape:  BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(height: 4),
                Text(label,
                    style: TextStyle(
                        fontSize:   9,
                        fontWeight: FontWeight.w800,
                        color:      color,
                        letterSpacing: 0.5)),
              ],
            ),
          ],
        ),
      );
    });
  }

  // ── Notifications ─────────────────────────────────────────────
  Widget _buildNotificationsSection() {
    return Obx(() {
      final notifs = _ctrl.notifications;
      if (notifs.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.notifications_active_rounded,
                  color: AppColors.warning, size: 18),
              const SizedBox(width: 8),
              const Text('Expiring Soon',
                  style: TextStyle(
                      fontSize:   15,
                      fontWeight: FontWeight.w700,
                      color:      AppColors.textPrimary)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color:        AppColors.warning.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('${notifs.length}',
                    style: const TextStyle(
                        fontSize:   11,
                        color:      AppColors.warning,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...notifs.take(3).map((n) => _notifTile(n)),
          if (notifs.length > 3)
            TextButton(
              onPressed: () =>
                  Get.toNamed(AppRoutes.membershipsList),
              child: Text('View all ${notifs.length} expiring...',
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.primary)),
            ),
        ],
      );
    });
  }

  Widget _notifTile(Map<String, dynamic> n) {
    final daysLeft = n['days_left'] as int? ?? 0;
    final color    = daysLeft <= 2
        ? AppColors.error
        : daysLeft <= 5 ? AppColors.warning : AppColors.accent;

    return Container(
      margin:   const EdgeInsets.only(bottom: 8),
      padding:  const EdgeInsets.symmetric(
          horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(n['full_name'] as String? ?? '—',
                    style: const TextStyle(
                        fontSize:   13,
                        fontWeight: FontWeight.w600,
                        color:      AppColors.textPrimary)),
                Text(n['type_name'] as String? ?? '—',
                    style: const TextStyle(
                        fontSize: 11,
                        color:    AppColors.textSecondary)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                daysLeft == 0 ? 'Today!' : '$daysLeft days',
                style: TextStyle(
                    fontSize:   12,
                    fontWeight: FontWeight.w700,
                    color:      color),
              ),
              Text(
                n['end_date'] != null
                    ? AppFormatters.formatDate(
                        DateTime.tryParse(n['end_date'] as String)!)
                    : '',
                style: const TextStyle(
                    fontSize: 10, color: AppColors.textHint),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Today's List ──────────────────────────────────────────────
  Widget _buildTodayList() {
    return Obx(() {
      if (_ctrl.isLoading.value) {
        return const LoadingIndicator(message: 'Loading...');
      }
      final list = _ctrl.todayAttendance;
      if (list.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color:        AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border:       Border.all(color: AppColors.surfaceBorder),
          ),
          child: const Center(
            child: Text('No check-ins today yet',
                style: TextStyle(
                    color: AppColors.textSecondary, fontSize: 14)),
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Today's Check-ins (${list.length})",
              style: const TextStyle(
                  fontSize:   15,
                  fontWeight: FontWeight.w700,
                  color:      AppColors.textPrimary)),
          const SizedBox(height: 10),
          ...list.map((a) => _attendanceTile(a)),
        ],
      );
    });
  }

  Widget _attendanceTile(AttendanceModel a) {
    final isOut    = a.isCheckedOut;
    final duration = a.duration;

    return Container(
      margin:   const EdgeInsets.only(bottom: 8),
      padding:  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius:          20,
            backgroundColor: AppColors.primary.withOpacity(0.12),
            backgroundImage: a.memberPhoto != null
                ? FileImage(File(a.memberPhoto!))
                : null,
            child: a.memberPhoto == null
                ? Text(
                    AppFormatters.initials(a.memberName ?? '?'),
                    style: const TextStyle(
                        color:      AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize:   12))
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.memberName ?? '—',
                    style: const TextStyle(
                        fontSize:   13,
                        fontWeight: FontWeight.w600,
                        color:      AppColors.textPrimary)),
                Row(children: [
                  Icon(Icons.login_rounded,
                      size: 11, color: AppColors.success),
                  const SizedBox(width: 3),
                  Text(AppFormatters.formatTime(a.checkInTime),
                      style: const TextStyle(
                          fontSize: 11,
                          color:    AppColors.textSecondary)),
                  if (isOut) ...[
                    const Text(' → ',
                        style: TextStyle(
                            fontSize: 10,
                            color:    AppColors.textHint)),
                    Icon(Icons.logout_rounded,
                        size: 11, color: AppColors.accent),
                    const SizedBox(width: 3),
                    Text(
                      AppFormatters.formatTime(a.checkOutTime),
                      style: const TextStyle(
                          fontSize: 11,
                          color:    AppColors.textSecondary),
                    ),
                  ],
                ]),
              ],
            ),
          ),
          if (duration != null)
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color:        AppColors.accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(AppFormatters.formatDuration(duration),
                  style: const TextStyle(
                      fontSize:   11,
                      fontWeight: FontWeight.w600,
                      color:      AppColors.accent)),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color:        AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('In Gym',
                  style: TextStyle(
                      fontSize:   11,
                      fontWeight: FontWeight.w600,
                      color:      AppColors.success)),
            ),
        ],
      ),
    );
  }
}
