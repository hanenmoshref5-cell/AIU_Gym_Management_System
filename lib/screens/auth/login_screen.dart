import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../config/routes.dart';
import '../../theme/app_colors.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtr = TextEditingController();
  final _passwordCtr = TextEditingController();
  bool _obscure = true;

  late final AuthController _auth;

  @override
  void initState() {
    super.initState();
    // Register controller if not already
    if (!Get.isRegistered<AuthController>()) {
      Get.put(AuthController());
    }
    _auth = Get.find<AuthController>();
  }

  @override
  void dispose() {
    _usernameCtr.dispose();
    _passwordCtr.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    _auth.login(_usernameCtr.text.trim(), _passwordCtr.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const SizedBox(height: 60),

              // ── Logo / Header ──────────────────────────────
              _buildHeader(),
              const SizedBox(height: 52),

              // ── Form ──────────────────────────────────────
              _buildForm(),
              const SizedBox(height: 12),

              // ── Change Password Link ───────────────────────
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Get.toNamed(AppRoutes.changePassword),
                  child: const Text('Forgot password?',
                      style: TextStyle(
                          fontSize: 13, color: AppColors.textSecondary)),
                ),
              ),
              const SizedBox(height: 24),

              // ── Login Button ───────────────────────────────
              Obx(() => CustomButton(
                    label: 'Sign In',
                    icon: Icons.login_rounded,
                    isLoading: _auth.isLoading.value,
                    onPressed: _submit,
                  )),
              const SizedBox(height: 40),

              // ── Demo credentials ───────────────────────────
              _buildDemoHint(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Column(
      children: [
        // Icon
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.35),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(Icons.fitness_center_rounded,
              color: Colors.black, size: 40),
        ),
        const SizedBox(height: 24),
        const Text('Welcome Back',
            style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.5)),
        const SizedBox(height: 8),
        const Text('Sign in to manage your gym',
            style: TextStyle(fontSize: 15, color: AppColors.textSecondary)),
      ],
    );
  }

  // ── Form ──────────────────────────────────────────────────────
  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // Username
          TextFormField(
            controller: _usernameCtr,
            validator: AppValidators.username,
            textInputAction: TextInputAction.next,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: const InputDecoration(
              labelText: 'Username',
              hintText: 'Enter your username',
              prefixIcon: Icon(Icons.person_rounded),
            ),
          ),
          const SizedBox(height: 16),

          // Password
          TextFormField(
            controller: _passwordCtr,
            validator: AppValidators.password,
            obscureText: _obscure,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'Enter your password',
              prefixIcon: const Icon(Icons.lock_rounded),
              suffixIcon: IconButton(
                icon: Icon(_obscure
                    ? Icons.visibility_rounded
                    : Icons.visibility_off_rounded),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Demo Hint ─────────────────────────────────────────────────
  Widget _buildDemoHint() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Icon(Icons.info_rounded, size: 14, color: AppColors.textHint),
            SizedBox(width: 6),
            Text('Demo Credentials',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textHint)),
          ]),
          const SizedBox(height: 10),
          _credRow('Admin', AppConstants.defaultAdminUsername,
              AppConstants.defaultAdminPassword),
          _credRow('Receptionist', 'reception', 'reception123'),
          _credRow('Coach', 'coach_ali', 'coach123'),
        ],
      ),
    );
  }

  Widget _credRow(String role, String user, String pass) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(role,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary)),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                _usernameCtr.text = user;
                _passwordCtr.text = pass;
              },
              child: Text('$user / $pass',
                  style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}
