import 'dart:async';
import 'package:flutter/material.dart';
import 'package:nexwage/screen/home_screen/ui/dailBox/showPunchOutConfirmDialog.dart';
import 'package:nexwage/util/color/app_colors.dart';
import 'package:nexwage/util/image_resource/image_resource.dart';
import 'package:nexwage/widget/commonAppBar.dart';
import 'package:nexwage/widget/customImageView.dart';
import 'package:nexwage/widget/custom_text.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../util/core/device_id/device_service.dart';
import '../model/today_attendance_model.dart';
import '../provider/attendance_provider.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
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
    loadDeviceId();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<AttendanceProvider>(context, listen: false);
      await provider.getPunchInInfo();
      await restoreShiftAndTimer();
    });

    Provider.of<AttendanceProvider>(context, listen: false)
        .getTodayAttendanceDate();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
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

  /// Safely parses full ISO / "YYYY-MM-DD HH:MM:SS" / time-only strings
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

  Future<void> restoreShiftAndTimer() async {
    try {
      final provider = Provider.of<AttendanceProvider>(context, listen: false);
      final info = provider.panchingInfoModel?.data;

      if (info == null) return;

      final bool apiPunchedIn = info.isPunchedIn ?? false;
      final bool apiPunchedOut = info.isPunchedOut ?? false;
      final attendance = info.attendance;

      _timer?.cancel();

      // ---------- Case 1: COMPLETED (Punched Out) ----------
      if (apiPunchedIn && apiPunchedOut) {
        // Prefer totalWork if available
        if (attendance?.totalWork != null &&
            attendance!.totalWork!.trim().isNotEmpty) {
          final parts = attendance.totalWork!.split(':');
          if (parts.length >= 3) {
            if (!mounted) return;
            setState(() {
              isPunchedIn = true;
              isPunchedOut = true;
              _duration = Duration(
                hours: int.tryParse(parts[0]) ?? 0,
                minutes: int.tryParse(parts[1]) ?? 0,
                seconds: int.tryParse(parts[2]) ?? 0,
              );
            });
            return;
          }
        }

        // Fallback: calculate from clockIn + clockOut
        final DateTime? punchInDT = _parseServerDateTime(
          attendance?.clockIn,
          dateStr: attendance?.attendanceDate,
        );
        final DateTime? punchOutDT = _parseServerDateTime(
          attendance?.clockOut,
          dateStr: attendance?.attendanceDate,
        );

        final Duration worked = (punchInDT != null && punchOutDT != null)
            ? _calculateWorkedDuration(punchInDT, punchOutDT)
            : _duration;

        if (!mounted) return;
        setState(() {
          isPunchedIn = true;
          isPunchedOut = true;
          _duration = worked;
        });
        return;
      }

      // ---------- Case 2: ON SHIFT (Live Timer) ----------
      if (apiPunchedIn && !apiPunchedOut) {
        final DateTime? punchTime = _parseServerDateTime(
          attendance?.clockIn,
          dateStr: attendance?.attendanceDate,
        );

        if (punchTime != null) {
          if (!mounted) return;
          setState(() {
            isPunchedIn = true;
            isPunchedOut = false;
          });
          startTimerFromPunchTime(punchTime);
        }
        return;
      }

      // ---------- Case 3: OFF SHIFT ----------
      if (!mounted) return;
      setState(() {
        isPunchedIn = false;
        isPunchedOut = false;
        _duration = Duration.zero;
      });
    } catch (e) {
      debugPrint("restoreShiftAndTimer ERROR: $e");
    }
  }

  void startTimerFromPunchTime(DateTime punchTime) {
    _timer?.cancel();
    if (!mounted) return;

    void updateTimer() {
      if (!mounted) return;
      final now = DateTime.now();
      setState(() {
        _duration =
        now.isBefore(punchTime) ? Duration.zero : now.difference(punchTime);
      });
    }

    updateTimer();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => updateTimer());
  }

  String displayShiftTime(String? time) {
    if (time == null || time.trim().isEmpty || time == "00:00") {
      return "00:00";
    }
    return formatTime(time);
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

      debugPrint("USER LOCATION : $latitude, $longitude");
      debugPrint("OFFICE LOCATION : $officeLat, $officeLng");
      debugPrint("DISTANCE : $distance meters");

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

        final String shiftEnd = data.shift?.end ?? "18:30:00";

        await prefs.setString('shiftStart', data.punchInTime ?? "");
        await prefs.setString('shiftEnd', shiftEnd);
        await prefs.setString('punchTime', punchInDT.toIso8601String());

        attendanceProvider.shiftStart = data.punchInTime;
        attendanceProvider.shiftEnd = shiftEnd;

        setState(() {
          isPunchedIn = true;
          isPunchedOut = false;
        });
        startTimerFromPunchTime(punchInDT);

        // Refresh from server
        await attendanceProvider.getPunchInInfo();
        if (!mounted) return;
        await restoreShiftAndTimer();

        ShowDailBox.showAttendanceSuccessDialog(context);
      } else if (attendanceProvider.error!.toLowerCase().contains("already")) {
        await attendanceProvider.getPunchInInfo();
        if (!mounted) return;
        await restoreShiftAndTimer();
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

      final response = await attendanceProvider.PostAttendanceOutData(
        latitude: latitude,
        longitude: longitude,
        timestamp: currentTimestamp,
      );

      if (!mounted) return;

      if (attendanceProvider.error == null) {
        // Stop timer but KEEP the current duration
        _timer?.cancel();

        setState(() {
          isPunchedIn = true;
          isPunchedOut = true;
          // _duration remains as is
        });

        // Clear local prefs
        await prefs.remove('shiftStart');
        await prefs.remove('shiftEnd');
        await prefs.remove('punchTime');

        // Refresh data
        await attendanceProvider.getPunchInInfo();
        await attendanceProvider.getTodayAttendanceDate();
        if (!mounted) return;
        await restoreShiftAndTimer();

        ShowDailBox.showPunchOutConfirmDialog(context);
      } else if (attendanceProvider.error!.toLowerCase().contains("already")) {
        await attendanceProvider.getPunchInInfo();
        if (!mounted) return;
        await restoreShiftAndTimer();
        ShowDailBox.showAlreadyMarkedDialog(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(attendanceProvider.error!)),
        );
      }
    } catch (e) {
      debugPrint("punchOut ERROR: $e");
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

  Color getStatusColor(WeeklySummary item) {
    if (item.isPresent == true) return Colors.green;
    if (item.isAbsent == true) return Colors.red;
    if (item.isLeave == true) return Colors.blue;
    if (item.isOfficeOff == true) return Colors.grey;
    return Colors.transparent;
  }

  String getDay(String? day) {
    if (day == null || day.length < 2) return "";
    return day.substring(0, 2).toUpperCase();
  }

  String getDayNumber(String? date) {
    if (date == null) return "";
    return DateTime.parse(date).day.toString();
  }

  bool isRefreshing = false;

  Future<void> _handleRefresh() async {
    setState(() => isRefreshing = true);

    final provider = Provider.of<AttendanceProvider>(context, listen: false);
    await provider.getTodayAttendanceDate(isRefresh: true);
    await provider.getPunchInInfo();
    await restoreShiftAndTimer();

    if (mounted) {
      setState(() => isRefreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AttendanceProvider>(
      builder: (context, attendanceProvider, child) {
        final info = attendanceProvider.panchingInfoModel?.data;
        final bool isAlreadyPunchedIn = info?.isPunchedIn == true;
        final bool isAlreadyPunchedOut = info?.isPunchedOut == true;

        return SafeArea(
          top: false,
          child: Scaffold(
            appBar: CommonAppBar(title: 'Attendance', isBack: false),
            backgroundColor: ColorResource.white,
            body: Stack(
              children: [
                RefreshIndicator(
                  onRefresh: _handleRefresh,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),

                          // Timer Circle
                          Center(
                            child: Container(
                              height: 160,
                              width: 160,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  width: 7,
                                  color: ColorResource.button1,
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CustomText(
                                    timerText,
                                    size: 25,
                                    weight: FontWeight.w700,
                                    color: ColorResource.black,
                                  ),
                                  CustomText(
                                    'TOTAL HOURS TODAY',
                                    size: 10,
                                    weight: FontWeight.w400,
                                    color: ColorResource.grayText,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          // Clock In / Clock Out Buttons
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              // Clock In
                              Opacity(
                                opacity: isAlreadyPunchedIn ? 0.5 : 1.0,
                                child: IgnorePointer(
                                  ignoring: isAlreadyPunchedIn,
                                  child: checkInCard(
                                    image: AppImages.checkIn,
                                    title: 'Punch In',
                                    subTitle: formatTime(
                                      attendanceProvider.shiftStart ?? "-",
                                    ),
                                    backgroundColor: ColorResource.white,
                                    subtitleColor: ColorResource.grayText,
                                    titleColor: ColorResource.black,
                                    onTap: () => getLocationData(context),
                                  ),
                                ),
                              ),

                              // Clock Out
                              Opacity(
                                opacity: (isAlreadyPunchedOut ||
                                    !isAlreadyPunchedIn)
                                    ? 0.5
                                    : 1.0,
                                child: IgnorePointer(
                                  ignoring: isAlreadyPunchedOut ||
                                      !isAlreadyPunchedIn,
                                  child: checkInCard(
                                    image: AppImages.checkOut,
                                    title: 'Punch Out',
                                    subTitle: 'End Shift',
                                    backgroundColor: ColorResource.button1,
                                    subtitleColor: ColorResource.white,
                                    titleColor: ColorResource.white,
                                    onTap: () => punchOut(context),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 15),

                          // Office Address
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                color: ColorResource.button1,
                                size: 15,
                              ),
                              const SizedBox(width: 2),
                              Expanded(
                                child: CustomText(
                                  'Office Premises • '
                                      '${attendanceProvider.todayAttendanceModel?.data?.office_address ?? ""}',
                                  size: 12,
                                  weight: FontWeight.w400,
                                  color: ColorResource.button1,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // Today's Timeline Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CustomText(
                                "Today's Timeline",
                                size: 16,
                                weight: FontWeight.w700,
                                color: ColorResource.black,
                              ),
                              // CustomText(
                              //   'View All',
                              //   size: 12,
                              //   weight: FontWeight.w600,
                              //   color: ColorResource.button1,
                              // ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // Timeline
                          Row(
                            children: [
                              Column(
                                children: [
                                  CustomImageView(
                                    imagePath: AppImages.clockInImage,
                                    height: 40,
                                    width: 40,
                                  ),
                                  SizedBox(
                                    height: 25,
                                    child: VerticalDivider(
                                      thickness: 1,
                                      color: ColorResource.searchBar,
                                    ),
                                  ),
                                  CustomImageView(
                                    imagePath: AppImages.checkOutImage,
                                    height: 40,
                                    width: 40,
                                  ),
                                ],
                              ),
                              const SizedBox(width: 15),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomText(
                                    'Clock In',
                                    size: 14,
                                    weight: FontWeight.w700,
                                    color: ColorResource.black,
                                  ),
                                  CustomText(
                                    displayShiftTime(
                                      attendanceProvider.panchingInfoModel?.data?.attendance?.clockIn ?? "00:00",
                                    ),
                                    size: 12,
                                    weight: FontWeight.w400,
                                    color: ColorResource.gray,
                                  ),
                                  const SizedBox(height: 25),
                                  CustomText(
                                    'Clock Out',
                                    size: 14,
                                    weight: FontWeight.w700,
                                    color: ColorResource.black,
                                  ),
                                  CustomText(

                                    displayShiftTime(
                                      attendanceProvider.panchingInfoModel?.data?.attendance?.clockOut ?? "00:00",
                                    ),
                                    size: 12,
                                    weight: FontWeight.w400,
                                    color: ColorResource.gray,
                                  ),
                                ],
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // Monthly Summary
                          CustomText(
                            'October ${DateTime.now().year} Summary',
                            size: 16,
                            weight: FontWeight.w700,
                            color: ColorResource.black,
                          ),
                          const SizedBox(height: 10),
                          weeklyCalendar(
                            attendanceProvider.todayAttendanceModel?.data
                                ?.weeklySummary ??
                                [],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                if (isRefreshing)
                  const Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: LinearProgressIndicator(
                      color: ColorResource.button1,
                      minHeight: 2,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget weeklyCalendar(List<WeeklySummary> weeklySummary) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: weeklySummary.map((item) {
              final today = DateTime.now();
              final itemDate =
              item.date != null ? DateTime.parse(item.date!) : null;
              final isToday = itemDate != null &&
                  itemDate.year == today.year &&
                  itemDate.month == today.month &&
                  itemDate.day == today.day;
              final color = getStatusColor(item);

              return Expanded(
                child: Column(
                  children: [
                    Text(
                      getDay(item.day),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: isToday ? Colors.blue : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        getDayNumber(item.date),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isToday ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 8,
                      width: 8,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              legendItem(Colors.green, "Present"),
              legendItem(Colors.red, "Absent"),
              legendItem(Colors.blue, "Leave"),
            ],
          ),
        ],
      ),
    );
  }

  Widget legendItem(Color color, String text) {
    return Row(
      children: [
        Container(
          height: 10,
          width: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget checkInCard({
    required String image,
    required String title,
    required String subTitle,
    required Color backgroundColor,
    required Color titleColor,
    required Color subtitleColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        height: 137,
        decoration: ShapeDecoration(
          color: backgroundColor,
          shape: RoundedRectangleBorder(
            side: const BorderSide(width: 1, color: Color(0xFFD9EAFB)),
            borderRadius: BorderRadius.circular(24),
          ),
          shadows: const [
            BoxShadow(
              color: Color(0x0C000000),
              blurRadius: 2,
              offset: Offset(0, 1),
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomImageView(
              imagePath: image,
              height: 50,
              width: 50,
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 10),
            CustomText(
              title,
              size: 16,
              weight: FontWeight.w700,
              color: titleColor,
            ),
            const SizedBox(height: 10),
            CustomText(
              subTitle,
              size: 10,
              weight: FontWeight.w400,
              color: subtitleColor,
            ),
          ],
        ),
      ),
    );
  }
}