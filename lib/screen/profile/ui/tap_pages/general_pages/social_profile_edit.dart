import 'package:flutter/material.dart';
import 'package:nexwage/screen/profile/provider/profile_provider.dart';
import 'package:nexwage/util/color/app_colors.dart';
import 'package:nexwage/widget/commonAppBar.dart';
import 'package:nexwage/widget/commonAppButton.dart';
import 'package:nexwage/widget/commonTextFormField.dart';
import 'package:nexwage/widget/custom_text.dart';
import 'package:nexwage/widget/navigator_method.dart';
import 'package:provider/provider.dart';
import '../../../../../widget/custom_tost.dart';


class AddEditSocialScreen extends StatefulWidget {
  const AddEditSocialScreen({super.key});

  @override
  State<AddEditSocialScreen> createState() => _AddEditSocialScreenState();
}

class _AddEditSocialScreenState extends State<AddEditSocialScreen> {
  final TextEditingController facebookController = TextEditingController();
  final TextEditingController twitterController = TextEditingController();
  final TextEditingController linkedController = TextEditingController();
  final TextEditingController whatshappController = TextEditingController();
  final TextEditingController skypeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
      await profileProvider.getProfileData();
      final profile = profileProvider.getProfileModel?.data;
      if (profile != null) {
        facebookController.text = profile.fbId ?? '';
        twitterController.text = profile.twitterId ?? '';
        linkedController.text = profile.linkedInId ?? '';
        whatshappController.text = profile.whatsappId ?? '';
        skypeController.text = profile.skypeId ?? '';
      }
    });
  }

  @override
  void dispose() {
    facebookController.dispose();
    twitterController.dispose();
    linkedController.dispose();
    whatshappController.dispose();
    skypeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, profileProvider, child) {
        return Scaffold(
          appBar: const CommonAppBar(title: "Edit Social Link"),
          backgroundColor: ColorResource.white,
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  label(title: 'Facebook'),
                  CommonTextFormField(
                    controller: facebookController,
                    hintText: 'Facebook',
                  ),
                  const SizedBox(height: 10),
                  label(title: 'Twitter'),
                  CommonTextFormField(
                    controller: twitterController,
                    hintText: 'Twitter',
                  ),
                  const SizedBox(height: 10),
                  label(title: 'LinkedIn'),
                  CommonTextFormField(
                    controller: linkedController,
                    hintText: 'LinkedIn',
                  ),
                  const SizedBox(height: 10),
                  label(title: 'WhatsApp'),
                  CommonTextFormField(
                    controller: whatshappController,
                    hintText: 'WhatsApp',
                  ),
                  const SizedBox(height: 10),
                  label(title: 'Skype'),
                  CommonTextFormField(
                    controller: skypeController,
                    hintText: 'Skype',
                  ),
                  const SizedBox(height: 20),
                  CommonAppButton(
                    text: 'Save',
                    isLoading: profileProvider.isLoading,
                    onPressed: () async {
                      final result = await profileProvider.postSocialLink(
                        fb_id: facebookController.text.trim(),
                        twitter_id: twitterController.text.trim(),
                        linkedIn_id: linkedController.text.trim(),
                        whatsapp_id: whatshappController.text.trim(),
                        skype_id: skypeController.text.trim(),
                      );

                      if (!context.mounted) return;

                      if (result.success) {
                        CustomToast.show(
                          context,
                          message: result.message,
                          type: ToastType.success,
                        );
                        navPop(context: context);
                      } else {
                        CustomToast.show(
                          context,
                          message: result.message,
                          type: ToastType.error,
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget label({required String title}) {
    return CustomText(
      title,
      size: 12,
      weight: FontWeight.w400,
      color: ColorResource.gray,
    );
  }
}