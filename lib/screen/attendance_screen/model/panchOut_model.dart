// class PanchOutModel {
//  var status;
//   var message;
//   Data? data;
//
//   PanchOutModel({this.status, this.message, this.data});
//
//   PanchOutModel.fromJson(Map<String, dynamic> json) {
//     status = json['status'];
//     message = json['message'];
//     data = json['data'] != null ? new Data.fromJson(json['data']) : null;
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['status'] = this.status;
//     data['message'] = this.message;
//     if (this.data != null) {
//       data['data'] = this.data!.toJson();
//     }
//     return data;
//   }
// }
//
// class Data {
//   var attendanceId;
//   var punchOutTime;
//   var punchInTime;
//   var totalHours;
//   var totalWork;
//   var overtimeHours;
//   var overtimeStatus;
//   var earlyLeaving;
//  var isOffDay;
//  var workedOnLeave;
//  var isOutsideLocation;
//   AttendanceSummary? attendanceSummary;
//
//   Data(
//       {this.attendanceId,
//         this.punchOutTime,
//         this.punchInTime,
//         this.totalHours,
//         this.totalWork,
//         this.overtimeHours,
//         this.overtimeStatus,
//         this.earlyLeaving,
//         this.isOffDay,
//         this.workedOnLeave,
//         this.isOutsideLocation,
//         this.attendanceSummary});
//
//   Data.fromJson(Map<String, dynamic> json) {
//     attendanceId = json['attendance_id'];
//     punchOutTime = json['punch_out_time'];
//     punchInTime = json['punch_in_time'];
//     totalHours = json['total_hours'];
//     totalWork = json['total_work'];
//     overtimeHours = json['overtime_hours'];
//     overtimeStatus = json['overtime_status'];
//     earlyLeaving = json['early_leaving'];
//     isOffDay = json['is_off_day'];
//     workedOnLeave = json['worked_on_leave'];
//     isOutsideLocation = json['is_outside_location'];
//     attendanceSummary = json['attendance_summary'] != null
//         ? new AttendanceSummary.fromJson(json['attendance_summary'])
//         : null;
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['attendance_id'] = this.attendanceId;
//     data['punch_out_time'] = this.punchOutTime;
//     data['punch_in_time'] = this.punchInTime;
//     data['total_hours'] = this.totalHours;
//     data['total_work'] = this.totalWork;
//     data['overtime_hours'] = this.overtimeHours;
//     data['overtime_status'] = this.overtimeStatus;
//     data['early_leaving'] = this.earlyLeaving;
//     data['is_off_day'] = this.isOffDay;
//     data['worked_on_leave'] = this.workedOnLeave;
//     data['is_outside_location'] = this.isOutsideLocation;
//     if (this.attendanceSummary != null) {
//       data['attendance_summary'] = this.attendanceSummary!.toJson();
//     }
//     return data;
//   }
// }
//
// class AttendanceSummary {
//   var date;
//   var employeeName;
//   var shiftStart;
//   var shiftEnd;
//   var clockIn;
//   var clockOut;
//   var totalWorkHrs;
//   var overtimeHrs;
//   var overtimeStatus;
//
//   AttendanceSummary(
//       {this.date,
//         this.employeeName,
//         this.shiftStart,
//         this.shiftEnd,
//         this.clockIn,
//         this.clockOut,
//         this.totalWorkHrs,
//         this.overtimeHrs,
//         this.overtimeStatus});
//
//   AttendanceSummary.fromJson(Map<String, dynamic> json) {
//     date = json['date'];
//     employeeName = json['employee_name'];
//     shiftStart = json['shift_start'];
//     shiftEnd = json['shift_end'];
//     clockIn = json['clock_in'];
//     clockOut = json['clock_out'];
//     totalWorkHrs = json['total_work_hrs'];
//     overtimeHrs = json['overtime_hrs'];
//     overtimeStatus = json['overtime_status'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['date'] = this.date;
//     data['employee_name'] = this.employeeName;
//     data['shift_start'] = this.shiftStart;
//     data['shift_end'] = this.shiftEnd;
//     data['clock_in'] = this.clockIn;
//     data['clock_out'] = this.clockOut;
//     data['total_work_hrs'] = this.totalWorkHrs;
//     data['overtime_hrs'] = this.overtimeHrs;
//     data['overtime_status'] = this.overtimeStatus;
//     return data;
//   }
// }


class PanchOutModel {
  bool? status;
  String? message;
  Data? data;

  PanchOutModel({this.status, this.message, this.data});

