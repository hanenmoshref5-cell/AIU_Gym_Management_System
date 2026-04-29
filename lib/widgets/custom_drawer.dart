import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../config/routes.dart';
import '../controllers/auth_controller.dart';
import '../theme/app_colors.dart';
import '../utils/constants.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Drawer(
      backgroundColor: AppColors.surface,
      child: SafeArea(
        child: Column(
          children: [
            // ── Header ────────────────────────────────────────────
            _buildHeader(auth),
            const SizedBox(height: 8),
            const Divider(color: AppColors.surfaceBorder, height: 1),
            const SizedBox(height: 8),

            // ── Menu Items ────────────────────────────────────────
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _tile(Icons.dashboard_rounded,   'Dashboard',
                      AppRoutes.dashboard),
                  _tile(Icons.people_rounded,      'Members',
                      AppRoutes.membersList),
                  _tile(Icons.card_membership_rounded, 'Memberships',
                      AppRoutes.membershipsList),
                  _tile(Icons.payment_rounded,     'Payments',
                      AppRoutes.paymentsList),
                  _tile(Icons.how_to_reg_rounded,  'Attendance',
                      AppRoutes.checkInOut),
                  _tile(Icons.history_rounded,     'Attendance History',
                      AppRoutes.attendanceHistory),

                  // ── Admin only ────────────────────────────────
                  Obx(() {
                    if (!auth.isAdmin) return const SizedBox.shrink();
                    return Column(
                      children: [
                        const Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 4, vertical: 10),
                          child: Row(children: [
                            Text('ADMIN',
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textHint,
                                    letterSpacing: 1.5)),
                          ]),
                        ),
                        _tile(Icons.sports_rounded, 'Coaches',
                            AppRoutes.coachesList),
                        _tile(Icons.fitness_center_rounded,
                            'Training Sessions', AppRoutes.trainingSessions),
                      ],
                    );
                  }),

                  const Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                    child: Row(children: [
                      Text('TOOLS',
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textHint,
                              letterSpacing: 1.5)),
                    ]),
                  ),
                  _tile(Icons.search_rounded, 'Advanced Search',
                      AppRoutes.advancedSearch),
                ],
              ),
            ),

            const Divider(color: AppColors.surfaceBorder, height: 1),

            // ── Bottom Actions ────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  ListTile(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    leading: const Icon(Icons.lock_reset_rounded,
                        color: AppColors.textSecondary, size: 20),
                    title: const Text('Change Password',
                        style: TextStyle(
                            fontSize: 14, color: AppColors.textPrimary)),
                    onTap: () {
                      Get.back();
                      Get.toNamed(AppRoutes.changePassword);
                    },
                  ),
                  ListTile(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    leading: const Icon(Icons.logout_rounded,
                        color: AppColors.error, size: 20),
                    title: const Text('Logout',
                        style:
                            TextStyle(fontSize: 14, color: AppColors.error)),
                    onTap: () {
                      Get.back();
                      auth.logout();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────
  Widget _buildHeader(AuthController auth) {
    return Obx(() {
      final user = auth.currentUser.value;
      return Container(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primary.withOpacity(0.15),
              child: Text(
                user?.fullName.isNotEmpty == true
                    ? user!.fullName[0].toUpperCase()
                    : 'U',
                style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 18),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user?.fullName ?? '',
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary),
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _roleLabel(user?.userType ?? ''),
                      style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  // ── Tile ──────────────────────────────────────────────────────
  Widget _tile(IconData icon, String label, String route) {
    final isCurrent = Get.currentRoute == route;
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      child: ListTile(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)),
        tileColor: isCurrent
            ? AppColors.primary.withOpacity(0.1)
            : Colors.transparent,
        leading: Icon(icon,
            size: 20,
            color: isCurrent ? AppColors.primary : AppColors.textSecondary),
        title: Text(label,
            style: TextStyle(
                fontSize: 14,
                fontWeight:
                    isCurrent ? FontWeight.w600 : FontWeight.w400,
                color: isCurrent
                    ? AppColors.primary
                    : AppColors.textPrimary)),
        onTap: () {
          Get.back();
          if (!isCurrent) Get.toNamed(route);
        },
      ),
    );
  }

  String _roleLabel(String type) {
    switch (type) {
      case AppConstants.userAdmin:        return 'Administrator';
      case AppConstants.userReceptionist: return 'Receptionist';
      case AppConstants.userCoach:        return 'Coach';
      default:                            return type;
    }
  }
}
