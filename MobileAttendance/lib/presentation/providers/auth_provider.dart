import 'package:flutter/foundation.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repo;

  AuthProvider(this._repo);

  AuthStatus _status = AuthStatus.initial;
  UserModel? _currentUser;
  String? _errorMessage;
  List<UserModel> _employees = [];

  AuthStatus get status => _status;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  List<UserModel> get employees => _employees;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  Future<void> checkAuthStatus() async {
    _status = AuthStatus.loading;
    notifyListeners();

    try {
      final user = await _repo.getCurrentUser();
      if (user != null) {
        _currentUser = user;
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (e) {
      _status = AuthStatus.unauthenticated;
    }

    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _repo.login(email.trim(), password);
      if (user != null) {
        _currentUser = user;
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Email hoặc mật khẩu không đúng';
        _status = AuthStatus.error;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Đã xảy ra lỗi. Vui lòng thử lại.';
      _status = AuthStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _repo.logout();
    _currentUser = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> loadEmployees() async {
    try {
      _employees = await _repo.getAllEmployees();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading employees: $e');
    }
  }

  Future<bool> addEmployee({
    required String name,
    required String email,
    required String password,
    required String employeeId,
    required String department,
  }) async {
    try {
      await _repo.createEmployee(
        name: name,
        email: email,
        password: password,
        employeeId: employeeId,
        department: department,
      );
      await loadEmployees();
      return true;
    } catch (e) {
      _errorMessage = 'Không thể thêm nhân viên: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  Future<void> deleteEmployee(String userId) async {
    try {
      await _repo.deleteEmployee(userId);
      await loadEmployees();
    } catch (e) {
      debugPrint('Error deleting employee: $e');
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
