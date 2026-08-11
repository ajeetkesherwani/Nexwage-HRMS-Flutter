// class PostProfileDataModel {
//   bool? status;
//   String? message;
//   Data? data;
//
//   PostProfileDataModel({this.status, this.message, this.data});
//
//   PostProfileDataModel.fromJson(Map<String, dynamic> json) {
//     status = json['status'];
//     message = json['message'];
//     data = json['data'] != null ? new Data.fromJson(json['data']) : null;
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['status'] = this.status;
//     data['message'] = this.message;
//     if (this.data != null) {
//       data['data'] = this.data!.toJson();
//     }
//     return data;
//   }
// }
//
// class Data {
//   int? id;
//   String? onSiteAttendance;
//   String? firstName;
//   String? lastName;
//   String? staffId;
//   String? oldEmpId;
//   String? email;
//   String? contactNo;
//   String? dateOfBirth;
//   String? gender;
//   int? officeShiftId;
//   int? companyId;
//   int? departmentId;
//   int? designationId;
//   int? reportingTo;
//   String? locationId;
//   int? roleUsersId;
//   String? statusId;
//   String? joiningDate;
//   String? exitDate;
//   String? maritalStatus;
//   String? address;
//   String? city;
//   String? state;
//   String? country;
//   String? zipCode;
//   String? cv;
//   String? skypeId;
//   String? fbId;
//   String? twitterId;
//   String? linkedInId;
//   String? whatsappId;
//   int? basicSalary;
//   String? payslipType;
//   String? attendanceType;
//   String? pensionType;
//   int? pensionAmount;
//   int? isActive;
//   String? createdAt;
//   String? updatedAt;
//   String? profilePhoto;
//
//   Data(
//       {this.id,
//         this.onSiteAttendance,
//         this.firstName,
//         this.lastName,
//         this.staffId,
//         this.oldEmpId,
//         this.email,
//         this.contactNo,
//         this.dateOfBirth,
//         this.gender,
//         this.officeShiftId,
//         this.companyId,
//         this.departmentId,
//         this.designationId,
//         this.reportingTo,
//         this.locationId,
//         this.roleUsersId,
//         this.statusId,
//         this.joiningDate,
//         this.exitDate,
//         this.maritalStatus,
//         this.address,
//         this.city,
//         this.state,
//         this.country,
//         this.zipCode,
//         this.cv,
//         this.skypeId,
//         this.fbId,
//         this.twitterId,
//         this.linkedInId,
//         this.whatsappId,
//         this.basicSalary,
//         this.payslipType,
//         this.attendanceType,
//         this.pensionType,
//         this.pensionAmount,
//         this.isActive,
//         this.createdAt,
//         this.updatedAt,
//         this.profilePhoto});
//
//   Data.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     onSiteAttendance = json['on_site_attendance'];
//     firstName = json['first_name'];
//     lastName = json['last_name'];
//     staffId = json['staff_id'];
//     oldEmpId = json['old_emp_id'];
//     email = json['email'];
//     contactNo = json['contact_no'];
//     dateOfBirth = json['date_of_birth'];
//     gender = json['gender'];
//     officeShiftId = json['office_shift_id'];
//     companyId = json['company_id'];
//     departmentId = json['department_id'];
//     designationId = json['designation_id'];
//     reportingTo = json['reporting_to'];
//     locationId = json['location_id'];
//     roleUsersId = json['role_users_id'];
//     statusId = json['status_id'];
//     joiningDate = json['joining_date'];
//     exitDate = json['exit_date'];
//     maritalStatus = json['marital_status'];
//     address = json['address'];
//     city = json['city'];
//     state = json['state'];
//     country = json['country'];
//     zipCode = json['zip_code'];
//     cv = json['cv'];
//     skypeId = json['skype_id'];
//     fbId = json['fb_id'];
//     twitterId = json['twitter_id'];
//     linkedInId = json['linkedIn_id'];
//     whatsappId = json['whatsapp_id'];
//     basicSalary = json['basic_salary'];
//     payslipType = json['payslip_type'];
//     attendanceType = json['attendance_type'];
//     pensionType = json['pension_type'];
//     pensionAmount = json['pension_amount'];
//     isActive = json['is_active'];
//     createdAt = json['created_at'];
//     updatedAt = json['updated_at'];
//     profilePhoto = json['profile_photo'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['on_site_attendance'] = this.onSiteAttendance;
//     data['first_name'] = this.firstName;
//     data['last_name'] = this.lastName;
//     data['staff_id'] = this.staffId;
//     data['old_emp_id'] = this.oldEmpId;
//     data['email'] = this.email;
//     data['contact_no'] = this.contactNo;
//     data['date_of_birth'] = this.dateOfBirth;
//     data['gender'] = this.gender;
//     data['office_shift_id'] = this.officeShiftId;
//     data['company_id'] = this.companyId;
//     data['department_id'] = this.departmentId;
//     data['designation_id'] = this.designationId;
//     data['reporting_to'] = this.reportingTo;
//     data['location_id'] = this.locationId;
//     data['role_users_id'] = this.roleUsersId;
//     data['status_id'] = this.statusId;
//     data['joining_date'] = this.joiningDate;
//     data['exit_date'] = this.exitDate;
//     data['marital_status'] = this.maritalStatus;
//     data['address'] = this.address;
//     data['city'] = this.city;
//     data['state'] = this.state;
//     data['country'] = this.country;
//     data['zip_code'] = this.zipCode;
//     data['cv'] = this.cv;
//     data['skype_id'] = this.skypeId;
//     data['fb_id'] = this.fbId;
//     data['twitter_id'] = this.twitterId;
//     data['linkedIn_id'] = this.linkedInId;
//     data['whatsapp_id'] = this.whatsappId;
//     data['basic_salary'] = this.basicSalary;
//     data['payslip_type'] = this.payslipType;
//     data['attendance_type'] = this.attendanceType;
//     data['pension_type'] = this.pensionType;
//     data['pension_amount'] = this.pensionAmount;
//     data['is_active'] = this.isActive;
//     data['created_at'] = this.createdAt;
//     data['updated_at'] = this.updatedAt;
//     data['profile_photo'] = this.profilePhoto;
//     return data;
//   }
// }

