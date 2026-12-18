class ProjectModel {
  bool? status;
 var message;
  List<Data>? data;
  Meta? meta;

  ProjectModel({this.status, this.message, this.data, this.meta});

  ProjectModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(v));
      });
    }
    meta = json['meta'] != null ? new Meta.fromJson(json['meta']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    if (this.meta != null) {
      data['meta'] = this.meta!.toJson();
    }
    return data;
  }
}

class Data {
  var id;
 var title;
  var companyId;
  Company? company;
 var clientId;
 var client;
 var startDate;
 var endDate;
 var projectPriority;
 var projectStatus;
  var projectProgress;
 var summary;
 var description;
  List<AssignedEmployees>? assignedEmployees;
 var createdAt;
 var updatedAt;

  Data(
      {this.id,
        this.title,
        this.companyId,
        this.company,
        this.clientId,
        this.client,
        this.startDate,
        this.endDate,
        this.projectPriority,
        this.projectStatus,
        this.projectProgress,
        this.summary,
        this.description,
        this.assignedEmployees,
        this.createdAt,
        this.updatedAt});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    companyId = json['company_id'];
    company =
    json['company'] != null ? new Company.fromJson(json['company']) : null;
    clientId = json['client_id'];
    client = json['client'];
    startDate = json['start_date'];
    endDate = json['end_date'];
    projectPriority = json['project_priority'];
    projectStatus = json['project_status'];
    projectProgress = json['project_progress'];
    summary = json['summary'];
    description = json['description'];
    if (json['assigned_employees'] != null) {
      assignedEmployees = <AssignedEmployees>[];
      json['assigned_employees'].forEach((v) {
        assignedEmployees!.add(new AssignedEmployees.fromJson(v));
      });
    }
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['title'] = this.title;
    data['company_id'] = this.companyId;
    if (this.company != null) {
      data['company'] = this.company!.toJson();
    }
    data['client_id'] = this.clientId;
    data['client'] = this.client;
    data['start_date'] = this.startDate;
    data['end_date'] = this.endDate;
    data['project_priority'] = this.projectPriority;
    data['project_status'] = this.projectStatus;
    data['project_progress'] = this.projectProgress;
    data['summary'] = this.summary;
    data['description'] = this.description;
    if (this.assignedEmployees != null) {
      data['assigned_employees'] =
          this.assignedEmployees!.map((v) => v.toJson()).toList();
    }
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}

class Company {
  var id;
 var companyName;

  Company({this.id, this.companyName});

  Company.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    companyName = json['company_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['company_name'] = this.companyName;
    return data;
  }
}

class AssignedEmployees {
  var id;
 var name;
 var staffId;

  AssignedEmployees({this.id, this.name, this.staffId});

  AssignedEmployees.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    staffId = json['staff_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['staff_id'] = this.staffId;
    return data;
  }
}

class Meta {
  var currentPage;
  var lastPage;
  var perPage;
  var total;

  Meta({this.currentPage, this.lastPage, this.perPage, this.total});

  Meta.fromJson(Map<String, dynamic> json) {
    currentPage = json['current_page'];
    lastPage = json['last_page'];
    perPage = json['per_page'];
    total = json['total'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['current_page'] = this.currentPage;
    data['last_page'] = this.lastPage;
    data['per_page'] = this.perPage;
    data['total'] = this.total;
    return data;
  }
}
