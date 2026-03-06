class AttendanceRecord {
  final String id;
  final String userId;
  final String userName;
  final DateTime checkInTime;
  final DateTime? checkOutTime;
  final double? checkInLat;
  final double? checkInLng;
  final double? checkOutLat;
  final double? checkOutLng;
  final String date; // yyyy-MM-dd
  final AttendanceStatus status;
  final double? workHours;
  final String? note;

  const AttendanceRecord({
    required this.id,
    required this.userId,
    required this.userName,
    required this.checkInTime,
    this.checkOutTime,
    this.checkInLat,
    this.checkInLng,
    this.checkOutLat,
    this.checkOutLng,
    required this.date,
    required this.status,
    this.workHours,
    this.note,
  });

  bool get isCheckedOut => checkOutTime != null;

  double get calculatedWorkHours {
    if (checkOutTime == null) return 0;
    return checkOutTime!.difference(checkInTime).inMinutes / 60.0;
  }

  String get formattedWorkHours {
    final hours = calculatedWorkHours;
    final h = hours.floor();
    final m = ((hours - h) * 60).round();
    return '${h}h ${m}m';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'user_name': userName,
      'check_in_time': checkInTime.toIso8601String(),
      'check_out_time': checkOutTime?.toIso8601String(),
      'check_in_lat': checkInLat,
      'check_in_lng': checkInLng,
      'check_out_lat': checkOutLat,
      'check_out_lng': checkOutLng,
      'date': date,
      'status': status.name,
      'work_hours': workHours,
      'note': note,
    };
  }

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) {
    return AttendanceRecord(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      userName: map['user_name'] as String,
      checkInTime: DateTime.parse(map['check_in_time'] as String),
      checkOutTime: map['check_out_time'] != null
          ? DateTime.parse(map['check_out_time'] as String)
          : null,
      checkInLat: map['check_in_lat'] as double?,
      checkInLng: map['check_in_lng'] as double?,
      checkOutLat: map['check_out_lat'] as double?,
      checkOutLng: map['check_out_lng'] as double?,
      date: map['date'] as String,
      status: AttendanceStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => AttendanceStatus.present,
      ),
      workHours: map['work_hours'] as double?,
      note: map['note'] as String?,
    );
  }

  AttendanceRecord copyWith({
    String? id,
    String? userId,
    String? userName,
    DateTime? checkInTime,
    DateTime? checkOutTime,
    double? checkInLat,
    double? checkInLng,
    double? checkOutLat,
    double? checkOutLng,
    String? date,
    AttendanceStatus? status,
    double? workHours,
    String? note,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      checkInLat: checkInLat ?? this.checkInLat,
      checkInLng: checkInLng ?? this.checkInLng,
      checkOutLat: checkOutLat ?? this.checkOutLat,
      checkOutLng: checkOutLng ?? this.checkOutLng,
      date: date ?? this.date,
      status: status ?? this.status,
      workHours: workHours ?? this.workHours,
      note: note ?? this.note,
    );
  }
}

enum AttendanceStatus {
  present,
  late,
  earlyLeave,
  absent;

  String get displayName {
    switch (this) {
      case AttendanceStatus.present:
        return 'Đúng giờ';
      case AttendanceStatus.late:
        return 'Đi muộn';
      case AttendanceStatus.earlyLeave:
        return 'Về sớm';
      case AttendanceStatus.absent:
        return 'Vắng mặt';
    }
  }
}
