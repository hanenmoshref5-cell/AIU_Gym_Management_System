import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mapfinallproject/database/database_helper.dart';
import '../models/attendance.dart';
import '../database/attendance_dao.dart';
import '../controllers/auth_controller.dart';
import '../theme/app_colors.dart';

class AttendanceController extends GetxController {
  static AttendanceController get to => Get.find();

  final _dao = AttendanceDao.instance;
  final _auth = Get.find<AuthController>();

  // ── State ─────────────────────────────────────────────────────
  final todayAttendance = <AttendanceModel>[].obs;
  final allAttendance = <AttendanceModel>[].obs;
  final attendanceStats = <String, dynamic>{}.obs;
  final coaches = <Map<String, dynamic>>[].obs;
  final trainingSessions = <Map<String, dynamic>>[].obs;
  final notifications = <Map<String, dynamic>>[].obs;

  final isLoading = false.obs;
  final isSaving = false.obs;
  final isCheckingIn = false.obs;

  // ── Last checked-in member info ───────────────────────────────
  final lastCheckedMember = Rxn<Map<String, dynamic>>();
  final lastAction = ''.obs; // 'check_in' | 'check_out'

  // ── Load Today ────────────────────────────────────────────────
  Future<void> loadTodayAttendance() async {
    Future.microtask(() => isLoading.value = true);
    try {
      todayAttendance.value = await _dao.getToday();
    } catch (e) {
      _showError('Failed to load attendance');
    } finally {
      isLoading.value = false;
    }
  }

  // ── Load All History ──────────────────────────────────────────
  Future<void> loadAllAttendance() async {
    Future.microtask(() => isLoading.value = true);
    try {
      allAttendance.value = await _dao.getAll(limit: 100);
    } catch (e) {
      _showError('Failed to load attendance history');
    } finally {
      isLoading.value = false;
    }
  }

  // ── Load Stats ────────────────────────────────────────────────
  Future<void> loadStats() async {
    try {
      attendanceStats.value = await _dao.getStats();
    } catch (_) {}
  }

  // ── Check In / Out by Membership Number ───────────────────────
  Future<void> processCheckInOut(String membershipNumber) async {
    if (membershipNumber.trim().isEmpty) {
      _showError('Please enter a membership number');
      return;
    }

    Future.microtask(() => isCheckingIn.value = true);
    lastCheckedMember.value = null;

    try {
      // 1. Find member
      final member =
          await _dao.getMemberByNumber(membershipNumber.trim().toUpperCase());
      if (member == null) {
        _showError('Member not found: $membershipNumber');
        return;
      }

      // 2. Check active membership
      final hasActive = await _dao.hasActiveMembership(member['id'] as int);
      if (!hasActive) {
        _showError('${member['full_name']} has no active membership!');
        lastCheckedMember.value = {
          ...member,
          'action': 'denied',
          'reason': 'No active membership',
        };
        return;
      }

      // 3. Check if already checked in today
      final activeCheckIn =
          await _dao.getTodayActiveCheckIn(member['id'] as int);

      if (activeCheckIn != null) {
        // ── Check Out ────────────────────────────────────────
        await _dao.checkOut(activeCheckIn.id!);
        lastAction.value = 'check_out';
        lastCheckedMember.value = {
          ...member,
          'action': 'check_out',
          'check_in_time': activeCheckIn.checkInTime.toIso8601String(),
          'check_out_time': DateTime.now().toIso8601String(),
        };
        _showSuccess('✅ ${member['full_name']} checked OUT successfully');
      } else {
        // ── Check In ─────────────────────────────────────────
        await _dao.checkIn(
          memberId: member['id'] as int,
          recordedBy: _auth.currentUser.value?.id ?? 1,
        );
        lastAction.value = 'check_in';
        lastCheckedMember.value = {
          ...member,
          'action': 'check_in',
          'check_in_time': DateTime.now().toIso8601String(),
        };
        _showSuccess('✅ ${member['full_name']} checked IN successfully');
      }

      await loadTodayAttendance();
      await loadStats();
    } catch (e) {
      _showError('Operation failed. Please try again.');
    } finally {
      isCheckingIn.value = false;
    }
  }

