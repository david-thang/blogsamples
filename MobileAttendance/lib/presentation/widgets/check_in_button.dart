import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class CheckInButton extends StatelessWidget {
  final bool isCheckedIn;
  final bool isCheckedOut;
  final bool isLoading;
  final VoidCallback? onCheckIn;
  final VoidCallback? onCheckOut;

  const CheckInButton({
    super.key,
    required this.isCheckedIn,
    required this.isCheckedOut,
    required this.isLoading,
    this.onCheckIn,
    this.onCheckOut,
  });

  @override
  Widget build(BuildContext context) {
    if (isCheckedOut) {
      return _CompletedButton();
    }

    return GestureDetector(
      onTap: isLoading ? null : (isCheckedIn ? onCheckOut : onCheckIn),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 180,
        height: 180,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isCheckedIn
                ? [Colors.orange.shade400, Colors.deepOrange.shade600]
                : [AppTheme.primaryColor, Colors.blue.shade700],
          ),
          boxShadow: [
            BoxShadow(
              color: (isCheckedIn ? Colors.orange : AppTheme.primaryColor)
                  .withOpacity(0.4),
              blurRadius: 24,
              spreadRadius: 4,
            ),
          ],
        ),
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isCheckedIn ? Icons.logout : Icons.login,
                    size: 48,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isCheckedIn ? 'CHECK OUT' : 'CHECK IN',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isCheckedIn ? 'Nhấn để ra về' : 'Nhấn để vào làm',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _CompletedButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      height: 180,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.successColor.withOpacity(0.1),
        border: Border.all(color: AppTheme.successColor, width: 3),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_outline, size: 48, color: AppTheme.successColor),
          const SizedBox(height: 8),
          Text(
            'HOÀN THÀNH',
            style: TextStyle(
              color: AppTheme.successColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Đã chấm công xong',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
