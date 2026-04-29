import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../controllers/membership_controller.dart';
import '../../config/routes.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_drawer.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/empty_state.dart';

class PaymentsListScreen extends StatefulWidget {
  const PaymentsListScreen({super.key});

  @override
  State<PaymentsListScreen> createState() => _PaymentsListScreenState();
}

class _PaymentsListScreenState extends State<PaymentsListScreen>
    with SingleTickerProviderStateMixin {
  late final MembershipController _ctrl;
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    if (!Get.isRegistered<MembershipController>()) {
      Get.put(MembershipController());
    }
    _ctrl = Get.find<MembershipController>();
    _ctrl.loadPayments();
    _ctrl.loadFinancialReport();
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
                  _buildPaymentsList(),
                  _buildReport(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Get.toNamed(AppRoutes.addPayment);
          _ctrl.loadPayments();
          _ctrl.loadFinancialReport();
        },
        icon:  const Icon(Icons.add_rounded, color: Colors.black),
        label: const Text('Add Payment',
            style: TextStyle(
                color: Colors.black, fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.primary,
      ),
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
            child: Text('Payments',
                style: TextStyle(
                    fontSize:   20,
                    fontWeight: FontWeight.w800,
                    color:      AppColors.textPrimary)),
          ),
          Obx(() {
            final total = (_ctrl.financialReport['totalRevenue'] as num?)
                    ?.toDouble() ??
                0;
            return Text(AppFormatters.formatCurrency(total),
                style: const TextStyle(
                    fontSize:   14,
                    fontWeight: FontWeight.w700,
                    color:      AppColors.primary));
          }),
          const SizedBox(width: 8),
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
          Tab(text: 'Transactions'),
          Tab(text: 'Financial Report'),
        ],
      ),
    );
  }

  // ── Payments List ─────────────────────────────────────────────
  Widget _buildPaymentsList() {
    return Obx(() {
      if (_ctrl.isLoading.value) {
        return const LoadingIndicator(message: 'Loading payments...');
      }
      final list = _ctrl.payments;
      if (list.isEmpty) {
        return const EmptyState(
          icon:     Icons.receipt_long_rounded,
          title:    'No Payments Yet',
          subtitle: 'Payment records will appear here',
        );
      }
      return RefreshIndicator(
        color:    AppColors.primary,
        onRefresh:_ctrl.loadPayments,
        child: ListView.builder(
          padding:     const EdgeInsets.fromLTRB(16, 12, 16, 100),
          itemCount:   list.length,
          itemBuilder: (_, i) {
            final p = list[i];
            return Container(
              margin:   const EdgeInsets.only(bottom: 8),
              padding:  const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color:        AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.surfaceBorder),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color:        AppColors.success.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _payIcon(p.paymentMethod),
                      color: AppColors.success, size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.memberName ?? '—',
                            style: const TextStyle(
                                fontSize:   14,
                                fontWeight: FontWeight.w700,
                                color:      AppColors.textPrimary)),
                        Text(p.membershipTypeName ?? '—',
                            style: const TextStyle(
                                fontSize: 12,
                                color:    AppColors.textSecondary)),
                        Text(AppFormatters.formatDateTime(p.paymentDate),
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.textHint)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(AppFormatters.formatCurrency(p.amount),
                          style: const TextStyle(
                              fontSize:   15,
                              fontWeight: FontWeight.w800,
                              color:      AppColors.success)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color:        AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          AppFormatters.paymentMethodLabel(
                              p.paymentMethod),
                          style: const TextStyle(
                              fontSize: 9,
                              color:    AppColors.textHint),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      );
    });
  }

  // ── Financial Report ──────────────────────────────────────────
  Widget _buildReport() {
    return Obx(() {
      if (_ctrl.reportLoading.value) {
        return const LoadingIndicator(message: 'Loading report...');
      }
      final report = _ctrl.financialReport;
      if (report.isEmpty) {
        return const EmptyState(
          icon:     Icons.bar_chart_rounded,
          title:    'No Data Yet',
          subtitle: 'Financial data will appear here',
        );
      }

      final totalRevenue   = (report['totalRevenue']   as num?)?.toDouble() ?? 0;
      final monthlyRevenue = (report['monthlyRevenue'] as num?)?.toDouble() ?? 0;
      final pendingAmount  = (report['pendingAmount']  as num?)?.toDouble() ?? 0;
      final activeMships   = report['activeMemberships'] ?? 0;
      final byMonth        = (report['byMonth'] as List?) ?? [];
      final byType         = (report['byType']  as List?) ?? [];
      final byMethod       = (report['byMethod'] as List?) ?? [];

      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Summary Cards ──────────────────────────────────
            Row(
              children: [
                _summaryCard('Total Revenue',
                    AppFormatters.formatCurrency(totalRevenue),
                    Icons.account_balance_wallet_rounded,
                    AppColors.success),
                const SizedBox(width: 10),
                _summaryCard('This Month',
                    AppFormatters.formatCurrency(monthlyRevenue),
                    Icons.calendar_month_rounded,
                    AppColors.primary),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _summaryCard('Pending',
                    AppFormatters.formatCurrency(pendingAmount),
                    Icons.pending_rounded,
                    AppColors.warning),
                const SizedBox(width: 10),
                _summaryCard('Active Plans',
                    '$activeMships',
                    Icons.card_membership_rounded,
                    AppColors.accent),
              ],
            ),
            const SizedBox(height: 24),

            // ── Monthly Revenue Chart ──────────────────────────
            if (byMonth.isNotEmpty) ...[
              _chartTitle('Monthly Revenue (Last 6 Months)'),
              const SizedBox(height: 12),
              _buildMonthlyChart(byMonth),
              const SizedBox(height: 24),
            ],

            // ── By Type ───────────────────────────────────────
            if (byType.isNotEmpty) ...[
              _chartTitle('Revenue by Membership Type'),
              const SizedBox(height: 12),
              _buildByTypeList(byType),
              const SizedBox(height: 24),
            ],

            // ── By Method ─────────────────────────────────────
            if (byMethod.isNotEmpty) ...[
              _chartTitle('Revenue by Payment Method'),
              const SizedBox(height: 12),
              _buildByMethodList(byMethod, totalRevenue),
            ],
            const SizedBox(height: 20),
          ],
        ),
      );
    });
  }

  Widget _buildMonthlyChart(List data) {
    return Container(
      height:  160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border:       Border.all(color: AppColors.surfaceBorder),
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: _maxValue(data),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (g, gi, r, ri) => BarTooltipItem(
                AppFormatters.formatCurrency(r.toY),
                const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 11),
              ),
            ),
          ),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, m) {
                  if (v.toInt() >= data.length) return const SizedBox.shrink();
                  final month = data[v.toInt()]['month'] as String? ?? '';
                  final parts = month.split('-');
                  final label = parts.length == 2
                      ? ['Jan','Feb','Mar','Apr','May','Jun',
                         'Jul','Aug','Sep','Oct','Nov','Dec']
                            [int.parse(parts[1]) - 1]
                      : month;
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(label,
                        style: const TextStyle(
                            fontSize: 9, color: AppColors.textHint)),
                  );
                },
              ),
            ),
            leftTitles:   const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData:   const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(data.length, (i) {
            final total = (data[i]['total'] as num?)?.toDouble() ?? 0;
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY:   total,
                  width: 20,
                  borderRadius: BorderRadius.circular(6),
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primary],
                    begin:  Alignment.bottomCenter,
                    end:    Alignment.topCenter,
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildByTypeList(List data) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border:       Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        children: List.generate(data.length, (i) {
          final item  = data[i];
          final name  = item['name']  as String? ?? '';
          final total = (item['total'] as num?)?.toDouble() ?? 0;
          final count = item['count'] as int?   ?? 0;
          final color = AppColors.chartColors[i % AppColors.chartColors.length];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(
                  width: 10, height: 10,
                  decoration: BoxDecoration(
                      color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: const TextStyle(
                              fontSize:   13,
                              fontWeight: FontWeight.w600,
                              color:      AppColors.textPrimary)),
                      Text('$count plans sold',
                          style: const TextStyle(
                              fontSize: 11,
                              color:    AppColors.textHint)),
                    ],
                  ),
                ),
                Text(AppFormatters.formatCurrency(total),
                    style: const TextStyle(
                        fontSize:   13,
                        fontWeight: FontWeight.w700,
                        color:      AppColors.textPrimary)),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildByMethodList(List data, double totalRevenue) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border:       Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        children: data.map((item) {
          final method = item['payment_method'] as String? ?? '';
          final total  = (item['total'] as num?)?.toDouble() ?? 0;
          final count  = item['count'] as int? ?? 0;
          final pct    = totalRevenue > 0 ? total / totalRevenue : 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(_payIcon(method),
                        size: 16, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                          AppFormatters.paymentMethodLabel(method),
                          style: const TextStyle(
                              fontSize:   13,
                              color:      AppColors.textPrimary)),
                    ),
                    Text('$count transactions',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textHint)),
                    const SizedBox(width: 8),
                    Text(AppFormatters.formatCurrency(total),
                        style: const TextStyle(
                            fontSize:   13,
                            fontWeight: FontWeight.w700,
                            color:      AppColors.textPrimary)),
                  ],
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value:           pct,
                  backgroundColor: AppColors.surfaceBorder,
                  valueColor:
                      const AlwaysStoppedAnimation(AppColors.primary),
                  borderRadius:    BorderRadius.circular(4),
                  minHeight:       4,
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────
  Widget _summaryCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color:        AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border:       Border.all(color: AppColors.surfaceBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(value,
                style: const TextStyle(
                    fontSize:   18,
                    fontWeight: FontWeight.w800,
                    color:      AppColors.textPrimary)),
            Text(title,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _chartTitle(String title) => Text(title,
      style: const TextStyle(
          fontSize:   14,
          fontWeight: FontWeight.w700,
          color:      AppColors.textPrimary));

  double _maxValue(List data) {
    if (data.isEmpty) return 100;
    final max = data
        .map((e) => (e['total'] as num?)?.toDouble() ?? 0)
        .reduce((a, b) => a > b ? a : b);
    return max * 1.2;
  }

  IconData _payIcon(String method) {
    switch (method) {
      case 'card':          return Icons.credit_card_rounded;
      case 'bank_transfer': return Icons.account_balance_rounded;
      default:              return Icons.money_rounded;
    }
  }
}
