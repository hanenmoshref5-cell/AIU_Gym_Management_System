import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/membership.dart';
import '../models/membership_type.dart';
import '../models/payment.dart';
import '../database/membership_dao.dart';
import '../database/payment_dao.dart';
import '../controllers/auth_controller.dart';
import '../theme/app_colors.dart';
import '../utils/date_helpers.dart';

class MembershipController extends GetxController {
  static MembershipController get to => Get.find();

  final _msDao = MembershipDao.instance;
  final _payDao = PaymentDao.instance;
  final _auth = Get.find<AuthController>();

  // ── State ─────────────────────────────────────────────────────
  final memberships = <MembershipModel>[].obs;
  final membershipTypes = <MembershipTypeModel>[].obs;
  final payments = <PaymentModel>[].obs;
  final financialReport = <String, dynamic>{}.obs;

  final isLoading = false.obs;
  final isSaving = false.obs;
  final reportLoading = false.obs;

  // Selected for forms
  final selectedType = Rxn<MembershipTypeModel>();

  @override
  void onInit() {
    super.onInit();
    // Don't load data here - let screens request it to avoid build conflicts
  }

  // ── Load All ──────────────────────────────────────────────────
  Future<void> loadMemberships() async {
    if (isLoading.value) return;

    Future.microtask(() => isLoading.value = true);

    try {
      memberships.value = await _msDao.getAll();
    } catch (e) {
      _showError('Failed to load memberships');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadTypes() async {
    try {
      final types = await _msDao.getAllTypes();
      membershipTypes.value = types;
    } catch (e) {
      _showError('Failed to load membership types');
    }
  }

  Future<void> loadPayments() async {
    if (isLoading.value) return;

    Future.microtask(() => isLoading.value = true);

    try {
      payments.value = await _payDao.getAll();
    } catch (e) {
      _showError('Failed to load payments');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadFinancialReport() async {
    Future.microtask(() => reportLoading.value = true);

    try {
      final report = await _msDao.getFinancialReport();
      financialReport.value = report;
    } catch (e) {
      _showError('Failed to load financial report');
    } finally {
      reportLoading.value = false;
    }
  }

  // ── Get Member's Memberships ──────────────────────────────────
  Future<List<MembershipModel>> getMemberMemberships(int memberId) async {
    return _msDao.getByMember(memberId);
  }

  // ── Get Active Membership ─────────────────────────────────────
  Future<MembershipModel?> getActiveMembership(int memberId) async {
    return _msDao.getActiveMembership(memberId);
  }

  // ── Add Membership ────────────────────────────────────────────
  Future<bool> addMembership({
    required int memberId,
    required int membershipTypeId,
    required DateTime startDate,
    required double pricePaid,
    required String paymentMethod,
    required String paymentStatus,
    double discountPercentage = 0,
    String? discountReason,
    double remainingAmount = 0,
    String? notes,
  }) async {
    isSaving.value = true;
    try {
      // Get type for duration
      final type = await _msDao.getTypeById(membershipTypeId);
      if (type == null) {
        _showError('Invalid membership type');
        return false;
      }

      final endDate =
          DateHelpers.calculateEndDate(startDate, type.durationDays);

      final membership = MembershipModel(
        memberId: memberId,
        membershipTypeId: membershipTypeId,
        startDate: startDate,
        endDate: endDate,
        pricePaid: pricePaid,
        discountPercentage: discountPercentage,
        discountReason: discountReason,
        paymentStatus: paymentStatus,
        remainingAmount: remainingAmount,
        notes: notes,
        createdBy: _auth.currentUser.value?.id,
        createdAt: DateTime.now(),
      );

      final msId = await _msDao.insert(membership);

      // Record payment if paid or partial
      if (pricePaid > 0) {
        final payment = PaymentModel(
          membershipId: msId,
          amount: pricePaid,
          paymentDate: DateTime.now(),
          paymentMethod: paymentMethod,
          notes: notes,
          createdBy: _auth.currentUser.value?.id,
          createdAt: DateTime.now(),
        );
        await _payDao.insert(payment);
      }

      await loadMemberships();
      _showSuccess('Membership added successfully');
      return true;
    } catch (e) {
      _showError('Failed to add membership');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // ── Renew Membership ──────────────────────────────────────────
  Future<bool> renewMembership({
    required int memberId,
    required int membershipTypeId,
    required DateTime startDate,
    required double pricePaid,
    required String paymentMethod,
    required String paymentStatus,
    double remainingAmount = 0,
    String? notes,
  }) async {
    isSaving.value = true;
    try {
      final type = await _msDao.getTypeById(membershipTypeId);
      if (type == null) {
        _showError('Invalid membership type');
        return false;
      }

      final endDate =
          DateHelpers.calculateEndDate(startDate, type.durationDays);

      final msId = await _msDao.renew(
        memberId: memberId,
        membershipTypeId: membershipTypeId,
        newStartDate: startDate,
        newEndDate: endDate,
        pricePaid: pricePaid,
        paymentStatus: paymentStatus,
        remainingAmount: remainingAmount,
        createdBy: _auth.currentUser.value?.id ?? 1,
        notes: notes,
      );

      // Record payment
      if (pricePaid > 0) {
        await _payDao.insert(PaymentModel(
          membershipId: msId,
          amount: pricePaid,
          paymentDate: DateTime.now(),
          paymentMethod: paymentMethod,
          createdBy: _auth.currentUser.value?.id,
          createdAt: DateTime.now(),
        ));
      }

      await loadMemberships();
      _showSuccess('Membership renewed successfully');
      return true;
    } catch (e) {
      _showError('Failed to renew membership');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // ── Cancel Membership ─────────────────────────────────────────
  Future<bool> cancelMembership(int id, String reason) async {
    isSaving.value = true;
    try {
      await _msDao.cancel(id, reason);
      await loadMemberships();
      _showSuccess('Membership cancelled');
      return true;
    } catch (e) {
      _showError('Failed to cancel membership');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // ── Add Payment ───────────────────────────────────────────────
  Future<bool> addPayment({
    required int membershipId,
    required double amount,
    required String paymentMethod,
    String? notes,
  }) async {
    isSaving.value = true;
    try {
      final payment = PaymentModel(
        membershipId: membershipId,
        amount: amount,
        paymentDate: DateTime.now(),
        paymentMethod: paymentMethod,
        notes: notes,
        createdBy: _auth.currentUser.value?.id,
        createdAt: DateTime.now(),
      );
      await _payDao.insert(payment);
      await loadPayments();
      _showSuccess('Payment recorded successfully');
      return true;
    } catch (e) {
      _showError('Failed to record payment');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // ── Get Payment by ID ─────────────────────────────────────────
  Future<PaymentModel?> getPaymentById(int id) async {
    return _payDao.getById(id);
  }

  // ── Expiring Soon ─────────────────────────────────────────────
  Future<List<MembershipModel>> getExpiringSoon({int days = 7}) async {
    return _msDao.getExpiringSoon(days: days);
  }

  // ── Calculate Price with Discount ────────────────────────────
  double calculateFinalPrice(double originalPrice, double discountPct) {
    return originalPrice * (1 - discountPct / 100);
  }

  // ── Snackbar Helpers ──────────────────────────────────────────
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
