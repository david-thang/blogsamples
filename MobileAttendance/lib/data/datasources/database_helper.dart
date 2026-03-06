import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';

import '../models/user_model.dart';
import '../models/attendance_record.dart';
import '../models/work_location.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;
  static const _dbName = 'attendance.db';
  static const _dbVersion = 1;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'employee',
        employee_id TEXT NOT NULL,
        department TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE attendance_records (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        user_name TEXT NOT NULL,
        check_in_time TEXT NOT NULL,
        check_out_time TEXT,
        check_in_lat REAL,
        check_in_lng REAL,
        check_out_lat REAL,
        check_out_lng REAL,
        date TEXT NOT NULL,
        status TEXT NOT NULL,
        work_hours REAL,
        note TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE work_locations (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        radius_meters REAL NOT NULL DEFAULT 200
      )
    ''');

    await _seedInitialData(db);
  }

  Future<void> _seedInitialData(Database db) async {
    final uuid = const Uuid();

    // Seed admin account
    final adminId = uuid.v4();
    await db.insert('users', {
      'id': adminId,
      'name': 'Admin',
      'email': 'admin@company.com',
      'password_hash': _hashPassword('admin123'),
      'role': 'admin',
      'employee_id': 'ADM001',
      'department': 'IT',
      'created_at': DateTime.now().toIso8601String(),
    });

    // Seed sample employees
    final employees = [
      {'name': 'Nguyễn Văn An', 'email': 'an.nguyen@company.com', 'dept': 'Kỹ thuật', 'eid': 'EMP001'},
      {'name': 'Trần Thị Bình', 'email': 'binh.tran@company.com', 'dept': 'Kỹ thuật', 'eid': 'EMP002'},
      {'name': 'Lê Văn Cường', 'email': 'cuong.le@company.com', 'dept': 'Kinh doanh', 'eid': 'EMP003'},
    ];

    for (final emp in employees) {
      await db.insert('users', {
        'id': uuid.v4(),
        'name': emp['name'],
        'email': emp['email'],
        'password_hash': _hashPassword('password123'),
        'role': 'employee',
        'employee_id': emp['eid'],
        'department': emp['dept'],
        'created_at': DateTime.now().toIso8601String(),
      });
    }

    // Seed work locations
    await db.insert('work_locations', {
      'id': uuid.v4(),
      'name': 'Văn phòng Hà Nội',
      'latitude': 21.0285,
      'longitude': 105.8542,
      'radius_meters': 300,
    });

    await db.insert('work_locations', {
      'id': uuid.v4(),
      'name': 'Văn phòng TP.HCM',
      'latitude': 10.7769,
      'longitude': 106.7009,
      'radius_meters': 300,
    });
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // ─── User Operations ────────────────────────────────────────────────────────

  Future<UserModel?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  Future<UserModel?> getUserById(String id) async {
    final db = await database;
    final maps = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  Future<List<UserModel>> getAllEmployees() async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'role = ?',
      whereArgs: ['employee'],
      orderBy: 'name ASC',
    );
    return maps.map((m) => UserModel.fromMap(m)).toList();
  }

  Future<String> insertUser(UserModel user) async {
    final db = await database;
    await db.insert('users', user.toMap());
    return user.id;
  }

  Future<void> updateUser(UserModel user) async {
    final db = await database;
    await db.update('users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
  }

  Future<void> deleteUser(String userId) async {
    final db = await database;
    await db.delete('users', where: 'id = ?', whereArgs: [userId]);
  }

  Future<bool> validateCredentials(String email, String password) async {
    final user = await getUserByEmail(email);
    if (user == null) return false;
    return user.passwordHash == _hashPassword(password);
  }

  // ─── Attendance Operations ───────────────────────────────────────────────

  Future<void> insertAttendanceRecord(AttendanceRecord record) async {
    final db = await database;
    await db.insert('attendance_records', record.toMap());
  }

  Future<void> updateAttendanceRecord(AttendanceRecord record) async {
    final db = await database;
    await db.update(
      'attendance_records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<AttendanceRecord?> getTodayRecord(String userId) async {
    final db = await database;
    final today = _formatDate(DateTime.now());
    final maps = await db.query(
      'attendance_records',
      where: 'user_id = ? AND date = ?',
      whereArgs: [userId, today],
    );
    if (maps.isEmpty) return null;
    return AttendanceRecord.fromMap(maps.first);
  }

  Future<List<AttendanceRecord>> getRecordsByUser(
    String userId, {
    DateTime? from,
    DateTime? to,
  }) async {
    final db = await database;
    String where = 'user_id = ?';
    List<dynamic> args = [userId];

    if (from != null) {
      where += ' AND date >= ?';
      args.add(_formatDate(from));
    }
    if (to != null) {
      where += ' AND date <= ?';
      args.add(_formatDate(to));
    }

    final maps = await db.query(
      'attendance_records',
      where: where,
      whereArgs: args,
      orderBy: 'check_in_time DESC',
    );
    return maps.map((m) => AttendanceRecord.fromMap(m)).toList();
  }

  Future<List<AttendanceRecord>> getAllRecordsByDate(String date) async {
    final db = await database;
    final maps = await db.query(
      'attendance_records',
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'check_in_time ASC',
    );
    return maps.map((m) => AttendanceRecord.fromMap(m)).toList();
  }

  Future<List<AttendanceRecord>> getAllRecords({
    DateTime? from,
    DateTime? to,
  }) async {
    final db = await database;
    String? where;
    List<dynamic>? args;

    if (from != null && to != null) {
      where = 'date >= ? AND date <= ?';
      args = [_formatDate(from), _formatDate(to)];
    }

    final maps = await db.query(
      'attendance_records',
      where: where,
      whereArgs: args,
      orderBy: 'date DESC, check_in_time DESC',
    );
    return maps.map((m) => AttendanceRecord.fromMap(m)).toList();
  }

  // ─── Work Location Operations ────────────────────────────────────────────

  Future<List<WorkLocation>> getWorkLocations() async {
    final db = await database;
    final maps = await db.query('work_locations');
    return maps.map((m) => WorkLocation.fromMap(m)).toList();
  }

  Future<void> insertWorkLocation(WorkLocation location) async {
    final db = await database;
    await db.insert('work_locations', location.toMap());
  }

  Future<void> deleteWorkLocation(String id) async {
    final db = await database;
    await db.delete('work_locations', where: 'id = ?', whereArgs: [id]);
  }

  String _formatDate(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
}
