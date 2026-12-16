// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../../../bottom_bar/ui/bottom_bar_screen.dart';
// import '../model/login_model.dart';
// import '../repo/login_repo.dart';
//
// class LoginProvider with ChangeNotifier {
//   final _repo = LoginRepository();
//   bool loading = false;
//   LoginModel? otpModel;
//   TextEditingController emailController = TextEditingController();
//   TextEditingController passController = TextEditingController();
//   Future<void> sendOtpProvider(BuildContext context) async {
//     String username = emailController.text.trim();
//     String password = passController.text.trim();
//     if (username.isEmpty || password.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please enter username & password")),
//       );
//       return;
//     }
//     try {
//       loading = true;
//       notifyListeners();
//       var response = await _repo.sendOtp(username, password);
//       print("FULL LOGIN API RESPONSE: $response");
//       otpModel = LoginModel.fromJson(response);
//       if (otpModel?.status == true && otpModel?.data != null) {
//         final company = otpModel!.data!.company;
//         if (company == null) {
//           throw Exception("Company data is null");
//         }
//         String token = otpModel?.data?.token ?? "";
//         String companyName = company.companyName ?? "";
//         String tradingName = company.tradingName ?? "";
//         String email = company.email ?? "";
//         String contactNo = company.contactNo ?? "";
//         String website = company.website ?? "";
//         double officeLatitude = company.officeLatitude ?? 0.0;
//         double officeLongitude = company.officeLongitude ?? 0.0;
//         double attendanceRadius =
//         (company.attendanceRadius ?? 0).toDouble();
//         bool allowOutsideLocation =
//             company.allowOutsideLocation ?? false;
//         print("====== DEBUG COMPANY DATA ======");
//         print("Lat: $officeLatitude");
//         print("Lng: $officeLongitude");
//         print("Radius: $attendanceRadius");
//         print("AllowOutside: $allowOutsideLocation");
//         print("================================");
//         final prefs = await SharedPreferences.getInstance();
//         await prefs.setString('auth_token', token);
//         await prefs.setString('company_name', companyName);
//         await prefs.setString('tradingName', tradingName);
//         await prefs.setString('email', email);
//         await prefs.setString('contactNo', contactNo);
//         await prefs.setString('website', website);
//         await prefs.setDouble('officeLatitude', officeLatitude);
//         await prefs.setDouble('officeLongitude', officeLongitude);
//         await prefs.setDouble('attendanceRadius', attendanceRadius);
//         await prefs.setBool('allowOutsideLocation', allowOutsideLocation);
//         print("=========== STORED DATA ===========");
//         print("TOKEN: ${prefs.getString('auth_token')}");
//         print("Company Name: ${prefs.getString('company_name')}");
//         print("Office Latitude: ${prefs.getDouble('officeLatitude')}");
//         print("Office Longitude: ${prefs.getDouble('officeLongitude')}");
//         print("Attendance Radius: ${prefs.getDouble('attendanceRadius')}");
//         print("Allow Outside Location: ${prefs.getBool('allowOutsideLocation')}");
//         print("===================================");
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(otpModel?.message ?? "Login Successful")),
//         );
//         if (!context.mounted) return;
//         WidgetsBinding.instance.addPostFrameCallback((_) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(
//               builder: (context) => const MainScreen(),
//             ),
//           );
//         });
//
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(otpModel?.message ?? "Login Failed")),
//         );
//       }
//
//     } catch (e, stackTrace) {
//       print("LOGIN ERROR: $e");
//       print("STACK TRACE: $stackTrace");
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Error: ${e.toString()}")),
//       );
//
//     } finally {
//       loading = false;
//       notifyListeners();
//     }
//   }
// }

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

  // Future<void> sendOtpProvider(BuildContext context) async {
  //   String username = emailController.text.trim();
  //   String password = passController.text.trim();
  //
  //   // Required field validation
  //   if (username.isEmpty) {
  //     CustomToast.show(
  //       context,
  //       message: "Please enter your Email / Employee ID",
  //       type: ToastType.warning,
  //     );
  //     return;
  //   }
  //
  //   if (password.isEmpty) {
  //     CustomToast.show(
  //       context,
  //       message: "Please enter your password",
  //       type: ToastType.warning,
  //     );
  //     return;
  //   }
  //
  //   try {
  //     loading = true;
  //     notifyListeners();
  //
  //     var response = await _repo.sendOtp(username, password);
  //     otpModel = LoginModel.fromJson(response);
  //
  //     if (!context.mounted) return;
  //
  //     if (otpModel?.status == true && otpModel?.data != null) {
  //       final company = otpModel!.data!.company;
  //       if (company == null) {
  //         throw Exception("Company data not found");
  //       }
  //
  //       final prefs = await SharedPreferences.getInstance();
  //       await prefs.setString('auth_token', otpModel?.data?.token ?? "");
  //       await prefs.setString('company_name', company.companyName ?? "");
  //       await prefs.setString('tradingName', company.tradingName ?? "");
  //       await prefs.setString('email', company.email ?? "");
  //       await prefs.setString('contactNo', company.contactNo ?? "");
  //       await prefs.setString('website', company.website ?? "");
  //       await prefs.setDouble('officeLatitude', company.officeLatitude ?? 0.0);
  //       await prefs.setDouble('officeLongitude', company.officeLongitude ?? 0.0);
  //       await prefs.setDouble('attendanceRadius', (company.attendanceRadius ?? 0).toDouble());
  //       await prefs.setBool('allowOutsideLocation', company.allowOutsideLocation ?? false);
  //
  //       if (!context.mounted) return;
  //
  //       CustomToast.show(
  //         context,
  //         message: otpModel?.message ?? "Login Successful",
  //         type: ToastType.success,
  //       );
  //
  //       WidgetsBinding.instance.addPostFrameCallback((_) {
  //         Navigator.pushReplacement(
  //           context,
  //           MaterialPageRoute(builder: (context) => const MainScreen()),
  //         );
  //       });
  //     } else {
  //       CustomToast.show(
  //         context,
  //         message: otpModel?.message ?? "Login Failed",
  //         type: ToastType.error,
  //       );
  //     }
  //   } catch (e) {
  //     if (!context.mounted) return;
  //     CustomToast.show(
  //       context,
  //       message: e.toString().replaceFirst("Exception: ", ""),
  //       type: ToastType.error,
  //     );
  //   } finally {
  //     loading = false;
  //     notifyListeners();
  //   }
  // }
