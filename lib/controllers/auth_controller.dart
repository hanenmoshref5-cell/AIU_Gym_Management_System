import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/user.dart';
import '../database/user_dao.dart';
import '../config/routes.dart';
import '../theme/app_colors.dart';

class AuthController extends GetxController {
  static AuthController get to => Get.find();

  final _dao = UserDao.instance;

  // ── State ─────────────────────────────────────────────────────
  final currentUser = Rxn<UserModel>();
  final isLoading = false.obs;
  final dashboardStats = <String, dynamic>{}.obs;
  final statsLoading = false.obs;

  // ── Getters ───────────────────────────────────────────────────
  bool get isLoggedIn => currentUser.value != null;
  bool get isAdmin => currentUser.value?.userType == 'admin';
  bool get isReceptionist => currentUser.value?.userType == 'receptionist';
  bool get isCoach => currentUser.value?.userType == 'coach';
  bool get canManageMembers => isAdmin || isReceptionist;

  // ── Login ─────────────────────────────────────────────────────
  Future<void> login(String username, String password) async {
    if (username.trim().isEmpty || password.isEmpty) {
      _showError('Please enter username and password');
      return;
    }

    isLoading.value = true;
    try {
      final user = await _dao.login(username.trim(), password);
      if (user == null) {
        _showError('Invalid username or password');
        return;
      }

      // Update last login
      await _dao.updateLastLogin(user.id!);
      currentUser.value = user;

      Get.offAllNamed(AppRoutes.dashboard);
    } catch (e) {
      _showError('An error occurred. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  // ── Logout ────────────────────────────────────────────────────
  void logout() {
    currentUser.value = null;
    dashboardStats.clear();
    Get.offAllNamed(AppRoutes.login);
  }

  // ── Change Password ───────────────────────────────────────────
  Future<bool> changePassword(String oldPass, String newPass) async {
    if (currentUser.value == null) return false;
    isLoading.value = true;
    try {
      final success = await _dao.changePassword(
        currentUser.value!.id!,
        oldPass,
        newPass,
      );
      if (success) {
        _showSuccess('Password changed successfully');
      } else {
        _showError('Current password is incorrect');
      }
      return success;
    } catch (e) {
      _showError('Failed to change password');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ── Load Dashboard Stats ──────────────────────────────────────
  Future<void> loadDashboardStats() async {
    Future.microtask(() => statsLoading.value = true);
    try {
      final stats = await _dao.getDashboardStats();
      dashboardStats.value = stats;
    } catch (e) {
      _showError('Failed to load dashboard data');
    } finally {
      statsLoading.value = false;
    }
  }

  // ── Helpers ───────────────────────────────────────────────────
  void _showError(String msg) => Get.snackbar(
        'Error',
        msg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error.withOpacity(0.92),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.error_rounded, color: Colors.white),
      );

  void _showSuccess(String msg) => Get.snackbar(
        'Success',
        msg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.success.withOpacity(0.92),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 2),
        icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
      );
}
