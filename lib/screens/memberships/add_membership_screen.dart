import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/membership_controller.dart';
import '../../database/member_dao.dart';
import '../../models/member.dart';
import '../../models/membership_type.dart';
import '../../theme/app_colors.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/date_helpers.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/loading_indicator.dart';

class AddMembershipScreen extends StatefulWidget {
  const AddMembershipScreen({super.key});

  @override
  State<AddMembershipScreen> createState() => _AddMembershipScreenState();
}

class _AddMembershipScreenState extends State<AddMembershipScreen> {
  final _formKey   = GlobalKey<FormState>();
  late final MembershipController _ctrl;
  final _memberDao = MemberDao.instance;

  // Pre-selected member (from arguments)
  MemberModel?          _selectedMember;
  MembershipTypeModel?  _selectedType;
  DateTime              _startDate  = DateTime.now();
  String                _payStatus  = AppConstants.paymentPaid;
  String                _payMethod  = AppConstants.paymentCash;
  double                _discount   = 0;
  final _discountCtr    = TextEditingController();
  final _discountReason = TextEditingController();
  final _notesCtr       = TextEditingController();
  final _remainingCtr   = TextEditingController(text: '0');

  List<MemberModel> _allMembers = [];
  bool              _loadingMembers = true;

  // Computed
  double get _originalPrice => _selectedType?.price ?? 0;
  double get _finalPrice =>
      _ctrl.calculateFinalPrice(_originalPrice, _discount);
  DateTime get _endDate => _selectedType != null
      ? DateHelpers.calculateEndDate(_startDate, _selectedType!.durationDays)
      : _startDate;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<MembershipController>()) {
      Get.put(MembershipController());
    }
    _ctrl = Get.find<MembershipController>();
    _ctrl.loadTypes();
    _loadMembers();

    // Check if member was pre-selected
    final args = Get.arguments;
    if (args is Map && args['memberId'] != null) {
      _loadPreSelectedMember(args['memberId'] as int);
    }
  }

  Future<void> _loadMembers() async {
    final members = await _memberDao.getAll(activeOnly: true);
    setState(() {
      _allMembers     = members;
      _loadingMembers = false;
    });
  }

  Future<void> _loadPreSelectedMember(int id) async {
    final member = await _memberDao.getById(id);
    setState(() => _selectedMember = member);
  }

  @override
  void dispose() {
    _discountCtr.dispose();
    _discountReason.dispose();
    _notesCtr.dispose();
    _remainingCtr.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context:     context,
      initialDate: _startDate,
      firstDate:   DateTime(2020),
      lastDate:    DateTime.now().add(const Duration(days: 30)),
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
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMember == null) {
      _showValidationError('Please select a member');
      return;
    }
    if (_selectedType == null) {
      _showValidationError('Please select a membership type');
      return;
    }

    final remaining = double.tryParse(_remainingCtr.text) ?? 0;

    final success = await _ctrl.addMembership(
      memberId:           _selectedMember!.id!,
      membershipTypeId:   _selectedType!.id!,
      startDate:          _startDate,
      pricePaid:          _finalPrice,
      paymentMethod:      _payMethod,
      paymentStatus:      _payStatus,
      discountPercentage: _discount,
      discountReason:     _discountReason.text.trim().isEmpty
          ? null : _discountReason.text.trim(),
      remainingAmount:    remaining,
      notes:              _notesCtr.text.trim().isEmpty
          ? null : _notesCtr.text.trim(),
    );

    if (success) Get.back();
  }

  void _showValidationError(String msg) {
    Get.snackbar('Validation', msg,
        snackPosition:   SnackPosition.BOTTOM,
        backgroundColor: AppColors.warning.withOpacity(0.9),
        colorText:       Colors.black,
        margin:          const EdgeInsets.all(16),
        borderRadius:    12);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'New Membership'),
      body: _loadingMembers
          ? const LoadingIndicator(message: 'Loading...')
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Select Member', Icons.person_rounded),
                    const SizedBox(height: 12),
                    _buildMemberDropdown(),
                    const SizedBox(height: 24),

                    _sectionTitle('Membership Plan',
                        Icons.card_membership_rounded),
                    const SizedBox(height: 12),
                    _buildTypeSelector(),
                    const SizedBox(height: 24),

                    _sectionTitle('Duration',
                        Icons.calendar_today_rounded),
                    const SizedBox(height: 12),
                    _buildDateSection(),
                    const SizedBox(height: 24),

                    _sectionTitle('Payment', Icons.payment_rounded),
                    const SizedBox(height: 12),
                    _buildPaymentSection(),
                    const SizedBox(height: 12),
                    _buildDiscountSection(),
                    const SizedBox(height: 12),
                    _buildPriceSummary(),
                    const SizedBox(height: 16),
                    _buildPaymentMethodSelector(),
                    const SizedBox(height: 16),
                    _buildPaymentStatusSelector(),
                    const SizedBox(height: 24),

                    // Notes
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
                          label:     'Add Membership',
                          icon:      Icons.add_rounded,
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

  // ── Member Dropdown ───────────────────────────────────────────
  Widget _buildMemberDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color:        AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: AppColors.surfaceBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<MemberModel>(
          value:       _selectedMember,
          isExpanded:  true,
          dropdownColor: AppColors.surfaceLight,
          hint: const Text('Select member',
              style: TextStyle(color: AppColors.textHint, fontSize: 14)),
          style: const TextStyle(
              color: AppColors.textPrimary, fontSize: 14),
          items: _allMembers.map((m) => DropdownMenuItem(
                value: m,
                child: Text('${m.fullName} (${m.membershipNumber})',
                    overflow: TextOverflow.ellipsis),
              )).toList(),
          onChanged: (m) => setState(() => _selectedMember = m),
        ),
      ),
    );
  }

  // ── Type Selector ─────────────────────────────────────────────
  Widget _buildTypeSelector() {
    return Obx(() {
      final types = _ctrl.membershipTypes;
      if (types.isEmpty) {
        return const LoadingIndicator();
      }
      return Column(
        children: types.map((t) {
          final isSelected = _selectedType?.id == t.id;
          return GestureDetector(
            onTap: () => setState(() => _selectedType = t),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin:   const EdgeInsets.only(bottom: 8),
              padding:  const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color:  isSelected
                    ? AppColors.primary.withOpacity(0.1)
                    : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:  isSelected
                      ? AppColors.primary
                      : AppColors.surfaceBorder,
                  width:  isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color:        isSelected
                          ? AppColors.primary.withOpacity(0.15)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.fitness_center_rounded,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textHint,
                        size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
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
      );
    });
  }

  // ── Date Section ──────────────────────────────────────────────
  Widget _buildDateSection() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: _pickStartDate,
            child: _dateBox('Start Date', _startDate),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _dateBox('End Date', _endDate,
              isComputed: true),
        ),
      ],
    );
  }

  Widget _dateBox(String label, DateTime date, {bool isComputed = false}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:        isComputed
            ? AppColors.primary.withOpacity(0.05)
            : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isComputed ? AppColors.primary.withOpacity(0.3) : AppColors.surfaceBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.calendar_today_rounded,
                size:  12,
                color: isComputed ? AppColors.primary : AppColors.textHint),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 10,
                    color: isComputed
                        ? AppColors.primary
                        : AppColors.textHint)),
          ]),
          const SizedBox(height: 4),
          Text(AppFormatters.formatDate(date),
              style: TextStyle(
                  fontSize:   13,
                  fontWeight: FontWeight.w700,
                  color: isComputed
                      ? AppColors.primary
                      : AppColors.textPrimary)),
        ],
      ),
    );
  }

  // ── Payment Section ───────────────────────────────────────────
  Widget _buildPaymentSection() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:        AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Original Price',
                  style: TextStyle(
                      fontSize: 13, color: AppColors.textSecondary)),
              Text(AppFormatters.formatCurrency(_originalPrice),
                  style: const TextStyle(
                      fontSize:   14,
                      fontWeight: FontWeight.w600,
                      color:      AppColors.textPrimary)),
            ],
          ),
        ],
      ),
    );
  }

  // ── Discount ──────────────────────────────────────────────────
  Widget _buildDiscountSection() {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller:  _discountCtr,
            keyboardType:const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
            decoration: const InputDecoration(
              labelText:  'Discount %',
              prefixIcon: Icon(Icons.local_offer_rounded),
              suffixText: '%',
            ),
            onChanged: (v) {
              setState(() {
                _discount = double.tryParse(v) ?? 0;
                if (_discount < 0)   _discount = 0;
                if (_discount > 100) _discount = 100;
              });
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: _discountReason,
            style: const TextStyle(
                color: AppColors.textPrimary, fontSize: 14),
            decoration: const InputDecoration(
              labelText:  'Reason',
              prefixIcon: Icon(Icons.notes_rounded),
            ),
          ),
        ),
      ],
    );
  }

  // ── Price Summary ─────────────────────────────────────────────
  Widget _buildPriceSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient:     AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total Price',
                  style: TextStyle(
                      fontSize: 12, color: Colors.black54)),
              Text(AppFormatters.formatCurrency(_finalPrice),
                  style: const TextStyle(
                      fontSize:   22,
                      fontWeight: FontWeight.w900,
                      color:      Colors.black)),
            ],
          ),
          if (_discount > 0)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${_discount.toStringAsFixed(0)}% OFF',
                    style: const TextStyle(
                        fontSize:   12,
                        fontWeight: FontWeight.w700,
                        color:      Colors.black87)),
                Text('Save ${AppFormatters.formatCurrency(_originalPrice - _finalPrice)}',
                    style: const TextStyle(
                        fontSize: 11, color: Colors.black54)),
              ],
            ),
        ],
      ),
    );
  }

  // ── Payment Method ────────────────────────────────────────────
  Widget _buildPaymentMethodSelector() {
    final methods = [
      (AppConstants.paymentCash,         'Cash',          Icons.money_rounded),
      (AppConstants.paymentCard,         'Card',          Icons.credit_card_rounded),
      (AppConstants.paymentBankTransfer, 'Bank Transfer', Icons.account_balance_rounded),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Payment Method',
            style: TextStyle(
                fontSize:   13,
                fontWeight: FontWeight.w600,
                color:      AppColors.textSecondary)),
        const SizedBox(height: 8),
        Row(
          children: methods.map((m) {
            final isSelected = _payMethod == m.$1;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _payMethod = m.$1),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(
                      vertical: 12, horizontal: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withOpacity(0.1)
                        : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.surfaceBorder,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(m.$3,
                          size: 20,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textHint),
                      const SizedBox(height: 4),
                      Text(m.$2,
                          style: TextStyle(
                              fontSize:   10,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textSecondary),
                          textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ── Payment Status ────────────────────────────────────────────
  Widget _buildPaymentStatusSelector() {
    final statuses = [
      (AppConstants.paymentPaid,    'Paid',    AppColors.success),
      (AppConstants.paymentPartial, 'Partial', AppColors.warning),
      (AppConstants.paymentPending, 'Pending', AppColors.error),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Payment Status',
            style: TextStyle(
                fontSize:   13,
                fontWeight: FontWeight.w600,
                color:      AppColors.textSecondary)),
        const SizedBox(height: 8),
        Row(
          children: statuses.map((s) {
            final isSelected = _payStatus == s.$1;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _payStatus = s.$1),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? s.$3.withOpacity(0.12)
                        : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? s.$3 : AppColors.surfaceBorder,
                    ),
                  ),
                  child: Text(s.$2,
                      style: TextStyle(
                          fontSize:   12,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? s.$3 : AppColors.textSecondary),
                      textAlign: TextAlign.center),
                ),
              ),
            );
          }).toList(),
        ),
        if (_payStatus == AppConstants.paymentPartial) ...[
          const SizedBox(height: 12),
          TextFormField(
            controller:   _remainingCtr,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator:    AppValidators.positiveNumber,
            style: const TextStyle(
                color: AppColors.textPrimary, fontSize: 14),
            decoration: const InputDecoration(
              labelText:  'Remaining Amount',
              prefixIcon: Icon(Icons.money_off_rounded),
            ),
          ),
        ],
      ],
    );
  }

  Widget _sectionTitle(String title, IconData icon) => Row(
    children: [
      Icon(icon, color: AppColors.primary, size: 18),
      const SizedBox(width: 8),
      Text(title,
          style: const TextStyle(
              fontSize:   15,
              fontWeight: FontWeight.w700,
              color:      AppColors.textPrimary)),
    ],
  );
}
