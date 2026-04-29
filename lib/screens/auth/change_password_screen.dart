import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../theme/app_colors.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_button.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _oldPassCtr = TextEditingController();
  final _newPassCtr = TextEditingController();
  final _confCtr    = TextEditingController();

  bool _obscureOld  = true;
  bool _obscureNew  = true;
  bool _obscureConf = true;

  final _auth = Get.find<AuthController>();

  @override
  void dispose() {
    _oldPassCtr.dispose();
    _newPassCtr.dispose();
    _confCtr.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final success = await _auth.changePassword(
      _oldPassCtr.text,
      _newPassCtr.text,
    );
    if (success) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Change Password'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // ── Icon ──────────────────────────────────────────
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                color:        AppColors.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.lock_reset_rounded,
                  color: AppColors.primary, size: 34),
            ),
            const SizedBox(height: 20),
            const Text('Update your password',
                style: TextStyle(
                    fontSize:   16,
                    color:      AppColors.textSecondary)),
            const SizedBox(height: 32),

            // ── Form ──────────────────────────────────────────
            Form(
              key: _formKey,
              child: Column(
                children: [
                  _passField(
                    controller: _oldPassCtr,
                    label:      'Current Password',
                    hint:       'Enter current password',
                    obscure:    _obscureOld,
                    onToggle:   () =>
                        setState(() => _obscureOld = !_obscureOld),
                    validator:  AppValidators.password,
                  ),
                  const SizedBox(height: 16),
                  _passField(
                    controller: _newPassCtr,
                    label:      'New Password',
                    hint:       'Enter new password',
                    obscure:    _obscureNew,
                    onToggle:   () =>
                        setState(() => _obscureNew = !_obscureNew),
                    validator:  AppValidators.password,
                  ),
                  const SizedBox(height: 16),
                  _passField(
                    controller: _confCtr,
                    label:      'Confirm New Password',
                    hint:       'Re-enter new password',
                    obscure:    _obscureConf,
                    onToggle:   () =>
                        setState(() => _obscureConf = !_obscureConf),
                    validator:  (v) => AppValidators.confirmPassword(
                        v, _newPassCtr.text),
                  ),
                  const SizedBox(height: 32),
                  Obx(() => CustomButton(
                        label:     'Update Password',
                        icon:      Icons.check_rounded,
                        isLoading: _auth.isLoading.value,
                        onPressed: _submit,
                      )),
                  const SizedBox(height: 12),
                  CustomButton(
                    label:    'Cancel',
                    variant:  ButtonVariant.ghost,
                    onPressed:Get.back,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _passField({
    required TextEditingController controller,
    required String                label,
    required String                hint,
    required bool                  obscure,
    required VoidCallback          onToggle,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller:  controller,
      obscureText: obscure,
      validator:   validator,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText:  label,
        hintText:   hint,
        prefixIcon: const Icon(Icons.lock_rounded),
        suffixIcon: IconButton(
          icon: Icon(obscure
              ? Icons.visibility_rounded
              : Icons.visibility_off_rounded),
          onPressed: onToggle,
        ),
      ),
    );
  }
}
