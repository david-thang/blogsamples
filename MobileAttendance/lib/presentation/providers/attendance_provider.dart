import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../../data/models/attendance_record.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/attendance_repository.dart';

enum AttendanceActionStatus { idle, loading, success, error }

class AttendanceProvider extends ChangeNotifier {
  final AttendanceRepository _repo;

  AttendanceProvider(this._repo);

  AttendanceRecord? _todayRecord;
  List<AttendanceRecord> _records = [];
  List<AttendanceRecord> _allRecords = [];
  AttendanceSummary? _monthlySummary;
  AttendanceActionStatus _actionStatus = AttendanceActionStatus.idle;
  String? _errorMessage;
  Position? _currentPosition;
  LocationCheckResult? _locationResult;
  bool _isLoadingLocation = false;

  AttendanceRecord? get todayRecord => _todayRecord;
  List<AttendanceRecord> get records => _records;
  List<AttendanceRecord> get allRecords => _allRecords;
  AttendanceSummary? get monthlySummary => _monthlySummary;
  AttendanceActionStatus get actionStatus => _actionStatus;
  String? get errorMessage => _errorMessage;
  Position? get currentPosition => _currentPosition;
  LocationCheckResult? get locationResult => _locationResult;
  bool get isLoadingLocation => _isLoadingLocation;

  bool get isCheckedIn => _todayRecord != null;
  bool get isCheckedOut => _todayRecord?.isCheckedOut ?? false;
  bool get canCheckIn => !isCheckedIn;
  bool get canCheckOut => isCheckedIn && !isCheckedOut;

  Future<void> loadTodayRecord(String userId) async {
    try {
      _todayRecord = await _repo.getTodayRecord(userId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading today record: $e');
    }
  }

  Future<void> fetchCurrentLocation() async {
    _isLoadingLocation = true;
    notifyListeners();

    try {
      _currentPosition = await _repo.getCurrentPosition();
      if (_currentPosition != null) {
        _locationResult = await _repo.checkLocationValidity(_currentPosition!);
      }
    } catch (e) {
      debugPrint('Error fetching location: $e');
    } finally {
      _isLoadingLocation = false;
      notifyListeners();
    }
  }

  Future<bool> checkIn(UserModel user) async {
    _actionStatus = AttendanceActionStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await fetchCurrentLocation();
      _todayRecord = await _repo.checkIn(user, position: _currentPosition);
      _actionStatus = AttendanceActionStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Không thể check-in: ${e.toString()}';
      _actionStatus = AttendanceActionStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> checkOut(UserModel user) async {
    if (_todayRecord == null) return false;

    _actionStatus = AttendanceActionStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await fetchCurrentLocation();
      _todayRecord = await _repo.checkOut(
        _todayRecord!,
        position: _currentPosition,
      );
      _actionStatus = AttendanceActionStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Không thể check-out: ${e.toString()}';
      _actionStatus = AttendanceActionStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadMyRecords(
    String userId, {
    DateTime? from,
    DateTime? to,
  }) async {
    try {
      _records = await _repo.getMyRecords(userId, from: from, to: to);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading records: $e');
    }
  }

  Future<void> loadAllRecords({DateTime? from, DateTime? to}) async {
    try {
      _allRecords = await _repo.getAllRecords(from: from, to: to);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading all records: $e');
    }
  }

  Future<void> loadMonthlySummary(
    String userId, {
    int? year,
    int? month,
  }) async {
    final now = DateTime.now();
    try {
      _monthlySummary = await _repo.getMonthlySummary(
        userId,
        year ?? now.year,
        month ?? now.month,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading monthly summary: $e');
    }
  }

  void resetActionStatus() {
    _actionStatus = AttendanceActionStatus.idle;
    _errorMessage = null;
    notifyListeners();
  }
}
