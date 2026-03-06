import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/attendance_record.dart';
import '../providers/attendance_provider.dart';
import '../providers/auth_provider.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  int _selectedTabIndex = 0; // 0=list, 1=summary

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final from = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final to = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);
    final att = context.read<AttendanceProvider>();

    await Future.wait([
      att.loadMyRecords(user.id, from: from, to: to),
      att.loadMonthlySummary(
        user.id,
        year: _selectedMonth.year,
        month: _selectedMonth.month,
      ),
    ]);
  }

  void _previousMonth() {
    setState(() {
      _selectedMonth =
          DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    });
    _loadData();
  }

  void _nextMonth() {
    final now = DateTime.now();
    if (_selectedMonth.year == now.year && _selectedMonth.month == now.month) {
      return;
    }
    setState(() {
      _selectedMonth =
          DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    });
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử chấm công'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: _MonthSelector(
            selectedMonth: _selectedMonth,
            onPrevious: _previousMonth,
            onNext: _nextMonth,
          ),
        ),
      ),
      body: Column(
        children: [
          // Tab bar
          Container(
            color: Colors.white,
            child: Row(
              children: [
                _TabButton(
                  label: 'Danh sách',
                  isSelected: _selectedTabIndex == 0,
                  onTap: () => setState(() => _selectedTabIndex = 0),
                ),
                _TabButton(
                  label: 'Tổng kết',
                  isSelected: _selectedTabIndex == 1,
                  onTap: () => setState(() => _selectedTabIndex = 1),
                ),
              ],
            ),
          ),
          Expanded(
            child: _selectedTabIndex == 0
                ? _RecordListTab()
                : _SummaryTab(month: _selectedMonth),
          ),
        ],
      ),
    );
  }
}

class _MonthSelector extends StatelessWidget {
  final DateTime selectedMonth;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _MonthSelector({
    required this.selectedMonth,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isCurrentMonth =
        selectedMonth.year == now.year && selectedMonth.month == now.month;

    return Container(
      color: AppTheme.primaryColor,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, color: Colors.white),
            onPressed: onPrevious,
          ),
          Text(
            DateFormat('MMMM yyyy', 'vi_VN').format(selectedMonth),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.chevron_right,
              color: isCurrentMonth
                  ? Colors.white.withOpacity(0.3)
                  : Colors.white,
            ),
            onPressed: isCurrentMonth ? null : onNext,
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? AppTheme.primaryColor : Colors.transparent,
                width: 2.5,
              ),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? AppTheme.primaryColor : Colors.grey,
              fontWeight:
                  isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

class _RecordListTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<AttendanceProvider>(
      builder: (_, att, __) {
        final records = att.records;
        if (records.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                SizedBox(height: 12),
                Text(
                  'Không có dữ liệu chấm công',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: records.length,
          itemBuilder: (ctx, i) => _AttendanceListItem(record: records[i]),
        );
      },
    );
  }
}

class _AttendanceListItem extends StatelessWidget {
  final AttendanceRecord record;

  const _AttendanceListItem({required this.record});

