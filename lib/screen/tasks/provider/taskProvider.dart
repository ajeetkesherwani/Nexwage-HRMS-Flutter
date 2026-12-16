import 'package:flutter/material.dart';
import '../model/task_model.dart';
import '../repo/taskRepogistory.dart';


class TaskProvider with ChangeNotifier {
  final TaskRepository _repo = TaskRepository();

  TaskModel? taskModel;
  List<Data> taskList = [];

  bool loading = false;
  bool loadingMore = false;
  bool isUpdating = false;

  int currentPage = 1;
  int lastPage = 1;

  // Active status based on tab: 'pending', 'inProgess', or 'completed'
  String currentStatus = 'pending';

  bool get hasMoreData => currentPage < lastPage;

  // Tab switcher helper
  void setStatus(String status) {
    if (currentStatus != status) {
      currentStatus = status;
      getTaskApi(isRefresh: true);
    }
  }

  Future<void> getTaskApi({bool isRefresh = false}) async {
    if (isRefresh) {
      currentPage = 1;
      taskList.clear();
      loading = true;
      notifyListeners();
    } else if (currentPage > 1) {
      loadingMore = true;
      notifyListeners();
    } else {
      loading = true;
      notifyListeners();
    }

    try {
      taskModel = await _repo.getTaskApi(
        status: currentStatus,
        page: currentPage,
      );

      if (taskModel?.data != null && taskModel!.data!.isNotEmpty) {
        taskList.addAll(taskModel!.data!);
      }

      if (taskModel?.meta != null) {
        currentPage = taskModel!.meta!.currentPage ?? currentPage;
        lastPage = taskModel!.meta!.lastPage ?? lastPage;
      }
    } catch (e) {
      debugPrint("Task API Error: $e");
    } finally {
      loading = false;
      loadingMore = false;
      notifyListeners();
    }
  }

  void loadMore() {
    if (!loading && !loadingMore && hasMoreData) {
      currentPage++;
      getTaskApi();
    }
  }

  // Update Status via PATCH request: taskStatus: 'started' | 'ongoing' | 'completed'
  Future<bool> updateTaskStatus({
    required int taskId,
    required String taskStatus,
     int? taskProgress,
  }) async {
    isUpdating = true;
    notifyListeners();

    try {
      await _repo.updateTaskStatusApi(
        taskId: taskId,
        taskStatus: taskStatus,
        taskProgress: taskProgress,
      );
      // Refresh current list to reflect updated status
      await getTaskApi(isRefresh: true);
      return true;
    } catch (e) {
      debugPrint("Update Task Error: $e");
      return false;
    } finally {
      isUpdating = false;
      notifyListeners();
    }
  }
}