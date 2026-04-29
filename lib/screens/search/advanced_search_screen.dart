import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/member_controller.dart';
import '../../config/routes.dart';
import '../../theme/app_colors.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/member_card.dart';

class AdvancedSearchScreen extends StatefulWidget {
  const AdvancedSearchScreen({super.key});

  @override
  State<AdvancedSearchScreen> createState() => _AdvancedSearchScreenState();
}

class _AdvancedSearchScreenState extends State<AdvancedSearchScreen> {
  late final MemberController _ctrl;

  // Search fields
  final _nameCtr   = TextEditingController();
  final _phoneCtr  = TextEditingController();
  final _emailCtr  = TextEditingController();

  String?   _selectedStatus;
  String?   _selectedType;
  String?   _selectedGender;
  DateTime? _expiryBefore;
  DateTime? _expiryAfter;

  bool _filtersExpanded = false;
  bool _hasSearched     = false;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<MemberController>()) {
      Get.put(MemberController());
    }
    _ctrl = Get.find<MemberController>();
  }

  @override
  void dispose() {
    _nameCtr.dispose();
    _phoneCtr.dispose();
    _emailCtr.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    setState(() => _hasSearched = true);
    await _ctrl.advancedSearch(
      name:          _nameCtr.text.trim().isEmpty  ? null : _nameCtr.text.trim(),
      phone:         _phoneCtr.text.trim().isEmpty ? null : _phoneCtr.text.trim(),
      email:         _emailCtr.text.trim().isEmpty ? null : _emailCtr.text.trim(),
      status:        _selectedStatus,
      membershipType:_selectedType,
      gender:        _selectedGender,
      expiryBefore:  _expiryBefore,
      expiryAfter:   _expiryAfter,
    );
  }

  void _reset() {
    _nameCtr.clear();
    _phoneCtr.clear();
    _emailCtr.clear();
    setState(() {
      _selectedStatus  = null;
      _selectedType    = null;
      _selectedGender  = null;
      _expiryBefore    = null;
      _expiryAfter     = null;
      _hasSearched     = false;
    });
    _ctrl.clearSearch();
  }

  Future<void> _pickDate(bool isBefore) async {
    final picked = await showDatePicker(
      context:     context,
      initialDate: DateTime.now(),
      firstDate:   DateTime(2020),
      lastDate:    DateTime(2030),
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
    if (picked != null) {
      setState(() {
        if (isBefore) _expiryBefore = picked;
        else          _expiryAfter  = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Advanced Search',
        actions: [
          if (_hasSearched)
            TextButton(
              onPressed: _reset,
              child: const Text('Reset',
                  style: TextStyle(color: AppColors.error, fontSize: 14)),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Basic Search ───────────────────────────────
                  _buildBasicSearch(),
                  const SizedBox(height: 16),

                  // ── Advanced Filters ───────────────────────────
                  _buildFiltersToggle(),
                  if (_filtersExpanded) ...[
                    const SizedBox(height: 16),
                    _buildAdvancedFilters(),
                  ],
                  const SizedBox(height: 20),

                  // ── Search Button ──────────────────────────────
                  Row(children: [
                    Expanded(
                      child: Obx(() => CustomButton(
                            label:     'Search',
                            icon:      Icons.search_rounded,
                            isLoading: _ctrl.isSearching.value,
                            onPressed: _search,
                          )),
                    ),
                    const SizedBox(width: 12),
                    CustomButton(
                      label:    'Reset',
                      variant:  ButtonVariant.outlined,
                      fullWidth:false,
                      onPressed:_reset,
                    ),
                  ]),
                  const SizedBox(height: 24),

                  // ── Results ────────────────────────────────────
                  if (_hasSearched) _buildResults(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Basic Search ──────────────────────────────────────────────
  Widget _buildBasicSearch() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border:       Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Search By',
              style: TextStyle(
                  fontSize:   14,
                  fontWeight: FontWeight.w700,
                  color:      AppColors.textSecondary)),
          const SizedBox(height: 14),
          _searchField(_nameCtr,  'Member Name',
              Icons.person_rounded),
          const SizedBox(height: 12),
          _searchField(_phoneCtr, 'Phone Number',
              Icons.phone_rounded,
              keyboardType: TextInputType.phone),
          const SizedBox(height: 12),
          _searchField(_emailCtr, 'Email Address',
              Icons.email_rounded,
              keyboardType: TextInputType.emailAddress),
        ],
      ),
    );
  }

  // ── Filters Toggle ────────────────────────────────────────────
  Widget _buildFiltersToggle() {
    return GestureDetector(
      onTap: () => setState(() => _filtersExpanded = !_filtersExpanded),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color:        AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _filtersExpanded
                ? AppColors.primary
                : AppColors.surfaceBorder,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.filter_list_rounded,
                color: _filtersExpanded
                    ? AppColors.primary
                    : AppColors.textSecondary,
                size: 20),
            const SizedBox(width: 10),
            Text('Advanced Filters',
                style: TextStyle(
                    fontSize:   14,
                    fontWeight: FontWeight.w600,
                    color: _filtersExpanded
                        ? AppColors.primary
                        : AppColors.textPrimary)),
            const Spacer(),
            // Active filters count
            if (_activeFiltersCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color:        AppColors.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('$_activeFiltersCount active',
                    style: const TextStyle(
                        fontSize: 11,
                        color:    AppColors.primary,
                        fontWeight: FontWeight.w700)),
              ),
            const SizedBox(width: 8),
            Icon(
              _filtersExpanded
                  ? Icons.expand_less_rounded
                  : Icons.expand_more_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  int get _activeFiltersCount {
    int count = 0;
    if (_selectedStatus != null)  count++;
    if (_selectedType   != null)  count++;
    if (_selectedGender != null)  count++;
    if (_expiryBefore   != null)  count++;
    if (_expiryAfter    != null)  count++;
    return count;
  }

  // ── Advanced Filters ──────────────────────────────────────────
  Widget _buildAdvancedFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border:       Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Membership Status
          _filterLabel('Membership Status'),
          const SizedBox(height: 8),
          _chipGroup(
            options: ['active', 'expired', 'suspended'],
            labels:  ['Active', 'Expired', 'Suspended'],
            selected:_selectedStatus,
            onSelect:(v) => setState(() =>
                _selectedStatus = _selectedStatus == v ? null : v),
          ),
          const SizedBox(height: 16),

          // Membership Type
          _filterLabel('Membership Type'),
          const SizedBox(height: 8),
          _chipGroup(
            options:  AppConstants.membershipTypes,
            labels:   AppConstants.membershipTypes,
            selected: _selectedType,
            onSelect: (v) => setState(() =>
                _selectedType = _selectedType == v ? null : v),
          ),
          const SizedBox(height: 16),

          // Gender
          _filterLabel('Gender'),
          const SizedBox(height: 8),
          _chipGroup(
            options: ['male', 'female'],
            labels:  ['Male', 'Female'],
            selected:_selectedGender,
            onSelect:(v) => setState(() =>
                _selectedGender = _selectedGender == v ? null : v),
          ),
          const SizedBox(height: 16),

          // Expiry Date Range
          _filterLabel('Expiry Date Range'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _datePicker(
                  'From', _expiryAfter,  () => _pickDate(false))),
              const SizedBox(width: 10),
              Expanded(child: _datePicker(
                  'To',   _expiryBefore, () => _pickDate(true))),
            ],
          ),
        ],
      ),
    );
  }

  // ── Results ───────────────────────────────────────────────────
  Widget _buildResults() {
    return Obx(() {
      if (_ctrl.isSearching.value) {
        return const LoadingIndicator(message: 'Searching...');
      }

      final results = _ctrl.searchResults;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Results (${results.length})',
                  style: const TextStyle(
                      fontSize:   15,
                      fontWeight: FontWeight.w700,
                      color:      AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 12),
          if (results.isEmpty)
            const EmptyState(
              icon:     Icons.search_off_rounded,
              title:    'No Results Found',
              subtitle: 'Try different search criteria',
            )
          else
            ...results.map((m) => MemberCard(
                  member: m,
                  onTap:  () => Get.toNamed(
                      AppRoutes.memberDetails, arguments: m.id),
                )),
        ],
      );
    });
  }

  // ── Helpers ───────────────────────────────────────────────────
  Widget _searchField(TextEditingController c, String hint, IconData icon,
      {TextInputType? keyboardType}) {
    return TextField(
      controller:   c,
      keyboardType: keyboardType,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        hintText:   hint,
        prefixIcon: Icon(icon, size: 20),
        suffixIcon: c.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear_rounded, size: 18),
                onPressed: () => setState(() => c.clear()),
              )
            : null,
      ),
    );
  }

  Widget _filterLabel(String label) => Text(label,
      style: const TextStyle(
          fontSize:   12,
          fontWeight: FontWeight.w700,
          color:      AppColors.textHint,
          letterSpacing: 0.8));

  Widget _chipGroup({
    required List<String> options,
    required List<String> labels,
    required String?      selected,
    required void Function(String) onSelect,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(options.length, (i) {
        final isSelected = selected == options[i];
        return GestureDetector(
          onTap: () => onSelect(options[i]),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary
                  : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.surfaceBorder,
              ),
            ),
            child: Text(labels[i],
                style: TextStyle(
                    fontSize:   13,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? Colors.black
                        : AppColors.textSecondary)),
          ),
        );
      }),
    );
  }

  Widget _datePicker(String label, DateTime? date, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color:        AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: date != null
                ? AppColors.primary
                : AppColors.surfaceBorder,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_rounded,
                size:  14,
                color: date != null
                    ? AppColors.primary
                    : AppColors.textHint),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                date != null
                    ? AppFormatters.formatDate(date)
                    : label,
                style: TextStyle(
                    fontSize: 12,
                    color: date != null
                        ? AppColors.textPrimary
                        : AppColors.textHint),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
