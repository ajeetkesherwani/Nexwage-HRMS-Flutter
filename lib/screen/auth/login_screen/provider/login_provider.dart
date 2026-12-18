//
// import 'dart:io';
// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../../../../services/notification_service.dart';
// import '../../../../widget/custom_tost.dart';
// import '../../../bottom_bar/ui/bottom_bar_screen.dart';
// import '../model/login_model.dart';
// import '../repo/login_repo.dart';
//
// class LoginProvider with ChangeNotifier {
//   final _repo = LoginRepository();
//   bool loading = false;
//   LoginModel? otpModel;
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passController = TextEditingController();
//   final String? fcmToken =
//       NotificationService.instance.fcmToken ??
//           await NotificationService.instance.getToken();
//   /// Fetch FCM token, Device ID, and Device Model safely
//   Future _getDeviceAndFcmDetails() async {
//     String fcmToken = "";
//     String deviceId = "";
//     String deviceModel = "";
//
//     // 1. Get FCM Token
//     try {
//       fcmToken = await FirebaseMessaging.instance.getToken() ?? "";
//     } catch (e) {
//       debugPrint("FCM Token Fetch Error: $e");
//     }
//
//     // 2. Get Device ID & Device Model
//     try {
//       final deviceInfo = DeviceInfoPlugin();
//       if (Platform.isAndroid) {
//         final androidInfo = await deviceInfo.androidInfo;
//         deviceId = androidInfo.id;
//         deviceModel = "${androidInfo.brand} ${androidInfo.model}".trim();
//       } else if (Platform.isIOS) {
//         final iosInfo = await deviceInfo.iosInfo;
//         deviceId = iosInfo.identifierForVendor ?? "";
//         deviceModel = iosInfo.utsname.machine;
//       }
//     } catch (e) {
//       debugPrint("Device Info Fetch Error: $e");
//     }
//
//     return {
//       "fcm_token": fcmToken,
//       "device_id": deviceId,
//       "device_model": deviceModel,
//     };
//   }
//
//   Future<void> sendOtpProvider(
//       BuildContext context, {
//         required bool isRememberChecked,
//       }) async {
//     String username = emailController.text.trim();
//     String password = passController.text.trim();
//
//     // 1. Email / ID check
//     if (username.isEmpty) {
//       CustomToast.show(
//         context,
//         message: "Please enter your Email / Employee ID",
//         type: ToastType.warning,
//       );
//       return;
//     }
//
//     // 2. Password check
//     if (password.isEmpty) {
//       CustomToast.show(
//         context,
//         message: "Please enter your password",
//         type: ToastType.warning,
//       );
//       return;
//     }
//
//     // 3. Checkbox required check
//     if (!isRememberChecked) {
//       CustomToast.show(
//         context,
//         message: "Please check Remember Me to continue",
//         type: ToastType.warning,
//       );
//       return;
//     }
//
//     try {
//       loading = true;
//       notifyListeners();
//
//       // Fetch FCM & Device info before calling login API
//       final deviceDetails = await _getDeviceAndFcmDetails();
//
//       var response = await _repo.sendOtp(
//         username: username,
//         password: password,
//         fcmToken: deviceDetails["fcm_token"] ?? "",
//         deviceId: deviceDetails["device_id"] ?? "",
//         deviceModel: deviceDetails["device_model"] ?? "",
//       );
//
//       otpModel = LoginModel.fromJson(response);
//
//       if (!context.mounted) return;
//
//       if (otpModel?.status == true && otpModel?.data != null) {
//         final company = otpModel!.data!.company;
//         if (company == null) {
//           throw Exception("Company data not found");
//         }
//
//         final prefs = await SharedPreferences.getInstance();
//         await prefs.setString('auth_token', otpModel?.data?.token ?? "");
//         await prefs.setString('fcm_token', deviceDetails["fcm_token"] ?? "");
//         await prefs.setString('device_id', deviceDetails["device_id"] ?? "");
//         await prefs.setString('company_name', company.companyName ?? "");
//         await prefs.setString('tradingName', company.tradingName ?? "");
//         await prefs.setString('email', company.email ?? "");
//         await prefs.setString('contactNo', company.contactNo ?? "");
//         await prefs.setString('website', company.website ?? "");
//         await prefs.setDouble('officeLatitude', company.officeLatitude ?? 0.0);
//         await prefs.setDouble('officeLongitude', company.officeLongitude ?? 0.0);
//         await prefs.setDouble(
//           'attendanceRadius',
//           (company.attendanceRadius ?? 0).toDouble(),
//         );
//         await prefs.setBool(
//           'allowOutsideLocation',
//           company.allowOutsideLocation ?? false,
//         );
//
//         if (!context.mounted) return;
//
//         CustomToast.show(
//           context,
//           message: otpModel?.message ?? "Login Successful",
//           type: ToastType.success,
//         );
//
//         WidgetsBinding.instance.addPostFrameCallback((_) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => const MainScreen()),
//           );
//         });
//       } else {
//         CustomToast.show(
//           context,
//           message: otpModel?.message ?? "Login Failed",
//           type: ToastType.error,
//         );
//       }
//     } catch (e) {
//       if (!context.mounted) return;
//       CustomToast.show(
//         context,
//         message: e.toString().replaceFirst("Exception: ", ""),
//         type: ToastType.error,
//       );
//     } finally {
//       loading = false;
//       notifyListeners();
//     }
//   }
//
//   @override
//   void dispose() {
//     emailController.dispose();
//     passController.dispose();
//     super.dispose();
//   }
// }


