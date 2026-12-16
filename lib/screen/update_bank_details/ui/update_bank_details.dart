
import 'package:flutter/material.dart';
import 'package:nexwage/screen/profile/provider/profile_provider.dart';
import 'package:nexwage/util/color/app_colors.dart';
import 'package:nexwage/widget/commonAppBar.dart';
import 'package:nexwage/widget/commonAppButton.dart';
import 'package:nexwage/widget/commonTextFormField.dart';
import 'package:nexwage/widget/custom_text.dart';
import 'package:provider/provider.dart';
import '../../../../../widget/three_dot_loader.dart';
import '../../../widget/custom_tost.dart';


class UpdateBankDetails extends StatefulWidget {
  const UpdateBankDetails({super.key});

  @override
  State<UpdateBankDetails> createState() => _UpdateBankDetailsState();
}

class _UpdateBankDetailsState extends State<UpdateBankDetails> {
  final List<String> accountTypes = [
    'Current',
    'Savings',
    'Salary',
  ];

  // Specific Error State Variables
  String? bankNameError;
  String? branchNameError;
  String? holderNameError;
  String? accountNumberError;
  String? accountTypeError;
  String? ifscError;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<ProfileProvider>(context, listen: false).getBankData();
    });
  }

  bool _validateInputs(ProfileProvider provider) {
    bool isValid = true;

    setState(() {
      // 1. Bank Name
      if (provider.bankController.text.trim().isEmpty) {
        bankNameError = "Bank name is required";
        isValid = false;
      } else {
        bankNameError = null;
      }

      // 2. Branch Name
      if (provider.branchNameController.text.trim().isEmpty) {
        branchNameError = "Bank branch is required";
        isValid = false;
      } else {
        branchNameError = null;
      }

      // 3. Account Holder Name
      if (provider.accountHolderNameController.text.trim().isEmpty) {
        holderNameError = "Account holder name is required";
        isValid = false;
      } else {
        holderNameError = null;
      }

      // 4. Account Number
      final accNumber = provider.accountNumberController.text.trim();
      if (accNumber.isEmpty) {
        accountNumberError = "Account number is required";
        isValid = false;
      } else if (accNumber.length < 8) {
        accountNumberError = "Enter a valid account number";
        isValid = false;
      } else {
        accountNumberError = null;
      }

      // 5. Account Type
      if (provider.accountTypeController.text.trim().isEmpty) {
        accountTypeError = "Please select account type";
        isValid = false;
      } else {
        accountTypeError = null;
      }

      // 6. IFSC Code
      final ifsc = provider.ifscController.text.trim();
      if (ifsc.isEmpty) {
        ifscError = "IFSC / Routing code is required";
        isValid = false;
      } else {
        ifscError = null;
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
            appBar: const CommonAppBar(title: 'Update Bank Details'),
            backgroundColor: ColorResource.white,
            body: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    'Account Information',
                    size: 18,
                    weight: FontWeight.w700,
                    color: ColorResource.black,
                  ),
                  const SizedBox(height: 6),
                  CustomText(
                    'Please ensure the details match your bank passbook exactly to avoid payment delays.',
                    size: 13,
                    weight: FontWeight.w400,
                    color: ColorResource.gray,
                  ),
                  const SizedBox(height: 16),

                  // Bank Name
                  label(title: 'Bank Name'),
                  CommonTextFormField(
                    controller: provider.bankController,
                    prefixIcon: Icons.account_balance_outlined,
                    hintText: 'Enter Bank Name',
                    errorText: bankNameError,
                    onChanged: (val) {
                      if (bankNameError != null && val.trim().isNotEmpty) {
                        setState(() => bankNameError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  // Bank Branch
                  label(title: 'Bank Branch'),
                  CommonTextFormField(
                    controller: provider.branchNameController,
                    prefixIcon: Icons.location_city_outlined,
                    hintText: 'Enter Bank Branch',
                    errorText: branchNameError,
                    onChanged: (val) {
                      if (branchNameError != null && val.trim().isNotEmpty) {
                        setState(() => branchNameError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  // Account Holder Name
                  label(title: 'Account Holder Name'),
                  CommonTextFormField(
                    controller: provider.accountHolderNameController,
                    prefixIcon: Icons.person_outline,
                    hintText: 'Enter Account Holder Name',
                    errorText: holderNameError,
                    onChanged: (val) {
                      if (holderNameError != null && val.trim().isNotEmpty) {
                        setState(() => holderNameError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  // Account Number
                  label(title: 'Account Number'),
                  CommonTextFormField(
                    controller: provider.accountNumberController,
                    obscureText: true,
                    prefixIcon: Icons.pin_outlined,
                    hintText: 'Enter Account Number',
                    keyboardType: TextInputType.number,
                    errorText: accountNumberError,
                    onChanged: (val) {
                      if (accountNumberError != null && val.trim().isNotEmpty) {
                        setState(() => accountNumberError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  // Account Type
                  label(title: 'Account Type'),
                  CommonTextFormField(
                    controller: provider.accountTypeController,
                    readOnly: true,
                    prefixIcon: Icons.credit_card_outlined,
                    suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
                    hintText: 'Select Account Type',
                    errorText: accountTypeError,
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        builder: (context) {
                          return ListView.builder(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shrinkWrap: true,
                            itemCount: accountTypes.length,
                            itemBuilder: (context, index) {
                              return ListTile(
                                title: Text(accountTypes[index]),
                                onTap: () {
                                  provider.accountTypeController.text = accountTypes[index];
                                  if (accountTypeError != null) {
                                    setState(() => accountTypeError = null);
                                  }
                                  Navigator.pop(context);
                                },
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  // IFSC / Routing Code
                  label(title: 'IFSC / Routing Code'),
                  CommonTextFormField(
                    controller: provider.ifscController,
                    prefixIcon: Icons.tag,
                    hintText: 'Enter IFSC / Routing Code',
                    errorText: ifscError,
                    onChanged: (val) {
                      if (ifscError != null && val.trim().isNotEmpty) {
                        setState(() => ifscError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 28),

                  CommonAppButton(
                    text: 'Update Account Details',
                    onPressed: provider.loading1
                        ? null
                        : () async {
                      if (!_validateInputs(provider)) return;

                      final result = await provider.postBankAccountDetails();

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