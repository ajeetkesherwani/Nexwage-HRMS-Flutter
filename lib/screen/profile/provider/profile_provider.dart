
import 'dart:io';

import 'package:flutter/material.dart';

import '../../../widget/custom_tost.dart';
import '../../profile_view_all/model/delete_emergencymodel.dart';
import '../../profile_view_all/model/delete_experience_model.dart';
import '../../profile_view_all/model/delete_qualification_model.dart';
import '../model/bankAccountPostModel.dart';
import '../model/chnagePasswordDataModel.dart';
import '../model/document_delete_model.dart';
import '../model/document_mater_model.dart';
import '../model/emergencyGetByIdModel.dart';
import '../model/emergency_contact_model.dart';
import '../model/emergency_get_all_data_model.dart';
import '../model/emergency_get_byId_update_model.dart';
import '../model/experienceGetAllDataModel.dart';
import '../model/getBankDataModel.dart';
import '../model/getDocumentDataModel.dart';
import '../model/get_profile_model.dart';
import '../model/postProfileDataModel.dart';
import '../model/postSocialModel.dart';
import '../model/qualificationGetDataModel.dart';
import '../repo/profile_repo.dart';

class ProfileProvider with ChangeNotifier {
   TextEditingController nameController = TextEditingController();
   TextEditingController relationController = TextEditingController();
   TextEditingController phoneController = TextEditingController();
   TextEditingController personEmailController = TextEditingController();

   TextEditingController bankController = TextEditingController();
   TextEditingController branchNameController = TextEditingController();
   TextEditingController accountHolderNameController = TextEditingController();
   TextEditingController accountNumberController = TextEditingController();
   TextEditingController accountTypeController = TextEditingController();
   TextEditingController ifscController = TextEditingController();


   TextEditingController currentControlleer = TextEditingController();
   TextEditingController newPasswordController = TextEditingController();
   TextEditingController conformPasswordController = TextEditingController();


  final ProfileRepository _repo = ProfileRepository();

  bool loading = false;
  GetProfileModel? getProfileModel;

  Future<void> getProfileData({bool isRefresh = false}) async {
    loading = true;
    notifyListeners();
    try {
      getProfileModel = await _repo.getProfileApi();
    } catch (e) {
      print("ReservedRides API ERROR: $e");
    }
    loading = false;
    notifyListeners();
  }

   EmergencyGetAllDataModel? emergencyGetAllDataModel;

   Future<void> getemergencyGetAllData({bool isRefresh = false}) async {
     loading = true;
     notifyListeners();
     try {
       emergencyGetAllDataModel = await _repo.emergencyContactGetAllDataApi();
     } catch (e) {
       print("ReservedRides API ERROR: $e");
     }
     loading = false;
     notifyListeners();
   }


   EmergencyGetByIdModel? emergencyGetByIdModel;



   Future<void> getemergencyGetByIdData({required String id}) async {
     loading = true;
     notifyListeners();

     try {
       emergencyGetByIdModel =
       await _repo.emergencyContactGetByIdDataApi(id: id);

       // ✅ SET DATA TO CONTROLLERS HERE
       final data = emergencyGetByIdModel?.data;

       if (data != null) {
         nameController.text = data.contactName ?? '';
         relationController.text = data.relation ?? '';
         phoneController.text = data.personalPhone ?? '';
         personEmailController.text = data.personalEmail ?? '';
       }

     } catch (e) {
       print("ReservedRides API ERROR: $e");
     }

     loading = false;
     notifyListeners();
   }



  EmergencyContactModel? _postEmergencyContactModel;
  EmergencyContactModel? get postEmergencyContactModel => _postEmergencyContactModel;

  String? _error;
  String? get error => _error;
  bool loading1 = false;