class PostProfileDataModel {
  bool? status;
  String? message;
  Data? data;

  PostProfileDataModel({this.status, this.message, this.data});

  PostProfileDataModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? id;
  String? bloodGrp;
  int? onSiteAttendance;
  String? firstName;
  String? lastName;
  String? staffId;
  String? oldEmpId;
  String? email;
  String? contactNo;
  String? dateOfBirth;
  String? gender;
  int? officeShiftId;
  int? companyId;
  int? departmentId;
  int? designationId;
  int? reportingTo;
  dynamic locationId;
  int? roleUsersId;
  int? statusId;
  String? joiningDate;
  String? exitDate;
  String? maritalStatus;
  String? address;
  String? city;
  String? state;
  dynamic country;          // ← changed to dynamic (sometimes int, sometimes String)
  String? zipCode;
  String? cv;
  String? skypeId;
  String? fbId;
  String? twitterId;
  String? linkedInId;
  String? whatsappId;
  int? basicSalary;
  String? payslipType;
  String? attendanceType;
  String? pensionType;
  int? pensionAmount;
  bool? isActive;
  String? createdAt;
  String? updatedAt;
  String? profilePhoto;

  // Extra useful fields
  String? esicNumber;
  String? pfNumber;
  String? uanNumber;
  String? panNumber;
  String? aadhaarNumber;
  bool? pfEnabled;
  bool? esiEnabled;
  String? taxRegime;
  String? professionalTaxState;
  bool? isPtApplicable;
  String? hraResidenceCityType;

  Data({
    this.id,
    this.bloodGrp,
    this.onSiteAttendance,
    this.firstName,
    this.lastName,
    this.staffId,
    this.oldEmpId,
    this.email,
    this.contactNo,
    this.dateOfBirth,
    this.gender,
    this.officeShiftId,
    this.companyId,
    this.departmentId,
    this.designationId,
    this.reportingTo,
    this.locationId,
    this.roleUsersId,
    this.statusId,
    this.joiningDate,
    this.exitDate,
    this.maritalStatus,
    this.address,
    this.city,
    this.state,
    this.country,
    this.zipCode,
    this.cv,
    this.skypeId,
    this.fbId,
    this.twitterId,
    this.linkedInId,
    this.whatsappId,
    this.basicSalary,
    this.payslipType,
    this.attendanceType,
    this.pensionType,
    this.pensionAmount,
    this.isActive,
    this.createdAt,
    this.updatedAt,
    this.profilePhoto,
    this.esicNumber,
    this.pfNumber,
    this.uanNumber,
    this.panNumber,
    this.aadhaarNumber,
    this.pfEnabled,
    this.esiEnabled,
    this.taxRegime,
    this.professionalTaxState,
    this.isPtApplicable,
    this.hraResidenceCityType,
  });

