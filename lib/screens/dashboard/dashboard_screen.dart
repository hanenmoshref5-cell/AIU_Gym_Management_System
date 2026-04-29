import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../controllers/auth_controller.dart';
import '../../config/routes.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import '../../utils/date_helpers.dart';
import '../../widgets/custom_drawer.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/stat_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _auth = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    _auth.loadDashboardStats();
  } 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const CustomDrawer(),
      body: SafeArea(
        child: Obx(() {
          if (_auth.statsLoading.value) {
            return const LoadingIndicator(message: 'Loading dashboard...');
          }
          return RefreshIndicator(
            color:       AppColors.primary,
            onRefresh:   _auth.loadDashboardStats,
            child: CustomScrollView(
              slivers: [
                _buildAppBar(),
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildGreeting(),
                      const SizedBox(height: 24),
                      _buildStatCards(),
                      const SizedBox(height: 28),
                      _buildQuickActions(),
                      const SizedBox(height: 28),
                      _buildWeeklyChart(),
                      const SizedBox(height: 28),
                      _buildExpiringSoon(),
                      const SizedBox(height: 20),
                    ]),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // ── SliverAppBar ──────────────────────────────────────────────
  Widget _buildAppBar() {
    return SliverAppBar(
      floating:        true,
      backgroundColor: AppColors.surface,
      elevation:       0,
      leading: Builder(
        builder: (ctx) => IconButton(
          icon: const Icon(Icons.menu_rounded, color: AppColors.textPrimary),
          onPressed: () => Scaffold.of(ctx).openDrawer(),
        ),
      ),
      title: Row(
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              gradient:     AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.fitness_center_rounded,
                color: Colors.black, size: 16),
          ),
          const SizedBox(width: 10),
          const Text('Gym Manager',
              style: TextStyle(
                  fontSize:   18,
                  fontWeight: FontWeight.w800,
                  color:      AppColors.textPrimary)),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_rounded,
              color: AppColors.textSecondary),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.logout_rounded,
              color: AppColors.textSecondary),
          onPressed: _auth.logout,
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.surfaceBorder),
      ),
    );
  }

  // ── Greeting ──────────────────────────────────────────────────
  Widget _buildGreeting() {
    final user  = _auth.currentUser.value;
    final hour  = DateTime.now().hour;
    final greet = hour < 12
        ? 'Good Morning'
        : hour < 17
            ? 'Good Afternoon'
            : 'Good Evening';
    final firstName = user?.fullName.split(' ').first ?? '';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$greet,',
                style: const TextStyle(
                    fontSize: 14, color: AppColors.textSecondary)),
            Text(firstName,
                style: const TextStyle(
                    fontSize:   24,
                    fontWeight: FontWeight.w800,
                    color:      AppColors.textPrimary)),
          ],
        ),
        Text(AppFormatters.formatDate(DateTime.now()),
            style: const TextStyle(
                fontSize: 13, color: AppColors.textHint)),
      ],
    );
  }

  // ── Stat Cards ────────────────────────────────────────────────
  Widget _buildStatCards() {
    final stats = _auth.dashboardStats;

    final totalMembers      = stats['totalMembers']     ?? 0;
    final todayAttendance   = stats['todayAttendance']  ?? 0;
    final monthlyRevenue    = (stats['monthlyRevenue']  as num?)?.toDouble() ?? 0.0;
    final activeMemberships = stats['activeMemberships']?? 0;
    final newMembers        = stats['newMembers']       ?? 0;
    final expiringSoon      = (stats['expiringSoon']    as List?)?.length ?? 0;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StatCard(
                title:    'Total Members',
                value:    '$totalMembers',
                icon:     Icons.people_rounded,
                color:    AppColors.primary,
                subtitle: '+$newMembers this month',
                onTap:    () => Get.toNamed(AppRoutes.membersList),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                title:    'Today\'s Check-ins',
                value:    '$todayAttendance',
                icon:     Icons.how_to_reg_rounded,
                color:    AppColors.accent,
                onTap:    () => Get.toNamed(AppRoutes.checkInOut),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatCard(
                title:    'Monthly Revenue',
                value:    AppFormatters.formatCurrency(monthlyRevenue),
                icon:     Icons.attach_money_rounded,
                color:    AppColors.success,
                onTap:    () => Get.toNamed(AppRoutes.paymentsList),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                title:    'Active Plans',
                value:    '$activeMemberships',
                icon:     Icons.card_membership_rounded,
                color:    AppColors.warning,
                subtitle: expiringSoon > 0
                    ? '$expiringSoon expiring soon'
                    : null,
                onTap:    () => Get.toNamed(AppRoutes.membershipsList),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Quick Actions ─────────────────────────────────────────────
  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Quick Actions',
            style: TextStyle(
                fontSize:   16,
                fontWeight: FontWeight.w700,
                color:      AppColors.textPrimary)),
        const SizedBox(height: 14),
        Row(
          children: [
            _actionBtn(Icons.person_add_rounded,   'Add Member',
                AppColors.primary, AppRoutes.addMember),
            const SizedBox(width: 10),
            _actionBtn(Icons.how_to_reg_rounded,   'Check In',
                AppColors.accent,   AppRoutes.checkInOut),
            const SizedBox(width: 10),
            _actionBtn(Icons.card_membership_rounded, 'New Plan',
                AppColors.warning,  AppRoutes.addMembership),
            const SizedBox(width: 10),
            _actionBtn(Icons.search_rounded,        'Search',
                AppColors.success,  AppRoutes.advancedSearch),
          ],
        ),
                const SizedBox(height: 14),
        Row(
          children: [
            _actionBtn(Icons.person_outline_sharp,   'ُEdit Member',
                AppColors.primary, AppRoutes.editMember),
          ],
        ),
      ],
    );
  }

  Widget _actionBtn(IconData icon, String label, Color color, String route) {
    return Expanded(
      child: GestureDetector(
        onTap: () => Get.toNamed(route),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color:        color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(14),
            border:       Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              Text(label,
                  style: TextStyle(
                      fontSize:   10,
                      fontWeight: FontWeight.w600,
                      color:      color),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  // ── Weekly Chart ──────────────────────────────────────────────
  Widget _buildWeeklyChart() {
    final weekly = (_auth.dashboardStats['weeklyAttendance'] as List?) ?? [];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border:       Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Weekly Attendance',
                  style: TextStyle(
                      fontSize:   15,
                      fontWeight: FontWeight.w700,
                      color:      AppColors.textPrimary)),
              Text('Last 7 days',
                  style: TextStyle(
                      fontSize: 12, color: AppColors.textHint)),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 140,
            child: weekly.isEmpty
                ? const Center(
                    child: Text('No data yet',
                        style: TextStyle(color: AppColors.textHint)))
                : BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY:      _maxY(weekly),
                      barTouchData: BarTouchData(
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipItem: (g, gi, r, ri) =>
                              BarTooltipItem('${r.toY.toInt()}',
                                  const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w700)),
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (v, m) {
                              if (v.toInt() >= weekly.length) {
                                return const SizedBox.shrink();
                              }
                              final dateStr =
                                  weekly[v.toInt()]['date'] as String? ?? '';
                              final dt = DateTime.tryParse(dateStr);
                              if (dt == null) return const SizedBox.shrink();
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  DateHelpers.isToday(dt) ? 'Today'
                                      : ['Mon','Tue','Wed','Thu','Fri','Sat','Sun']
                                          [dt.weekday - 1],
                                  style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.textHint),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      gridData:  const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      barGroups: List.generate(weekly.length, (i) {
                        final count =
                            (weekly[i]['count'] as int? ?? 0).toDouble();
                        return BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY:   count,
                              width: 18,
                              borderRadius: BorderRadius.circular(6),
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.primaryDark,
                                  AppColors.primary
                                ],
                                begin: Alignment.bottomCenter,
                                end:   Alignment.topCenter,
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  double _maxY(List data) {
    if (data.isEmpty) return 10;
    final max = data
        .map((e) => (e['count'] as int? ?? 0))
        .reduce((a, b) => a > b ? a : b);
    return (max + 2).toDouble();
  }

  // ── Expiring Soon ─────────────────────────────────────────────
  Widget _buildExpiringSoon() {
    final expiring =
        (_auth.dashboardStats['expiringSoon'] as List?) ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Text('Expiring Soon',
                    style: TextStyle(
                        fontSize:   16,
                        fontWeight: FontWeight.w700,
                        color:      AppColors.textPrimary)),
                if (expiring.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color:        AppColors.warning.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('${expiring.length}',
                        style: const TextStyle(
                            fontSize:   11,
                            color:      AppColors.warning,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ],
            ),
            TextButton(
              onPressed: () => Get.toNamed(AppRoutes.membershipsList),
              child: const Text('View All',
                  style:
                      TextStyle(fontSize: 13, color: AppColors.primary)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (expiring.isEmpty)
          Container(
            width:   double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color:        AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border:       Border.all(color: AppColors.surfaceBorder),
            ),
            child: const Center(
              child: Text('No memberships expiring soon 🎉',
                  style: TextStyle(
                      fontSize: 14, color: AppColors.textSecondary)),
            ),
          )
        else
          ...expiring.map((e) => _expiringTile(e)),
      ],
    );
  }

  Widget _expiringTile(Map<String, dynamic> item) {
    final name     = item['full_name']  as String? ?? '';
    final endDate  = item['end_date']   as String? ?? '';
    final typeName = item['type_name']  as String? ?? '';
    final dt       = DateTime.tryParse(endDate);
    final days     = dt != null ? DateHelpers.daysUntilExpiry(dt) : 0;
    final color    = days <= 3
        ? AppColors.error
        : days <= 5
            ? AppColors.warning
            : AppColors.accent;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color:        color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.warning_amber_rounded, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontSize:   14,
                        fontWeight: FontWeight.w600,
                        color:      AppColors.textPrimary)),
                Text(typeName,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(days == 0 ? 'Today' : '$days days',
                  style: TextStyle(
                      fontSize:   13,
                      fontWeight: FontWeight.w700,
                      color:      color)),
              Text(dt != null ? AppFormatters.formatDate(dt) : '',
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textHint)),
            ],
          ),
        ],
      ),
    );
  }
}