   Future<void> submitEmergencyContact(BuildContext context) async {
     final relation = relationController.text.trim();
     final name = nameController.text.trim();
     final phone = phoneController.text.trim();
     final email = personEmailController.text.trim();

     // 1. Relation Validation
     if (relation.isEmpty) {
       CustomToast.show(
         context,
         message: "Relation is required",
         type: ToastType.warning,
       );
       return;
     }

     // 2. Contact Name Validation
     if (name.isEmpty) {
       CustomToast.show(
         context,
         message: "Contact name is required",
         type: ToastType.warning,
       );
       return;
     }

     // 3. Phone Number Validation
     if (phone.isEmpty) {
       CustomToast.show(
         context,
         message: "Phone number is required",
         type: ToastType.warning,
       );
       return;
     }

     if (phone.length < 10) {
       CustomToast.show(
         context,
         message: "Please enter a valid 10-digit phone number",
         type: ToastType.warning,
       );
       return;
     }

     // 4. Email Validation
     if (email.isEmpty) {
       CustomToast.show(
         context,
         message: "Email is required",
         type: ToastType.warning,
       );
       return;
     }

     final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
     if (!emailRegex.hasMatch(email)) {
       CustomToast.show(
         context,
         message: "Please enter a valid email address",
         type: ToastType.warning,
       );
       return;
     }

     // Sabhi validations pass hone par hi API call hogi
     loading1 = true;
     _error = null;
     notifyListeners();

     try {
       _postEmergencyContactModel = await _repo.emergencyContactApi(
         relation: relation,
         contact_name: name,
         personal_phone: phone,
         personal_email: email,
       );
       getemergencyGetAllData();

       print("SUCCESS RESPONSE: $_postEmergencyContactModel");

       _clearFields();

       if (!context.mounted) return;

       final successMsg = _postEmergencyContactModel?.message ?? "Contact saved successfully";
       CustomToast.show(
         context,
         message: successMsg,
         type: ToastType.success,
       );
       Navigator.pop(context, true);

     } catch (e) {
       _error = e.toString().replaceAll("Exception: ", "").trim();
       print("ERROR: $_error");

       if (!context.mounted) return;

       CustomToast.show(
         context,
         message: _error ?? "Something went wrong",
         type: ToastType.error,
       );
     } finally {
       loading1 = false;
       notifyListeners();
     }
   }


  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
  void _clearFields() {
    relationController.clear();
    nameController.clear();
    phoneController.clear();
    personEmailController.clear();
  }


  @override
  void dispose() {
    nameController.dispose();
    relationController.dispose();
    phoneController.dispose();
    personEmailController.dispose();
    super.dispose();
  }
   EmergencyGetByIdUpdateModel? emergencyGetByIdUpdateModel;


   Future<({bool success, String message})> updateEmergencyContact({required String id}) async {
     final relation = relationController.text.trim();
     final name = nameController.text.trim();
     final phone = phoneController.text.trim();
     final email = personEmailController.text.trim();

     loading1 = true;
     _error = null;
     notifyListeners();

     try {
       emergencyGetByIdUpdateModel = await _repo.emergencyContactUpdateApi(
         id: id,
         relation: relation,
         contact_name: name,
         personal_phone: phone,
         personal_email: email,
       );
       await getemergencyGetAllData();

       print("UPDATE SUCCESS RESPONSE: $emergencyGetByIdUpdateModel");

       final bool isSuccess = emergencyGetByIdUpdateModel?.status ?? true;
       final String msg = emergencyGetByIdUpdateModel?.message?.toString() ?? "Emergency contact updated successfully";

       if (isSuccess) {
         _clearFields();
       }

       return (success: isSuccess, message: msg);
     } catch (e) {
       _error = e.toString().replaceAll("Exception: ", "").trim();
       print("ERROR: $_error");

       return (
       success: false,
       message: _error ?? "Something went wrong",
       );
     } finally {
       loading1 = false;
       notifyListeners();
     }
   }

   // Documnet Part ====================================
   DocumentMasterModel? documentMasterModel;

   Future<void> documnetMasterApiData({bool isRefresh = false}) async {
     loading = true;
     notifyListeners();
     try {
       documentMasterModel = await _repo.documnetMasterApi();
     } catch (e) {
       print("ReservedRides API ERROR: $e");
     }
     loading = false;
     notifyListeners();
   }