  // Safe conversion helpers
  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static bool? _toBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return null;
  }

  Data.fromJson(Map<String, dynamic> json) {
    id = _toInt(json['id']);
    bloodGrp = json['blood_grp']?.toString();
    onSiteAttendance = _toInt(json['on_site_attendance']);
    firstName = json['first_name']?.toString();
    lastName = json['last_name']?.toString();
    staffId = json['staff_id']?.toString();
    oldEmpId = json['old_emp_id']?.toString();
    email = json['email']?.toString();
    contactNo = json['contact_no']?.toString();
    dateOfBirth = json['date_of_birth']?.toString();
    gender = json['gender']?.toString();
    officeShiftId = _toInt(json['office_shift_id']);
    companyId = _toInt(json['company_id']);
    departmentId = _toInt(json['department_id']);
    designationId = _toInt(json['designation_id']);
    reportingTo = _toInt(json['reporting_to']);
    locationId = json['location_id'];
    roleUsersId = _toInt(json['role_users_id']);
    statusId = _toInt(json['status_id']);
    joiningDate = json['joining_date']?.toString();
    exitDate = json['exit_date']?.toString();
    maritalStatus = json['marital_status']?.toString();
    address = json['address']?.toString();
    city = json['city']?.toString();
    state = json['state']?.toString();
    country = json['country']; // kept dynamic
    zipCode = json['zip_code']?.toString();
    cv = json['cv']?.toString();
    skypeId = json['skype_id']?.toString();
    fbId = json['fb_id']?.toString();
    twitterId = json['twitter_id']?.toString();
    linkedInId = json['linkedIn_id']?.toString();
    whatsappId = json['whatsapp_id']?.toString();
    basicSalary = _toInt(json['basic_salary']);
    payslipType = json['payslip_type']?.toString();
    attendanceType = json['attendance_type']?.toString();
    pensionType = json['pension_type']?.toString();
    pensionAmount = _toInt(json['pension_amount']);
    isActive = _toBool(json['is_active']);
    createdAt = json['created_at']?.toString();
    updatedAt = json['updated_at']?.toString();
    profilePhoto = json['profile_photo']?.toString();

    // Extra fields
    esicNumber = json['esic_number']?.toString();
    pfNumber = json['pf_number']?.toString();
    uanNumber = json['uan_number']?.toString();
    panNumber = json['pan_number']?.toString();
    aadhaarNumber = json['aadhaar_number']?.toString();
    pfEnabled = _toBool(json['pf_enabled']);
    esiEnabled = _toBool(json['esi_enabled']);
    taxRegime = json['tax_regime']?.toString();
    professionalTaxState = json['professional_tax_state']?.toString();
    isPtApplicable = _toBool(json['is_pt_applicable']);
    hraResidenceCityType = json['hra_residence_city_type']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['blood_grp'] = bloodGrp;
    data['on_site_attendance'] = onSiteAttendance;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['staff_id'] = staffId;
    data['old_emp_id'] = oldEmpId;
    data['email'] = email;
    data['contact_no'] = contactNo;
    data['date_of_birth'] = dateOfBirth;
    data['gender'] = gender;
    data['office_shift_id'] = officeShiftId;
    data['company_id'] = companyId;
    data['department_id'] = departmentId;
    data['designation_id'] = designationId;
    data['reporting_to'] = reportingTo;
    data['location_id'] = locationId;
    data['role_users_id'] = roleUsersId;
    data['status_id'] = statusId;
    data['joining_date'] = joiningDate;
    data['exit_date'] = exitDate;
    data['marital_status'] = maritalStatus;
    data['address'] = address;
    data['city'] = city;
    data['state'] = state;
    data['country'] = country;
    data['zip_code'] = zipCode;
    data['cv'] = cv;
    data['skype_id'] = skypeId;
    data['fb_id'] = fbId;
    data['twitter_id'] = twitterId;
    data['linkedIn_id'] = linkedInId;
    data['whatsapp_id'] = whatsappId;
    data['basic_salary'] = basicSalary;
    data['payslip_type'] = payslipType;
    data['attendance_type'] = attendanceType;
    data['pension_type'] = pensionType;
    data['pension_amount'] = pensionAmount;
    data['is_active'] = isActive;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['profile_photo'] = profilePhoto;

    data['esic_number'] = esicNumber;
    data['pf_number'] = pfNumber;
    data['uan_number'] = uanNumber;
    data['pan_number'] = panNumber;
    data['aadhaar_number'] = aadhaarNumber;
    data['pf_enabled'] = pfEnabled;
    data['esi_enabled'] = esiEnabled;
    data['tax_regime'] = taxRegime;
    data['professional_tax_state'] = professionalTaxState;
    data['is_pt_applicable'] = isPtApplicable;
    data['hra_residence_city_type'] = hraResidenceCityType;

    return data;
  }
}