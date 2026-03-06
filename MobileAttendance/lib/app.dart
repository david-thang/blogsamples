import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/database_helper.dart';
import 'data/repositories/attendance_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'presentation/providers/attendance_provider.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/screens/admin/admin_dashboard_screen.dart';
import 'presentation/screens/admin/employee_management_screen.dart';
import 'presentation/screens/attendance_history_screen.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/login_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final dbHelper = DatabaseHelper();
    final authRepo = AuthRepository(dbHelper);
    final attendanceRepo = AttendanceRepository(dbHelper);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authRepo)),
        ChangeNotifierProvider(
          create: (_) => AttendanceProvider(attendanceRepo),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        initialRoute: AppConstants.routeLogin,
        routes: {
          AppConstants.routeLogin: (_) => const LoginScreen(),
          AppConstants.routeHome: (_) => const HomeScreen(),
          AppConstants.routeHistory: (_) => const AttendanceHistoryScreen(),
          AppConstants.routeAdminDashboard: (_) => const AdminDashboardScreen(),
          AppConstants.routeEmployeeManagement: (_) =>
              const EmployeeManagementScreen(),
        },
      ),
    );
  }
}