  @override
  Widget build(BuildContext context) {
    final statusColor = AppTheme.statusColor(record.status.name);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            // Date badge
            Container(
              width: 44,
              height: 52,
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('dd').format(record.checkInTime),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                  Text(
                    DateFormat('EEE', 'vi_VN').format(record.checkInTime),
                    style: TextStyle(fontSize: 11, color: statusColor),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            // Times
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.status.displayName,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.login, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('HH:mm').format(record.checkInTime),
                        style: const TextStyle(fontSize: 13),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.logout, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        record.checkOutTime != null
                            ? DateFormat('HH:mm').format(record.checkOutTime!)
                            : '--:--',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Work hours
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  record.isCheckedOut ? record.formattedWorkHours : '--',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
                Text(
                  'làm việc',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryTab extends StatelessWidget {
  final DateTime month;

  const _SummaryTab({required this.month});

  @override
  Widget build(BuildContext context) {
    return Consumer<AttendanceProvider>(
      builder: (_, att, __) {
        final summary = att.monthlySummary;
        if (summary == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final records = att.records;
        final totalDays = DateTime(month.year, month.month + 1, 0).day;
        final workDays = _countWorkDays(month);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Overview card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        DateFormat('MMMM yyyy', 'vi_VN').format(month),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _SummaryTile(
                            label: 'Ngày công',
                            value: '${summary.presentDays}/$workDays',
                            icon: Icons.calendar_today,
                            color: AppTheme.primaryColor,
                          ),
                          _SummaryTile(
                            label: 'Đi muộn',
                            value: '${summary.lateDays}',
                            icon: Icons.schedule,
                            color: AppTheme.warningColor,
                          ),
                          _SummaryTile(
                            label: 'Vắng mặt',
                            value: '${summary.absentDays}',
                            icon: Icons.person_off,
                            color: AppTheme.errorColor,
                          ),
                        ],
                      ),
                      const Divider(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Tổng giờ làm việc',
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                          Text(
                            '${summary.totalWorkHours.toStringAsFixed(1)} giờ',
                            style: TextStyle(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Giờ chuẩn ($workDays ngày × 8h)',
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                          Text(
                            '${(workDays * 8).toStringAsFixed(0)} giờ',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Attendance bar chart by week
              if (records.isNotEmpty) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      'Chi tiết theo ngày',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _AttendanceCalendarView(
                      records: records,
                      month: month,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  int _countWorkDays(DateTime month) {
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    int workDays = 0;
    for (int d = 1; d <= daysInMonth; d++) {
      final date = DateTime(month.year, month.month, d);
      if (date.weekday != DateTime.saturday && date.weekday != DateTime.sunday) {
        workDays++;
      }
    }
    return workDays;
  }
}

class _SummaryTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}

class _AttendanceCalendarView extends StatelessWidget {
  final List<AttendanceRecord> records;
  final DateTime month;

  const _AttendanceCalendarView({
    required this.records,
    required this.month,
  });

  @override
  Widget build(BuildContext context) {
    final recordMap = {for (final r in records) r.date: r};
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final firstDayOfMonth = DateTime(month.year, month.month, 1);
    final startWeekday = firstDayOfMonth.weekday % 7; // 0=Sun, 1=Mon, ..., 6=Sat

    final headers = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];

    return Column(
      children: [
        // Day headers
        Row(
          children: headers.map((h) {
            return Expanded(
              child: Text(
                h,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        // Calendar grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 1,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
          ),
          itemCount: startWeekday + daysInMonth,
          itemBuilder: (ctx, index) {
            if (index < startWeekday) return const SizedBox.shrink();
            final day = index - startWeekday + 1;
            final date = DateTime(month.year, month.month, day);
            final dateStr =
                '${month.year}-${month.month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
            final record = recordMap[dateStr];
            final isWeekend = date.weekday == DateTime.saturday ||
                date.weekday == DateTime.sunday;
            final isToday = dateStr ==
                '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';

            Color? bgColor;
            if (record != null) {
              bgColor = AppTheme.statusColor(record.status.name).withOpacity(0.2);
            }

            return Container(
              decoration: BoxDecoration(
                color: isToday
                    ? AppTheme.primaryColor.withOpacity(0.15)
                    : bgColor,
                borderRadius: BorderRadius.circular(6),
                border: isToday
                    ? Border.all(color: AppTheme.primaryColor, width: 1.5)
                    : null,
              ),
              child: Center(
                child: Text(
                  '$day',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                    color: isWeekend
                        ? Colors.red.shade300
                        : record != null
                            ? AppTheme.statusColor(record.status.name)
                            : Colors.grey.shade700,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        // Legend
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            _LegendItem(
                color: AppTheme.successColor, label: 'Đúng giờ'),
            _LegendItem(
                color: AppTheme.warningColor, label: 'Đi muộn'),
            _LegendItem(color: Colors.orange, label: 'Về sớm'),
            _LegendItem(color: AppTheme.errorColor, label: 'Vắng'),
          ],
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration:
              BoxDecoration(color: color.withOpacity(0.5), shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
      ],
    );
  }
}
