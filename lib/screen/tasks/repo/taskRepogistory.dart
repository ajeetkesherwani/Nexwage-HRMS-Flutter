import '../../../WebServices/app_url.dart';
import '../../../WebServices/network/network_api_services.dart';
import '../model/task_model.dart';

class TaskRepository {
  final _apiService = NetworkApiServices();

  Future<TaskModel> getTaskApi({required String status, int page = 1}) async {
    try {
      final response = await _apiService.getApiWithToken(
        '${AppUrl.tasks}?status=$status&page=$page',
      );
      if (response != null) {
        return TaskModel.fromJson(response);
      } else {
        throw Exception('Failed to load tasks: response is null');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> updateTaskStatusApi({
    required int taskId,
    required String taskStatus,
     int? taskProgress,
  }) async {
    try {
      final Map<String, dynamic> body = {
        'task_status': taskStatus,
        'task_progress': taskProgress,
      };
      final response = await _apiService.patchApiWithToken(
        '${AppUrl.tasks}/$taskId/status',
        body,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}