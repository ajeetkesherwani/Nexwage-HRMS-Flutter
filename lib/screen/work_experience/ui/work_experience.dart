import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:nexwage/screen/profile/provider/profile_provider.dart';
import 'package:nexwage/util/color/app_colors.dart';
import 'package:nexwage/widget/commonAppBar.dart';
import 'package:nexwage/widget/commonAppButton.dart';
import 'package:nexwage/widget/commonTextFormField.dart';
import 'package:nexwage/widget/custom_text.dart';
import 'package:provider/provider.dart';
import '../../../../../widget/three_dot_loader.dart';
import '../../../widget/custom_tost.dart';

class WorkExperience extends StatefulWidget {
  const WorkExperience({super.key});

  @override
  State<WorkExperience> createState() => _WorkExperienceState();
}

class _WorkExperienceState extends State<WorkExperience> {
  final TextEditingController endDateController = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController companyController = TextEditingController();
  final TextEditingController remarkController = TextEditingController();
  final TextEditingController designationController = TextEditingController();

  File? selectedFile;
  final int maxFileSize = 5 * 1024 * 1024; // 5MB

  DateTime? _startDateObj;
  DateTime? _endDateObj;

  // Validation Error States
  String? companyError;
  String? designationError;
  String? startDateError;
  String? endDateError;
  bool fileError = false;

  @override
  void dispose() {
    companyController.dispose();
    designationController.dispose();
    startDateController.dispose();
    endDateController.dispose();
    remarkController.dispose();
    super.dispose();
  }

