class AppUrl {
 //local
  //static const String baseUrl = 'http://35.154.123.59';
 //static const String baseUrl = 'http://192.168.1.17:7001';


 //live
 //static const String baseUrl = 'https://teknikoglobal.in/other/nexwage';
 //static const String baseUrl = 'http://hrms.nexwage.com';
 static const String baseUrl = 'http://hrms.nexwage.com';


  static const String sendOtp = '$baseUrl/api/employee/login';
  static const String getProfile = '$baseUrl/api/employee/profile';
  static const String getCms = '$baseUrl/api/cms';
  static const String appVersion = '$baseUrl/api/app-version';
  static const String postAttendance = '$baseUrl/api/employee/attendance/punch-in';
  static const String holiDay = '$baseUrl/api/employee/holidays';
  static const String panchOut = '$baseUrl/api/employee/attendance/punch-out';
  static const String todayAttendance = '$baseUrl/api/employee/attendance/today';
  static const String home = '$baseUrl/api/employee/home';
  static const String leave = '$baseUrl/api/employee/leave-summary';
  static const String leaveType = '$baseUrl/api/employee/leaves/types';
  static const String applyLeave = '$baseUrl/api/employee/leaves/apply';
  static const String emergencyContactPost = '$baseUrl/api/employee/profile/contacts';
  static const String masterData = '$baseUrl/api/master-data';
  static const String document = '$baseUrl/api/employee/profile/documents';
  static const String qualifications = '$baseUrl/api/employee/profile/qualifications';
  static const String experiences = '$baseUrl/api/employee/profile/work-experiences';
  static const String bankDetails = '$baseUrl/api/employee/profile/bank-details';
  static const String changePassword = '$baseUrl/api/employee/change-password';
  static const String categories = '$baseUrl/api/employee/reimbursements/categories';
  static const String reimbursements = '$baseUrl/api/employee/reimbursements';
  static const String tasks = '$baseUrl/api/employee/tasks';
 static const String punchInInfo = '$baseUrl/api/employee/attendance/punch-in-info';
 static const String projects = '$baseUrl/api/v1/employee/projects';

 static const String getNotifications = "$baseUrl/api/employee/notifications";
 static String markNotificationRead(String id) =>
     "$baseUrl/api/employee/notifications/$id/read";
 static const String markAllNotificationsRead =
     "$baseUrl/api/employee/notifications/read-all";

 static const String getMonthlyAttendance =
     '$baseUrl/api/employee/attendance/calendar';
 static const String annualReport = '$baseUrl/api/employee/attendance/history';


}
