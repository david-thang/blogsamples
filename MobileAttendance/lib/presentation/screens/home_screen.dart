import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../providers/attendance_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/attendance_status_card.dart';
import '../widgets/check_in_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Timer _clockTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _now = DateTime.now());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    final attendance = context.read<AttendanceProvider>();
    await attendance.loadTodayRecord(user.id);
    await attendance.fetchCurrentLocation();
    await attendance.loadMonthlySummary(user.id);
  }

  Future<void> _handleCheckIn() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final locationResult = context.read<AttendanceProvider>().locationResult;

    if (locationResult != null && !locationResult.isValid) {
      final confirm = await _showLocationWarning(locationResult.distance);
      if (!confirm) return;
    }

    final success = await context.read<AttendanceProvider>().checkIn(user);
    if (success && mounted) {
      _showSnackBar('Check-in thành công!', isSuccess: true);
    }
  }

  Future<void> _handleCheckOut() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final success = await context.read<AttendanceProvider>().checkOut(user);
    if (success && mounted) {
      _showSnackBar('Check-out thành công!', isSuccess: true);
    }
  }

  Future<bool> _showLocationWarning(double distance) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Cảnh báo vị trí'),
            content: Text(
              'Bạn đang ở cách văn phòng ${distance.toStringAsFixed(0)}m.\n'
              'Bạn có muốn tiếp tục check-in không?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Hủy'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Tiếp tục'),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showSnackBar(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? AppTheme.successColor : AppTheme.errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Lịch sử',
            onPressed: () =>
                Navigator.pushNamed(context, AppConstants.routeHistory),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Đăng xuất',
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
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Xin chào, ${user?.name ?? ''}!',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${user?.department ?? ''} • ${user?.employeeId ?? ''}',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Clock
              Center(
                child: Column(
                  children: [
                    Text(
                      DateFormat('HH:mm:ss').format(_now),
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w200,
                        letterSpacing: 4,
                      ),
                    ),
                    Text(
                      DateFormat('EEEE, dd MMMM yyyy', 'vi_VN').format(_now),
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Check-in button
              Consumer<AttendanceProvider>(
                builder: (_, att, __) {
                  return Center(
                    child: CheckInButton(
                      isCheckedIn: att.isCheckedIn,
                      isCheckedOut: att.isCheckedOut,
                      isLoading:
                          att.actionStatus == AttendanceActionStatus.loading,
                      onCheckIn: _handleCheckIn,
                      onCheckOut: _handleCheckOut,
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),

              // Location status
              Consumer<AttendanceProvider>(
                builder: (_, att, __) {
                  return _LocationStatusWidget(
                    isLoading: att.isLoadingLocation,
                    locationResult: att.locationResult,
                  );
                },
              ),
              const SizedBox(height: 24),

              // Today's status
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Trạng thái hôm nay',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Consumer<AttendanceProvider>(
                builder: (_, att, __) =>
                    AttendanceStatusCard(record: att.todayRecord),
              ),
              const SizedBox(height: 24),

              // Monthly summary
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Tổng kết tháng ${DateFormat('MM/yyyy').format(_now)}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Consumer<AttendanceProvider>(
                builder: (_, att, __) {
                  final s = att.monthlySummary;
                  if (s == null) return const SizedBox.shrink();
                  return _MonthlySummaryCard(summary: s);
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationStatusWidget extends StatelessWidget {
  final bool isLoading;
  final dynamic locationResult;

  const _LocationStatusWidget({required this.isLoading, this.locationResult});

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 8),
              Text('Đang xác định vị trí...', style: TextStyle(fontSize: 12)),
            ],
          ),
        ),
      );
    }

    if (locationResult == null) {
      return Center(
        child: TextButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.location_off, size: 16),
          label: const Text('Không lấy được vị trí', style: TextStyle(fontSize: 12)),
        ),
      );
    }

    final isValid = locationResult.isValid as bool;
    final distance = locationResult.distance as double;
    final locationName = locationResult.nearestLocation?.name as String?;

    return Center(
      child: Chip(
        avatar: Icon(
          isValid ? Icons.location_on : Icons.location_off,
          size: 16,
          color: isValid ? AppTheme.successColor : AppTheme.warningColor,
        ),
        label: Text(
          isValid
              ? '${locationName ?? 'Văn phòng'} (${distance.toStringAsFixed(0)}m)'
              : 'Ngoài khu vực (${distance.toStringAsFixed(0)}m)',
          style: TextStyle(
            fontSize: 12,
            color: isValid ? AppTheme.successColor : AppTheme.warningColor,
          ),
        ),
        backgroundColor: (isValid ? AppTheme.successColor : AppTheme.warningColor)
            .withOpacity(0.1),
        side: BorderSide.none,
      ),
    );
  }
}

class _MonthlySummaryCard extends StatelessWidget {
  final dynamic summary;

  const _MonthlySummaryCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _StatItem(
              label: 'Có mặt',
              value: '${summary.presentDays}',
              unit: 'ngày',
              color: AppTheme.successColor,
            ),
            _StatItem(
              label: 'Đi muộn',
              value: '${summary.lateDays}',
              unit: 'ngày',
              color: AppTheme.warningColor,
            ),
            _StatItem(
              label: 'Vắng',
              value: '${summary.absentDays}',
              unit: 'ngày',
              color: AppTheme.errorColor,
            ),
            _StatItem(
              label: 'Tổng giờ',
              value: summary.totalWorkHours.toStringAsFixed(1),
              unit: 'giờ',
              color: AppTheme.primaryColor,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(unit, style: TextStyle(color: color, fontSize: 11)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
      ],
    );
  }
}
