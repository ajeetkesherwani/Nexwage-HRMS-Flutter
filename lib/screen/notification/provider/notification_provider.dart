import 'package:flutter/material.dart';
import '../model/notification_model.dart';
import '../repo/notification_repo.dart';

class NotificationProvider with ChangeNotifier {
  final NotificationRepository _repo = NotificationRepository();

  List<NotificationItem> _notifications = [];
  List<NotificationItem> get notifications => _notifications;

  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  bool _isMarkingAll = false;
  bool get isMarkingAll => _isMarkingAll;

  String? _error;
  String? get error => _error;

  // Pagination state
  int _currentPage = 1;
  final int _limit = 20;
  bool _hasMore = true;
  bool get hasMore => _hasMore;

  /// Save device FCM token to server
  // Future<bool> updateFcmToken(String token) async {
  //   try {
  //     final res = await _repo.saveFcmToken(token);
  //     return res.status;
  //   } catch (e) {
  //     debugPrint("FCM Token API ERROR: $e");
  //     return false;
  //   }
  // }

  /// Initial fetch or pull-to-refresh
  Future<void> fetchNotifications({bool isRefresh = false}) async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    if (isRefresh) {
      _currentPage = 1;
      _hasMore = true;
    }
    notifyListeners();

    try {
      final response = await _repo.getNotifications(
        page: 1,
        limit: _limit,
      );

      if (response.status) {
        // Keep only unread notifications since read ones auto-delete
        final unreadItems =
        response.data.where((item) => !item.isRead).toList();

        _notifications = unreadItems;
        _unreadCount = response.unreadCount;
        _currentPage = 1;
        _hasMore = response.data.length >= _limit;
      } else {
        _error = response.message.isNotEmpty
            ? response.message
            : "Failed to fetch notifications";
      }
    } catch (e) {
      _error = e.toString();
      debugPrint("Get Notifications API ERROR: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load next page on scroll
  Future<void> loadMoreNotifications() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final response = await _repo.getNotifications(
        page: nextPage,
        limit: _limit,
      );

      if (response.status) {
        final existingIds = _notifications.map((e) => e.id).toSet();
        final newUnreadItems = response.data
            .where((item) => !item.isRead && !existingIds.contains(item.id))
            .toList();

        if (newUnreadItems.isEmpty || response.data.length < _limit) {
          _hasMore = false;
        }

        if (newUnreadItems.isNotEmpty) {
          _notifications.addAll(newUnreadItems);
          _currentPage = nextPage;
        }
        _unreadCount = response.unreadCount;
      }
    } catch (e) {
      debugPrint("Load More Notifications ERROR: $e");
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Mark one notification as read and auto-delete it from the list
  Future<bool> markAsReadAndDelete(String id) async {
    final index = _notifications.indexWhere((item) => item.id == id);
    if (index == -1) return false;

    // Optimistically remove from list immediately for instant UI feedback
    final removedItem = _notifications[index];
    final previousUnreadCount = _unreadCount;

    _notifications.removeAt(index);
    if (_unreadCount > 0) _unreadCount--;
    notifyListeners();

    try {
      final res = await _repo.markAsRead(id);
      if (res.status) {
        if (res.unreadCount != null) {
          _unreadCount = res.unreadCount!;
          notifyListeners();
        }
        return true;
      } else {
        // Rollback if API returns status: false
        _notifications.insert(index, removedItem);
        _unreadCount = previousUnreadCount;
        notifyListeners();
        return false;
      }
    } catch (e) {
      // Rollback on network failure
      _notifications.insert(index, removedItem);
      _unreadCount = previousUnreadCount;
      notifyListeners();
      debugPrint("Mark As Read API ERROR: $e");
      return false;
    }
  }

  /// Mark all notifications as read and auto-delete all from the list
  Future<bool> markAllAsReadAndDelete() async {
    if (_notifications.isEmpty || _isMarkingAll) return false;

    _isMarkingAll = true;
    notifyListeners();

    try {
      final res = await _repo.markAllAsRead();
      if (res.status) {
        _notifications.clear();
        _unreadCount = res.unreadCount ?? 0;
        _hasMore = false;
        _isMarkingAll = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Mark All As Read API ERROR: $e");
    }

    _isMarkingAll = false;
    notifyListeners();
    return false;
  }
}
