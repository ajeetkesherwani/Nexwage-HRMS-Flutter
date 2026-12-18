// import 'package:flutter/material.dart';
// import 'package:nexwage/screen/attendance_screen/provider/attendance_provider.dart';
// import 'package:nexwage/screen/auth/login_screen/provider/login_provider.dart';
// import 'package:nexwage/screen/cmsScreen/provider/cmsProvider.dart';
// import 'package:nexwage/screen/holidays/provider/holiday_provider.dart';
// import 'package:nexwage/screen/home_screen/provider/home_provider.dart';
// import 'package:nexwage/screen/hr_reports/monthly_attendance/provider/report_provider.dart';
// import 'package:nexwage/screen/leave_screen/provider/leave_provider.dart';
// import 'package:nexwage/screen/notification/provider/notification_provider.dart';
// import 'package:nexwage/screen/profile/provider/profile_provider.dart';
// import 'package:nexwage/screen/reimbursement/provider/reimbursement_provider.dart';
// import 'package:nexwage/screen/splash/splash_screen.dart';
// import 'package:nexwage/screen/tasks/provider/taskProvider.dart';
// import 'package:nexwage/screen/version_update/provider/version_provider.dart';
// import 'package:nexwage/util/color/app_colors.dart';
// import 'package:nexwage/util/core/device_id/device_service.dart';
// import 'package:provider/provider.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   await DeviceManager.init();
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => LoginProvider()),
//         ChangeNotifierProvider(create: (_) => ProfileProvider()),
//         ChangeNotifierProvider(create: (_) => CmsProvider()),
//         ChangeNotifierProvider(create: (_) => AppVersionProvider()),
//         ChangeNotifierProvider(create: (_) => AttendanceProvider()),
//         ChangeNotifierProvider(create: (_) => HoliDayProvider()),
//         ChangeNotifierProvider(create: (_) => HomeProvider()),
//         ChangeNotifierProvider(create: (_) => ReportProvider()),
//         ChangeNotifierProvider(create: (_) => LeaveProvider()),
//         ChangeNotifierProvider(create: (_) => ReimbursementProvider()),
//         ChangeNotifierProvider(create: (_) => TaskProvider()),
//         ChangeNotifierProvider(create: (_) => NotificationProvider()),
//       ],
//       child: MaterialApp(
//         debugShowCheckedModeBanner: false,
//         title: 'NexWages',
//         theme: ThemeData(
//           colorScheme: ColorScheme.fromSeed(seedColor: ColorResource.button1),
//         ),
//        home: const SplashScreen(),
//         //home: const TestScreen(),
//       ),
//     );
//   }
// }


import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:nexwage/firebase_options.dart';
import 'package:nexwage/screen/attendance_screen/provider/attendance_provider.dart';
import 'package:nexwage/screen/auth/login_screen/provider/login_provider.dart';
import 'package:nexwage/screen/cmsScreen/provider/cmsProvider.dart';
import 'package:nexwage/screen/holidays/provider/holiday_provider.dart';
import 'package:nexwage/screen/home_screen/provider/home_provider.dart';
import 'package:nexwage/screen/hr_reports/monthly_attendance/provider/report_provider.dart';
import 'package:nexwage/screen/leave_screen/provider/leave_provider.dart';
import 'package:nexwage/screen/notification/provider/notification_provider.dart';
import 'package:nexwage/screen/profile/provider/profile_provider.dart';
import 'package:nexwage/screen/project/provider/project_provider.dart';
import 'package:nexwage/screen/reimbursement/provider/reimbursement_provider.dart';
import 'package:nexwage/screen/splash/splash_screen.dart';
import 'package:nexwage/screen/tasks/provider/taskProvider.dart';
import 'package:nexwage/screen/version_update/provider/version_provider.dart';
import 'package:nexwage/services/firebase_message_handler.dart';
import 'package:nexwage/services/notification_service.dart';
import 'package:nexwage/util/color/app_colors.dart';
import 'package:nexwage/util/core/device_id/device_service.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Must be registered before runApp()
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await DeviceManager.init();
  await NotificationService.instance.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LoginProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => CmsProvider()),
        ChangeNotifierProvider(create: (_) => AppVersionProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => HoliDayProvider()),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => ReportProvider()),
        ChangeNotifierProvider(create: (_) => LeaveProvider()),
        ChangeNotifierProvider(create: (_) => ReimbursementProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => ProjectProvider()),
      ],
      child: MaterialApp(
        navigatorKey: rootNavigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'NexWages',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: ColorResource.button1),
        ),
        home: const SplashScreen(),
        //home: const TestScreen(),
      ),
    );
  }
}
