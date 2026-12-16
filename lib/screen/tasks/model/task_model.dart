class TaskModel {
  var status;
  var message;
  List<Data>? data;
  Meta? meta;

  TaskModel({this.status, this.message, this.data, this.meta});

  TaskModel.fromJson(Map<String, dynamic> json) {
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
  var taskName;
  var description;
  var taskStatus;
  var isPrimary;
  var taskProgress;
  var taskHour;
  var startDate;
  var endDate;
  Project? project;
  var updatedAt;

  Data(
      {this.id,
        this.taskName,
        this.description,
        this.taskStatus,
        this.isPrimary,
        this.taskProgress,
        this.taskHour,
        this.startDate,
        this.endDate,
        this.project,
        this.updatedAt});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    taskName = json['task_name'];
    description = json['description'];
    taskStatus = json['task_status'];
    isPrimary = json['is_primary'];
    taskProgress = json['task_progress'];
    taskHour = json['task_hour'];
    startDate = json['start_date'];
    endDate = json['end_date'];
    project =
    json['project'] != null ? new Project.fromJson(json['project']) : null;
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['task_name'] = this.taskName;
    data['description'] = this.description;
    data['task_status'] = this.taskStatus;
    data['is_primary'] = this.isPrimary;
    data['task_progress'] = this.taskProgress;
    data['task_hour'] = this.taskHour;
    data['start_date'] = this.startDate;
    data['end_date'] = this.endDate;
    if (this.project != null) {
      data['project'] = this.project!.toJson();
    }
    data['updated_at'] = this.updatedAt;
    return data;
  }
}

class Project {
  var id;
  var title;

  Project({this.id, this.title});

  Project.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['title'] = this.title;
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
