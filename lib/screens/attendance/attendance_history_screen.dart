import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/attendance_controller.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import '../../utils/date_helpers.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/empty_state.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  late final AttendanceController _ctrl;
  DateTime? _filterFrom;
  DateTime? _filterTo;
  final _searchCtr = TextEditingController();
  String    _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _ctrl = Get.find<AttendanceController>();
    _ctrl.loadAllAttendance();
  }

  @override
  void dispose() {
    _searchCtr.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange() async {
    final range = await showDateRangePicker(
      context:   context,
      firstDate: DateTime(2020),
      lastDate:  DateTime.now(),
      builder:   (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary:   AppColors.primary,
            onPrimary: Colors.black,
            surface:   AppColors.surface,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (range != null) {
      setState(() {
        _filterFrom = range.start;
        _filterTo   = range.end;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Attendance History',
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range_rounded,
                color: AppColors.primary),
            onPressed: _pickDateRange,
          ),
          if (_filterFrom != null)
            IconButton(
              icon: const Icon(Icons.clear_rounded,
                  color: AppColors.error, size: 20),
              onPressed: () => setState(() {
                _filterFrom = null;
                _filterTo   = null;
              }),
            ),
        ],
      ),
      body: Column(
        children: [
          // Search
          Container(
            color:   AppColors.surface,
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchCtr,
              onChanged:  (v) => setState(() => _searchQuery = v),
              style: const TextStyle(
                  color: AppColors.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                hintText:   'Search by member name...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () => setState(() {
                          _searchCtr.clear();
                          _searchQuery = '';
                        }),
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
              ),
            ),
          ),

          // Filter indicator
          if (_filterFrom != null)
            Container(
              color:   AppColors.primary.withOpacity(0.08),
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              child: Row(children: [
                const Icon(Icons.filter_list_rounded,
                    size: 14, color: AppColors.primary),
                const SizedBox(width: 6),
                Text(
                  '${AppFormatters.formatDate(_filterFrom)} → '
                  '${AppFormatters.formatDate(_filterTo ?? _filterFrom!)}',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.primary),
                ),
              ]),
            ),

          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildList() {
    return Obx(() {
      if (_ctrl.isLoading.value) {
        return const LoadingIndicator(message: 'Loading history...');
      }

      var list = _ctrl.allAttendance.toList();

      // Filter by date
      if (_filterFrom != null) {
        final from = DateHelpers.startOfDay(_filterFrom!);
        final to   = DateHelpers.endOfDay(_filterTo ?? _filterFrom!);
        list = list.where((a) =>
            a.checkInTime.isAfter(from) &&
            a.checkInTime.isBefore(to)).toList();
      }

      // Filter by search
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        list = list.where((a) =>
            (a.memberName ?? '').toLowerCase().contains(q) ||
            (a.membershipNumber ?? '').toLowerCase().contains(q)).toList();
      }

      if (list.isEmpty) {
        return const EmptyState(
          icon:     Icons.history_rounded,
          title:    'No Records Found',
          subtitle: 'Try adjusting your filters',
        );
      }

      // Group by date
      final grouped = <String, List>{}; 
      for (final a in list) {
        final key = AppFormatters.formatDate(a.checkInTime);
        grouped.putIfAbsent(key, () => []).add(a);
      }

      return ListView.builder(
        padding:     const EdgeInsets.all(16),
        itemCount:   grouped.length,
        itemBuilder: (_, i) {
          final dateKey = grouped.keys.elementAt(i);
          final dayList = grouped[dateKey]!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8, top: 4),
                child: Row(children: [
                  Text(dateKey,
                      style: const TextStyle(
                          fontSize:   13,
                          fontWeight: FontWeight.w700,
                          color:      AppColors.textSecondary)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color:        AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text('${dayList.length}',
                        style: const TextStyle(
                            fontSize: 11,
                            color:    AppColors.textHint)),
                  ),
                ]),
              ),
              ...dayList.map((a) => _tile(a)),
              const SizedBox(height: 8),
            ],
          );
        },
      );
    });
  }

  Widget _tile(dynamic a) {
    final duration = a.duration as Duration?;
    return Container(
      margin:   const EdgeInsets.only(bottom: 6),
      padding:  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: AppColors.surfaceBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius:          18,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            backgroundImage: a.memberPhoto != null
                ? FileImage(File(a.memberPhoto as String))
                : null,
            child: a.memberPhoto == null
                ? Text(
                    AppFormatters.initials(a.memberName ?? '?'),
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700))
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.memberName ?? '—',
                    style: const TextStyle(
                        fontSize:   13,
                        fontWeight: FontWeight.w600,
                        color:      AppColors.textPrimary)),
                Row(children: [
                  Text(AppFormatters.formatTime(a.checkInTime),
                      style: const TextStyle(
                          fontSize: 11,
                          color:    AppColors.success)),
                  if (a.checkOutTime != null) ...[
                    const Text(' → ',
                        style: TextStyle(
                            fontSize: 10, color: AppColors.textHint)),
                    Text(AppFormatters.formatTime(a.checkOutTime),
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.accent)),
                  ],
                ]),
              ],
            ),
          ),
          if (duration != null)
            Text(AppFormatters.formatDuration(duration),
                style: const TextStyle(
                    fontSize:   11,
                    fontWeight: FontWeight.w600,
                    color:      AppColors.textSecondary))
          else
            const Text('No checkout',
                style: TextStyle(
                    fontSize: 10, color: AppColors.textHint)),
        ],
      ),
    );
  }
}
