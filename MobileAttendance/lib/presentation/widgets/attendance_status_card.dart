import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/attendance_record.dart';

class AttendanceStatusCard extends StatelessWidget {
  final AttendanceRecord? record;

  const AttendanceStatusCard({super.key, this.record});

  @override
  Widget build(BuildContext context) {
    if (record == null) {
      return _buildNoRecord();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.statusColor(record!.status.name)
                        .withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    record!.status.displayName,
                    style: TextStyle(
                      color: AppTheme.statusColor(record!.status.name),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  DateFormat('dd/MM/yyyy').format(record!.checkInTime),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _TimeBlock(
                    label: 'Vào làm',
                    time: DateFormat('HH:mm').format(record!.checkInTime),
                    icon: Icons.login,
                    color: AppTheme.successColor,
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: Colors.grey.shade200,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                ),
                Expanded(
                  child: _TimeBlock(
                    label: 'Ra về',
                    time: record!.checkOutTime != null
                        ? DateFormat('HH:mm').format(record!.checkOutTime!)
                        : '--:--',
                    icon: Icons.logout,
                    color: record!.isCheckedOut
                        ? AppTheme.primaryColor
                        : Colors.grey,
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: Colors.grey.shade200,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                ),
                Expanded(
                  child: _TimeBlock(
                    label: 'Giờ làm',
                    time: record!.isCheckedOut
                        ? record!.formattedWorkHours
                        : '--',
                    icon: Icons.timer_outlined,
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoRecord() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.event_busy_outlined, color: Colors.grey.shade400, size: 32),
            const SizedBox(width: 12),
            Text(
              'Chưa chấm công hôm nay',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeBlock extends StatelessWidget {
  final String label;
  final String time;
  final IconData icon;
  final Color color;

  const _TimeBlock({
    required this.label,
    required this.time,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          time,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
        ),
      ],
    );
  }
}
