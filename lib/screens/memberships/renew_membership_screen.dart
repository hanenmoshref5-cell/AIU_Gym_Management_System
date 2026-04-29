import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/membership_controller.dart';
import '../../models/membership.dart';
import '../../theme/app_colors.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/date_helpers.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_button.dart';

class RenewMembershipScreen extends StatefulWidget {
  const RenewMembershipScreen({super.key});

  @override
  State<RenewMembershipScreen> createState() => _RenewMembershipScreenState();
}

class _RenewMembershipScreenState extends State<RenewMembershipScreen> {
  late final MembershipController _ctrl;

  late MembershipModel _membership;
  int     _selectedTypeId   = 0;
  // ignore: unused_field
  String  _selectedTypeName = '';
  int     _selectedDuration = 30;
  double  _selectedPrice    = 0;
  DateTime _startDate       = DateTime.now();
  String  _payMethod        = AppConstants.paymentCash;
  String  _payStatus        = AppConstants.paymentPaid;
  final _notesCtr           = TextEditingController();

  DateTime get _endDate =>
      DateHelpers.calculateEndDate(_startDate, _selectedDuration);

  @override
  void initState() {
    super.initState();
    _ctrl       = Get.find<MembershipController>();
    _membership = Get.arguments as MembershipModel;
    _ctrl.loadTypes();

    // Pre-select same type
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final types = _ctrl.membershipTypes;
      if (types.isNotEmpty) {
        final match = types.where(
            (t) => t.id == _membership.membershipTypeId).toList();
        final type  = match.isNotEmpty ? match.first : types.first;
        setState(() {
          _selectedTypeId   = type.id!;
          _selectedTypeName = type.name;
          _selectedDuration = type.durationDays;
          _selectedPrice    = type.price;
        });
      }
    });
  }

  @override
  void dispose() {
    _notesCtr.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context:     context,
      initialDate: _startDate,
      firstDate:   DateTime(2020),
      lastDate:    DateTime.now().add(const Duration(days: 90)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary, onPrimary: Colors.black,
            surface: AppColors.surface, onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _submit() async {
    if (_selectedTypeId == 0) {
      Get.snackbar('Error', 'Please select a plan',
          backgroundColor: AppColors.error.withOpacity(0.9),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16));
      return;
    }

    final success = await _ctrl.renewMembership(
      memberId:          _membership.memberId,
      membershipTypeId:  _selectedTypeId,
      startDate:         _startDate,
      pricePaid:         _selectedPrice,
      paymentMethod:     _payMethod,
      paymentStatus:     _payStatus,
      notes: _notesCtr.text.trim().isEmpty
          ? null : _notesCtr.text.trim(),
    );
    if (success) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Renew Membership'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Member Info ──────────────────────────────────
            _memberInfoCard(),
            const SizedBox(height: 24),

            // ── Plan Selection ────────────────────────────────
            _sectionTitle('Select Plan', Icons.fitness_center_rounded),
            const SizedBox(height: 12),
            Obx(() => Column(
                  children: _ctrl.membershipTypes.map((t) {
                    final isSelected = _selectedTypeId == t.id;
                    return GestureDetector(
                      onTap: () => setState(() {
                        _selectedTypeId   = t.id!;
                        _selectedTypeName = t.name;
                        _selectedDuration = t.durationDays;
                        _selectedPrice    = t.price;
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin:   const EdgeInsets.only(bottom: 8),
                        padding:  const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary.withOpacity(0.1)
                              : AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.surfaceBorder,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(t.name,
                                      style: TextStyle(
                                          fontSize:   14,
                                          fontWeight: FontWeight.w700,
                                          color: isSelected
                                              ? AppColors.primary
                                              : AppColors.textPrimary)),
                                  Text('${t.durationDays} days',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color:    AppColors.textSecondary)),
                                ],
                              ),
                            ),
                            Text(AppFormatters.formatCurrency(t.price),
                                style: TextStyle(
                                    fontSize:   15,
                                    fontWeight: FontWeight.w800,
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.textPrimary)),
                            if (isSelected) ...[
                              const SizedBox(width: 8),
                              const Icon(Icons.check_circle_rounded,
                                  color: AppColors.primary, size: 20),
                            ],
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                )),
            const SizedBox(height: 24),

            // ── Dates ─────────────────────────────────────────
            _sectionTitle('Period', Icons.date_range_rounded),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: _pickStartDate,
                    child: _dateBox('Start Date', _startDate),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: _dateBox('End Date', _endDate, computed: true)),
              ],
            ),
            const SizedBox(height: 24),

            // ── Payment ───────────────────────────────────────
            _sectionTitle('Payment', Icons.payment_rounded),
            const SizedBox(height: 12),
            _buildPaymentMethods(),
            const SizedBox(height: 16),
            _buildPaymentStatus(),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesCtr,
              maxLines:   2,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
              decoration: const InputDecoration(
                labelText:  'Notes (optional)',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 24),

            // ── Price Summary ─────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient:     AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total',
                      style: TextStyle(
                          fontSize: 14, color: Colors.black54)),
                  Text(AppFormatters.formatCurrency(_selectedPrice),
                      style: const TextStyle(
                          fontSize:   24,
                          fontWeight: FontWeight.w900,
                          color:      Colors.black)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Obx(() => CustomButton(
                  label:     'Renew Membership',
                  icon:      Icons.refresh_rounded,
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
    );
  }

  Widget _memberInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border:       Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color:        AppColors.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.person_rounded,
                color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_membership.memberName ?? '—',
                  style: const TextStyle(
                      fontSize:   15,
                      fontWeight: FontWeight.w700,
                      color:      AppColors.textPrimary)),
              Text(_membership.membershipNumber ?? '—',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.primary,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dateBox(String label, DateTime date, {bool computed = false}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: computed
            ? AppColors.primary.withOpacity(0.05)
            : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: computed
              ? AppColors.primary.withOpacity(0.3)
              : AppColors.surfaceBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 10,
                  color: computed ? AppColors.primary : AppColors.textHint)),
          const SizedBox(height: 4),
          Text(AppFormatters.formatDate(date),
              style: TextStyle(
                  fontSize:   13,
                  fontWeight: FontWeight.w700,
                  color: computed
                      ? AppColors.primary
                      : AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildPaymentMethods() {
    final methods = [
      (AppConstants.paymentCash,         'Cash',    Icons.money_rounded),
      (AppConstants.paymentCard,         'Card',    Icons.credit_card_rounded),
      (AppConstants.paymentBankTransfer, 'Bank',    Icons.account_balance_rounded),
    ];
    return Row(
      children: methods.map((m) {
        final sel = _payMethod == m.$1;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _payMethod = m.$1),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: sel
                    ? AppColors.primary.withOpacity(0.1)
                    : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: sel ? AppColors.primary : AppColors.surfaceBorder),
              ),
              child: Column(
                children: [
                  Icon(m.$3,
                      size: 20,
                      color: sel ? AppColors.primary : AppColors.textHint),
                  const SizedBox(height: 4),
                  Text(m.$2,
                      style: TextStyle(
                          fontSize:   10,
                          fontWeight: FontWeight.w600,
                          color: sel ? AppColors.primary : AppColors.textSecondary),
                      textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPaymentStatus() {
    final statuses = [
      (AppConstants.paymentPaid,    'Paid',    AppColors.success),
      (AppConstants.paymentPartial, 'Partial', AppColors.warning),
      (AppConstants.paymentPending, 'Pending', AppColors.error),
    ];
    return Row(
      children: statuses.map((s) {
        final sel = _payStatus == s.$1;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _payStatus = s.$1),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: sel ? s.$3.withOpacity(0.12) : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: sel ? s.$3 : AppColors.surfaceBorder),
              ),
              child: Text(s.$2,
                  style: TextStyle(
                      fontSize:   12,
                      fontWeight: FontWeight.w700,
                      color: sel ? s.$3 : AppColors.textSecondary),
                  textAlign: TextAlign.center),
            ),
          ),
        );
      }).toList(),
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
