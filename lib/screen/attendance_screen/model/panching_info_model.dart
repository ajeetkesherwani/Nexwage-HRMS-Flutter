class PanchingInfoModel {
  bool? status;
  String? message;
  Data? data;

  PanchingInfoModel({
    this.status,
    this.message,
    this.data,
  });

  factory PanchingInfoModel.fromJson(Map<String, dynamic> json) {
    return PanchingInfoModel(
      status: json['status'],
      message: json['message'],
      data: json['data'] != null
          ? Data.fromJson(json['data'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'data': data?.toJson(),
    };
  }
}

class Data {
  bool? isPunchedIn;
  bool? isPunchedOut;
  Attendance? attendance;
  Shift? shift;

  Data({
    this.isPunchedIn,
    this.isPunchedOut,
    this.attendance,
    this.shift,
  });

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      isPunchedIn: json['is_punched_in'],
      isPunchedOut: json['is_punched_out'],
      attendance: json['attendance'] != null
          ? Attendance.fromJson(json['attendance'])
          : null,
      shift: json['shift'] != null
          ? Shift.fromJson(json['shift'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'is_punched_in': isPunchedIn,
      'is_punched_out': isPunchedOut,
      'attendance': attendance?.toJson(),
      'shift': shift?.toJson(),
    };
  }
}

class Attendance {
  int? id;
  String? attendanceDate;
  String? clockIn;
  String? clockOut;
  int? clockInOut;

  double? latitudeIn;
  double? longitudeIn;
  double? latitudeOut;
  double? longitudeOut;

  bool? isOutsideLocation;

  String? totalWork;
  String? timeCovered;
  String? attendanceStatus;

  String? punchInPhotoUrl;
  String? punchOutPhotoUrl;

  Attendance({
    this.id,
    this.attendanceDate,
    this.clockIn,
    this.clockOut,
    this.clockInOut,
    this.latitudeIn,
    this.longitudeIn,
    this.latitudeOut,
    this.longitudeOut,
    this.isOutsideLocation,
    this.totalWork,
    this.timeCovered,
    this.attendanceStatus,
    this.punchInPhotoUrl,
    this.punchOutPhotoUrl,
  });

  factory Attendance.fromJson(Map<String, dynamic> json) {
    return Attendance(
      id: json['id'],
      attendanceDate: json['attendance_date'],
      clockIn: json['clock_in'],
      clockOut: json['clock_out'],
      clockInOut: json['clock_in_out'],

      latitudeIn: (json['latitude_in'] as num?)?.toDouble(),
      longitudeIn: (json['longitude_in'] as num?)?.toDouble(),
      latitudeOut: (json['latitude_out'] as num?)?.toDouble(),
      longitudeOut: (json['longitude_out'] as num?)?.toDouble(),

      isOutsideLocation: json['is_outside_location'],
      totalWork: json['total_work'],
      timeCovered: json['time_covered'],
      attendanceStatus: json['attendance_status'],

      punchInPhotoUrl: json['punch_in_photo_url'],
      punchOutPhotoUrl: json['punch_out_photo_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'attendance_date': attendanceDate,
      'clock_in': clockIn,
      'clock_out': clockOut,
      'clock_in_out': clockInOut,
      'latitude_in': latitudeIn,
      'longitude_in': longitudeIn,
      'latitude_out': latitudeOut,
      'longitude_out': longitudeOut,
      'is_outside_location': isOutsideLocation,
      'total_work': totalWork,
      'time_covered': timeCovered,
      'attendance_status': attendanceStatus,
      'punch_in_photo_url': punchInPhotoUrl,
      'punch_out_photo_url': punchOutPhotoUrl,
    };
  }
}

class Shift {
  String? start;
  String? end;

  Shift({
    this.start,
    this.end,
  });

  factory Shift.fromJson(Map<String, dynamic> json) {
    return Shift(
      start: json['start']?.toString(),
      end: json['end']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'start': start,
      'end': end,
    };
  }
}
