import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mapfinallproject/models/member.dart';
import '../../controllers/member_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../config/routes.dart';
import '../../theme/app_colors.dart';
import '../../utils/date_helpers.dart';
import '../../widgets/custom_drawer.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../widgets/member_card.dart';

class MembersListScreen extends StatefulWidget {
  const MembersListScreen({super.key});

  @override
  State<MembersListScreen> createState() => _MembersListScreenState();
}

class _MembersListScreenState extends State<MembersListScreen> {
  late final MemberController _ctrl;
  final _searchCtr = TextEditingController();
  final _auth      = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<MemberController>()) {
      Get.put(MemberController());
    }
    _ctrl = Get.find<MemberController>();
    _ctrl.loadMembers();
  }

  @override
  void dispose() {
    _searchCtr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const CustomDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            _buildFilterChips(),
            const SizedBox(height: 4),
            Expanded(child: _buildList()),
          ],
        ),
      ),
      floatingActionButton: _auth.canManageMembers
          ? FloatingActionButton.extended(
              onPressed: () async {
                await Get.toNamed(AppRoutes.addMember);
                _ctrl.loadMembers();
              },
              icon:  const Icon(Icons.person_add_rounded, color: Colors.black),
              label: const Text('Add Member',
                  style: TextStyle(
                      color: Colors.black, fontWeight: FontWeight.w700)),
              backgroundColor: AppColors.primary,
            )
          : null,
    );
  }

  // ── Header ────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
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
            child: Text('Members',
                style: TextStyle(
                    fontSize:   20,
                    fontWeight: FontWeight.w800,
                    color:      AppColors.textPrimary)),
          ),
          Obx(() => Text(
                '${_ctrl.filteredMembers.length} members',
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSecondary),
              )),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  // ── Search Bar ────────────────────────────────────────────────
  Widget _buildSearchBar() {
    return Container(
      color:   AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller:   _searchCtr,
        onChanged:    _ctrl.onSearchChanged,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText:    'Search by name, phone, email...',
          prefixIcon:  const Icon(Icons.search_rounded, size: 20),
          suffixIcon: Obx(() => _ctrl.searchQuery.value.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  onPressed: () {
                    _searchCtr.clear();
                    _ctrl.onSearchChanged('');
                  },
                )
              : const SizedBox.shrink()),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        ),
      ),
    );
  }

  // ── Filter Chips ──────────────────────────────────────────────
  Widget _buildFilterChips() {
    return Container(
      color:   AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Obx(() {
        final filters = [
          ('all',     'All'),
          ('active',  'Active'),
          ('expired', 'Expired'),
        ];
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: filters.map((f) {
              final isSelected = _ctrl.filterStatus.value == f.$1;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => _ctrl.onFilterChanged(f.$1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.surfaceBorder,
                      ),
                    ),
                    child: Text(f.$2,
                        style: TextStyle(
                            fontSize:   13,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.black
                                : AppColors.textSecondary)),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }),
    );
  }

  // ── List ──────────────────────────────────────────────────────
  Widget _buildList() {
    return Obx(() {
      if (_ctrl.isLoading.value) {
        return const LoadingIndicator(message: 'Loading members...');
      }

      final list = _ctrl.filteredMembers;

      if (list.isEmpty) {
        return EmptyState(
          icon:        Icons.people_outline_rounded,
          title:       'No Members Found',
          subtitle:    _ctrl.searchQuery.value.isNotEmpty
              ? 'Try a different search term'
              : 'Add your first member to get started',
          actionLabel: _auth.canManageMembers ? 'Add Member' : null,
          onAction:    _auth.canManageMembers
              ? () => Get.toNamed(AppRoutes.addMember)
              : null,
        );
      }

      return ListView.builder(
        padding:     const EdgeInsets.fromLTRB(16, 8, 16, 100),
        itemCount:   list.length,
        itemBuilder: (_, i) {
          final item         = list[i];
          final status       = item['membership_status'] as String? ?? 'no_membership';
          final endDateStr   = item['membership_end_date'] as String?;
          final endDate      = endDateStr != null
              ? DateTime.tryParse(endDateStr)
              : null;

          Color statusColor;
          String statusLabel;
          switch (status) {
            case 'active':
              statusColor  = AppColors.statusActive;
              statusLabel  = 'Active';
            case 'expired':
              statusColor  = AppColors.statusExpired;
              statusLabel  = 'Expired';
            default:
              statusColor  = AppColors.statusSuspend;
              statusLabel  = 'No Plan';
          }

          // Expiring soon badge
          if (status == 'active' && endDate != null &&
              DateHelpers.isExpiringSoon(endDate)) {
            statusColor  = AppColors.warning;
            statusLabel  = 'Expiring';
          }

          // Build a MemberModel from the map for the card
          final member = _memberFromMap(item);

          return MemberCard(
            member:      member,
            statusLabel: statusLabel,
            statusColor: statusColor,
            onTap: () async {
              await Get.toNamed(AppRoutes.memberDetails,
                  arguments: member.id);
              _ctrl.loadMembers();
            },
            onEdit: _auth.canManageMembers
                ? () async {
                    await Get.toNamed(AppRoutes.editMember,
                        arguments: member);
                    _ctrl.loadMembers();
                  }
                : null,
            onDelete: _auth.isAdmin
                ? () async {
                    final confirm = await ConfirmationDialog.show(
                      title:   'Delete Member',
                      message:
                          'Are you sure you want to remove ${member.fullName}? This action cannot be undone.',
                    );
                    if (confirm) {
                      await _ctrl.deleteMember(member.id!);
                    }
                  }
                : null,
          );
        },
      );
    });
  }

  // Build member model from joined map
  MemberModel _memberFromMap(Map<String, dynamic> map) {
    return MemberModel(
      id:               map['id'] as int?,
      membershipNumber: map['membership_number'] as String,
      fullName:         map['full_name'] as String,
      phone:            map['phone'] as String,
      alternatePhone:   map['alternate_phone'] as String?,
      email:            map['email'] as String?,
      birthDate:        map['birth_date'] != null
          ? DateTime.tryParse(map['birth_date'] as String)
          : null,
      gender:           map['gender'] as String?,
      address:          map['address'] as String?,
      emergencyContactName:  map['emergency_contact_name'] as String?,
      emergencyContactPhone: map['emergency_contact_phone'] as String?,
      medicalNotes:     map['medical_notes'] as String?,
      photoPath:        map['photo_path'] as String?,
      joinDate:         DateTime.parse(map['join_date'] as String),
      createdBy:        map['created_by'] as int?,
      createdAt:        DateTime.parse(map['created_at'] as String),
      isActive:         (map['is_active'] as int? ?? 1) == 1,
    );
  }
}
