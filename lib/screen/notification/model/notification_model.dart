class NotificationResponseModel {
  final bool status;
  final String message;
  final int unreadCount;
  final List<NotificationItem> data;

  NotificationResponseModel({
    required this.status,
    required this.message,
    required this.unreadCount,
    required this.data,
  });

  factory NotificationResponseModel.fromJson(Map<String, dynamic> json) {
    return NotificationResponseModel(
      status: json['status'] == true,
      message: json['message']?.toString() ?? '',
      unreadCount: int.tryParse(json['unread_count']?.toString() ?? '0') ?? 0,
      data: (json['data'] as List<dynamic>?)
          ?.map((item) =>
          NotificationItem.fromJson(item as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }
}

class NotificationItem {
  final String id;
  final String type;
  final NotificationPayloadData payload;
  final bool isRead;
  final String? readAt;
  final DateTime? createdAt;

  NotificationItem({
    required this.id,
    required this.type,
    required this.payload,
    required this.isRead,
    this.readAt,
    this.createdAt,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return NotificationItem(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'Notification',
      payload: rawData is Map<String, dynamic>
          ? NotificationPayloadData.fromJson(rawData)
          : NotificationPayloadData(),
      isRead: json['is_read'] == true,
      readAt: json['read_at']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())?.toLocal()
          : null,
    );
  }

  /// Helper getters for clean UI rendering
  String get displayTitle {
    if (payload.title != null && payload.title!.trim().isNotEmpty) {
      return payload.title!;
    }
    // Convert "AnnouncementPublished" -> "Announcement Published"
    return type.replaceAllMapped(
      RegExp(r'([a-z])([A-Z])'),
          (match) => '${match.group(1)} ${match.group(2)}',
    );
  }

  String get displaySummary {
    if (payload.summary != null && payload.summary!.trim().isNotEmpty) {
      return payload.summary!;
    }
    if (payload.data != null && payload.data!.trim().isNotEmpty) {
      return payload.data!;
    }
    return '';
  }
}

class NotificationPayloadData {
  final int? announcementId;
  final String? title;
  final String? summary;
  final String? data;
  final String? link;

  NotificationPayloadData({
    this.announcementId,
    this.title,
    this.summary,
    this.data,
    this.link,
  });

  factory NotificationPayloadData.fromJson(Map<String, dynamic> json) {
    return NotificationPayloadData(
      announcementId:
      int.tryParse(json['announcement_id']?.toString() ?? ''),
      title: json['title']?.toString(),
      summary: json['summary']?.toString(),
      data: json['data']?.toString(),
      link: json['link']?.toString(),
    );
  }
}

class NotificationActionResponse {
  final bool status;
  final String message;
  final int? unreadCount;

  NotificationActionResponse({
    required this.status,
    required this.message,
    this.unreadCount,
  });

  factory NotificationActionResponse.fromJson(Map<String, dynamic> json) {
    return NotificationActionResponse(
      status: json['status'] == true,
      message: json['message']?.toString() ?? '',
      unreadCount: json['unread_count'] != null
          ? int.tryParse(json['unread_count'].toString())
          : null,
    );
  }
}
