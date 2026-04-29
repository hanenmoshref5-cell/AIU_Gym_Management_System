import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/member_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../config/routes.dart';
import '../../models/member.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import '../../utils/date_helpers.dart';
import '../../database/database_helper.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../widgets/custom_button.dart';

class MemberDetailsScreen extends StatefulWidget {
  const MemberDetailsScreen({super.key});

  @override
  State<MemberDetailsScreen> createState() => _MemberDetailsScreenState();
}

class _MemberDetailsScreenState extends State<MemberDetailsScreen>
    with SingleTickerProviderStateMixin {
  final _ctrl  = Get.find<MemberController>();
  final _auth  = Get.find<AuthController>();
  final _db    = DatabaseHelper.instance;

  late TabController _tabCtrl;
  int? _memberId;

  List<Map<String, dynamic>> _memberships = [];
  List<Map<String, dynamic>> _attendance  = [];
  bool _loadingMemberships = false;
  bool _loadingAttendance  = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl  = TabController(length: 3, vsync: this);
    _memberId = Get.arguments as int?;
    if (_memberId != null) {
      _ctrl.loadMemberDetails(_memberId!);
      _loadMemberships();
      _loadAttendance();
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadMemberships() async {
    setState(() => _loadingMemberships = true);
    final rows = await _db.rawQuery('''
      SELECT ms.*, mt.name as type_name, mt.duration_days
      FROM memberships ms
      JOIN membership_types mt ON ms.membership_type_id = mt.id
      WHERE ms.member_id = ?
      ORDER BY ms.created_at DESC
    ''', [_memberId]);
    setState(() {
      _memberships         = rows;
      _loadingMemberships  = false;
    });
  }

  Future<void> _loadAttendance() async {
    setState(() => _loadingAttendance = true);
    final rows = await _db.rawQuery('''
      SELECT * FROM attendance
      WHERE member_id = ?
      ORDER BY check_in_time DESC
      LIMIT 50
    ''', [_memberId]);
    setState(() {
      _attendance         = rows;
      _loadingAttendance  = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (_ctrl.isLoading.value) {
          return const LoadingIndicator(message: 'Loading...');
        }
        final member = _ctrl.selectedMember.value;
        if (member == null) {
          return const Center(
              child: Text('Member not found',
                  style: TextStyle(color: AppColors.textSecondary)));
        }
        return _buildContent(member);
      }),
    );
  }

  Widget _buildContent(MemberModel member) {
    return NestedScrollView(
      headerSliverBuilder: (_, __) => [
        _buildSliverHeader(member),
      ],
      body: Column(
        children: [
          // ── Tabs ────────────────────────────────────────────
          Container(
            color: AppColors.surface,
            child: TabBar(
              controller: _tabCtrl,
              tabs: const [
                Tab(text: 'Info'),
                Tab(text: 'Memberships'),
                Tab(text: 'Attendance'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _buildInfoTab(member),
                _buildMembershipsTab(),
                _buildAttendanceTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Sliver Header ─────────────────────────────────────────────
  Widget _buildSliverHeader(MemberModel member) {
    return SliverAppBar(
      expandedHeight: 220,
      pinned:         true,
      backgroundColor:AppColors.surface,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary),
        onPressed: Get.back,
      ),
      actions: [
        if (_auth.canManageMembers)
          IconButton(
            icon: const Icon(Icons.edit_rounded,
                color: AppColors.primary),
            onPressed: () async {
              await Get.toNamed(AppRoutes.editMember,
                  arguments: member);
              _ctrl.loadMemberDetails(_memberId!);
            },
          ),
        if (_auth.isAdmin)
          IconButton(
            icon: const Icon(Icons.delete_rounded,
                color: AppColors.error),
            onPressed: () async {
              final confirm = await ConfirmationDialog.show(
                title:   'Delete Member',
                message: 'Remove ${member.fullName} permanently?',
              );
              if (confirm) {
                await _ctrl.deleteMember(member.id!);
                Get.back();
              }
            },
          ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.darkGradient,
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                // Avatar
                CircleAvatar(
                  radius:          44,
                  backgroundColor: AppColors.primary.withOpacity(0.15),
                  backgroundImage: member.photoPath != null
                      ? FileImage(File(member.photoPath!))
                      : null,
                  child: member.photoPath == null
                      ? Text(AppFormatters.initials(member.fullName),
                          style: const TextStyle(
                              fontSize:   28,
                              fontWeight: FontWeight.w800,
                              color:      AppColors.primary))
                      : null,
                ),
                const SizedBox(height: 10),
                Text(member.fullName,
                    style: const TextStyle(
                        fontSize:   20,
                        fontWeight: FontWeight.w800,
                        color:      AppColors.textPrimary)),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color:        AppColors.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(member.membershipNumber,
                          style: const TextStyle(
                              fontSize:   12,
                              color:      AppColors.primary,
                              fontWeight: FontWeight.w700)),
                    ),
                    if (member.gender != null) ...[
                      const SizedBox(width: 8),
                      Icon(
                        member.gender == 'male'
                            ? Icons.male_rounded
                            : Icons.female_rounded,
                        color: member.gender == 'male'
                            ? AppColors.accent
                            : Colors.pinkAccent,
                        size: 16,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Info Tab ──────────────────────────────────────────────────
  Widget _buildInfoTab(MemberModel member) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _infoCard('Contact', Icons.contact_phone_rounded, [
            _infoRow(Icons.phone_rounded,     'Phone',
                member.phone),
            if (member.alternatePhone != null)
              _infoRow(Icons.phone_outlined,  'Alt Phone',
                  member.alternatePhone!),
            if (member.email != null)
              _infoRow(Icons.email_rounded,   'Email',
                  member.email!),
            if (member.address != null)
              _infoRow(Icons.location_on_rounded, 'Address',
                  member.address!),
          ]),
          const SizedBox(height: 14),
          _infoCard('Personal', Icons.person_rounded, [
            if (member.birthDate != null)
              _infoRow(Icons.cake_rounded, 'Birth Date',
                  '${AppFormatters.formatDate(member.birthDate)} '
                  '(${DateHelpers.calculateAge(member.birthDate!)} years)'),
            _infoRow(Icons.calendar_today_rounded, 'Join Date',
                AppFormatters.formatDate(member.joinDate)),
            if (member.gender != null)
              _infoRow(Icons.wc_rounded, 'Gender',
                  AppFormatters.capitalize(member.gender!)),
          ]),
          if (member.emergencyContactName != null ||
              member.emergencyContactPhone != null) ...[
            const SizedBox(height: 14),
            _infoCard('Emergency Contact', Icons.emergency_rounded, [
              if (member.emergencyContactName != null)
                _infoRow(Icons.person_rounded, 'Name',
                    member.emergencyContactName!),
              if (member.emergencyContactPhone != null)
                _infoRow(Icons.phone_rounded, 'Phone',
                    member.emergencyContactPhone!),
            ]),
          ],
          if (member.medicalNotes != null) ...[
            const SizedBox(height: 14),
            _infoCard('Medical Notes', Icons.medical_information_rounded, [
              _infoRow(Icons.notes_rounded, 'Notes',
                  member.medicalNotes!),
            ]),
          ],
          const SizedBox(height: 20),
          if (_auth.canManageMembers)
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    label:    'Edit Member',
                    icon:     Icons.edit_rounded,
                    variant:  ButtonVariant.outlined,
                    onPressed: () async {
                      await Get.toNamed(AppRoutes.editMember,
                          arguments: member);
                      _ctrl.loadMemberDetails(_memberId!);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    label:    'New Plan',
                    icon:     Icons.add_rounded,
                    onPressed: () => Get.toNamed(
                        AppRoutes.addMembership,
                        arguments: {'memberId': member.id}),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // ── Memberships Tab ───────────────────────────────────────────
  Widget _buildMembershipsTab() {
    if (_loadingMemberships) {
      return const LoadingIndicator(message: 'Loading memberships...');
    }
    if (_memberships.isEmpty) {
      return const Center(
        child: Text('No memberships yet',
            style: TextStyle(color: AppColors.textSecondary)),
      );
    }
    return ListView.builder(
      padding:     const EdgeInsets.all(16),
      itemCount:   _memberships.length,
      itemBuilder: (_, i) => _membershipTile(_memberships[i]),
    );
  }

  Widget _membershipTile(Map<String, dynamic> ms) {
    final startDate = DateTime.tryParse(ms['start_date'] as String? ?? '');
    final endDate   = DateTime.tryParse(ms['end_date']   as String? ?? '');
    final isActive  = (ms['is_active'] as int? ?? 0) == 1;
    final isExpired = endDate != null && DateHelpers.isExpired(endDate);
    final typeName  = ms['type_name'] as String? ?? '';
    final price     = (ms['price_paid'] as num?)?.toDouble() ?? 0;

    Color statusColor;
    String statusLabel;
    if (!isActive) {
      statusColor = AppColors.statusSuspend;
      statusLabel = 'Cancelled';
    } else if (isExpired) {
      statusColor = AppColors.statusExpired;
      statusLabel = 'Expired';
    } else {
      statusColor = AppColors.statusActive;
      statusLabel = 'Active';
    }

    return Container(
      margin:   const EdgeInsets.only(bottom: 10),
      padding:  const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(typeName,
                  style: const TextStyle(
                      fontSize:   15,
                      fontWeight: FontWeight.w700,
                      color:      AppColors.textPrimary)),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color:        statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(statusLabel,
                    style: TextStyle(
                        fontSize:   11,
                        fontWeight: FontWeight.w700,
                        color:      statusColor)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _msInfoChip(Icons.calendar_today_rounded,
                  AppFormatters.formatDate(startDate)),
              const Text(' → ',
                  style: TextStyle(color: AppColors.textHint)),
              _msInfoChip(Icons.event_rounded,
                  AppFormatters.formatDate(endDate)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppFormatters.formatCurrency(price),
                  style: const TextStyle(
                      fontSize:   14,
                      fontWeight: FontWeight.w700,
                      color:      AppColors.primary)),
              if (endDate != null && !isExpired)
                Text(DateHelpers.expiryLabel(endDate),
                    style: TextStyle(
                        fontSize: 12, color: statusColor)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _msInfoChip(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 13, color: AppColors.textHint),
        const SizedBox(width: 4),
        Text(text,
            style: const TextStyle(
                fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }

  // ── Attendance Tab ────────────────────────────────────────────
  Widget _buildAttendanceTab() {
    if (_loadingAttendance) {
      return const LoadingIndicator(message: 'Loading attendance...');
    }
    if (_attendance.isEmpty) {
      return const Center(
        child: Text('No attendance records',
            style: TextStyle(color: AppColors.textSecondary)),
      );
    }
    return ListView.builder(
      padding:     const EdgeInsets.all(16),
      itemCount:   _attendance.length,
      itemBuilder: (_, i) => _attendanceTile(_attendance[i]),
    );
  }

  Widget _attendanceTile(Map<String, dynamic> att) {
    final checkIn  = DateTime.tryParse(
        att['check_in_time'] as String? ?? '');
    final checkOut = att['check_out_time'] != null
        ? DateTime.tryParse(att['check_out_time'] as String)
        : null;

    Duration? duration;
    if (checkIn != null && checkOut != null) {
      duration = checkOut.difference(checkIn);
    }

    return Container(
      margin:  const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: AppColors.surfaceBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color:        AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.login_rounded,
                color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  checkIn != null
                      ? AppFormatters.formatDateTime(checkIn)
                      : '—',
                  style: const TextStyle(
                      fontSize:   13,
                      fontWeight: FontWeight.w600,
                      color:      AppColors.textPrimary),
                ),
                if (checkOut != null)
                  Text('Check-out: ${AppFormatters.formatTime(checkOut)}',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          if (duration != null)
            Text(AppFormatters.formatDuration(duration),
                style: const TextStyle(
                    fontSize:   12,
                    fontWeight: FontWeight.w600,
                    color:      AppColors.accent)),
        ],
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────
  Widget _infoCard(String title, IconData icon, List<Widget> children) {
    return Container(
      width:   double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border:       Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: AppColors.primary, size: 16),
            const SizedBox(width: 8),
            Text(title,
                style: const TextStyle(
                    fontSize:   13,
                    fontWeight: FontWeight.w700,
                    color:      AppColors.textSecondary,
                    letterSpacing: 0.5)),
          ]),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.textHint),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textHint)),
                Text(value,
                    style: const TextStyle(
                        fontSize: 14, color: AppColors.textPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
