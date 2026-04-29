import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/membership_controller.dart';
import '../../database/member_dao.dart';
import '../../database/membership_dao.dart';
import '../../models/member.dart';
import '../../models/membership.dart';
import '../../theme/app_colors.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/loading_indicator.dart';

class AddPaymentScreen extends StatefulWidget {
  const AddPaymentScreen({super.key});

  @override
  State<AddPaymentScreen> createState() => _AddPaymentScreenState();
}

class _AddPaymentScreenState extends State<AddPaymentScreen> {
  final _formKey      = GlobalKey<FormState>();
  final _ctrl         = Get.find<MembershipController>();
  final _memberDao    = MemberDao.instance;
  final _msDao        = MembershipDao.instance;
  final _amountCtr    = TextEditingController();
  final _notesCtr     = TextEditingController();

  List<MemberModel>     _members         = [];
  List<MembershipModel> _memberships     = [];
  MemberModel?          _selectedMember;
  MembershipModel?      _selectedMs;
  String                _payMethod       = AppConstants.paymentCash;
  bool                  _loadingMembers  = true;
  bool                  _loadingMs       = false;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    final members = await _memberDao.getAll(activeOnly: true);
    setState(() {
      _members        = members;
      _loadingMembers = false;
    });
  }

  Future<void> _loadMemberships(int memberId) async {
    setState(() => _loadingMs = true);
    final ms = await _msDao.getByMember(memberId);
    setState(() {
      _memberships = ms.where((m) => m.isActive).toList();
      _selectedMs  = _memberships.isNotEmpty ? _memberships.first : null;
      if (_selectedMs != null && _selectedMs!.remainingAmount > 0) {
        _amountCtr.text = _selectedMs!.remainingAmount.toStringAsFixed(2);
      }
      _loadingMs = false;
    });
  }

  @override
  void dispose() {
    _amountCtr.dispose();
    _notesCtr.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMs == null) {
      Get.snackbar('Error', 'Please select a membership',
          backgroundColor: AppColors.error.withOpacity(0.9),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16));
      return;
    }

    final success = await _ctrl.addPayment(
      membershipId:  _selectedMs!.id!,
      amount:        double.parse(_amountCtr.text),
      paymentMethod: _payMethod,
      notes: _notesCtr.text.trim().isEmpty
          ? null : _notesCtr.text.trim(),
    );
    if (success) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Add Payment'),
      body: _loadingMembers
          ? const LoadingIndicator()
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Member', Icons.person_rounded),
                    const SizedBox(height: 12),
                    _memberDropdown(),
                    if (_loadingMs)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: LoadingIndicator(),
                      ),
                    if (!_loadingMs && _memberships.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _sectionTitle('Membership', Icons.card_membership_rounded),
                      const SizedBox(height: 12),
                      _membershipDropdown(),
                    ],
                    if (_selectedMs != null &&
                        _selectedMs!.remainingAmount > 0) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color:        AppColors.warning.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: AppColors.warning.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_rounded,
                                color: AppColors.warning, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              'Remaining: ${AppFormatters.formatCurrency(_selectedMs!.remainingAmount)}',
                              style: const TextStyle(
                                  fontSize: 13, color: AppColors.warning),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    _sectionTitle('Payment Details', Icons.payment_rounded),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller:   _amountCtr,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      validator:    AppValidators.price,
                      style: const TextStyle(
                          color: AppColors.textPrimary, fontSize: 14),
                      decoration: const InputDecoration(
                        labelText:  'Amount *',
                        prefixIcon: Icon(Icons.attach_money_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildPaymentMethods(),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _notesCtr,
                      maxLines:   2,
                      style: const TextStyle(
                          color: AppColors.textPrimary, fontSize: 14),
                      decoration: const InputDecoration(
                        labelText:  'Notes (optional)',
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Obx(() => CustomButton(
                          label:     'Record Payment',
                          icon:      Icons.payment_rounded,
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

  Widget _memberDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color:        AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: AppColors.surfaceBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<MemberModel>(
          value:        _selectedMember,
          isExpanded:   true,
          dropdownColor:AppColors.surfaceLight,
          hint: const Text('Select member',
              style: TextStyle(color: AppColors.textHint, fontSize: 14)),
          style: const TextStyle(
              color: AppColors.textPrimary, fontSize: 14),
          items: _members.map((m) => DropdownMenuItem(
                value: m,
                child: Text('${m.fullName} (${m.membershipNumber})',
                    overflow: TextOverflow.ellipsis),
              )).toList(),
          onChanged: (m) {
            setState(() {
              _selectedMember = m;
              _selectedMs     = null;
              _memberships    = [];
            });
            if (m != null) _loadMemberships(m.id!);
          },
        ),
      ),
    );
  }

  Widget _membershipDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color:        AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: AppColors.surfaceBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<MembershipModel>(
          value:        _selectedMs,
          isExpanded:   true,
          dropdownColor:AppColors.surfaceLight,
          style: const TextStyle(
              color: AppColors.textPrimary, fontSize: 14),
          items: _memberships.map((ms) => DropdownMenuItem(
                value: ms,
                child: Text(
                  '${ms.membershipTypeName} - ${AppFormatters.formatDate(ms.endDate)}',
                  overflow: TextOverflow.ellipsis,
                ),
              )).toList(),
          onChanged: (ms) {
            setState(() {
              _selectedMs = ms;
              if (ms != null && ms.remainingAmount > 0) {
                _amountCtr.text =
                    ms.remainingAmount.toStringAsFixed(2);
              }
            });
          },
        ),
      ),
    );
  }

  Widget _buildPaymentMethods() {
    final methods = [
      (AppConstants.paymentCash,         'Cash',  Icons.money_rounded),
      (AppConstants.paymentCard,         'Card',  Icons.credit_card_rounded),
      (AppConstants.paymentBankTransfer, 'Bank',  Icons.account_balance_rounded),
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
                    color: sel
                        ? AppColors.primary : AppColors.surfaceBorder),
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
                          color: sel
                              ? AppColors.primary
                              : AppColors.textSecondary),
                      textAlign: TextAlign.center),
                ],
              ),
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