   //Document Post Model
   bool isLoading = false;
   // Future<void> documentDataPost({
   //   required String document_title,
   //   required String document_type_id,
   //   required String expiry_date,
   //   File? document_file,
   // }) async {
   //
   //
   //   try {
   //     isLoading = true;
   //     notifyListeners();
   //
   //     final response = await _repo.documentPost(
   //       document_title: document_title,
   //       document_type_id: document_type_id,
   //       expiry_date: expiry_date,
   //       document_file: document_file,
   //     );
   //
   //     if (response.status == true) {
   //       print(" Applied Successfully");
   //     } else {
   //       // errorMessage = response.message;
   //     }
   //   } catch (e) {
   //     // errorMessage = e.toString();
   //   } finally {
   //     isLoading = false;
   //     notifyListeners();
   //   }
   // }
   Future<({bool success, String message})> documentDataPost({
     required String document_title,
     required String document_type_id,
     required String expiry_date,
     File? document_file,
   }) async {
     isLoading = true;
     notifyListeners();

     try {
       final response = await _repo.documentPost(
         document_title: document_title,
         document_type_id: document_type_id,
         expiry_date: expiry_date,
         document_file: document_file,
       );
       getAllDocument();
       documnetMasterApiData();

       final bool isSuccess = response.status ?? true;
       final String msg = response.message?.toString() ?? "Document uploaded successfully";

       if (isSuccess) {
         await getAllDocument(); // Refresh list automatically
       }

       return (success: isSuccess, message: msg);
     } catch (e) {
       final cleanError = e.toString().replaceAll("Exception: ", "").trim();
       return (success: false, message: cleanError.isNotEmpty ? cleanError : "Failed to upload document");
     } finally {
       isLoading = false;
       notifyListeners();
     }
   }

   // Future<({bool success, String message})> deleteDocument({
   //   required String id,
   //   bool isRefresh = true,
   // }) async {
   //   loading = true;
   //   notifyListeners();
   //
   //   try {
   //     final response = await _repo.documentDelete(id: id);
   //
   //     if (response != null) {
   //       documentDeleteModel = response;
   //     } else {
   //       documentDeleteModel = DocumentDeleteModel(
   //         status: true,
   //         message: 'Document deleted successfully',
   //       );
   //     }
   //
   //     if (isRefresh) {
   //       await getAllDocument();
   //     }
   //
   //     final bool isSuccess = documentDeleteModel?.status ?? true;
   //     final String msg = documentDeleteModel?.message?.toString() ?? 'Document deleted successfully';
   //
   //     return (success: isSuccess, message: msg);
   //   } catch (e) {
   //     final cleanError = e.toString().replaceAll("Exception: ", "").trim();
   //     documentDeleteModel = DocumentDeleteModel(
   //       status: false,
   //       message: cleanError,
   //     );
   //     return (success: false, message: cleanError.isNotEmpty ? cleanError : "Failed to delete document");
   //   } finally {
   //     loading = false;
   //     notifyListeners();
   //   }
   // }

   Future<({bool success, String message})> deleteDocument({
     required String id,
     bool isRefresh = true,
   }) async {
     loading = true;
     notifyListeners();

     try {
       final response = await _repo.documentDelete(id: id);

       if (response != null) {
         documentDeleteModel = response;
       } else {
         documentDeleteModel = DocumentDeleteModel(
           status: true,
           message: 'Document deleted successfully',
         );
       }

       // Delete hone ke baad document list refresh karne ke liye:
       if (isRefresh) {
         await getAllDocument();
       }

       final bool isSuccess = documentDeleteModel?.status ?? true;
       final String msg = documentDeleteModel?.message?.toString() ?? 'Document deleted successfully';

       return (success: isSuccess, message: msg);
     } catch (e) {
       final cleanError = e.toString().replaceAll("Exception: ", "").trim();
       documentDeleteModel = DocumentDeleteModel(
         status: false,
         message: cleanError,
       );
       return (success: false, message: cleanError.isNotEmpty ? cleanError : "Failed to delete document");
     } finally {
       loading = false;
       notifyListeners();
     }
   }