import 'dart:async';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../services/notification_service.dart';
import '../../../../widget/custom_tost.dart';
import '../../../bottom_bar/ui/bottom_bar_screen.dart';
import '../model/login_model.dart';
import '../repo/login_repo.dart';

class LoginProvider with ChangeNotifier {
  final _repo = LoginRepository();
  bool loading = false;
  LoginModel? otpModel;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passController = TextEditingController();

  /// Fetch FCM token, Device ID, and Device Model safely
  Future _getDeviceAndFcmDetails() async {
    String fcmToken = "";
    String deviceId = "";
    String deviceModel = "";

    // 1. Get FCM Token via NotificationService (uses cached token if available)
    try {
      String? token = NotificationService.instance.fcmToken;
      if (token == null || token.isEmpty) {
        token = await NotificationService.instance.getToken();
      }
      fcmToken = token ?? "";
      debugPrint("FCM Token (Login): $fcmToken");
    } catch (e) {
      debugPrint("FCM Token Fetch Error: $e");
    }

    // 2. Get Device ID & Device Model
    try {
      final deviceInfo = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        deviceId = androidInfo.id;
        deviceModel = "${androidInfo.brand} ${androidInfo.model}".trim();
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceId = iosInfo.identifierForVendor ?? "";
        deviceModel = iosInfo.utsname.machine;
      }
    } catch (e) {
      debugPrint("Device Info Fetch Error: $e");
    }

    return {
      "fcm_token": fcmToken,
      "device_id": deviceId,
      "device_model": deviceModel,
    };
  }

  Future<void> sendOtpProvider(
      BuildContext context, {
        required bool isRememberChecked,
      }) async {
    String username = emailController.text.trim();
    String password = passController.text.trim();

    // 1. Email / ID check
    if (username.isEmpty) {
      CustomToast.show(
        context,
        message: "Please enter your Email / Employee ID",
        type: ToastType.warning,
      );
      return;
    }

    // 2. Password check
    if (password.isEmpty) {
      CustomToast.show(
        context,
        message: "Please enter your password",
        type: ToastType.warning,
      );
      return;
    }

    // 3. Checkbox required check
    if (!isRememberChecked) {
      CustomToast.show(
        context,
        message: "Please check Remember Me to continue",
        type: ToastType.warning,
      );
      return;
    }

    try {
      loading = true;
      notifyListeners();

      // Fetch FCM & Device info before calling login API
      final deviceDetails = await _getDeviceAndFcmDetails();
      final fcmToken = deviceDetails["fcm_token"] ?? "";
      final deviceId = deviceDetails["device_id"] ?? "";
      final deviceModel = deviceDetails["device_model"] ?? "";

      final response = await _repo.sendOtp(
        username: username,
        password: password,
        fcmToken: fcmToken,
        deviceId: deviceId,
        deviceModel: deviceModel,
      );

      otpModel = LoginModel.fromJson(response);

      if (!context.mounted) return;

      if (otpModel?.status == true && otpModel?.data != null) {
        final company = otpModel!.data!.company;
        if (company == null) {
          throw Exception("Company data not found");
        }

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', otpModel?.data?.token ?? "");
        await prefs.setString('fcm_token', fcmToken);
        await prefs.setString('device_id', deviceId);
        await prefs.setString('company_name', company.companyName ?? "");
        await prefs.setString('tradingName', company.tradingName ?? "");
        await prefs.setString('email', company.email ?? "");
        await prefs.setString('contactNo', company.contactNo ?? "");
        await prefs.setString('website', company.website ?? "");
        await prefs.setDouble('officeLatitude', company.officeLatitude ?? 0.0);
        await prefs.setDouble('officeLongitude', company.officeLongitude ?? 0.0);
        await prefs.setDouble(
          'attendanceRadius',
          (company.attendanceRadius ?? 0).toDouble(),
        );
        await prefs.setBool(
          'allowOutsideLocation',
          company.allowOutsideLocation ?? false,
        );

        if (!context.mounted) return;

        CustomToast.show(
          context,
          message: otpModel?.message ?? "Login Successful",
          type: ToastType.success,
        );

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!context.mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainScreen()),
          );
        });
      } else {
        CustomToast.show(
          context,
          message: otpModel?.message ?? "Login Failed",
          type: ToastType.error,
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      CustomToast.show(
        context,
        message: e.toString().replaceFirst("Exception: ", ""),
        type: ToastType.error,
      );
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passController.dispose();
    super.dispose();
  }
}
