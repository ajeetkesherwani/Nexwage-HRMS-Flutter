// import 'package:flutter/material.dart';
// import 'package:nexwage/screen/profile/provider/profile_provider.dart';
// import 'package:nexwage/widget/commonAppBar.dart';
// import 'package:nexwage/widget/commonAppButton.dart';
// import 'package:provider/provider.dart';
// import '../../../../../util/color/app_colors.dart';
// import '../../../../../util/image_resource/image_resource.dart';
// import '../../../../../widget/commonTextFormField.dart';
// import '../../../../../widget/customImageView.dart';
// import '../../../../../widget/custom_text.dart';
// import '../../../model/emergency_get_all_data_model.dart';
// import '../../../model/emergency_model.dart';
//
// class EmergencyContact extends StatefulWidget {
//   final EmergencyContactData? data;
//
//   const EmergencyContact({super.key, this.data});
//
//   @override
//   State<EmergencyContact> createState() => _EmergencyContactState();
// }
//
// class _EmergencyContactState extends State<EmergencyContact> {
//
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController relationController = TextEditingController();
//   final TextEditingController phoneController = TextEditingController();
//   final TextEditingController personEmailController = TextEditingController();
//
//   @override
//   void initState() {
//     super.initState();
//
//
//   }
//   final List<String> relations = [
//     "Spouse",
//     "Parents",
//     "Sibling",
//     "Friend",
//     "Other",
//   ];
//   @override
//   Widget build(BuildContext context) {
//     return Consumer<ProfileProvider>(
//         builder: (context, provider, child) {
//           return  SafeArea(
//             top: false,
//             child: Scaffold(
//               appBar: CommonAppBar(title:  widget.data == null ? "Add Contact" : "Edit Contact",),
//               backgroundColor: ColorResource.white,
//               body: SingleChildScrollView(
//                 child: Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Container( padding: EdgeInsets.all(15), width: double.infinity, decoration: BoxDecoration( borderRadius: BorderRadius.circular(12), color: ColorResource.searchBar,  ),
//                         child: Row( crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             CustomImageView(
//                               imagePath: AppImages.passwordUpdate,
//                               height: 24, width: 24, ),
//                             SizedBox(width: 10),
//                             Expanded(
//                               child: CustomText(
//                                 'Provide the details of someone we can contact in case of an emergency. This information is kept strictly confidential.',
//                                 size: 14,
//                                 weight: FontWeight.w400,
//                                 color: ColorResource.gray,
//                               ), ), ], ), ),
//                       SizedBox(height: 10,),
//                       labelText(title: 'Contact Name'),
//                       CommonTextFormField(
//                         controller: provider.nameController,
//                         prefixIcon: Icons.person_2_outlined,
//                         hintText: 'Enter Name',
//                       ),
//
//                       const SizedBox(height: 10),
//                       labelText(title: 'Relationship'),
//
//                       CommonTextFormField(
//                         controller: provider.relationController,
//                         prefixIcon: Icons.share,
//                         hintText: 'Selected Relationship',
//                         suffixIcon: Icon(Icons.keyboard_arrow_down),
//                         readOnly: true,
//                         onTap: () {
//                           showModalBottomSheet(
//                             context: context,
//                             builder: (context) {
//                               return Container(
//                                 padding: EdgeInsets.all(16),
//                                 child: ListView.builder(
//                                   shrinkWrap: true,
//                                   itemCount: relations.length,
//                                   itemBuilder: (context, index) {
//                                     return ListTile(
//                                       title: Text(relations[index]),
//                                       onTap: () {
//                                         // ✅ FIX HERE
//                                         provider.relationController.text = relations[index];
//
//                                         Navigator.pop(context);
//                                       },
//                                     );
//                                   },
//                                 ),
//                               );
//                             },
//                           );
//                         },
//                       ),
//
//
//                       const SizedBox(height: 10),
//                       labelText(title: 'Phone Number'),
//                       CommonTextFormField(
//                         controller: provider.phoneController,
//                         prefixIcon: Icons.call,
//                         hintText: 'Phone Number',
//                         maxLength: 10,
//                         keyboardType: TextInputType.number,
//                       ),
//
//                       const SizedBox(height: 10),
//                       labelText(title: 'Person Email'),
//                       CommonTextFormField(
//                         prefixIcon: Icons.email_outlined,
//                         controller: provider.personEmailController,
//                         hintText: 'Person Email',
//                       ),
//
//
//
//                       const SizedBox(height: 30),
//
//                       CommonAppButton(
//                         text: 'Save Contact',
//                         isLoading: provider.loading1,
//                         onPressed: () {
//                           provider.submitEmergencyContact(context);
//                         },
//                       ),
//                       SizedBox(height: 10,),
//
//
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           );
//         }
//     );
//   }
//   Widget labelText({required String title}){
//     return CustomText(
//       title,
//       size: 14,
//       weight: FontWeight.w400,
//       color: ColorResource.gray,
//     );
//   }
// }
//
//
//


import 'package:flutter/material.dart';
import 'package:nexwage/screen/profile/provider/profile_provider.dart';
import 'package:nexwage/widget/commonAppBar.dart';
import 'package:nexwage/widget/commonAppButton.dart';
import 'package:provider/provider.dart';
import '../../../../../util/color/app_colors.dart';
import '../../../../../util/image_resource/image_resource.dart';
import '../../../../../widget/commonTextFormField.dart';
import '../../../../../widget/customImageView.dart';
import '../../../../../widget/custom_text.dart';
import '../../../model/emergency_get_all_data_model.dart';

class EmergencyContact extends StatefulWidget {
  final EmergencyContactData? data;

  const EmergencyContact({super.key, this.data});

  @override
  State<EmergencyContact> createState() => _EmergencyContactState();
}

class _EmergencyContactState extends State<EmergencyContact> {
  // Individual error messages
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

  bool _validateFields(ProfileProvider provider) {
    bool isValid = true;

    setState(() {
      // 1. Name
      if (provider.nameController.text.trim().isEmpty) {
        nameError = "Contact name is required";
        isValid = false;
      } else {
        nameError = null;
      }

      // 2. Relation
      if (provider.relationController.text.trim().isEmpty) {
        relationError = "Relation is required";
        isValid = false;
      } else {
        relationError = null;
      }

      // 3. Phone
      final phone = provider.phoneController.text.trim();
      if (phone.isEmpty) {
        phoneError = "Phone number is required";
        isValid = false;
      } else if (phone.length < 10) {
        phoneError = "Enter valid 10-digit number";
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
        emailError = "Enter valid email address";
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
            appBar: CommonAppBar(
              title: widget.data == null ? "Add Contact" : "Edit Contact",
            ),
            backgroundColor: ColorResource.white,
            body: SingleChildScrollView(
              child: Padding(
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
                    const SizedBox(height: 10),

                    // CONTACT NAME
                    labelText(title: 'Contact Name'),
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

                    const SizedBox(height: 10),

                    // RELATIONSHIP
                    labelText(title: 'Relationship'),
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

                    const SizedBox(height: 10),

                    // PHONE NUMBER
                    labelText(title: 'Phone Number'),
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

                    const SizedBox(height: 10),

                    // PERSON EMAIL
                    labelText(title: 'Person Email'),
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

                    // BUTTON
                    CommonAppButton(
                      text: 'Save Contact',
                      isLoading: provider.loading1,
                      onPressed: () {
                        if (_validateFields(provider)) {
                          provider.submitEmergencyContact(context);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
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