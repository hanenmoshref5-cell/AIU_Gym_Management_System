import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/attendance_controller.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_button.dart';

class AddCoachScreen extends StatefulWidget {
  const AddCoachScreen({super.key});

  @override
  State<AddCoachScreen> createState() => _AddCoachScreenState();
}

class _AddCoachScreenState extends State<AddCoachScreen> {
  final _formKey        = GlobalKey<FormState>();
  final _ctrl           = Get.find<AttendanceController>();

  final _usernameCtr    = TextEditingController();
  final _passwordCtr    = TextEditingController();
  final _fullNameCtr    = TextEditingController();
  final _emailCtr       = TextEditingController();
  final _phoneCtr       = TextEditingController();
  final _specializationCtr = TextEditingController();
  final _salaryCtr      = TextEditingController();
  final _certCtr        = TextEditingController();

  DateTime? _hireDate;
  bool      _obscure = true;

  @override
  void dispose() {
    _usernameCtr.dispose();   _passwordCtr.dispose();
    _fullNameCtr.dispose();   _emailCtr.dispose();
    _phoneCtr.dispose();      _specializationCtr.dispose();
    _salaryCtr.dispose();     _certCtr.dispose();
    super.dispose();
  }

  Future<void> _pickHireDate() async {
    final picked = await showDatePicker(
      context:     context,
      initialDate: _hireDate ?? DateTime.now(),
      firstDate:   DateTime(2000),
      lastDate:    DateTime.now(),
      builder:     (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary, onPrimary: Colors.black,
            surface: AppColors.surface, onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _hireDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await _ctrl.addCoach(
      username:       _usernameCtr.text.trim(),
      password:       _passwordCtr.text,
      fullName:       _fullNameCtr.text.trim(),
      email:          _emailCtr.text.trim().isEmpty
          ? null : _emailCtr.text.trim(),
      phone:          _phoneCtr.text.trim().isEmpty
          ? null : _phoneCtr.text.trim(),
      specialization: _specializationCtr.text.trim().isEmpty
          ? null : _specializationCtr.text.trim(),
      hireDate:       _hireDate,
      salary:         _salaryCtr.text.trim().isEmpty
          ? null : double.tryParse(_salaryCtr.text.trim()),
      certification:  _certCtr.text.trim().isEmpty
          ? null : _certCtr.text.trim(),
    );
    if (success) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Add New Coach'),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Center(
                child: Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    color:        AppColors.accent.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.sports_rounded,
                      color: AppColors.accent, size: 34),
                ),
              ),
              const SizedBox(height: 28),

              _sectionTitle('Account Info', Icons.lock_rounded),
              const SizedBox(height: 12),
              _field(_usernameCtr, 'Username *', Icons.person_rounded,
                  validator: AppValidators.username),
              const SizedBox(height: 12),
              TextFormField(
                controller:  _passwordCtr,
                obscureText: _obscure,
                validator:   AppValidators.password,
                style: const TextStyle(
                    color: AppColors.textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  labelText:  'Password *',
                  prefixIcon: const Icon(Icons.lock_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(_obscure
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded),
                    onPressed: () =>
                        setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              _sectionTitle('Personal Info', Icons.person_rounded),
              const SizedBox(height: 12),
              _field(_fullNameCtr, 'Full Name *', Icons.badge_rounded,
                  validator: AppValidators.fullName),
              const SizedBox(height: 12),
              _field(_emailCtr, 'Email', Icons.email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: AppValidators.email),
              const SizedBox(height: 12),
              _field(_phoneCtr, 'Phone', Icons.phone_rounded,
                  keyboardType: TextInputType.phone,
                  validator: AppValidators.optionalPhone),
              const SizedBox(height: 24),

              _sectionTitle('Professional Info',
                  Icons.fitness_center_rounded),
              const SizedBox(height: 12),
              _field(_specializationCtr, 'Specialization',
                  Icons.sports_rounded),
              const SizedBox(height: 12),
              _field(_certCtr, 'Certification', Icons.verified_rounded),
              const SizedBox(height: 12),
              _field(_salaryCtr, 'Monthly Salary',
                  Icons.attach_money_rounded,
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: true),
                  validator: AppValidators.salary),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _pickHireDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color:        AppColors.surfaceLight,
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
                            const Text('Hire Date',
                                style: TextStyle(
                                    fontSize: 12,
                                    color:    AppColors.textHint)),
                            Text(
                              _hireDate != null
                                  ? AppFormatters.formatDate(_hireDate)
                                  : 'Select hire date',
                              style: TextStyle(
                                  fontSize: 14,
                                  color: _hireDate != null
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
              ),
              const SizedBox(height: 32),

              Obx(() => CustomButton(
                    label:     'Add Coach',
                    icon:      Icons.sports_rounded,
                    isLoading: _ctrl.isSaving.value,
                    onPressed: _submit,
                  )),
              const SizedBox(height: 12),
              CustomButton(
                label:   'Cancel',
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

  Widget _field(TextEditingController c, String label, IconData icon,
      {TextInputType? keyboardType,
       String? Function(String?)? validator}) {
    return TextFormField(
      controller:   c,
      keyboardType: keyboardType,
      validator:    validator,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
      decoration: InputDecoration(
          labelText: label, prefixIcon: Icon(icon, size: 20)),
    );
  }

  Widget _sectionTitle(String title, IconData icon) => Row(
    children: [
      Icon(icon, color: AppColors.primary, size: 18),
      const SizedBox(width: 8),
      Text(title,
          style: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w700,
              color: AppColors.textPrimary)),
    ],
  );
}
