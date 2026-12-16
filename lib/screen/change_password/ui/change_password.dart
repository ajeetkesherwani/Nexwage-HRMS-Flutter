import 'package:flutter/material.dart';
import 'package:nexwage/screen/profile/provider/profile_provider.dart';
import 'package:nexwage/util/color/app_colors.dart';
import 'package:nexwage/util/image_resource/image_resource.dart';
import 'package:nexwage/widget/commonAppBar.dart';
import 'package:nexwage/widget/commonAppButton.dart';
import 'package:nexwage/widget/commonTextFormField.dart';
import 'package:nexwage/widget/customImageView.dart';
import 'package:nexwage/widget/custom_text.dart';
import 'package:provider/provider.dart';
import '../../../../../widget/three_dot_loader.dart';
import '../../../widget/custom_tost.dart';


class ChangePassword extends StatefulWidget {
  const ChangePassword({super.key});

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  // Specific error messages for red field highlighting
  String? currentPasswordError;
  String? newPasswordError;
  String? confirmPasswordError;

  final List<String> requirements = [
    'At least 8 characters long',
    'Contains a capital letter',
    'Includes at least one number',
    r'Includes a special character (@, #, $)',
  ];

  bool _validateFields(ProfileProvider profileProvider) {
    bool isValid = true;
    final current = profileProvider.currentControlleer.text.trim();
    final newPass = profileProvider.newPasswordController.text.trim();
    final confirmPass = profileProvider.conformPasswordController.text.trim();

    setState(() {
      // 1. Current Password Validation
      if (current.isEmpty) {
        currentPasswordError = "Current password is required";
        isValid = false;
      } else {
        currentPasswordError = null;
      }

      // 2. New Password Validation
      if (newPass.isEmpty) {
        newPasswordError = "New password is required";
        isValid = false;
      } else if (newPass.length < 8) {
        newPasswordError = "Must be at least 8 characters long";
        isValid = false;
      } else if (!RegExp(r'[A-Z]').hasMatch(newPass)) {
        newPasswordError = "Must contain at least one capital letter";
        isValid = false;
      } else if (!RegExp(r'[0-9]').hasMatch(newPass)) {
        newPasswordError = "Must include at least one number";
        isValid = false;
      } else if (!RegExp(r'[@#$]').hasMatch(newPass)) {
        newPasswordError = r'Must include a special character (@, #, $)';
        isValid = false;
      } else if (newPass == current) {
        newPasswordError = "New password cannot be the same as current password";
        isValid = false;
      } else {
        newPasswordError = null;
      }

      // 3. Confirm Password Validation
      if (confirmPass.isEmpty) {
        confirmPasswordError = "Please confirm your new password";
        isValid = false;
      } else if (newPass != confirmPass) {
        confirmPasswordError = "Passwords do not match";
        isValid = false;
      } else {
        confirmPasswordError = null;
      }
    });

    return isValid;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, profileProvider, child) {
        return SafeArea(
          top: false,
          child: Scaffold(
            appBar: const CommonAppBar(title: 'Change Password'),
            backgroundColor: ColorResource.white,
            body: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomImageView(
                    imagePath: AppImages.changepassword,
                    height: 48,
                    width: 48,
                  ),
                  const SizedBox(height: 12),
                  CustomText(
                    'Secure Your Account',
                    size: 20,
                    weight: FontWeight.w700,
                    color: ColorResource.black,
                  ),
                  const SizedBox(height: 6),
                  CustomText(
                    'Create a strong, unique password to ensure your HR data stays protected.',
                    size: 14,
                    weight: FontWeight.w400,
                    color: ColorResource.gray,
                  ),
                  const SizedBox(height: 18),

                  // Current Password
                  label(title: 'Current Password'),
                  CommonTextFormField(
                    controller: profileProvider.currentControlleer,
                    obscureText: true,
                    hintText: 'Enter Current Password',
                    errorText: currentPasswordError,
                    onChanged: (val) {
                      if (currentPasswordError != null && val.trim().isNotEmpty) {
                        setState(() => currentPasswordError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  // New Password
                  label(title: 'New Password'),
                  CommonTextFormField(
                    controller: profileProvider.newPasswordController,
                    obscureText: true,
                    hintText: 'Enter New Password',
                    errorText: newPasswordError,
                    onChanged: (val) {
                      if (newPasswordError != null && val.trim().isNotEmpty) {
                        setState(() => newPasswordError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  // Confirm New Password
                  label(title: 'Confirm New Password'),
                  CommonTextFormField(
                    controller: profileProvider.conformPasswordController,
                    obscureText: true,
                    hintText: 'Enter Confirm New Password',
                    errorText: confirmPasswordError,
                    onChanged: (val) {
                      if (confirmPasswordError != null && val.trim().isNotEmpty) {
                        setState(() => confirmPasswordError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  // Password Requirements Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: ColorResource.searchBar,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          'PASSWORD STRENGTH REQUIREMENTS',
                          size: 12,
                          weight: FontWeight.w700,
                          color: ColorResource.black,
                        ),
                        const SizedBox(height: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: requirements.map((item) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomImageView(
                                    imagePath: AppImages.passwordUpdate,
                                    height: 16,
                                    width: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: CustomText(
                                      item,
                                      size: 13,
                                      weight: FontWeight.w400,
                                      color: ColorResource.gray,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  CommonAppButton(
                    text: 'Update Password',
                    onPressed: profileProvider.loading1
                        ? null
                        : () async {
                      if (!_validateFields(profileProvider)) return;

                      final result = await profileProvider.changePassword();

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
      padding: const EdgeInsets.only(bottom: 5),
      child: CustomText(
        title,
        size: 14,
        weight: FontWeight.w600,
        color: ColorResource.black,
      ),
    );
  }
}