  // ── Load Coaches ──────────────────────────────────────────────
  Future<void> loadCoaches() async {
    Future.microtask(() => isLoading.value = true);
    try {
      coaches.value = await _dao.getAllCoaches();
    } catch (e) {
      _showError('Failed to load coaches');
    } finally {
      isLoading.value = false;
    }
  }

  // ── Add Coach ─────────────────────────────────────────────────
  Future<bool> addCoach({
    required String username,
    required String password,
    required String fullName,
    String? email,
    String? phone,
    String? specialization,
    DateTime? hireDate,
    double? salary,
    String? certification,
  }) async {
    Future.microtask(() => isSaving.value = true);
    try {
      // Insert user first
      final userId = await _dao._db.insert('users', {
        'username': username.trim(),
        'password': password,
        'full_name': fullName.trim(),
        'email': email?.trim(),
        'phone': phone?.trim(),
        'user_type': 'coach',
        'created_at': DateTime.now().toIso8601String(),
        'is_active': 1,
      });

      // Insert coach profile
      await _dao.insertCoach({
        'user_id': userId,
        'specialization': specialization?.trim(),
        'hire_date': hireDate != null ? _dateStr(hireDate) : null,
        'salary': salary,
        'certification': certification?.trim(),
        'is_active': 1,
      });

      await loadCoaches();
      _showSuccess('Coach added successfully');
      return true;
    } catch (e) {
      _showError('Failed to add coach. Username may already exist.');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // ── Load Training Sessions ────────────────────────────────────
  Future<void> loadSessions({bool todayOnly = false}) async {
    Future.microtask(() => isLoading.value = true);
    try {
      trainingSessions.value = todayOnly
          ? await _dao.getTodaySessions()
          : await _dao.getAllSessions();
    } catch (e) {
      _showError('Failed to load sessions');
    } finally {
      isLoading.value = false;
    }
  }

  // ── Add Session ───────────────────────────────────────────────
  Future<bool> addSession({
    required int coachId,
    required int memberId,
    required DateTime sessionDate,
    String? startTime,
    String? endTime,
    String? notes,
  }) async {
    Future.microtask(() => isSaving.value = true);
    try {
      await _dao.insertSession({
        'coach_id': coachId,
        'member_id': memberId,
        'session_date': _dateStr(sessionDate),
        'start_time': startTime,
        'end_time': endTime,
        'notes': notes,
        'is_completed': 0,
        'created_at': DateTime.now().toIso8601String(),
      });
      await loadSessions();
      _showSuccess('Training session scheduled');
      return true;
    } catch (e) {
      _showError('Failed to schedule session');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // ── Mark Session Complete ─────────────────────────────────────
  Future<void> markSessionComplete(int id) async {
    try {
      await _dao.markSessionComplete(id);
      await loadSessions();
      _showSuccess('Session marked as completed');
    } catch (e) {
      _showError('Failed to update session');
    }
  }

  // ── Delete Session ────────────────────────────────────────────
  Future<void> deleteSession(int id) async {
    try {
      await _dao.deleteSession(id);
      await loadSessions();
    } catch (e) {
      _showError('Failed to delete session');
    }
  }

  // ── Load Notifications ────────────────────────────────────────
  Future<void> loadNotifications() async {
    try {
      notifications.value = await _dao.getExpiringNotifications(days: 7);
    } catch (_) {}
  }

  // ── Helpers ───────────────────────────────────────────────────
  String _dateStr(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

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

// Extension to access private _db
extension on AttendanceDao {
  DatabaseHelper get _db => DatabaseHelper.instance;
}
