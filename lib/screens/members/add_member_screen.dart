import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/member_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../models/member.dart';
import '../../theme/app_colors.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_button.dart';

class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({super.key});

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  late final MemberController _ctrl;
  final _auth = Get.find<AuthController>();

  // Controllers
  final _memberNumCtr = TextEditingController();
  final _fullNameCtr = TextEditingController();
  final _phoneCtr = TextEditingController();
  final _altPhoneCtr = TextEditingController();
  final _emailCtr = TextEditingController();
  final _addressCtr = TextEditingController();
  final _emergNameCtr = TextEditingController();
  final _emergPhoneCtr = TextEditingController();
  final _medicalCtr = TextEditingController();

  // State
  String? _selectedGender;
  DateTime? _birthDate;
  DateTime _joinDate = DateTime.now();
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<MemberController>()) {
      Get.put(MemberController());
    }
    _ctrl = Get.find<MemberController>();
    _loadMembershipNumber();
  }

  Future<void> _loadMembershipNumber() async {
    final num = await _ctrl.generateMembershipNumber();
    _memberNumCtr.text = num;
  }

  @override
  void dispose() {
    _memberNumCtr.dispose();
    _fullNameCtr.dispose();
    _phoneCtr.dispose();
    _altPhoneCtr.dispose();
    _emailCtr.dispose();
    _addressCtr.dispose();
    _emergNameCtr.dispose();
    _emergPhoneCtr.dispose();
    _medicalCtr.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final choice = await _showImageSourceDialog();
    if (choice == null) return;
    final path =
        choice == 'gallery' ? await _ctrl.pickImage() : await _ctrl.takePhoto();
    if (path != null) setState(() => _photoPath = path);
  }

  Future<String?> _showImageSourceDialog() async {
    return showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surfaceBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded,
                  color: AppColors.primary),
              title: const Text('Choose from Gallery'),
              onTap: () => Get.back(result: 'gallery'),
            ),
            ListTile(
              leading:
                  const Icon(Icons.camera_alt_rounded, color: AppColors.accent),
              title: const Text('Take a Photo'),
              onTap: () => Get.back(result: 'camera'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _birthDate ?? DateTime.now().subtract(const Duration(days: 365 * 20)),
      firstDate: DateTime(1940),
      lastDate: DateTime.now()
          .subtract(const Duration(days: 365 * AppConstants.minAge)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary,
            onPrimary: Colors.black,
            surface: AppColors.surface,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _pickJoinDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _joinDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary,
            onPrimary: Colors.black,
            surface: AppColors.surface,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _joinDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // Validate birth date
    if (_birthDate != null) {
      final err = AppValidators.birthDate(_birthDate);
      if (err != null) {
        Get.snackbar('Validation Error', err,
            backgroundColor: AppColors.error.withOpacity(0.9),
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
            margin: const EdgeInsets.all(16));
        return;
      }
    }

    final member = MemberModel(
      membershipNumber: _memberNumCtr.text.trim(),
      fullName: _fullNameCtr.text.trim(),
      phone: _phoneCtr.text.trim(),
      alternatePhone:
          _altPhoneCtr.text.trim().isEmpty ? null : _altPhoneCtr.text.trim(),
      email: _emailCtr.text.trim().isEmpty ? null : _emailCtr.text.trim(),
      birthDate: _birthDate,
      gender: _selectedGender,
      address: _addressCtr.text.trim().isEmpty ? null : _addressCtr.text.trim(),
      emergencyContactName:
          _emergNameCtr.text.trim().isEmpty ? null : _emergNameCtr.text.trim(),
      emergencyContactPhone: _emergPhoneCtr.text.trim().isEmpty
          ? null
          : _emergPhoneCtr.text.trim(),
      medicalNotes:
          _medicalCtr.text.trim().isEmpty ? null : _medicalCtr.text.trim(),
      photoPath: _photoPath,
      joinDate: _joinDate,
      createdBy: _auth.currentUser.value?.id,
      createdAt: DateTime.now(),
    );

    final success = await _ctrl.addMember(member);
    if (success) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Add New Member'),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Photo ────────────────────────────────────────
              _buildPhotoSection(),
              const SizedBox(height: 28),

              // ── Personal Info ────────────────────────────────
              _sectionTitle('Personal Information', Icons.person_rounded),
              const SizedBox(height: 14),
              _buildTextField(
                  _memberNumCtr, 'Membership Number *', Icons.badge_rounded,
                  validator: AppValidators.membershipNumber),
              const SizedBox(height: 12),
              _buildTextField(_fullNameCtr, 'Full Name *', Icons.person_rounded,
                  validator: AppValidators.fullName),
              const SizedBox(height: 12),
              _buildGenderRow(),
              const SizedBox(height: 12),
              _buildDateRow(
                  'Birth Date (optional)', _birthDate, _pickBirthDate),
              const SizedBox(height: 28),

              // ── Contact ──────────────────────────────────────
              _sectionTitle('Contact Information', Icons.contact_phone_rounded),
              const SizedBox(height: 14),
              _buildTextField(_phoneCtr, 'Phone Number *', Icons.phone_rounded,
                  keyboardType: TextInputType.phone,
                  validator: AppValidators.phone),
              const SizedBox(height: 12),
              _buildTextField(
                  _altPhoneCtr, 'Alternate Phone', Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: AppValidators.optionalPhone),
              const SizedBox(height: 12),
              _buildTextField(_emailCtr, 'Email Address', Icons.email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: AppValidators.email),
              const SizedBox(height: 12),
              _buildTextField(_addressCtr, 'Address', Icons.location_on_rounded,
                  maxLines: 2),
              const SizedBox(height: 28),

              // ── Membership ───────────────────────────────────
              _sectionTitle('Membership Info', Icons.card_membership_rounded),
              const SizedBox(height: 14),
              _buildDateRow('Join Date *', _joinDate, _pickJoinDate,
                  required: true),
              const SizedBox(height: 28),

              // ── Emergency ────────────────────────────────────
              _sectionTitle('Emergency Contact', Icons.emergency_rounded),
              const SizedBox(height: 14),
              _buildTextField(
                  _emergNameCtr, 'Contact Name', Icons.person_outline_rounded),
              const SizedBox(height: 12),
              _buildTextField(
                  _emergPhoneCtr, 'Contact Phone', Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: AppValidators.optionalPhone),
              const SizedBox(height: 28),

              // ── Medical ──────────────────────────────────────
              _sectionTitle('Medical Notes', Icons.medical_information_rounded),
              const SizedBox(height: 14),
              _buildTextField(
                  _medicalCtr, 'Medical notes (optional)', Icons.notes_rounded,
                  maxLines: 3),
              const SizedBox(height: 32),

              // ── Submit ───────────────────────────────────────
              Obx(() => CustomButton(
                    label: 'Add Member',
                    icon: Icons.person_add_rounded,
                    isLoading: _ctrl.isSaving.value,
                    onPressed: _submit,
                  )),
              const SizedBox(height: 12),
              CustomButton(
                label: 'Cancel',
                variant: ButtonVariant.ghost,
                onPressed: Get.back,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ── Photo Section ─────────────────────────────────────────────
  Widget _buildPhotoSection() {
    return Center(
      child: GestureDetector(
        onTap: _pickImage,
        child: Stack(
          children: [
            CircleAvatar(
              radius: 52,
              backgroundColor: AppColors.surfaceLight,
              backgroundImage:
                  _photoPath != null ? FileImage(File(_photoPath!)) : null,
              child: _photoPath == null
                  ? const Icon(Icons.person_rounded,
                      size: 50, color: AppColors.textHint)
                  : null,
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 2),
                ),
                child: const Icon(Icons.camera_alt_rounded,
                    size: 16, color: Colors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Gender Row ────────────────────────────────────────────────
  Widget _buildGenderRow() {
    return Row(
      children: [
        Expanded(
            child: _genderBtn(
                'male', 'Male', Icons.male_rounded, AppColors.accent)),
        const SizedBox(width: 12),
        Expanded(
            child: _genderBtn(
                'female', 'Female', Icons.female_rounded, Colors.pinkAccent)),
      ],
    );
  }

  Widget _genderBtn(String value, String label, IconData icon, Color color) {
    final selected = _selectedGender == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedGender = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.12) : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: selected ? color : AppColors.surfaceBorder, width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? color : AppColors.textHint, size: 20),
            const SizedBox(width: 8),
            Text(label,
                style: TextStyle(
                    color: selected ? color : AppColors.textSecondary,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  // ── Date Row ──────────────────────────────────────────────────
  Widget _buildDateRow(String label, DateTime? date, VoidCallback onTap,
      {bool required = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_rounded,
                color: AppColors.textSecondary, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textHint)),
                  const SizedBox(height: 2),
                  Text(
                    date != null
                        ? AppFormatters.formatDate(date)
                        : 'Select date',
                    style: TextStyle(
                        fontSize: 15,
                        color: date != null
                            ? AppColors.textPrimary
                            : AppColors.textHint),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_drop_down_rounded,
                color: AppColors.textHint),
          ],
        ),
      ),
    );
  }

  // ── Text Field ────────────────────────────────────────────────
  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
      ),
    );
  }

  // ── Section Title ─────────────────────────────────────────────
  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 18),
        const SizedBox(width: 8),
        Text(title,
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
      ],
    );
  }
}
