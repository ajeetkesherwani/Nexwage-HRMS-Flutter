import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:nexwage/screen/home_screen/provider/home_provider.dart';
import 'package:nexwage/screen/home_screen/ui/dailBox/showPunchOutConfirmDialog.dart';
import 'package:nexwage/screen/home_screen/ui/reportHead.dart';
import 'package:nexwage/screen/profile/ui/profile_screen.dart';
import 'package:nexwage/screen/version_update/provider/version_provider.dart';
import 'package:nexwage/util/color/app_colors.dart';
import 'package:nexwage/util/image_resource/image_resource.dart';
import 'package:nexwage/widget/customImageView.dart';
import 'package:nexwage/widget/custom_text.dart';
import 'package:nexwage/widget/navigator_method.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../util/core/device_id/device_service.dart';
import '../../attendance_screen/provider/attendance_provider.dart';
import '../../holidays/ui/holidays_Screen.dart';
import '../../hr_reports/ui/hr_reports.dart';
import '../../notification/ui/notification_screen.dart';
import '../../profile/provider/profile_provider.dart';
import '../../project/ui/project_screen.dart';
import '../../reimbursement/ui/reimbursement_screen.dart';
import '../../tasks/ui/tasks_screen.dart';
import '../../tickets/ui/tickets_screen.dart';
import 'Announecement.dart';
import '_buildCardItem.dart';
import 'hedingTitle.dart';
import 'main_menu.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _timer;
  Duration _duration = Duration.zero;
  bool isPunchedIn = false;
  bool isPunchedOut = false;
  bool _isPunchingIn = false;
  bool _isPunchingOut = false;
  String deviceId = "";

  @override
  void initState() {
    super.initState();
    loadInitialData();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> loadInitialData() async {
    loadDeviceId();
    final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    final appProvider = Provider.of<AppVersionProvider>(context, listen: false);
    final homeProvider = Provider.of<HomeProvider>(context, listen: false);
    final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
    await profileProvider.getProfileData();
    await appProvider.fetchAppVersion();
    await homeProvider.getHomeData();
    await attendanceProvider.getPunchInInfo();

    if (!mounted) return;
    await syncAttendanceFromApi(attendanceProvider);
  }

  Future<void> loadDeviceId() async {
    final String id = await DeviceService.getDeviceId();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('deviceId', id);
    if (mounted) {
      setState(() {
        deviceId = id;
      });
    }
  }

  String get timerText {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(_duration.inHours);
    final minutes = twoDigits(_duration.inMinutes.remainder(60));
    final seconds = twoDigits(_duration.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }

  DateTime? _parseServerDateTime(String? timeStr, {String? dateStr}) {
    if (timeStr == null || timeStr.trim().isEmpty) return null;
    final raw = timeStr.trim();
    final direct = DateTime.tryParse(raw);
    if (direct != null) {
      return direct.isUtc ? direct.toLocal() : direct;
    }

    final baseDate = (dateStr != null && dateStr.trim().isNotEmpty)
        ? (DateTime.tryParse(dateStr.trim()) ?? DateTime.now())
        : DateTime.now();

    final upper = raw.toUpperCase();
    final bool hasAmPm = upper.contains('AM') || upper.contains('PM');
    final cleanTime = upper.replaceAll('AM', '').replaceAll('PM', '').trim();
    final parts = cleanTime.split(':');
    if (parts.length < 2) return null;

    int hour = int.tryParse(parts[0].trim()) ?? 0;
    final int minute = int.tryParse(parts[1].trim()) ?? 0;
    final int second = parts.length >= 3
        ? (int.tryParse(parts[2].split('.')[0].trim()) ?? 0)
        : 0;

    if (hasAmPm) {
      if (upper.contains('PM') && hour < 12) hour += 12;
      if (upper.contains('AM') && hour == 12) hour = 0;
    }

    return DateTime(
      baseDate.year,
      baseDate.month,
      baseDate.day,
      hour,
      minute,
      second,
    );
  }

  Duration _calculateWorkedDuration(DateTime punchIn, DateTime punchOut) {
    DateTime end = punchOut;
    if (end.isBefore(punchIn)) {
      end = end.add(const Duration(days: 1)); // Night shift support
    }
    final diff = end.difference(punchIn);
    return diff.isNegative ? Duration.zero : diff;
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> syncAttendanceFromApi(AttendanceProvider attendanceProvider) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final info = attendanceProvider.panchingInfoModel?.data;
      if (info == null) return;

      if (info.shift?.start != null && info.shift!.start!.isNotEmpty) {
        attendanceProvider.shiftStart = info.shift!.start!;
      }
      if (info.shift?.end != null && info.shift!.end!.isNotEmpty) {
        attendanceProvider.shiftEnd = info.shift!.end!;
      }

      final bool apiPunchedIn = info.isPunchedIn ?? false;
      final bool apiPunchedOut = info.isPunchedOut ?? false;
      final attendance = info.attendance;

      _timer?.cancel();

      if (!apiPunchedIn && !apiPunchedOut) {
        await prefs.remove('punchTime');
        if (!mounted) return;
        setState(() {
          isPunchedIn = false;
          isPunchedOut = false;
          _duration = Duration.zero;
        });
        return;
      }

      final DateTime? punchInDT = _parseServerDateTime(
        attendance?.clockIn,
        dateStr: attendance?.attendanceDate,
      );

      if (apiPunchedIn && apiPunchedOut) {
        final DateTime? punchOutDT = _parseServerDateTime(
          attendance?.clockOut,
          dateStr: attendance?.attendanceDate,
        );

        final Duration workedDuration =
        (punchInDT != null && punchOutDT != null)
            ? _calculateWorkedDuration(punchInDT, punchOutDT)
            : _duration;

        await prefs.remove('punchTime');
        if (!mounted) return;
        setState(() {
          isPunchedIn = true;
          isPunchedOut = true;
          _duration = workedDuration;
        });
        return;
      }
      if (apiPunchedIn && !apiPunchedOut) {
        DateTime? startDT = punchInDT;

        if (startDT != null) {
          await prefs.setString('punchTime', startDT.toIso8601String());
        } else {
          final savedStr = prefs.getString('punchTime');
          final savedDT = savedStr != null ? DateTime.tryParse(savedStr) : null;
          if (savedDT != null && _isSameDay(savedDT, DateTime.now())) {
            startDT = savedDT;
          }
        }

        if (!mounted) return;
        setState(() {
          isPunchedIn = true;
          isPunchedOut = false;
        });

        if (startDT != null) {
          startTimerFromPunchTime(startDT);
        }
      }
    } catch (e) {
      debugPrint("syncAttendanceFromApi ERROR: $e");
    }
  }

  void startTimerFromPunchTime(DateTime punchTime) {
    _timer?.cancel();
    if (!mounted) return;

    void updateTimer() {
      if (!mounted) return;
      final now = DateTime.now();
      setState(() {
        _duration = now.isBefore(punchTime)
            ? Duration.zero
            : now.difference(punchTime);
      });
    }

    updateTimer();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => updateTimer());
  }

  String formatTime(String time) {
    try {
      final parts = time.split(":");
      int hour = int.parse(parts[0]);
      final int minute = int.parse(parts[1]);
      final String period = hour >= 12 ? "PM" : "AM";
      hour = hour % 12 == 0 ? 12 : hour % 12;
      return "$hour:${minute.toString().padLeft(2, '0')} $period";
    } catch (e) {
      return time;
    }
  }

  String displayShiftTime(String? time) {
    if (time == null || time.trim().isEmpty || time == "00:00") {
      return "00:00";
    }
    return formatTime(time);
  }

  Future<void> getLocationData(BuildContext context) async {
    if (_isPunchingIn || _isPunchingOut || (isPunchedIn && isPunchedOut)) {
      return;
    }

    setState(() => _isPunchingIn = true);

    try {
      final attendanceProvider =
      Provider.of<AttendanceProvider>(context, listen: false);
      final Position? position = await getUserLocation();
      if (position == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Unable to fetch location")),
          );
        }
        return;
      }

      final double latitude = position.latitude;
      final double longitude = position.longitude;
      final prefs = await SharedPreferences.getInstance();
      final double officeLat = prefs.getDouble('officeLatitude') ?? 0.0;
      final double officeLng = prefs.getDouble('officeLongitude') ?? 0.0;
      final double allowedRadius = prefs.getDouble('attendanceRadius') ?? 100.0;
      final bool allowOutside = prefs.getBool('allowOutsideLocation') ?? false;

      final double distance = Geolocator.distanceBetween(
        latitude,
        longitude,
        officeLat,
        officeLng,
      );

      if (!(allowOutside || distance <= allowedRadius)) {
        if (mounted) {
          ShowDailBox.showOutOfRangeDialog(context, distance);
        }
        return;
      }

      final DateTime now = DateTime.now();
      final String currentTimestamp = now.toIso8601String();

      final checkInResponse = await attendanceProvider.PostAttendanceData(
        latitude: latitude,
        longitude: longitude,
        device_id: DeviceManager.deviceId,
        timestamp: currentTimestamp,
      );

      if (!mounted) return;

      if (attendanceProvider.error == null) {
        final data = checkInResponse?.data;
        if (data == null || (data.punchInTime ?? "").isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Punch-in time was not received from server"),
            ),
          );
          return;
        }

        final DateTime punchInDT = _parseServerDateTime(
          data.punchInTime,
          dateStr: data.attendanceDate,
        ) ??
            now;

        await prefs.setString('punchTime', punchInDT.toIso8601String());

        setState(() {
          isPunchedIn = true;
          isPunchedOut = false;
        });
        startTimerFromPunchTime(punchInDT);

        await attendanceProvider.getPunchInInfo();
        if (!mounted) return;
        await syncAttendanceFromApi(attendanceProvider);

        ShowDailBox.showAttendanceSuccessDialog(context);
      } else if (attendanceProvider.error!.toLowerCase().contains("already")) {
        await attendanceProvider.getPunchInInfo();
        if (!mounted) return;
        await syncAttendanceFromApi(attendanceProvider);
        ShowDailBox.showAlreadyMarkedDialog(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(attendanceProvider.error!)),
        );
      }
    } catch (e, stackTrace) {
      debugPrint("PUNCH-IN EXCEPTION: $e");
      debugPrint("STACK TRACE: $stackTrace");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Something went wrong")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPunchingIn = false);
      }
    }
  }

  Future<void> punchOut(BuildContext context) async {
    if (_isPunchingOut || _isPunchingIn || (isPunchedIn && isPunchedOut)) {
      return;
    }

    setState(() => _isPunchingOut = true);

    try {
      final attendanceProvider =
      Provider.of<AttendanceProvider>(context, listen: false);
      final Position? position = await getUserLocation();
      if (position == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Unable to fetch location")),
          );
        }
        return;
      }

      final double latitude = position.latitude;
      final double longitude = position.longitude;
      final prefs = await SharedPreferences.getInstance();
      final double officeLat = prefs.getDouble('officeLatitude') ?? 0.0;
      final double officeLng = prefs.getDouble('officeLongitude') ?? 0.0;
      final double allowedRadius = prefs.getDouble('attendanceRadius') ?? 100.0;
      final bool allowOutside = prefs.getBool('allowOutsideLocation') ?? false;

      final double distance = Geolocator.distanceBetween(
        latitude,
        longitude,
        officeLat,
        officeLng,
      );

      if (!(allowOutside || distance <= allowedRadius)) {
        if (mounted) {
          ShowDailBox.showOutOfRangeDialog(context, distance);
        }
        return;
      }

      final currentTimestamp = await attendanceProvider.getPublicTime();
      if (currentTimestamp == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Unable to fetch time")),
          );
        }
        return;
      }

      final checkOutResponse = await attendanceProvider.PostAttendanceOutData(
        latitude: latitude,
        longitude: longitude,
        timestamp: currentTimestamp,
      );

      if (!mounted) return;

      if (attendanceProvider.error == null) {
        _timer?.cancel();

        final data =
            checkOutResponse?.data ?? attendanceProvider.panchOutResponse?.data;

        final DateTime? punchInDT = _parseServerDateTime(
          data?.punchInTime,
        );
        final DateTime? punchOutDT = _parseServerDateTime(
          data?.punchOutTime,
        );

        final Duration workedDuration =
        (punchInDT != null && punchOutDT != null)
            ? _calculateWorkedDuration(punchInDT, punchOutDT)
            : _duration;

        await prefs.remove('punchTime');

        setState(() {
          isPunchedIn = true;
          isPunchedOut = true;
          _duration = workedDuration;
        });

        await attendanceProvider.getPunchInInfo();
        if (!mounted) return;
        await syncAttendanceFromApi(attendanceProvider);

        ShowDailBox.showPunchOutConfirmDialog(context);
      } else if (attendanceProvider.error!.toLowerCase().contains("already")) {
        await attendanceProvider.getPunchInInfo();
        if (!mounted) return;
        await syncAttendanceFromApi(attendanceProvider);
        ShowDailBox.showAlreadyMarkedDialog(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(attendanceProvider.error!)),
        );
      }
    } catch (e) {
      debugPrint("PUNCH-OUT ERROR: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Something went wrong")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPunchingOut = false);
      }
    }
  }

  Future<Position?> getUserLocation() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('Location services are disabled');
      return null;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint('Location permission denied');
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint('Location permission permanently denied');
      return null;
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning";
    if (hour < 17) return "Good Afternoon";
    return "Good Evening";
  }

  @override
  Widget build(BuildContext context) {
    return Consumer4<ProfileProvider, AppVersionProvider, AttendanceProvider,
        HomeProvider>(
      builder: (context, profileprovider, appProvider, attendanceProvider, homeProvder, child,) {
        final bool isShiftCompleted = isPunchedIn && isPunchedOut;

        final String statusText = isShiftCompleted ? "COMPLETED" : (isPunchedIn ? "ON SHIFT" : "OFF SHIFT");
        final String buttonText = isShiftCompleted ? "Punch Out" : (isPunchedIn ? "Punch-Out" : "Punch-In");
        final Color statusBg = isShiftCompleted ? Colors.grey.shade200 : (isPunchedIn ? ColorResource.greenBackground : Colors.orange.shade50);
        final Color statusColor = isShiftCompleted ? Colors.grey.shade700 : (isPunchedIn ? Colors.green.shade700 : Colors.orange.shade800);

        return Scaffold(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.854,
                    width: MediaQuery.of(context).size.width,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: ColorResource.button1,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(70),
                        bottomRight: Radius.circular(70),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 60),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                navPush(
                                  context: context,
                                  action: ProfileScreen(),
                                );
                              },
                              child: Row(
                                children: [

                                  Container(
                                    height: 40,
                                    width: 40,
                                    decoration: BoxDecoration(
                                      color: ColorResource.primaryColor,
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: Builder(
                                      builder: (context) {
                                        final String? profileImage = profileprovider
                                            .getProfileModel
                                            ?.data
                                            ?.profilePhoto;

                                        if (profileImage != null &&
                                            profileImage.isNotEmpty) {
                                          return Image.network(
                                            profileImage,
                                            height: 40,
                                            width: 40,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) {
                                              return const Icon(
                                                Icons.person,
                                                color: Colors.white,
                                                size: 25,
                                              );
                                            },
                                          );
                                        }

                                        return const Icon(
                                          Icons.person,
                                          color: Colors.white,
                                          size: 25,
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      CustomText(
                                        getGreeting(),
                                        size: 12,
                                        weight: FontWeight.w400,
                                        color: ColorResource.white,
                                      ),
                                      CustomText(
                                        profileprovider.getProfileModel?.data
                                            ?.fullName ??
                                            "",
                                        size: 16,
                                        weight: FontWeight.w600,
                                        color: ColorResource.white,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () {
                                navPush(
                                  context: context,
                                  action: NotificationScreen(),
                                );
                              },
                              child: CustomImageView(
                                imagePath: AppImages.bellImage,
                                height: 40,
                                width: 40,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 120,
                    left: 20,
                    right: 20,
                    bottom: -40,
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height * 0.9,
                      width: MediaQuery.of(context).size.width,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(15),
                            decoration: ShapeDecoration(
                              color: ColorResource.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              shadows: const [
                                BoxShadow(
                                  color: Color(0x3F000000),
                                  blurRadius: 18.40,
                                  offset: Offset(19, -5),
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                            child: BuildCardItem(
                              timer: timerText,
                              shiftStatus: statusText,
                              buttonText: buttonText,
                              shift:
                              "Shift ${displayShiftTime(attendanceProvider.shiftStart)} - "
                                  "${displayShiftTime(attendanceProvider.shiftEnd)}",
                              isLoading: _isPunchingIn || _isPunchingOut,
                              isDisabled: isShiftCompleted,
                              statusBgColor: statusBg,
                              statusTextColor: statusColor,
                              onTap: isShiftCompleted
                                  ? null
                                  : (isPunchedIn
                                  ? () => punchOut(context)
                                  : () => getLocationData(context)),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  hedingTitle(title: 'Reporting Head'),
                                  const SizedBox(height: 10),
                                  reportHead(
                                    title: homeProvder.homeModel?.data
                                        ?.reportingHead?.name ??
                                        "N/A",
                                    subTitle: homeProvder.homeModel?.data
                                        ?.reportingHead?.designation ??
                                        "N/A",
                                    email: homeProvder.homeModel?.data
                                        ?.reportingHead?.email ??
                                        "N/A",
                                    mobileNumber:
                                    '+91 ${homeProvder.homeModel?.data?.reportingHead?.phone ?? "N/A"}',
                                  ),
                                  const SizedBox(height: 10),
                                  hedingTitle(title: 'Main Menu'),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                    children: [
                                      mainMenu(
                                        onTap: () {
                                          navPush(
                                            context: context,
                                            action: HrReportsScreen(),
                                          );
                                        },
                                        title: 'HR REPORTS',
                                        image: AppImages.hrReport,
                                        color: ColorResource.menu1,
                                      ),
                                      mainMenu(
                                        onTap: () {
                                          navPush(
                                            context: context,
                                            action: HolidaysScreen(),
                                          );
                                        },
                                        title: 'HOLIDAYS',
                                        image: AppImages.holiday,
                                        color: ColorResource.menu2,
                                      ),
                                      mainMenu(
                                        onTap: () {
                                          navPush(
                                            context: context,
                                            action: ReimbursementScreen(),
                                          );
                                        },
                                        title: 'REIMBURSEMENT',
                                        image: AppImages.remebe,
                                        color: ColorResource.menu3,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 15),
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                    children: [
                                      mainMenu(
                                        onTap: () {
                                          navPush(
                                            context: context,
                                            action: ProjectScreen(),
                                          );
                                        },
                                        title: 'PROJECTS',
                                        image: AppImages.project,
                                        color: ColorResource.menu4,
                                      ),
                                      mainMenu(
                                        onTap: () {
                                          navPush(
                                            context: context,
                                            action: TicketScreen(),
                                          );
                                        },
                                        title: 'TICKETS',
                                        image: AppImages.ticket,
                                        color: ColorResource.menu5,
                                      ),
                                      mainMenu(
                                        onTap: () {
                                          navPush(
                                            context: context,
                                            action: TasksScreen(),
                                          );
                                        },
                                        title: 'TASKS',
                                        image: AppImages.task,
                                        color: ColorResource.menu6,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  hedingTitle(title: 'Announcements'),
                                  const SizedBox(height: 10),
                                  Announecement(
                                    image: AppImages.announcement,
                                    title: 'Townhall Meeting Today',
                                    subTitle:
                                    'Join at 4:00 PM in the Main\nCafeteria',
                                  ),
                                  const SizedBox(height: 10),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }
}