   // Get All Document Data
   GetDocumentDataModel? getDocumentDataModel;

   Future<void> getAllDocument({bool isRefresh = false}) async {
     loading = true;
     notifyListeners();
     try {
       getDocumentDataModel = await _repo.getAllDocument();
     } catch (e) {
       print("ReservedRides API ERROR: $e");
     }
     loading = false;
     notifyListeners();
   }

   //document Delete
   DocumentDeleteModel? documentDeleteModel;


   // Future<void> deleteDocument({required String id, bool isRefresh = false}) async {
   //   loading = true;
   //   notifyListeners();
   //
   //   try {
   //     final response = await _repo.documentDelete(id: id);
   //
   //     if (response != null) {
   //       documentDeleteModel = response;
   //     } else {
   //       // fallback for APIs returning no content
   //       documentDeleteModel = DocumentDeleteModel(
   //         status: true,
   //         message: 'Document deleted successfully',
   //       );
   //     }
   //
   //     if (isRefresh) {
   //       await refreshDocumentList();
   //     }
   //   } catch (e) {
   //     print("Delete Document API ERROR: $e");
   //     documentDeleteModel = DocumentDeleteModel(
   //       status: false,
   //       message: e.toString(),
   //     );
   //   } finally {
   //     loading = false;
   //     notifyListeners();
   //   }
   // }
   //

  Future<void> refreshDocumentList() async {

  }


  //Qualification Post Data

   // Future<void> qualificationPostData({
   //   required String institution_name,
   //   required String education_level_id,
   //   required String from_date,
   //   required String to_date,
   //   File? attachment,
   // }) async {
   //   try {
   //     isLoading = true;
   //     notifyListeners();
   //
   //     final response = await _repo.qualificationPost(
   //       institution_name: institution_name,
   //       education_level_id: education_level_id,
   //       from_date: from_date,
   //       to_date: to_date,
   //       attachment: attachment,
   //     );
   //
   //     if (response.status == true) {
   //       print(" Applied Successfully");
   //     } else {
   //
   //     }
   //   } catch (e) {
   //
   //   } finally {
   //     isLoading = false;
   //     notifyListeners();
   //   }
   // }

   Future<({bool success, String message})> qualificationPostData({
     required String institution_name,
     required String education_level_id,
     required String from_date,
     required String to_date,
     File? attachment,
   }) async {
     try {
       isLoading = true;
       notifyListeners();

       final response = await _repo.qualificationPost(
         institution_name: institution_name,
         education_level_id: education_level_id,
         from_date: from_date,
         to_date: to_date,
         attachment: attachment,
       );

       final bool isSuccess = response.status ?? true;
       final String msg = response.message?.toString() ?? "Qualification added successfully";

       return (success: isSuccess, message: msg);
     } catch (e) {
       final cleanError = e.toString().replaceAll("Exception: ", "").trim();
       print("Qualification Post Error: $cleanError");
       return (
       success: false,
       message: cleanError.isNotEmpty ? cleanError : "Failed to add qualification"
       );
     } finally {
       isLoading = false;
       notifyListeners();
     }
   }
   //Get All Qualification Data

   QualificationGetDataModel? qualificationGetDataModel;
   Future<void> getAllQualification({bool isRefresh = false}) async {
     loading = true;
     notifyListeners();
     try {
       qualificationGetDataModel = await _repo.getAllQualification();
     } catch (e) {
       print("ReservedRides API ERROR: $e");
     }
     loading = false;
     notifyListeners();
   }

   //experience

