import 'package:flutter/material.dart';
import 'package:nexwage/screen/profile/provider/profile_provider.dart';
import 'package:nexwage/widget/commonAppBar.dart';
import 'package:provider/provider.dart';
import '../../../../../../util/color/app_colors.dart';
import '../../../../../../util/image_resource/image_resource.dart';
import '../../../../../../widget/commonTextFormField.dart';
import '../../../../../../widget/customImageView.dart';
import '../../../../../../widget/custom_text.dart';
import '../../../../../../widget/custom_tost.dart';
import '../../../../../../widget/three_dot_loader.dart';


class EmergencyContactEditScreen extends StatefulWidget {
  final String id;

  const EmergencyContactEditScreen({super.key, required this.id});

  @override
  State<EmergencyContactEditScreen> createState() => _EmergencyContactEditScreenState();
}

class _EmergencyContactEditScreenState extends State<EmergencyContactEditScreen> {
  // Field-level error messages
  String? nameError;
  String? relationError;
  String? phoneError;
  String? emailError;

  final List<String> relations = [
    "Spouse",
    "Parents",
    "Sibling",
    "Friend",
    "Other",
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<ProfileProvider>(context, listen: false)
          .getemergencyGetByIdData(id: widget.id);
    });
  }

  bool _validateFields(ProfileProvider provider) {
    bool isValid = true;

    setState(() {
      // 1. Contact Name
      if (provider.nameController.text.trim().isEmpty) {
        nameError = "Contact name is required";
        isValid = false;
      } else {
        nameError = null;
      }

      // 2. Relationship
      if (provider.relationController.text.trim().isEmpty) {
        relationError = "Relation is required";
        isValid = false;
      } else {
        relationError = null;
      }

      // 3. Phone Number
      final phone = provider.phoneController.text.trim();
      if (phone.isEmpty) {
        phoneError = "Phone number is required";
        isValid = false;
      } else if (phone.length < 10) {
        phoneError = "Enter a valid 10-digit phone number";
        isValid = false;
      } else {
        phoneError = null;
      }

      // 4. Email
      final email = provider.personEmailController.text.trim();
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (email.isEmpty) {
        emailError = "Email is required";
        isValid = false;
      } else if (!emailRegex.hasMatch(email)) {
        emailError = "Enter a valid email address";
        isValid = false;
      } else {
        emailError = null;
      }
    });

    return isValid;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, provider, child) {
        return SafeArea(
          top: false,
          child: Scaffold(
            appBar: const CommonAppBar(title: "Edit Contact"),
            backgroundColor: ColorResource.white,
            body: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(15),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: ColorResource.searchBar,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomImageView(
                          imagePath: AppImages.passwordUpdate,
                          height: 24,
                          width: 24,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CustomText(
                            'Provide the details of someone we can contact in case of an emergency. This information is kept strictly confidential.',
                            size: 14,
                            weight: FontWeight.w400,
                            color: ColorResource.gray,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Contact Name
                  labelText(title: 'Contact Name'),
                  const SizedBox(height: 5),
                  CommonTextFormField(
                    controller: provider.nameController,
                    prefixIcon: Icons.person_2_outlined,
                    hintText: 'Enter Name',
                    errorText: nameError,
                    onChanged: (val) {
                      if (nameError != null && val.trim().isNotEmpty) {
                        setState(() => nameError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  // Relationship
                  labelText(title: 'Relationship'),
                  const SizedBox(height: 5),
                  CommonTextFormField(
                    controller: provider.relationController,
                    prefixIcon: Icons.share,
                    hintText: 'Selected Relationship',
                    suffixIcon: const Icon(Icons.keyboard_arrow_down),
                    readOnly: true,
                    errorText: relationError,
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        builder: (context) {
                          return Container(
                            padding: const EdgeInsets.all(16),
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: relations.length,
                              itemBuilder: (context, index) {
                                return ListTile(
                                  title: Text(relations[index]),
                                  onTap: () {
                                    provider.relationController.text = relations[index];
                                    if (relationError != null) {
                                      setState(() => relationError = null);
                                    }
                                    Navigator.pop(context);
                                  },
                                );
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  // Phone Number
                  labelText(title: 'Phone Number'),
                  const SizedBox(height: 5),
                  CommonTextFormField(
                    controller: provider.phoneController,
                    prefixIcon: Icons.call,
                    hintText: 'Phone Number',
                    maxLength: 10,
                    keyboardType: TextInputType.number,
                    errorText: phoneError,
                    onChanged: (val) {
                      if (phoneError != null && val.trim().length == 10) {
                        setState(() => phoneError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  // Person Email
                  labelText(title: 'Person Email'),
                  const SizedBox(height: 5),
                  CommonTextFormField(
                    prefixIcon: Icons.email_outlined,
                    controller: provider.personEmailController,
                    hintText: 'Person Email',
                    keyboardType: TextInputType.emailAddress,
                    errorText: emailError,
                    onChanged: (val) {
                      if (emailError != null && val.trim().isNotEmpty) {
                        setState(() => emailError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 30),

                  // Save Contact Button with ThreeDotLoader
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorResource.button1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      onPressed: provider.loading1
                          ? null
                          : () async {
                        if (!_validateFields(provider)) return;

                        final result = await provider.updateEmergencyContact(id: widget.id);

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
                      child: provider.loading1
                          ? const ThreeDotLoader()
                          : const Text(
                        'Save Contact',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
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

  Widget labelText({required String title}) {
    return CustomText(
      title,
      size: 14,
      weight: FontWeight.w400,
      color: ColorResource.gray,
    );
  }
}