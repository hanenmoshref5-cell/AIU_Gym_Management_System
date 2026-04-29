import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../models/member.dart';
import '../database/member_dao.dart';
import '../theme/app_colors.dart';

class MemberController extends GetxController {
  static MemberController get to => Get.find();
  final _dao = MemberDao.instance;

  // ── State ─────────────────────────────────────────────────────
  final members = <Map<String, dynamic>>[].obs;
  final filteredMembers = <Map<String, dynamic>>[].obs;
  final selectedMember = Rxn<MemberModel>();
  final isLoading = false.obs;
  final isSaving = false.obs;
  final searchQuery = ''.obs;
  final filterStatus = 'all'.obs; // all | active | expired

  // ── Search results (advanced) ─────────────────────────────────
  final searchResults = <MemberModel>[].obs;
  final isSearching = false.obs;

  // ── Load All Members ──────────────────────────────────────────
  Future<void> loadMembers() async {
    Future.microtask(() => isLoading.value = true);
    try {
      final data = await _dao.getMembersWithStatus();
      members.value = data;
      _applyFilter();
    } catch (e) {
      _showError('Failed to load members');
    } finally {
      isLoading.value = false;
    }
  }

  // ── Apply Filter + Search ─────────────────────────────────────
  void _applyFilter() {
    var list = members.toList();

    // Filter by status
    if (filterStatus.value != 'all') {
      list = list
          .where((m) => m['membership_status'] == filterStatus.value)
          .toList();
    }

    // Filter by search query
    final q = searchQuery.value.toLowerCase().trim();
    if (q.isNotEmpty) {
      list = list.where((m) {
        final name = (m['full_name'] as String? ?? '').toLowerCase();
        final phone = (m['phone'] as String? ?? '').toLowerCase();
        final email = (m['email'] as String? ?? '').toLowerCase();
        final number = (m['membership_number'] as String? ?? '').toLowerCase();
        return name.contains(q) ||
            phone.contains(q) ||
            email.contains(q) ||
            number.contains(q);
      }).toList();
    }

    filteredMembers.value = list;
  }

  void onSearchChanged(String q) {
    searchQuery.value = q;
    _applyFilter();
  }

  void onFilterChanged(String status) {
    filterStatus.value = status;
    _applyFilter();
  }

  // ── Load Member Details ───────────────────────────────────────
  Future<void> loadMemberDetails(int id) async {
    Future.microtask(() => isLoading.value = true);
    try {
      final member = await _dao.getById(id);
      selectedMember.value = member;
    } catch (e) {
      _showError('Failed to load member details');
    } finally {
      isLoading.value = false;
    }
  }

  // ── Add Member ────────────────────────────────────────────────
  Future<bool> addMember(MemberModel member) async {
    isSaving.value = true;
    try {
      // Validate unique membership number
      final numExists =
          await _dao.membershipNumberExists(member.membershipNumber);
      if (numExists) {
        _showError('Membership number already exists');
        return false;
      }

      // Validate unique phone
      final phoneExists = await _dao.phoneExists(member.phone);
      if (phoneExists) {
        _showError('Phone number already registered');
        return false;
      }

      await _dao.insert(member);
      await loadMembers();
      _showSuccess('Member added successfully');
      return true;
    } catch (e) {
      _showError('Failed to add member');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // ── Update Member ─────────────────────────────────────────────
  Future<bool> updateMember(MemberModel member) async {
    isSaving.value = true;
    try {
      // Validate unique membership number (exclude self)
      final numExists = await _dao.membershipNumberExists(
          member.membershipNumber,
          excludeId: member.id);
      if (numExists) {
        _showError('Membership number already exists');
        return false;
      }

      // Validate unique phone (exclude self)
      final phoneExists =
          await _dao.phoneExists(member.phone, excludeId: member.id);
      if (phoneExists) {
        _showError('Phone number already registered');
        return false;
      }

      await _dao.update(member);
      await loadMembers();
      selectedMember.value = member;
      _showSuccess('Member updated successfully');
      return true;
    } catch (e) {
      _showError('Failed to update member');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // ── Delete Member ─────────────────────────────────────────────
  Future<bool> deleteMember(int id) async {
    try {
      await _dao.delete(id);
      await loadMembers();
      _showSuccess('Member removed successfully');
      return true;
    } catch (e) {
      _showError('Failed to delete member');
      return false;
    }
  }

  // ── Pick Image ────────────────────────────────────────────────
  Future<String?> pickImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 800,
      );
      if (picked == null) return null;

      // Save to app documents directory
      final appDir = await getApplicationDocumentsDirectory();
      final imgDir = Directory('${appDir.path}/member_photos');
      if (!await imgDir.exists()) await imgDir.create(recursive: true);

      final fileName = 'member_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedPath = p.join(imgDir.path, fileName);
      await File(picked.path).copy(savedPath);

      return savedPath;
    } catch (e) {
      _showError('Failed to pick image');
      return null;
    }
  }

  // ── Take Photo ────────────────────────────────────────────────
  Future<String?> takePhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 800,
      );
      if (picked == null) return null;

      final appDir = await getApplicationDocumentsDirectory();
      final imgDir = Directory('${appDir.path}/member_photos');
      if (!await imgDir.exists()) await imgDir.create(recursive: true);

      final fileName = 'member_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedPath = p.join(imgDir.path, fileName);
      await File(picked.path).copy(savedPath);

      return savedPath;
    } catch (e) {
      _showError('Failed to take photo');
      return null;
    }
  }

  // ── Generate Membership Number ────────────────────────────────
  Future<String> generateMembershipNumber() async {
    return _dao.generateMembershipNumber();
  }

  // ── Advanced Search ───────────────────────────────────────────
  Future<void> advancedSearch({
    String? name,
    String? phone,
    String? email,
    String? status,
    String? membershipType,
    DateTime? expiryBefore,
    DateTime? expiryAfter,
    String? gender,
  }) async {
    Future.microtask(() => isSearching.value = true);
    try {
      final results = await _dao.advancedSearch(
        nameQuery: name,
        phoneQuery: phone,
        emailQuery: email,
        membershipStatus: status,
        membershipType: membershipType,
        expiryBefore: expiryBefore,
        expiryAfter: expiryAfter,
        gender: gender,
      );
      searchResults.value = results;
    } catch (e) {
      _showError('Search failed');
    } finally {
      isSearching.value = false;
    }
  }

  void clearSearch() => searchResults.clear();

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
