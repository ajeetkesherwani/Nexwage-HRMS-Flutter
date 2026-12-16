import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nexwage/screen/leave_screen/provider/leave_provider.dart';
import 'package:nexwage/util/color/app_colors.dart';
import 'package:nexwage/widget/commonAppBar.dart';
import 'package:nexwage/widget/commonTextFormField.dart';
import 'package:nexwage/widget/custom_text.dart';
import 'package:provider/provider.dart';
import '../../../util/image_resource/image_resource.dart';
import '../../../widget/commonAppButton.dart';
import '../../../widget/customImageView.dart';
import '../../../widget/custom_calender.dart';
import '../../../widget/custom_tost.dart';
import '../../../widget/navigator_method.dart';
import 'application_send_screen.dart';

class ApplyForLeaveScreen extends StatefulWidget {
  const ApplyForLeaveScreen({super.key});

  @override
  State<ApplyForLeaveScreen> createState() => _ApplyForLeaveScreenState();
}

class _ApplyForLeaveScreenState extends State<ApplyForLeaveScreen> {
  TextEditingController leaveController = TextEditingController();
  TextEditingController dateController = TextEditingController();
  TextEditingController reastionController = TextEditingController();

  DateTimeRange? selectedDateRange;
  File? _image;
  final ImagePicker _picker = ImagePicker();

  String? selectedLeaveTypeId;
  dynamic selectedLeaveObj;

  bool get isHalfDayAllowed {
    return selectedLeaveObj?.allowHalfDay == true;
  }

  int selectedTab = 0;
  String? selectedLeave;

