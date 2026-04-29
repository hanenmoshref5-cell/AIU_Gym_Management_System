import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/membership_controller.dart';
import '../../models/membership.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_button.dart';

class CancelMembershipScreen extends StatefulWidget {
  const CancelMembershipScreen({super.key});

  @override
  State<CancelMembershipScreen> createState() => _CancelMembershipScreenState();
}

class _CancelMembershipScreenState extends State<CancelMembershipScreen> {
  final _ctrl         = Get.find<MembershipController>();
  final _reasonCtr    = TextEditingController();
  late MembershipModel _membership;

  final _reasons = [
    'Member request',
    'Medical reasons',
    'Relocation',
    'Financial reasons',
    'Dissatisfied with service',
    'Other',
  ];
  String? _selectedReason;

  @override
  void initState() {
    super.initState();
    _membership = Get.arguments as MembershipModel;
  }

  @override
  void dispose() {
    _reasonCtr.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final reason = _selectedReason == 'Other'
        ? _reasonCtr.text.trim()
        : _selectedReason;

    if (reason == null || reason.isEmpty) {
      Get.snackbar('Error', 'Please select a cancellation reason',
          backgroundColor: AppColors.error.withOpacity(0.9),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16));
      return;
    }

    final success = await _ctrl.cancelMembership(
        _membership.id!, reason);
    if (success) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Cancel Membership'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Warning Banner ────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color:        AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: AppColors.error.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_rounded,
                      color: AppColors.error, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Cancel Membership',
                            style: TextStyle(
                                fontSize:   15,
                                fontWeight: FontWeight.w700,
                                color:      AppColors.error)),
                        const SizedBox(height: 4),
                        Text(
                          'This will cancel the active membership for '
                          '${_membership.memberName ?? 'this member'}.',
                          style: const TextStyle(
                              fontSize: 13,
                              color:    AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Membership Info ────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color:        AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.surfaceBorder),
              ),
              child: Column(
                children: [
                  _infoRow('Member',  _membership.memberName ?? '—'),
                  _infoRow('Plan',    _membership.membershipTypeName ?? '—'),
                  _infoRow('Expires', AppFormatters.formatDate(_membership.endDate)),
                  _infoRow('Price',   AppFormatters.formatCurrency(_membership.pricePaid)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Reason ────────────────────────────────────────
            const Text('Cancellation Reason *',
                style: TextStyle(
                    fontSize:   15,
                    fontWeight: FontWeight.w700,
                    color:      AppColors.textPrimary)),
            const SizedBox(height: 12),
            ..._reasons.map((r) => _reasonTile(r)),
            if (_selectedReason == 'Other') ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _reasonCtr,
                maxLines:   3,
                style: const TextStyle(
                    color: AppColors.textPrimary, fontSize: 14),
                decoration: const InputDecoration(
                  labelText:  'Describe the reason',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
            ],
            const SizedBox(height: 32),

            Obx(() => CustomButton(
                  label:     'Confirm Cancellation',
                  icon:      Icons.cancel_rounded,
                  variant:   ButtonVariant.danger,
                  isLoading: _ctrl.isSaving.value,
                  onPressed: _submit,
                )),
            const SizedBox(height: 12),
            CustomButton(
              label:   'Go Back',
              variant: ButtonVariant.ghost,
              onPressed: Get.back,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _reasonTile(String reason) {
    final isSelected = _selectedReason == reason;
    return GestureDetector(
      onTap: () => setState(() => _selectedReason = reason),
      child: Container(
        margin:   const EdgeInsets.only(bottom: 8),
        padding:  const EdgeInsets.symmetric(
            horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.error.withOpacity(0.08)
              : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? AppColors.error : AppColors.surfaceBorder,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: isSelected ? AppColors.error : AppColors.textHint,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(reason,
                style: TextStyle(
                    fontSize:   14,
                    color: isSelected
                        ? AppColors.error : AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textSecondary)),
          Text(value,
              style: const TextStyle(
                  fontSize:   13,
                  fontWeight: FontWeight.w600,
                  color:      AppColors.textPrimary)),
        ],
      ),
    );
  }
}