   Future<({bool success, String message})> experiencePostData({
     required String company_name,
     required String post,
     required String from_date,
     required String to_date,
     required String remark,
     File? attachment,
   }) async {
     try {
       isLoading = true;
       notifyListeners();

       final response = await _repo.experiencePost(
         company_name: company_name,
         post: post,
         from_date: from_date,
         to_date: to_date,
         remark: remark,
         attachment: attachment,
       );
       getAllexperence();
       print("API Response Status: ${response.status}");
       print("API Response Message: ${response.message}");

       final bool isSuccess = response.status ?? true;
       final String msg = response.message?.toString() ?? "Experience saved successfully";

       return (success: isSuccess, message: msg);
     } catch (e) {
       final cleanError = e.toString().replaceAll("Exception: ", "").trim();
       print("Experience Post Error: $cleanError");
       return (
       success: false,
       message: cleanError.isNotEmpty ? cleanError : "Failed to save experience",
       );
     } finally {
       isLoading = false;
       notifyListeners();
     }
   }

   //Get All Experience Data

   ExperienceGetAllDataModel? experienceGetAllDataModel;
   Future<void> getAllexperence({bool isRefresh = false}) async {
     loading = true;
     notifyListeners();
     try {
       experienceGetAllDataModel = await _repo.getAllExperience();
     } catch (e) {
       print("ReservedRides API ERROR: $e");
     }
     loading = false;
     notifyListeners();
   }

   //Post Bank Data Data

   BankAccountPostModel? bankAccountPostModel;

   Future<({bool success, String message})> postBankAccountDetails() async {
     loading1 = true;
     _error = null;
     notifyListeners();

     try {
       bankAccountPostModel = await _repo.bankAccountUpdateApi(
         account_title: accountHolderNameController.text.trim(),
         bank_branch: branchNameController.text.trim(),
         account_number: accountNumberController.text.trim(),
         bank_name: bankController.text.trim(),
         bank_code: ifscController.text.trim(),
         account_type: accountTypeController.text.trim(),
       );

       getBankData();

       print("UPDATE SUCCESS RESPONSE: $bankAccountPostModel");

       final bool isSuccess = bankAccountPostModel?.status ?? true;
       final String msg = bankAccountPostModel?.message?.toString() ?? "Bank account updated successfully";

       if (isSuccess) {
         _clearFields();
         await getBankData(); // List ya details refresh karne ke liye
       }

       return (success: isSuccess, message: msg);
     } catch (e) {
       _error = e.toString().replaceAll("Exception: ", "").trim();
       print("ERROR: $_error");

       return (
       success: false,
       message: _error ?? "Something went wrong",
       );
     } finally {
       loading1 = false;
       notifyListeners();
     }
   }

   GetBankAccountModel? getBankAccountModel;

   Future<void> getBankData({bool isRefresh = false}) async {
     loading = true;
     notifyListeners();

     try {
       getBankAccountModel = await _repo.getBankData();

       final data = getBankAccountModel?.data;

       if (data != null) {
         accountHolderNameController.text = data.accountTitle ?? "";
         branchNameController.text = data.bankBranch ?? "";
         accountNumberController.text = data.accountNumber ?? "";
         bankController.text = data.bankName ?? "";
         ifscController.text = data.bankCode ?? "";
         //accountTypeController.text = data.accountType ?? "";
       }
     } catch (e) {
       print("Bank API ERROR: $e");
     }

     loading = false;
     notifyListeners();
   }

   //Change Password

   ChangePasswordDataModel? changePasswordDataModel;


   String? validateCurrentPassword(String? value) {
     if (value == null || value.trim().isEmpty) {
       return "Please enter current password";
     }
     return null;
   }

   String? validateNewPassword(String? value) {
     if (value == null || value.trim().isEmpty) {
       return "Please enter new password";
     }

     if (value.trim().length < 6) {
       return "Password must be at least 6 characters";
     }

     return null;
   }

   String? validateConfirmPassword(String? value) {
     if (value == null || value.trim().isEmpty) {
       return "Please confirm your password";
     }

     if (value.trim() != newPasswordController.text.trim()) {
       return "Confirm password does not match";
     }

     return null;
   }



