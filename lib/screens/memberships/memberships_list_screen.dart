import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/membership_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../config/routes.dart';
import '../../models/membership.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import '../../utils/date_helpers.dart';
import '../../widgets/custom_drawer.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/empty_state.dart';

class MembershipsListScreen extends StatefulWidget {
  const MembershipsListScreen({super.key});

  @override
  State<MembershipsListScreen> createState() => _MembershipsListScreenState();
}

class _MembershipsListScreenState extends State<MembershipsListScreen>
    with SingleTickerProviderStateMixin {
  late final MembershipController _ctrl;
  late TabController _tabCtrl;
  final _auth = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    if (!Get.isRegistered<MembershipController>()) {
      Get.put(MembershipController());
    }
    _ctrl = Get.find<MembershipController>();
    _ctrl.loadMemberships();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const CustomDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildTabs(),
            Expanded(
              child: TabBarView(
                controller: _tabCtrl,
                children: [
                  _buildList('all'),
                  _buildList('active'),
                  _buildList('expired'),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _auth.canManageMembers
          ? FloatingActionButton.extended(
              onPressed: () async {
                await Get.toNamed(AppRoutes.addMembership);
                _ctrl.loadMemberships();
              },
              icon:  const Icon(Icons.add_rounded, color: Colors.black),
              label: const Text('New Plan',
                  style: TextStyle(
                      color: Colors.black, fontWeight: FontWeight.w700)),
              backgroundColor: AppColors.primary,
            )
          : null,
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      decoration: const BoxDecoration(
        color:  AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.surfaceBorder)),
      ),
      child: Row(
        children: [
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu_rounded,
                  color: AppColors.textPrimary),
              onPressed: () => Scaffold.of(ctx).openDrawer(),
            ),
          ),
          const Expanded(
            child: Text('Memberships',
                style: TextStyle(
                    fontSize:   20,
                    fontWeight: FontWeight.w800,
                    color:      AppColors.textPrimary)),
          ),
          // Financial report button
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded,
                color: AppColors.primary),
            tooltip: 'Financial Report',
            onPressed: () =>
                Get.toNamed(AppRoutes.paymentsList),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      color: AppColors.surface,
      child: TabBar(
        controller: _tabCtrl,
        tabs: const [
          Tab(text: 'All'),
          Tab(text: 'Active'),
          Tab(text: 'Expired'),
        ],
      ),
    );
  }

  Widget _buildList(String filter) {
    return Obx(() {
      if (_ctrl.isLoading.value) {
        return const LoadingIndicator(message: 'Loading...');
      }

      final all = _ctrl.memberships;
      List<MembershipModel> list;

      switch (filter) {
        case 'active':
          list = all.where((m) =>
              m.isActive && !m.isExpired).toList();
        case 'expired':
          list = all.where((m) =>
              m.isExpired || !m.isActive).toList();
        default:
          list = all.toList();
      }

      if (list.isEmpty) {
        return EmptyState(
          icon:        Icons.card_membership_rounded,
          title:       'No Memberships',
          subtitle:    'No ${filter == 'all' ? '' : filter} memberships found',
          actionLabel: _auth.canManageMembers ? 'Add Plan' : null,
          onAction:    _auth.canManageMembers
              ? () => Get.toNamed(AppRoutes.addMembership)
              : null,
        );
      }

      return RefreshIndicator(
        color:    AppColors.primary,
        onRefresh:_ctrl.loadMemberships,
        child: ListView.builder(
          padding:     const EdgeInsets.fromLTRB(16, 12, 16, 100),
          itemCount:   list.length,
          itemBuilder: (_, i) => _membershipCard(list[i]),
        ),
      );
    });
  }

  Widget _membershipCard(MembershipModel ms) {
    final daysLeft = DateHelpers.daysUntilExpiry(ms.endDate);
    final isExpiringSoon = ms.isCurrent &&
        DateHelpers.isExpiringSoon(ms.endDate);

    Color statusColor;
    String statusLabel;
    if (!ms.isActive) {
      statusColor = AppColors.statusSuspend;
      statusLabel = 'Cancelled';
    } else if (ms.isExpired) {
      statusColor = AppColors.statusExpired;
      statusLabel = 'Expired';
    } else if (isExpiringSoon) {
      statusColor = AppColors.warning;
      statusLabel = 'Expiring';
    } else {
      statusColor = AppColors.statusActive;
      statusLabel = 'Active';
    }

    return Container(
      margin:   const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          // ── Header ──────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color:        statusColor.withOpacity(0.06),
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    color:        statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.card_membership_rounded,
                      color: statusColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ms.memberName ?? '—',
                          style: const TextStyle(
                              fontSize:   15,
                              fontWeight: FontWeight.w700,
                              color:      AppColors.textPrimary)),
                      Text(ms.membershipNumber ?? '—',
                          style: const TextStyle(
                              fontSize: 12,
                              color:    AppColors.primary,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color:        statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(statusLabel,
                      style: TextStyle(
                          fontSize:   11,
                          fontWeight: FontWeight.w700,
                          color:      statusColor)),
                ),
              ],
            ),
          ),

          // ── Details ──────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    _detailItem(Icons.fitness_center_rounded,
                        'Type', ms.membershipTypeName ?? '—'),
                    _detailItem(Icons.attach_money_rounded,
                        'Price',
                        AppFormatters.formatCurrency(ms.pricePaid)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _detailItem(Icons.calendar_today_rounded,
                        'Start',
                        AppFormatters.formatDate(ms.startDate)),
                    _detailItem(Icons.event_rounded,
                        'End',
                        AppFormatters.formatDate(ms.endDate)),
                  ],
                ),
                if (ms.isCurrent) ...[
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: _progress(ms),
                    backgroundColor: AppColors.surfaceBorder,
                    valueColor:
                        AlwaysStoppedAnimation(statusColor),
                    borderRadius: BorderRadius.circular(4),
                    minHeight:    6,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text(DateHelpers.expiryLabel(ms.endDate),
                          style: TextStyle(
                              fontSize: 11, color: statusColor,
                              fontWeight: FontWeight.w600)),
                      Text('$daysLeft days left',
                          style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textHint)),
                    ],
                  ),
                ],

                // ── Actions ────────────────────────────────────
                if (_auth.canManageMembers) ...[
                  const SizedBox(height: 12),
                  const Divider(color: AppColors.surfaceBorder),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (ms.isCurrent) ...[
                        Expanded(
                          child: _actionBtn(
                            Icons.refresh_rounded,
                            'Renew',
                            AppColors.primary,
                            () => Get.toNamed(
                                AppRoutes.renewMembership,
                                arguments: ms),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _actionBtn(
                            Icons.cancel_rounded,
                            'Cancel',
                            AppColors.error,
                            () => Get.toNamed(
                                AppRoutes.cancelMembership,
                                arguments: ms),
                          ),
                        ),
                      ] else ...[
                        Expanded(
                          child: _actionBtn(
                            Icons.refresh_rounded,
                            'Renew Plan',
                            AppColors.primary,
                            () => Get.toNamed(
                                AppRoutes.renewMembership,
                                arguments: ms),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  double _progress(MembershipModel ms) {
    final total = ms.endDate.difference(ms.startDate).inDays;
    final elapsed = DateTime.now().difference(ms.startDate).inDays;
    if (total <= 0) return 1.0;
    return (elapsed / total).clamp(0.0, 1.0);
  }

  Widget _detailItem(IconData icon, String label, String value) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.textHint),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.textHint)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 13,
                      color:    AppColors.textPrimary,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionBtn(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color:        color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border:       Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    fontSize:   12,
                    fontWeight: FontWeight.w600,
                    color:      color)),
          ],
        ),
      ),
    );
  }
}
