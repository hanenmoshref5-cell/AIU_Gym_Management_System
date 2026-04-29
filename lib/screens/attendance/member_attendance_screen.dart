import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/attendance.dart';
import '../../database/attendance_dao.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/empty_state.dart';

class MemberAttendanceScreen extends StatefulWidget {
  const MemberAttendanceScreen({super.key});

  @override
  State<MemberAttendanceScreen> createState() =>
      _MemberAttendanceScreenState();
}

class _MemberAttendanceScreenState extends State<MemberAttendanceScreen> {
  final _dao     = AttendanceDao.instance;
  List<AttendanceModel> _records = [];
  bool  _loading = true;
  int?  _memberId;
  String _memberName = '';

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is Map) {
      _memberId   = args['memberId'] as int?;
      _memberName = args['memberName'] as String? ?? '';
    } else if (args is int) {
      _memberId = args;
    }
    if (_memberId != null) _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final records = await _dao.getByMember(_memberId!);
    setState(() {
      _records = records;
      _loading  = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: _memberName.isNotEmpty
            ? '$_memberName\'s Attendance'
            : 'Member Attendance',
      ),
      body: _loading
          ? const LoadingIndicator()
          : _records.isEmpty
              ? const EmptyState(
                  icon:     Icons.history_rounded,
                  title:    'No Attendance Records',
                  subtitle: 'This member has no check-in history yet',
                )
              : Column(
                  children: [
                    _buildSummary(),
                    Expanded(child: _buildList()),
                  ],
                ),
    );
  }

  Widget _buildSummary() {
    final totalVisits  = _records.length;
    final withCheckout = _records.where((r) => r.isCheckedOut).length;
    final totalMinutes = _records
        .where((r) => r.duration != null)
        .fold(0, (sum, r) => sum + r.duration!.inMinutes);
    final avgMinutes   = withCheckout > 0 ? totalMinutes ~/ withCheckout : 0;

    return Container(
      padding: const EdgeInsets.all(16),
      color:   AppColors.surface,
      child: Row(
        children: [
          _summaryItem('Total Visits', '$totalVisits', AppColors.primary),
          _summaryItem('With Checkout', '$withCheckout', AppColors.success),
          _summaryItem('Avg Duration',
              '${avgMinutes}min', AppColors.accent),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontSize:   22,
                  fontWeight: FontWeight.w800,
                  color:      color)),
          Text(label,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textSecondary),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildList() {
    return ListView.builder(
      padding:     const EdgeInsets.all(16),
      itemCount:   _records.length,
      itemBuilder: (_, i) {
        final a        = _records[i];
        final duration = a.duration;
        return Container(
          margin:   const EdgeInsets.only(bottom: 8),
          padding:  const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color:        AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border:       Border.all(color: AppColors.surfaceBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color:        AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.login_rounded,
                    color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppFormatters.formatDateTime(a.checkInTime),
                        style: const TextStyle(
                            fontSize:   13,
                            fontWeight: FontWeight.w600,
                            color:      AppColors.textPrimary)),
                    if (a.checkOutTime != null)
                      Text(
                        'Checkout: ${AppFormatters.formatTime(a.checkOutTime)}',
                        style: const TextStyle(
                            fontSize: 11,
                            color:    AppColors.textSecondary),
                      )
                    else
                      const Text('No checkout recorded',
                          style: TextStyle(
                              fontSize: 11, color: AppColors.textHint)),
                  ],
                ),
              ),
              if (duration != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color:        AppColors.accent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(AppFormatters.formatDuration(duration),
                      style: const TextStyle(
                          fontSize:   11,
                          fontWeight: FontWeight.w600,
                          color:      AppColors.accent)),
                ),
            ],
          ),
        );
      },
    );
  }
}
