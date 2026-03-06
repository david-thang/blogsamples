import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/attendance_record.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/auth_provider.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    final att = context.read<AttendanceProvider>();
    final dateStr = _formatDate(_selectedDate);
    await att.loadAllRecords(
      from: DateTime(_selectedDate.year, _selectedDate.month, 1),
      to: DateTime(_selectedDate.year, _selectedDate.month + 1, 0),
    );
  }

  String _formatDate(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản trị viên'),
        actions: [
          IconButton(
            icon: const Icon(Icons.people),
            tooltip: 'Quản lý nhân viên',
            onPressed: () => Navigator.pushNamed(
              context,
              AppConstants.routeEmployeeManagement,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (mounted) {
                Navigator.pushReplacementNamed(context, AppConstants.routeLogin);
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header stats
              _HeaderStats(),
              const SizedBox(height: 16),

              // Date filter
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Text(
                      'Chấm công ngày',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const Spacer(),
                    OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(
                        DateFormat('dd/MM/yyyy').format(_selectedDate),
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),

              // Today's attendance list
              _DailyAttendanceList(dateStr: _formatDate(_selectedDate)),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderStats extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<AttendanceProvider>(
      builder: (_, att, __) {
        final records = att.allRecords;
        final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
        final todayRecords = records.where((r) => r.date == today).toList();

        final presentCount =
            todayRecords.where((r) => r.status != AttendanceStatus.absent).length;
        final lateCount = todayRecords
            .where((r) => r.status == AttendanceStatus.late)
            .length;
        final checkedOut = todayRecords.where((r) => r.isCheckedOut).length;

        return Container(
          color: AppTheme.primaryColor,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hôm nay, ${DateFormat('EEEE dd/MM', 'vi_VN').format(DateTime.now())}',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _StatCard(
                    label: 'Đã vào',
                    value: '$presentCount',
                    icon: Icons.login,
                    bgColor: Colors.white.withOpacity(0.15),
                  ),
                  const SizedBox(width: 12),
                  _StatCard(
                    label: 'Đi muộn',
                    value: '$lateCount',
                    icon: Icons.schedule,
                    bgColor: Colors.white.withOpacity(0.15),
                  ),
                  const SizedBox(width: 12),
                  _StatCard(
                    label: 'Đã về',
                    value: '$checkedOut',
                    icon: Icons.logout,
                    bgColor: Colors.white.withOpacity(0.15),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color bgColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyAttendanceList extends StatelessWidget {
  final String dateStr;

  const _DailyAttendanceList({required this.dateStr});

  @override
  Widget build(BuildContext context) {
    return Consumer<AttendanceProvider>(
      builder: (_, att, __) {
        final records = att.allRecords
            .where((r) => r.date == dateStr)
            .toList();

        if (records.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
                  SizedBox(height: 8),
                  Text(
                    'Không có dữ liệu chấm công',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: records.length,
          padding: const EdgeInsets.only(bottom: 16),
          itemBuilder: (ctx, i) => _AdminAttendanceItem(record: records[i]),
        );
      },
    );
  }
}

class _AdminAttendanceItem extends StatelessWidget {
  final AttendanceRecord record;

  const _AdminAttendanceItem({required this.record});

  @override
  Widget build(BuildContext context) {
    final statusColor = AppTheme.statusColor(record.status.name);

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: statusColor.withOpacity(0.15),
          child: Text(
            record.userName.isNotEmpty ? record.userName[0] : '?',
            style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          record.userName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Row(
          children: [
            const Icon(Icons.login, size: 13, color: Colors.grey),
            const SizedBox(width: 2),
            Text(DateFormat('HH:mm').format(record.checkInTime)),
            if (record.checkOutTime != null) ...[
              const SizedBox(width: 8),
              const Icon(Icons.logout, size: 13, color: Colors.grey),
              const SizedBox(width: 2),
              Text(DateFormat('HH:mm').format(record.checkOutTime!)),
            ],
            if (record.checkInLat != null) ...[
              const SizedBox(width: 8),
              const Icon(Icons.location_on, size: 13, color: Colors.grey),
            ],
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            record.status.displayName,
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }
}
