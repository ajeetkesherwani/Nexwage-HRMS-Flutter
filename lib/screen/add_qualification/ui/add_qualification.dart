import 'dart:io';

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


class AddQualification extends StatefulWidget {
  const AddQualification({super.key});

  @override
  State<AddQualification> createState() => _AddQualificationState();
}

class _AddQualificationState extends State<AddQualification> {
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  final TextEditingController qualificationTypeController = TextEditingController();
  final TextEditingController univeristyController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  final int maxFileSize = 5 * 1024 * 1024; // 5 MB

  File? selectedImage;
  int? selectedDocumentId;
  DateTime? _startDateObj;
  DateTime? _endDateObj;

  // Validation Error States
  String? qualificationError;
  String? institutionError;
  String? startDateError;
  String? endDateError;
  bool imageError = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<ProfileProvider>(context, listen: false).documnetMasterApiData();
    });
  }

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    qualificationTypeController.dispose();
    univeristyController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(
      BuildContext context,
      TextEditingController controller,
      bool isStartDate,
      ) async {
    final DateTime now = DateTime.now();
    final DateTime initial = isStartDate
        ? (_startDateObj ?? now)
        : (_endDateObj ?? _startDateObj ?? now);

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1970),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        if (isStartDate) {
          _startDateObj = pickedDate;
          _startDateController.text = DateFormat('dd-MM-yyyy').format(pickedDate);
          startDateError = null;

          // Agar start date end date ke baad set ho jaye to end date reset karein
          if (_endDateObj != null && _endDateObj!.isBefore(_startDateObj!)) {
            _endDateObj = null;
            _endDateController.clear();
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
          _endDateController.text = DateFormat('dd-MM-yyyy').format(pickedDate);
          endDateError = null;
        }
      });
    }
  }

  Future<void> _showImagePickerOptions() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: const Text("Camera"),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text("Gallery"),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (picked != null) {
        final file = File(picked.path);
        final size = await file.length();
        if (size > maxFileSize) {
          if (!mounted) return;
          CustomToast.show(
            context,
            message: "Certificate size should be less than 5MB",
            type: ToastType.warning,
          );
          return;
        }
        setState(() {
          selectedImage = file;
          imageError = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      CustomToast.show(
        context,
        message: "Failed to pick file",
        type: ToastType.error,
      );
    }
  }

  void _removeImage() {
    setState(() {
      selectedImage = null;
    });
  }

  bool _validateInputs() {
    bool valid = true;
    setState(() {
      if (qualificationTypeController.text.trim().isEmpty || selectedDocumentId == null) {
        qualificationError = "Qualification type is required";
        valid = false;
      } else {
        qualificationError = null;
      }

      if (univeristyController.text.trim().isEmpty) {
        institutionError = "Institution name is required";
        valid = false;
      } else {
        institutionError = null;
      }

      if (_startDateController.text.trim().isEmpty) {
        startDateError = "Start date required";
        valid = false;
      } else {
        startDateError = null;
      }

      if (_endDateController.text.trim().isEmpty) {
        endDateError = "End date required";
        valid = false;
      } else {
        endDateError = null;
      }

      if (selectedImage == null) {
        imageError = true;
        valid = false;
        CustomToast.show(
          context,
          message: "Please upload certificate image",
          type: ToastType.warning,
        );
      } else {
        imageError = false;
      }
    });

    return valid;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, provider, child) {
        return SafeArea(
          top: false,
          child: Scaffold(
            appBar: const CommonAppBar(title: 'Add Qualification'),
            backgroundColor: ColorResource.white,
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  label(title: 'DEGREE NAME'),
                  CommonTextFormField(
                    prefixIcon: Icons.school_outlined,
                    controller: qualificationTypeController,
                    hintText: 'Select Qualification Type',
                    errorText: qualificationError,
                    suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
                    readOnly: true,
                    onTap: () {
                      final docList = provider.documentMasterModel?.data?.qualificationEducationLevel ?? [];
                      if (docList.isEmpty) {
                        CustomToast.show(
                          context,
                          message: "No qualification levels available",
                          type: ToastType.info,
                        );
                        return;
                      }
                      showModalBottomSheet(
                        context: context,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        builder: (context) => ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shrinkWrap: true,
                          itemCount: docList.length,
                          itemBuilder: (context, index) {
                            final doc = docList[index];
                            return ListTile(
                              title: Text(doc.name ?? ""),
                              onTap: () {
                                setState(() {
                                  qualificationTypeController.text = doc.name ?? "";
                                  selectedDocumentId = doc.id;
                                  qualificationError = null;
                                });
                                Navigator.pop(context);
                              },
                            );
                          },
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  label(title: 'INSTITUTION'),
                  CommonTextFormField(
                    controller: univeristyController,
                    hintText: 'e.g. Stanford University',
                    prefixIcon: Icons.account_balance,
                    errorText: institutionError,
                    onChanged: (val) {
                      if (institutionError != null && val.trim().isNotEmpty) {
                        setState(() => institutionError = null);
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
                            label(title: 'Start Date'),
                            CommonTextFormField(
                              hintText: 'DD-MM-YYYY',
                              prefixIcon: Icons.calendar_today,
                              controller: _startDateController,
                              errorText: startDateError,
                              readOnly: true,
                              onTap: () => _selectDate(context, _startDateController, true),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            label(title: 'End Date'),
                            CommonTextFormField(
                              prefixIcon: Icons.calendar_today,
                              hintText: 'DD-MM-YYYY',
                              controller: _endDateController,
                              errorText: endDateError,
                              readOnly: true,
                              onTap: () => _selectDate(context, _endDateController, false),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  label(title: 'CERTIFICATE ATTACHMENT'),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: _showImagePickerOptions,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          width: 1.5,
                          color: imageError
                              ? Colors.red
                              : (selectedImage != null
                              ? ColorResource.button1
                              : const Color(0xFFCBD5E1)),
                        ),
                      ),
                      child: selectedImage == null
                          ? Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              color: const Color(0xFFF1F5F9),
                            ),
                            child: const Icon(
                              Icons.cloud_upload_outlined,
                              color: Colors.blue,
                              size: 32,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Upload Certificate',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'JPG or PNG (max. 5MB)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      )
                          : Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.file(
                              selectedImage!,
                              height: 180,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              TextButton.icon(
                                icon: const Icon(Icons.edit, size: 16),
                                onPressed: _showImagePickerOptions,
                                label: const Text("Change"),
                              ),
                              const SizedBox(width: 10),
                              TextButton.icon(
                                icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                                onPressed: _removeImage,
                                label: const Text(
                                  "Remove",
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (imageError) ...[
                    const SizedBox(height: 4),
                    const Text(
                      "Certificate image is required",
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ],

                  const SizedBox(height: 35),

                  // Button With Three-Dot Loader
                  // SizedBox(
                  //   width: double.infinity,
                  //   height: 50,
                  //   child: ElevatedButton(
                  //     style: ElevatedButton.styleFrom(
                  //       backgroundColor: ColorResource.button1,
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.circular(12),
                  //       ),
                  //       elevation: 0,
                  //     ),
                  //     onPressed: provider.isLoading
                  //         ? null
                  //         : () async {
                  //       if (!_validateInputs()) return;
                  //
                  //       final result = await provider.qualificationPostData(
                  //         institution_name: univeristyController.text.trim(),
                  //         education_level_id: selectedDocumentId.toString(),
                  //         from_date: _startDateController.text.trim(),
                  //         to_date: _endDateController.text.trim(),
                  //         attachment: selectedImage,
                  //       );
                  //
                  //       if (!context.mounted) return;
                  //
                  //       if (result.success) {
                  //         CustomToast.show(
                  //           context,
                  //           message: result.message,
                  //           type: ToastType.success,
                  //         );
                  //         Navigator.pop(context, true);
                  //       } else {
                  //         CustomToast.show(
                  //           context,
                  //           message: result.message,
                  //           type: ToastType.error,
                  //         );
                  //       }
                  //     },
                  //     child: provider.isLoading
                  //         ? const ThreeDotLoader()
                  //         : const Text(
                  //       'Save Qualification',
                  //       style: TextStyle(
                  //         fontSize: 16,
                  //         fontWeight: FontWeight.w600,
                  //         color: Colors.white,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  CommonAppButton(
                    text: 'Save Qualification',
                    onPressed: provider.isLoading
                        ? null
                        : () async {
                      if (!_validateInputs()) return;

                      final result = await provider.qualificationPostData(
                        institution_name: univeristyController.text.trim(),
                        education_level_id: selectedDocumentId.toString(),
                        from_date: _startDateController.text.trim(),
                        to_date: _endDateController.text.trim(),
                        attachment: selectedImage,
                      );

                      if (!context.mounted) return;

                      if (result.success) {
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

  Widget label({required String title}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: CustomText(
        title,
        size: 13,
        weight: FontWeight.w600,
        color: ColorResource.black,
      ),
    );
  }
}