import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';

import '../datasources/database_helper.dart';
import '../models/attendance_record.dart';
import '../models/user_model.dart';
import '../models/work_location.dart';

class AttendanceRepository {
  final DatabaseHelper _db;
  static const _workStartHour = 8;
  static const _workStartMinute = 30;

  AttendanceRepository(this._db);

  // ─── Location Services ────────────────────────────────────────────────────

  Future<Position?> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    return Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  Future<List<WorkLocation>> getWorkLocations() => _db.getWorkLocations();

  Future<LocationCheckResult> checkLocationValidity(Position position) async {
    final locations = await _db.getWorkLocations();
    if (locations.isEmpty) {
      return LocationCheckResult(isValid: true, nearestLocation: null, distance: 0);
    }

    WorkLocation? nearest;
    double minDistance = double.infinity;

    for (final loc in locations) {
      final distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        loc.latitude,
        loc.longitude,
      );
      if (distance < minDistance) {
        minDistance = distance;
        nearest = loc;
      }
    }

    return LocationCheckResult(
      isValid: nearest != null && minDistance <= nearest.radiusMeters,
      nearestLocation: nearest,
      distance: minDistance,
    );
  }

  // ─── Attendance Operations ────────────────────────────────────────────────

  Future<AttendanceRecord?> getTodayRecord(String userId) =>
      _db.getTodayRecord(userId);

  Future<AttendanceRecord> checkIn(UserModel user, {Position? position}) async {
    final now = DateTime.now();
    final isLate = now.hour > _workStartHour ||
        (now.hour == _workStartHour && now.minute > _workStartMinute);

    final record = AttendanceRecord(
      id: const Uuid().v4(),
      userId: user.id,
      userName: user.name,
      checkInTime: now,
      checkInLat: position?.latitude,
      checkInLng: position?.longitude,
      date: _formatDate(now),
      status: isLate ? AttendanceStatus.late : AttendanceStatus.present,
    );

    await _db.insertAttendanceRecord(record);
    return record;
  }

  Future<AttendanceRecord> checkOut(
    AttendanceRecord record, {
    Position? position,
  }) async {
    final now = DateTime.now();
    final workHours = now.difference(record.checkInTime).inMinutes / 60.0;

    // Xác định trạng thái: về sớm nếu < 8 tiếng
    final status = workHours < 8 ? AttendanceStatus.earlyLeave : record.status;

    final updated = record.copyWith(
      checkOutTime: now,
      checkOutLat: position?.latitude,
      checkOutLng: position?.longitude,
      workHours: workHours,
      status: status,
    );

    await _db.updateAttendanceRecord(updated);
    return updated;
  }

  Future<List<AttendanceRecord>> getMyRecords(
    String userId, {
    DateTime? from,
    DateTime? to,
  }) =>
      _db.getRecordsByUser(userId, from: from, to: to);

  Future<List<AttendanceRecord>> getAllRecords({
    DateTime? from,
    DateTime? to,
  }) =>
      _db.getAllRecords(from: from, to: to);

  Future<List<AttendanceRecord>> getAllRecordsByDate(String date) =>
      _db.getAllRecordsByDate(date);

  Future<AttendanceSummary> getMonthlySummary(
    String userId,
    int year,
    int month,
  ) async {
    final from = DateTime(year, month, 1);
    final to = DateTime(year, month + 1, 0);
    final records = await _db.getRecordsByUser(userId, from: from, to: to);

    int presentDays = 0;
    int lateDays = 0;
    int absentDays = 0;
    double totalHours = 0;

    for (final r in records) {
      switch (r.status) {
        case AttendanceStatus.present:
          presentDays++;
        case AttendanceStatus.late:
          lateDays++;
          presentDays++;
        case AttendanceStatus.earlyLeave:
          presentDays++;
        case AttendanceStatus.absent:
          absentDays++;
      }
      totalHours += r.calculatedWorkHours;
    }

    return AttendanceSummary(
      presentDays: presentDays,
      lateDays: lateDays,
      absentDays: absentDays,
      totalWorkHours: totalHours,
    );
  }

  String _formatDate(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
}

class LocationCheckResult {
  final bool isValid;
  final WorkLocation? nearestLocation;
  final double distance;

  const LocationCheckResult({
    required this.isValid,
    required this.nearestLocation,
    required this.distance,
  });
}

class AttendanceSummary {
  final int presentDays;
  final int lateDays;
  final int absentDays;
  final double totalWorkHours;

  const AttendanceSummary({
    required this.presentDays,
    required this.lateDays,
    required this.absentDays,
    required this.totalWorkHours,
  });
}