   // Future<void> changePassword(BuildContext context) async {
   //   loading1 = true;
   //   _error = null;
   //   notifyListeners();
   //
   //   try {
   //     changePasswordDataModel = await _repo.changePassword(
   //       current_password: currentControlleer.text.trim(),
   //       new_password: newPasswordController.text.trim(),
   //     );
   //
   //     print("UPDATE SUCCESS RESPONSE: $changePasswordDataModel");
   //
   //     _showMessage(context, "Password updated successfully");
   //
   //     _clearFields();
   //   } catch (e) {
   //     _error = e.toString().replaceAll("Exception: ", "");
   //     print("ERROR: $_error");
   //
   //     _showMessage(context, _error ?? "Something went wrong");
   //   } finally {
   //     loading1 = false;
   //     notifyListeners();
   //   }
   // }

   Future<({bool success, String message})> changePassword() async {
     loading1 = true;
     _error = null;
     notifyListeners();

     try {
       changePasswordDataModel = await _repo.changePassword(
         current_password: currentControlleer.text.trim(),
         new_password: newPasswordController.text.trim(),
       );

       print("UPDATE SUCCESS RESPONSE: $changePasswordDataModel");

       final bool isSuccess = changePasswordDataModel?.status ?? true;
       final String msg = changePasswordDataModel?.message?.toString() ?? "Password updated successfully";

       if (isSuccess) {
         _clearFields();
       }

       return (success: isSuccess, message: msg);
     } catch (e) {
       _error = e.toString().replaceAll("Exception: ", "").trim();
       print("ERROR: $_error");

       return (
       success: false,
       message: _error ?? "Something went wrong",
       );
     } finally {
       loading1 = false;
       notifyListeners();
     }
   }




// Post Profile Details
  Future<bool> postProfileDetails({
    required String first_name,
    required String last_name,
    File? profile_photo,
  }) async {
    try {
      isLoading = true;
      notifyListeners();

      final response = await _repo.postProfileDetails(
        first_name: first_name,
        last_name: last_name,
        profile_photo: profile_photo,
      );

      print("API Response Status: ${response.status}");
      print("API Response Message: ${response.message}");

      if (response.status == true) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print("Experience Post Error: $e");
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  //Post Basic Details


  PostProfileDataModel? postProfileDataModel;

  // Future<bool> postBasicDetails({
  //   required String firstName,
  //   required String lastName,
  //   required String gender,
  //   required String dateOfBirth,
  //   required String contactNo,
  //   required String maritalStatus,
  //   required String bloodGrp,
  //   required String email,
  //   required String address,
  // }) async {
  //   isLoading = true;
  //   _error = null;
  //   notifyListeners();
  //
  //   try {
  //     postProfileDataModel = await _repo.postBasicDetails(
  //       first_name: firstName,
  //       last_name: lastName,
  //       gender: gender,
  //       date_of_birth: dateOfBirth,
  //       contact_no: contactNo,
  //       marital_status: maritalStatus,
  //       blood_grp: bloodGrp,
  //       email: email,
  //       address: address,
  //     );
  //
  //     print("UPDATE SUCCESS RESPONSE: $postProfileDataModel");
  //
  //     _clearFields();
  //
  //     return true;
  //   } catch (e) {
  //     _error = e.toString().replaceAll("Exception: ", "");
  //     print("ERROR: $_error");
  //
  //     return false;
  //   } finally {
  //     isLoading = false;
  //     notifyListeners();
  //   }
  // }

  Future<({bool success, String message})> postBasicDetails({
    required String firstName,
    required String lastName,
    required String gender,
    required String dateOfBirth,
    required String contactNo,
    required String maritalStatus,
    required String bloodGrp,
    required String email,
    required String address,
  }) async {
    isLoading = true;
    _error = null;
    notifyListeners();

    try {
      postProfileDataModel = await _repo.postBasicDetails(
        first_name: firstName,
        last_name: lastName,
        gender: gender,
        date_of_birth: dateOfBirth,
        contact_no: contactNo,
        marital_status: maritalStatus,
        blood_grp: bloodGrp,
        email: email,
        address: address,
      );
      getProfileData();
      print("UPDATE SUCCESS RESPONSE: $postProfileDataModel");

      _clearFields();

      // Model me jo message property ho (e.g., message, msg, etc.) use pass karein
      final successMsg = postProfileDataModel?.message ?? "Profile updated successfully";
      return (success: true, message: successMsg);

    } catch (e) {
      _error = e.toString().replaceAll("Exception: ", "");
      print("ERROR: $_error");

      return (success: false, message: _error ?? "Failed to update profile");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  //Post Social Link

  PostSocialModel? postSocialModel;

  // Future<({bool success, String message})> postSocialLink({
  //   required String fb_id,
  //   required String twitter_id,
  //   required String linkedIn_id,
  //   required String whatsapp_id,
  //   required String skype_id,
  // }) async {
  //   isLoading = true;
  //   _error = null;
  //   notifyListeners();
  //
  //   try {
  //     postSocialModel = await _repo.postSocial(
  //       fb_id: fb_id,
  //       twitter_id: twitter_id,
  //       linkedIn_id: linkedIn_id,
  //       whatsapp_id: whatsapp_id,
  //       skype_id: skype_id,
  //     );
  //     getProfileData();
  //
  //     print("UPDATE SUCCESS RESPONSE: ${postSocialModel?.toJson()}");
  //
  //     _clearFields();
  //
  //     // Check if API returned status true or false inside response
  //     final bool isSuccess = postSocialModel?.status ?? true;
  //
  //     // Backend message String ya List ho sakta hai, isliye safely handle kiya
  //     String successMsg = "Link updated successfully";
  //     if (postSocialModel?.message != null) {
  //       if (postSocialModel!.message is List && (postSocialModel!.message as List).isNotEmpty) {
  //         successMsg = (postSocialModel!.message as List).first.toString();
  //       } else {
  //         successMsg = postSocialModel!.message.toString();
  //       }
  //     }
  //
  //     return (success: isSuccess, message: successMsg);
  //   } catch (e) {
  //     _error = e.toString().replaceAll("Exception: ", "").trim();
  //     print("ERROR: $_error");
  //
  //     return (success: false, message: _error ?? "Failed to update Link");
  //   } finally {
  //     isLoading = false;
  //     notifyListeners();
  //   }
  // }

  Future<({bool success, String message})> postSocialLink({
    required String fb_id,
    required String twitter_id,
    required String linkedIn_id,
    required String whatsapp_id,
    required String skype_id,
  }) async {
    isLoading = true;
    _error = null;
    notifyListeners();

    try {
      postSocialModel = await _repo.postSocial(
        fb_id: fb_id,
        twitter_id: twitter_id,
        linkedIn_id: linkedIn_id,
        whatsapp_id: whatsapp_id,
        skype_id: skype_id,
      );

      print("UPDATE SUCCESS RESPONSE: ${postSocialModel?.toJson()}");

      // 1. Backend status verify karein
      final bool isSuccess = postSocialModel?.status ?? true;

      // 2. Safe message extraction
      String responseMsg = "Link updated successfully";
      if (postSocialModel?.message != null) {
        if (postSocialModel!.message is List && (postSocialModel!.message as List).isNotEmpty) {
          responseMsg = (postSocialModel!.message as List).first.toString();
        } else {
          responseMsg = postSocialModel!.message.toString();
        }
      }

      if (isSuccess) {
        _clearFields();
        await getProfileData(); // Success par profile data refresh karein
      }

      return (success: isSuccess, message: responseMsg);
    } catch (e) {
      _error = e.toString().replaceAll("Exception: ", "").trim();
      print("ERROR: $_error");

      return (
      success: false,
      message: _error ?? "Failed to update link",
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Delete Emergency Model
  DeleteEmergencyContactModel? deleteEmergencyContactModel;


  // Future<void> deleteEmergencyContact({required String id, bool isRefresh = false}) async {
  //   loading = true;
  //   notifyListeners();
  //
  //   try {
  //     final response = await _repo.deleteEmergencyContact(id: id);
  //
  //     if (response != null) {
  //       deleteEmergencyContactModel = response;
  //     } else {
  //       // fallback for APIs returning no content
  //       documentDeleteModel = DocumentDeleteModel(
  //         status: true,
  //         message: 'Document deleted successfully',
  //       );
  //     }
  //
  //     if (isRefresh) {
  //       await refreshDocumentList();
  //     }
  //   } catch (e) {
  //     print("Delete Emergency API ERROR: $e");
  //     deleteEmergencyContactModel = DeleteEmergencyContactModel(
  //       status: false,
  //       message: e.toString(),
  //     );
  //   } finally {
  //     loading = false;
  //     notifyListeners();
  //   }
  // }

  Future<void> deleteEmergencyContact({required String id, bool isRefresh = true}) async {
    loading = true;
    notifyListeners();

    try {
      final response = await _repo.deleteEmergencyContact(id: id);

      if (response != null) {
        deleteEmergencyContactModel = response;
      } else {
        deleteEmergencyContactModel = DeleteEmergencyContactModel(
          status: true,
          message: 'Contact deleted successfully',
        );
      }

      // Success hone par turant list refresh ho jayegi
      if (isRefresh && (deleteEmergencyContactModel?.status == true)) {
        await getemergencyGetAllData();
      }
    } catch (e) {
      print("Delete Emergency API ERROR: $e");
      deleteEmergencyContactModel = DeleteEmergencyContactModel(
        status: false,
        message: e.toString().replaceAll("Exception: ", "").trim(),
      );
    } finally {
      loading = false;
      notifyListeners();
    }
  }

// Delete Qualification
  DeleteQualificationModel? deleteQualificationModel;


  Future<void> deleteQualification({required String id, bool isRefresh = false}) async {
    loading = true;
    notifyListeners();

    try {
      final response = await _repo.deleteQualification(id: id);

      if (response != null) {
        deleteQualificationModel = response;
      } else {
        // fallback for APIs returning no content
        documentDeleteModel = DocumentDeleteModel(
          status: true,
          message: 'Document deleted successfully',
        );
      }

      if (isRefresh) {
        await refreshDocumentList();
      }
    } catch (e) {
      print("Delete Emergency API ERROR: $e");
      deleteQualificationModel = DeleteQualificationModel(
        status: false,
        message: e.toString(),
      );
    } finally {
      loading = false;
      notifyListeners();
    }
  }


// Delete Experience
  DeleteExperienceModel? deleteExperienceModel;


  // Future<void> deleteExperience({required String id, bool isRefresh = false}) async {
  //   loading = true;
  //   notifyListeners();
  //
  //   try {
  //     final response = await _repo.deleteExperience(id: id);
  //
  //     if (response != null) {
  //       deleteExperienceModel = response;
  //     } else {
  //       // fallback for APIs returning no content
  //       documentDeleteModel = DocumentDeleteModel(
  //         status: true,
  //         message: 'Document deleted successfully',
  //       );
  //     }
  //
  //     if (isRefresh) {
  //       await refreshDocumentList();
  //     }
  //   } catch (e) {
  //     print("Delete Emergency API ERROR: $e");
  //     deleteExperienceModel = DeleteExperienceModel(
  //       status: false,
  //       message: e.toString(),
  //     );
  //   } finally {
  //     loading = false;
  //     notifyListeners();
  //   }
  // }

  Future<void> deleteExperience({required String id, bool isRefresh = false}) async {
    loading = true;
    notifyListeners();

    try {
      final response = await _repo.deleteExperience(id: id);

      if (response != null) {
        deleteExperienceModel = response;
      } else {
        deleteExperienceModel = DeleteExperienceModel(
          status: true,
          message: 'Experience deleted successfully',
        );
      }

      // ✅ Yahan getAllexperence call karein
      if (isRefresh && (deleteExperienceModel?.status == true)) {
        await getAllexperence(isRefresh: true);
      }
    } catch (e) {
      print("Delete Experience API ERROR: $e");
      deleteExperienceModel = DeleteExperienceModel(
        status: false,
        message: e.toString().replaceAll("Exception: ", "").trim(),
      );
    } finally {
      loading = false;
      notifyListeners();
    }
  }

}