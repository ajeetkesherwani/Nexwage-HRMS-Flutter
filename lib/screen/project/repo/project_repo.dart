import '../../../WebServices/app_url.dart';
import '../../../WebServices/network/network_api_services.dart';
import '../model/project_model.dart';

class ProjectRepository {
  final _apiService = NetworkApiServices();

  Future<ProjectModel> getProjects({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final url = "${AppUrl.projects}?page=$page&limit=$limit";
      final response = await _apiService.getApiWithToken(url);
      if (response != null) {
        return ProjectModel.fromJson(response);
      } else {
        throw Exception('Failed to load projects: response is null');
      }
    } catch (e) {
      rethrow;
    }
  }
}
