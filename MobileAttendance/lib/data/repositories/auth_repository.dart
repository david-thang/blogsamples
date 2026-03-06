import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

import '../datasources/database_helper.dart';
import '../models/user_model.dart';

class AuthRepository {
  final DatabaseHelper _db;
  static const _keyUserId = 'current_user_id';

  AuthRepository(this._db);

  Future<UserModel?> login(String email, String password) async {
    final isValid = await _db.validateCredentials(email, password);
    if (!isValid) return null;

    final user = await _db.getUserByEmail(email);
    if (user != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyUserId, user.id);
    }
    return user;
  }

  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString(_keyUserId);
    if (userId == null) return null;
    return _db.getUserById(userId);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserId);
  }

  Future<UserModel> createEmployee({
    required String name,
    required String email,
    required String password,
    required String employeeId,
    required String department,
  }) async {
    final user = UserModel(
      id: const Uuid().v4(),
      name: name,
      email: email,
      passwordHash: _hashPassword(password),
      role: 'employee',
      employeeId: employeeId,
      department: department,
      createdAt: DateTime.now(),
    );
    await _db.insertUser(user);
    return user;
  }

  Future<List<UserModel>> getAllEmployees() => _db.getAllEmployees();

  Future<void> deleteEmployee(String userId) => _db.deleteUser(userId);

  Future<void> updateEmployee(UserModel user) => _db.updateUser(user);

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }
}