  DateTime? startDate;
  DateTime? endDate;
  DateTime focusedDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<LeaveProvider>(context, listen: false).getLeaveTypeData();
    });
  }

  // API Format: YYYY-MM-DD (e.g. 2026-11-05)
  String formatDateApi(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return "${date.year}-$month-$day";
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);

    if (pickedFile == null) return;

    final File file = File(pickedFile.path);
    final int fileSizeBytes = await file.length();
    const int maxSizeBytes = 2 * 1024 * 1024; // 2 MB limit

    if (fileSizeBytes > maxSizeBytes) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("The file size exceeds 2 MB. Please select a smaller file."),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    setState(() {
      _image = file;
    });
  }

  void _showPicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Camera"),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo),
                title: const Text("Gallery"),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LeaveProvider>(
      builder: (context, leaveProvider, child) {
        return SafeArea(
          top: false,
          child: Scaffold(
            appBar: const CommonAppBar(title: 'Apply for leave'),
            backgroundColor: ColorResource.white,
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      'Leave Type',
                      size: 14,
                      weight: FontWeight.w400,
                      color: ColorResource.gray,
                    ),
                    const SizedBox(height: 5),

                    CommonTextFormField(
                      controller: leaveProvider.leaveController,
                      hintText: 'Select leave type',
                      readOnly: true,
                      suffixIcon: const Icon(Icons.keyboard_arrow_down),
                      onTap: () {
                        final leaveList =
                            leaveProvider.getLeaveTypeModel?.data ?? [];

                        showModalBottomSheet(
                          context: context,
                          builder: (context) {
                            return ListView.builder(
                              itemCount: leaveList.length,
                              itemBuilder: (context, index) {
                                final leave = leaveList[index];
                                return ListTile(
                                  title: Text(
                                    leave.leaveType ?? "",
                                    style: TextStyle(color: ColorResource.black),
                                  ),
                                  onTap: () {
                                    leaveProvider.leaveController.text =
                                        leave.leaveType ?? "";
                                    leaveProvider.selectedLeaveTypeId =
                                        leave.id.toString();
                                    selectedLeaveObj = leave;
                                    Navigator.pop(context);
                                    setState(() {});
                                  },
                                );
                              },
                            );
                          },
                        );
                      },
                    ),

                    const SizedBox(height: 10),
//2262541643
                    CustomText(
                      'Selected Date',
                      size: 14,
                      weight: FontWeight.w400,
                      color: ColorResource.gray,
                    ),
                    const SizedBox(height: 5),

                    CommonTextFormField(
                      controller: leaveProvider.dateController,
                      prefixIcon: Icons.calendar_today,
                      hintText: 'Select date',
                      readOnly: true,
                      onTap: () async {
                        final result = await showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) {
                            return const CustomCalendarBottomSheet();
                          },
                        );

                        if (result != null) {
                          final start = result['rawStartDate'] as DateTime;
                          final end = result['rawEndDate'] as DateTime;

                          setState(() {
                            startDate = start;
                            endDate = end;

                            // Formatted to YYYY-MM-DD
                            final formattedStart = formatDateApi(start);
                            final formattedEnd = formatDateApi(end);

                            leaveProvider.dateController.text =
                            "$formattedStart to $formattedEnd";
                          });

                          print('Selected Start: ${formatDateApi(startDate!)}');
                          print('Selected End: ${formatDateApi(endDate!)}');
                        }
                      },
                    ),

                    const SizedBox(height: 10),

                    CustomText(
                      'Session',
                      size: 14,
                      weight: FontWeight.w400,
                      color: ColorResource.gray,
                    ),
                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: ColorResource.holidaysColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedTab = 0;
                                });
                              },
                              child: Container(
                                alignment: Alignment.center,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: selectedTab == 0
                                      ? ColorResource.white
                                      : ColorResource.holidaysColor,
                                ),
                                child: CustomText(
                                  "Full Day",
                                  size: 14,
                                  weight: FontWeight.w600,
                                  color: selectedTab == 0
                                      ? ColorResource.orange
                                      : ColorResource.grayText,
                                ),
                              ),
                            ),
                          ),

                          /// SHOW ONLY IF HALF DAY ALLOWED
                          if (isHalfDayAllowed) ...[
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedTab = 1;
                                  });
                                },
                                child: Container(
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: selectedTab == 1
                                        ? ColorResource.white
                                        : ColorResource.holidaysColor,
                                  ),
                                  child: CustomText(
                                    "First Half",
                                    size: 14,
                                    weight: FontWeight.w600,
                                    color: selectedTab == 1
                                        ? ColorResource.orange
                                        : ColorResource.grayText,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedTab = 2;
                                  });
                                },
                                child: Container(
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: selectedTab == 2
                                        ? ColorResource.white
                                        : ColorResource.holidaysColor,
                                  ),
                                  child: CustomText(
                                    "Second Half",
                                    size: 14,
                                    weight: FontWeight.w600,
                                    color: selectedTab == 2
                                        ? ColorResource.orange
                                        : ColorResource.grayText,
                                  ),
                                ),
                              ),
                            ),
                          ]
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    CustomText(
                      'Reason / Remarks',
                      size: 14,
                      weight: FontWeight.w400,
                      color: ColorResource.gray,
                    ),
                    const SizedBox(height: 5),

                    CommonTextFormField(
                      maxLines: 4,
                      controller: reastionController,
                      hintText: 'Briefly explain the reason for your leave...',
                    ),

                    const SizedBox(height: 10),

                    CustomText(
                      'Attachment (Optional)',
                      size: 14,
                      weight: FontWeight.w400,
                      color: ColorResource.gray,
                    ),
                    const SizedBox(height: 10),

                    GestureDetector(
                      onTap: _showPicker,
                      child: Container(
                        height: 130,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 2,
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: _image == null
                            ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.cloud_upload_outlined,
                              size: 40,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 10),
                            Text(
                              "Click or drag to upload file",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              "JPG or PNG (Max. 2MB)",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        )
                            : ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.file(
                            _image!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: ColorResource.redBackground,
                      ),
                      child: Row(
                        children: [
                          CustomImageView(
                            imagePath: AppImages.leaveimage,
                            height: 36,
                            width: 36,
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                'Leave Balance',
                                size: 12,
                                weight: FontWeight.w400,
                                color: ColorResource.gray,
                              ),
                              CustomText(
                                '12 days remaining this year',
                                size: 14,
                                weight: FontWeight.w700,
                                color: ColorResource.black,
                              )
                            ],
                          )
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    CommonAppButton(
                      text: 'Submit Leave Request',
                      backgroundColor1: ColorResource.button1,
                      backgroundColor2: ColorResource.button1,
                      isLoading: leaveProvider.isLoading,
                      onPressed: () async {
                        // 1. Leave Type Validation
                        if (leaveProvider.selectedLeaveTypeId == null) {
                          CustomToast.show(
                            context,
                            message: "Please select a leave type",
                            type: ToastType.warning,
                          );
                          return;
                        }

                        // 2. Date Selection Validation
                        if (startDate == null || endDate == null) {
                          CustomToast.show(
                            context,
                            message: "Please select start and end dates",
                            type: ToastType.warning,
                          );
                          return;
                        }

                        // 3. Format dates to YYYY-MM-DD
                        final String apiStartDate = formatDateApi(startDate!);
                        final String apiEndDate = formatDateApi(endDate!);

                        print('Submitting Start Date: $apiStartDate');
                        print('Submitting End Date: $apiEndDate');

                        // 4. API Call with CustomToast handled inside Provider
                        final bool isSuccess = await leaveProvider.applyLeaveData(
                          context: context,
                          leave_type_id: leaveProvider.selectedLeaveTypeId.toString(),
                          start_date: apiStartDate,
                          end_date: apiEndDate,
                          reason: reastionController.text.trim(),
                          is_half_day: selectedTab != 0 ? 1 : 0,
                          attachment: _image,
                        );

                        // 5. Navigate only if API succeeds
                        if (isSuccess && context.mounted) {
                          navPush(context: context, action: ApplicationSendScreen());
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}