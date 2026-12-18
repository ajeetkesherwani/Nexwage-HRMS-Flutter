import '../../../WebServices/app_url.dart';
import '../../../WebServices/network/network_api_services.dart';
import '../model/notification_model.dart';

class NotificationRepository {
  final _apiService = NetworkApiServices();

  /// 1. Save / Update FCM Token

  /// 2. Get Paginated Notifications List
  Future<NotificationResponseModel> getNotifications({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final url = "${AppUrl.getNotifications}?page=$page&limit=$limit";
      final response = await _apiService.getApiWithToken(url);
      if (response != null) {
        return NotificationResponseModel.fromJson(response);
      } else {
        throw Exception('Failed to load notifications: response is null');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// 3. Mark One Notification as Read
  Future<NotificationActionResponse> markAsRead(String id) async {
    try {
      final response = await _apiService.postApiWithToken(
        {},
        AppUrl.markNotificationRead(id),
      );
      if (response != null) {
        return NotificationActionResponse.fromJson(response);
      } else {
        throw Exception('Failed to mark notification as read: response is null');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// 4. Mark All Notifications as Read
  Future<NotificationActionResponse> markAllAsRead() async {
    try {
      final response = await _apiService.postApiWithToken(
        {},
        AppUrl.markAllNotificationsRead,
      );
      if (response != null) {
        return NotificationActionResponse.fromJson(response);
      } else {
        throw Exception('Failed to mark all as read: response is null');
      }
    } catch (e) {
      rethrow;
    }
  }
}