  Future<void> pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final size = await file.length();
      if (size > maxFileSize) {
        if (!mounted) return;
        CustomToast.show(
          context,
          message: "File size should be less than 5MB",
          type: ToastType.warning,
        );
        return;
      }
      setState(() {
        selectedFile = file;
        fileError = false;
      });
    }
  }

  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (image != null) {
      final file = File(image.path);
      final size = await file.length();
      if (size > maxFileSize) {
        if (!mounted) return;
        CustomToast.show(
          context,
          message: "Image size should be less than 5MB",
          type: ToastType.warning,
        );
        return;
      }
      setState(() {
        selectedFile = file;
        fileError = false;
      });
    }
  }

  Future<void> _pickDate({required bool isStartDate}) async {
    final DateTime now = DateTime.now();
    final DateTime initial = isStartDate
        ? (_startDateObj ?? now)
        : (_endDateObj ?? _startDateObj ?? now);

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1980),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      final String formattedDate = DateFormat('dd-MM-yyyy').format(pickedDate);

      setState(() {
        if (isStartDate) {
          _startDateObj = pickedDate;
          startDateController.text = formattedDate;
          startDateError = null;

          if (_endDateObj != null && _endDateObj!.isBefore(_startDateObj!)) {
            _endDateObj = null;
            endDateController.clear();
          }
        } else {
          if (_startDateObj != null && pickedDate.isBefore(_startDateObj!)) {
            CustomToast.show(
              context,
              message: "End Date cannot be before Start Date",
              type: ToastType.warning,
            );
            return;
          }
          _endDateObj = pickedDate;
          endDateController.text = formattedDate;
          endDateError = null;
        }
      });
    }
  }

  bool _validateFields() {
    bool valid = true;
    setState(() {
      if (companyController.text.trim().isEmpty) {
        companyError = "Company name is required";
        valid = false;
      } else {
        companyError = null;
      }

      if (designationController.text.trim().isEmpty) {
        designationError = "Designation is required";
        valid = false;
      } else {
        designationError = null;
      }

      if (startDateController.text.trim().isEmpty) {
        startDateError = "Start date is required";
        valid = false;
      } else {
        startDateError = null;
      }

      if (endDateController.text.trim().isEmpty) {
        endDateError = "End date is required";
        valid = false;
      } else {
        endDateError = null;
      }

      if (selectedFile == null) {
        fileError = true;
        valid = false;
        CustomToast.show(
          context,
          message: "Please attach experience document or certificate",
          type: ToastType.warning,
        );
      } else {
        fileError = false;
      }
    });

    return valid;
  }

  void _clearAllFields() {
    setState(() {
      companyController.clear();
      designationController.clear();
      startDateController.clear();
      endDateController.clear();
      remarkController.clear();
      selectedFile = null;
      _startDateObj = null;
      _endDateObj = null;
      companyError = null;
      designationError = null;
      startDateError = null;
      endDateError = null;
      fileError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, provider, child) {
        return SafeArea(
          top: false,
          child: Scaffold(
            appBar: const CommonAppBar(title: 'Add work experience'),
            backgroundColor: ColorResource.white,
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(15),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    'Professional Details',
                    size: 16,
                    weight: FontWeight.w700,
                    color: ColorResource.black,
                  ),
                  const SizedBox(height: 6),
                  CustomText(
                    'Tell us about your previous employment history.',
                    size: 14,
                    weight: FontWeight.w400,
                    color: ColorResource.gray,
                  ),
                  const SizedBox(height: 16),

                  CustomText(
                    'Company Name',
                    size: 14,
                    weight: FontWeight.w600,
                    color: ColorResource.black,
                  ),
                  const SizedBox(height: 5),
                  CommonTextFormField(
                    prefixIcon: Icons.cabin_rounded,
                    controller: companyController,
                    hintText: 'Enter Company Name',
                    errorText: companyError,
                    onChanged: (val) {
                      if (companyError != null && val.trim().isNotEmpty) {
                        setState(() => companyError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  CustomText(
                    'Designation',
                    size: 14,
                    weight: FontWeight.w600,
                    color: ColorResource.black,
                  ),
                  const SizedBox(height: 5),
                  CommonTextFormField(
                    prefixIcon: Icons.developer_board,
                    controller: designationController,
                    hintText: 'Enter Designation',
                    errorText: designationError,
                    onChanged: (val) {
                      if (designationError != null && val.trim().isNotEmpty) {
                        setState(() => designationError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              'Start Date',
                              size: 14,
                              weight: FontWeight.w600,
                              color: ColorResource.black,
                            ),
                            const SizedBox(height: 5),
                            CommonTextFormField(
                              controller: startDateController,
                              readOnly: true,
                              prefixIcon: Icons.calendar_month,
                              hintText: 'DD-MM-YYYY',
                              errorText: startDateError,
                              onTap: () => _pickDate(isStartDate: true),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              'End Date',
                              size: 14,
                              weight: FontWeight.w600,
                              color: ColorResource.black,
                            ),
                            const SizedBox(height: 5),
                            CommonTextFormField(
                              controller: endDateController,
                              readOnly: true,
                              prefixIcon: Icons.calendar_month,
                              hintText: 'DD-MM-YYYY',
                              errorText: endDateError,
                              onTap: () => _pickDate(isStartDate: false),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Upload Document Box
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 24),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: ColorResource.documentColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        width: 1.8,
                        color: fileError
                            ? Colors.red
                            : (selectedFile != null
                            ? ColorResource.button1
                            : const Color(0x4C1D4FD7)),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            color: ColorResource.cloudColor,
                          ),
                          child: Icon(Icons.cloud_upload_outlined, color: ColorResource.button1, size: 28),
                        ),
                        const SizedBox(height: 10),
                        CustomText(
                          'Upload Experience Proof',
                          size: 16,
                          weight: FontWeight.w700,
                          color: ColorResource.black,
                        ),
                        const SizedBox(height: 4),
                        CustomText(
                          'Offer letter, Relieving letter or Experience certificate',
                          size: 12,
                          weight: FontWeight.w400,
                          color: ColorResource.gray,
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            InkWell(
                              onTap: pickFile,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: ColorResource.white,
                                  borderRadius: BorderRadius.circular(6),
                                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.picture_as_pdf_outlined, color: Colors.red, size: 16),
                                    SizedBox(width: 6),
                                    CustomText('PDF', size: 11, weight: FontWeight.w700, color: Colors.black),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            InkWell(
                              onTap: pickImage,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: ColorResource.white,
                                  borderRadius: BorderRadius.circular(6),
                                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.image, color: Colors.blue, size: 16),
                                    SizedBox(width: 6),
                                    CustomText('JPG / PNG', size: 11, weight: FontWeight.w700, color: Colors.black),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: CustomText(
                                selectedFile != null
                                    ? 'Attached: ${selectedFile!.path.split('/').last}'
                                    : 'Maximum file size: 5MB',
                                size: 12,
                                weight: selectedFile != null ? FontWeight.w600 : FontWeight.w400,
                                color: selectedFile != null ? ColorResource.button1 : ColorResource.gray,
                              ),
                            ),
                            if (selectedFile != null) ...[
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => setState(() => selectedFile = null),
                                child: const Icon(Icons.close, size: 16, color: Colors.red),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (fileError) ...[
                    const SizedBox(height: 4),
                    const Text(
                      "Please upload an attachment",
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 14),

                  CustomText(
                    'Key Responsibilities',
                    size: 14,
                    weight: FontWeight.w600,
                    color: ColorResource.black,
                  ),
                  const SizedBox(height: 5),
                  CommonTextFormField(
                    controller: remarkController,
                    hintText: 'Enter Key Responsibilities (optional)',
                    maxLines: 4,
                  ),
                  const SizedBox(height: 30),


                  CommonAppButton(
                    text: 'Save Experience',
                    onPressed: provider.isLoading
                        ? null
                        : () async {
                      if (!_validateFields()) return;

                      final result = await provider.experiencePostData(
                        company_name: companyController.text.trim(),
                        post: designationController.text.trim(),
                        from_date: startDateController.text.trim(),
                        to_date: endDateController.text.trim(),
                        remark: remarkController.text.trim(),
                        attachment: selectedFile,
                      );

                      if (!context.mounted) return;

                      if (result.success) {
                        _clearAllFields();
                        CustomToast.show(
                          context,
                          message: result.message,
                          type: ToastType.success,
                        );
                        Navigator.pop(context, true);
                      } else {
                        CustomToast.show(
                          context,
                          message: result.message,
                          type: ToastType.error,
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}