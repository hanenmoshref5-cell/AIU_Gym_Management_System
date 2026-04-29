import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mapfinallproject/database/attendance_dao.dart';
import '../../controllers/attendance_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../config/routes.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_drawer.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/confirmation_dialog.dart';

class CoachesListScreen extends StatefulWidget {
  const CoachesListScreen({super.key});

  @override
  State<CoachesListScreen> createState() => _CoachesListScreenState();
}

class _CoachesListScreenState extends State<CoachesListScreen> {
  final _auth = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      Get.find<AttendanceController>().loadCoaches();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const CustomDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildList()),
          ],
        ),
      ),
      floatingActionButton: _auth.isAdmin
          ? FloatingActionButton.extended(
              onPressed: () async {
                await Get.toNamed(AppRoutes.addCoach);
                Get.find<AttendanceController>().loadCoaches();
              },
              icon: const Icon(Icons.person_add_rounded, color: Colors.black),
              label: const Text('Add Coach',
                  style: TextStyle(
                      color: Colors.black, fontWeight: FontWeight.w700)),
              backgroundColor: AppColors.primary,
            )
          : null,
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.surfaceBorder)),
      ),
      child: Row(
        children: [
          Builder(
            builder: (ctx) => IconButton(
              icon:
                  const Icon(Icons.menu_rounded, color: AppColors.textPrimary),
              onPressed: () => Scaffold.of(ctx).openDrawer(),
            ),
          ),
          const Expanded(
            child: Text('Coaches',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary)),
          ),
          TextButton.icon(
            onPressed: () => Get.toNamed(AppRoutes.trainingSessions),
            icon: const Icon(Icons.fitness_center_rounded,
                color: AppColors.primary, size: 16),
            label: const Text('Sessions',
                style: TextStyle(fontSize: 13, color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    return Obx(() {
      final ctrl = Get.find<AttendanceController>();
      if (ctrl.isLoading.value) {
        return const LoadingIndicator(message: 'Loading coaches...');
      }
      final coaches = ctrl.coaches;
      if (coaches.isEmpty) {
        return EmptyState(
          icon: Icons.sports_rounded,
          title: 'No Coaches Yet',
          subtitle: 'Add your first coach to get started',
          actionLabel: _auth.isAdmin ? 'Add Coach' : null,
          onAction:
              _auth.isAdmin ? () => Get.toNamed(AppRoutes.addCoach) : null,
        );
      }
      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: ctrl.loadCoaches,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          itemCount: coaches.length,
          itemBuilder: (_, i) => _coachCard(coaches[i]),
        ),
      );
    });
  }

  Widget _coachCard(Map<String, dynamic> coach) {
    final name = coach['full_name'] as String? ?? '—';
    final specialization = coach['specialization'] as String? ?? 'General';
    final certification = coach['certification'] as String?;
    final salary = (coach['salary'] as num?)?.toDouble();
    final hireDate = coach['hire_date'] != null
        ? DateTime.tryParse(coach['hire_date'] as String)
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.accent.withOpacity(0.12),
                child: Text(AppFormatters.initials(name),
                    style: const TextStyle(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                        fontSize: 16)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary)),
                    Text(specialization,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.accent)),
                    if (coach['phone'] != null)
                      Row(children: [
                        const Icon(Icons.phone_rounded,
                            size: 11, color: AppColors.textHint),
                        const SizedBox(width: 4),
                        Text(coach['phone'] as String,
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.textSecondary)),
                      ]),
                  ],
                ),
              ),
              if (_auth.isAdmin)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded,
                      color: AppColors.textHint, size: 20),
                  color: AppColors.surfaceLight,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  onSelected: (v) async {
                    if (v == 'deactivate') {
                      final confirm = await ConfirmationDialog.show(
                        title: 'Deactivate Coach',
                        message: 'Remove $name from active coaches?',
                      );
                      if (confirm) {
                        final ctrl = Get.find<AttendanceController>();
                        await ctrl._dao
                            .toggleCoachActive(coach['id'] as int, false);
                        ctrl.loadCoaches();
                      }
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'deactivate',
                      child: Row(children: [
                        Icon(Icons.person_off_rounded,
                            size: 16, color: AppColors.error),
                        SizedBox(width: 8),
                        Text('Deactivate',
                            style: TextStyle(color: AppColors.error)),
                      ]),
                    ),
                  ],
                ),
            ],
          ),
          if (certification != null || salary != null || hireDate != null) ...[
            const SizedBox(height: 12),
            const Divider(color: AppColors.surfaceBorder),
            const SizedBox(height: 8),
            Row(
              children: [
                if (certification != null)
                  Expanded(
                    child: _infoChip(Icons.verified_rounded, certification,
                        AppColors.success),
                  ),
                if (salary != null)
                  _infoChip(Icons.attach_money_rounded,
                      AppFormatters.formatCurrency(salary), AppColors.primary),
                if (hireDate != null)
                  _infoChip(
                      Icons.calendar_today_rounded,
                      'Since ${AppFormatters.formatDate(hireDate)}',
                      AppColors.textHint),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(text,
              style: TextStyle(fontSize: 11, color: color),
              overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(width: 10),
      ],
    );
  }
}

// Extension to access dao
extension on AttendanceController {
  AttendanceDao get _dao => AttendanceDao.instance;
}
