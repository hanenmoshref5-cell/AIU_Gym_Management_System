import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/attendance_controller.dart';
import '../../config/routes.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import '../../utils/date_helpers.dart';
import '../../widgets/custom_drawer.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/confirmation_dialog.dart';

class TrainingSessionsScreen extends StatefulWidget {
  const TrainingSessionsScreen({super.key});

  @override
  State<TrainingSessionsScreen> createState() => _TrainingSessionsScreenState();
}

class _TrainingSessionsScreenState extends State<TrainingSessionsScreen>
    with SingleTickerProviderStateMixin {
  late final AttendanceController _ctrl;
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _ctrl = Get.find<AttendanceController>();
    _ctrl.loadSessions();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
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
            Container(
              color: AppColors.surface,
              child: TabBar(
                controller: _tabCtrl,
                tabs: const [
                  Tab(text: 'All Sessions'),
                  Tab(text: 'Today'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabCtrl,
                children: [
                  _buildSessionList(false),
                  _buildSessionList(true),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Get.toNamed(AppRoutes.addTrainingSession);
          _ctrl.loadSessions();
        },
        icon: const Icon(Icons.add_rounded, color: Colors.black),
        label: const Text('Schedule Session',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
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
            child: Text('Training Sessions',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionList(bool todayOnly) {
    return Obx(() {
      if (_ctrl.isLoading.value) {
        return const LoadingIndicator(message: 'Loading sessions...');
      }

      var sessions = _ctrl.trainingSessions.toList();

      if (todayOnly) {
        sessions = sessions.where((s) {
          final date = DateTime.tryParse(s['session_date'] as String? ?? '');
          return date != null && DateHelpers.isToday(date);
        }).toList();
      }

      if (sessions.isEmpty) {
        return EmptyState(
          icon: Icons.fitness_center_rounded,
          title: todayOnly ? 'No Sessions Today' : 'No Sessions',
          subtitle: 'Schedule a training session to get started',
          actionLabel: 'Schedule Session',
          onAction: () => Get.toNamed(AppRoutes.addTrainingSession),
        );
      }

      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => _ctrl.loadSessions(),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          itemCount: sessions.length,
          itemBuilder: (_, i) => _sessionCard(sessions[i]),
        ),
      );
    });
  }

  Widget _sessionCard(Map<String, dynamic> s) {
    final coachName = s['coach_name'] as String? ?? '—';
    final memberName = s['member_name'] as String? ?? '—';
    final date = DateTime.tryParse(s['session_date'] as String? ?? '');
    final startTime = s['start_time'] as String?;
    final endTime = s['end_time'] as String?;
    final notes = s['notes'] as String?;
    final completed = (s['is_completed'] as int? ?? 0) == 1;
    final isToday = date != null && DateHelpers.isToday(date);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: completed
              ? AppColors.success.withOpacity(0.3)
              : isToday
                  ? AppColors.primary.withOpacity(0.4)
                  : AppColors.surfaceBorder,
          width: isToday ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: completed
                  ? AppColors.success.withOpacity(0.06)
                  : isToday
                      ? AppColors.primary.withOpacity(0.06)
                      : Colors.transparent,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: completed
                        ? AppColors.success.withOpacity(0.12)
                        : AppColors.accent.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    completed
                        ? Icons.check_circle_rounded
                        : Icons.fitness_center_rounded,
                    color: completed ? AppColors.success : AppColors.accent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(memberName,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary)),
                      Text('with $coachName',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                if (isToday && !completed)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('TODAY',
                        style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary)),
                  ),
                if (completed)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('DONE',
                        style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: AppColors.success)),
                  ),
              ],
            ),
          ),

          // Details
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Column(
              children: [
                Row(
                  children: [
                    _detail(Icons.calendar_today_rounded,
                        date != null ? AppFormatters.formatDate(date) : '—'),
                    if (startTime != null)
                      _detail(
                          Icons.access_time_rounded,
                          endTime != null
                              ? '$startTime → $endTime'
                              : startTime),
                  ],
                ),
                if (notes != null && notes.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.notes_rounded,
                          size: 13, color: AppColors.textHint),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(notes,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textSecondary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                ],

                // Actions
                if (!completed) ...[
                  const SizedBox(height: 10),
                  const Divider(color: AppColors.surfaceBorder),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              _ctrl.markSessionComplete(s['id'] as int),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.success.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: AppColors.success.withOpacity(0.3)),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.check_rounded,
                                    size: 14, color: AppColors.success),
                                SizedBox(width: 4),
                                Text('Mark Done',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.success,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () async {
                          final confirm = await ConfirmationDialog.show(
                            title: 'Delete Session',
                            message: 'Remove this training session?',
                          );
                          if (confirm) {
                            await _ctrl.deleteSession(s['id'] as int);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: AppColors.error.withOpacity(0.3)),
                          ),
                          child: const Icon(Icons.delete_rounded,
                              size: 16, color: AppColors.error),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detail(IconData icon, String text) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 13, color: AppColors.textHint),
          const SizedBox(width: 5),
          Flexible(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