// login_provider.dart

  Future<void> sendOtpProvider(BuildContext context, {required bool isRememberChecked}) async {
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

      var response = await _repo.sendOtp(username, password);
      otpModel = LoginModel.fromJson(response);

      if (!context.mounted) return;

      if (otpModel?.status == true && otpModel?.data != null) {
        final company = otpModel!.data!.company;
        if (company == null) {
          throw Exception("Company data not found");
        }

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', otpModel?.data?.token ?? "");
        await prefs.setString('company_name', company.companyName ?? "");
        await prefs.setString('tradingName', company.tradingName ?? "");
        await prefs.setString('email', company.email ?? "");
        await prefs.setString('contactNo', company.contactNo ?? "");
        await prefs.setString('website', company.website ?? "");
        await prefs.setDouble('officeLatitude', company.officeLatitude ?? 0.0);
        await prefs.setDouble('officeLongitude', company.officeLongitude ?? 0.0);
        await prefs.setDouble('attendanceRadius', (company.attendanceRadius ?? 0).toDouble());
        await prefs.setBool('allowOutsideLocation', company.allowOutsideLocation ?? false);

        if (!context.mounted) return;

        CustomToast.show(
          context,
          message: otpModel?.message ?? "Login Successful",
          type: ToastType.success,
        );

        WidgetsBinding.instance.addPostFrameCallback((_) {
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