  PanchOutModel.fromJson(Map<String, dynamic> json) {
    status = json['status'] is bool ? json['status'] : null;
    message = json['message']?.toString();
    // Validates that 'data' is actually a JSON Object/Map and not an empty List []
    data = (json['data'] != null && json['data'] is Map<String, dynamic>)
        ? Data.fromJson(json['data'] as Map<String, dynamic>)
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataMap = <String, dynamic>{};
    dataMap['status'] = status;
    dataMap['message'] = message;
    if (data != null) {
      dataMap['data'] = data!.toJson();
    }
    return dataMap;
  }
}

class Data {
  int? attendanceId;
  String? punchOutTime;
  String? punchInTime;
  dynamic totalHours;
  String? totalWork;
  dynamic overtimeHours;
  dynamic overtimeStatus;
  String? earlyLeaving;
  bool? isOffDay;
  bool? workedOnLeave;
  bool? isOutsideLocation;
  AttendanceSummary? attendanceSummary;

  Data({
    this.attendanceId,
    this.punchOutTime,
    this.punchInTime,
    this.totalHours,
    this.totalWork,
    this.overtimeHours,
    this.overtimeStatus,
    this.earlyLeaving,
    this.isOffDay,
    this.workedOnLeave,
    this.isOutsideLocation,
    this.attendanceSummary,
  });

  Data.fromJson(Map<String, dynamic> json) {
    attendanceId = json['attendance_id'];
    punchOutTime = json['punch_out_time']?.toString();
    punchInTime = json['punch_in_time']?.toString();
    totalHours = json['total_hours'];
    totalWork = json['total_work']?.toString();
    overtimeHours = json['overtime_hours'];
    overtimeStatus = json['overtime_status'];
    earlyLeaving = json['early_leaving']?.toString();
    isOffDay = json['is_off_day'];
    workedOnLeave = json['worked_on_leave'];
    isOutsideLocation = json['is_outside_location'];
    attendanceSummary = (json['attendance_summary'] != null &&
        json['attendance_summary'] is Map<String, dynamic>)
        ? AttendanceSummary.fromJson(
        json['attendance_summary'] as Map<String, dynamic>)
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataMap = <String, dynamic>{};
    dataMap['attendance_id'] = attendanceId;
    dataMap['punch_out_time'] = punchOutTime;
    dataMap['punch_in_time'] = punchInTime;
    dataMap['total_hours'] = totalHours;
    dataMap['total_work'] = totalWork;
    dataMap['overtime_hours'] = overtimeHours;
    dataMap['overtime_status'] = overtimeStatus;
    dataMap['early_leaving'] = earlyLeaving;
    dataMap['is_off_day'] = isOffDay;
    dataMap['worked_on_leave'] = workedOnLeave;
    dataMap['is_outside_location'] = isOutsideLocation;
    if (attendanceSummary != null) {
      dataMap['attendance_summary'] = attendanceSummary!.toJson();
    }
    return dataMap;
  }
}

class AttendanceSummary {
  String? date;
  String? employeeName;
  String? shiftStart;
  String? shiftEnd;
  String? clockIn;
  String? clockOut;
  dynamic totalWorkHrs;
  dynamic overtimeHrs;
  dynamic overtimeStatus;

  AttendanceSummary({
    this.date,
    this.employeeName,
    this.shiftStart,
    this.shiftEnd,
    this.clockIn,
    this.clockOut,
    this.totalWorkHrs,
    this.overtimeHrs,
    this.overtimeStatus,
  });

  AttendanceSummary.fromJson(Map<String, dynamic> json) {
    date = json['date']?.toString();
    employeeName = json['employee_name']?.toString();
    shiftStart = json['shift_start']?.toString();
    shiftEnd = json['shift_end']?.toString();
    clockIn = json['clock_in']?.toString();
    clockOut = json['clock_out']?.toString();
    totalWorkHrs = json['total_work_hrs'];
    overtimeHrs = json['overtime_hrs'];
    overtimeStatus = json['overtime_status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataMap = <String, dynamic>{};
    dataMap['date'] = date;
    dataMap['employee_name'] = employeeName;
    dataMap['shift_start'] = shiftStart;
    dataMap['shift_end'] = shiftEnd;
    dataMap['clock_in'] = clockIn;
    dataMap['clock_out'] = clockOut;
    dataMap['total_work_hrs'] = totalWorkHrs;
    dataMap['overtime_hrs'] = overtimeHrs;
    dataMap['overtime_status'] = overtimeStatus;
    return dataMap;
  }
}