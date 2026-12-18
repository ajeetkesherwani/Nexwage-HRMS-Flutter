import 'dart:io';

import 'package:flutter/cupertino.dart';

import '../../../WebServices/app_url.dart';
import '../../../WebServices/network/network_api_services.dart';
import '../model/attendance_model.dart';
import '../model/panchOut_model.dart';
import '../model/panching_info_model.dart';
import '../model/today_attendance_model.dart';

class AttendanceRepository {
  final _apiService = NetworkApiServices();

  Future<AttendanceModel> PostAttendance({
    required double latitude,
    required double longitude,
    required String device_id,
    required String timestamp,
  }) async {
    try {
      final Map<String, dynamic> body = {
        "latitude": latitude,
        "longitude": longitude,
        "device_id": device_id,
        "timestamp": timestamp,
      };

      final response = await _apiService.postApiWithToken(
        body,
        "${AppUrl.postAttendance}",
      );

      print('response: $response');

      if (response != null) {
        return AttendanceModel.fromJson(response);
      } else {
        throw Exception('Failed to load data: response is null');
      }
    } catch (e) {
      print('Error sending data: $e');
      rethrow;
    }
  }

  Future<PanchOutModel> PostAttendanceOut({
    required double latitude,
    required double longitude,
    required String timestamp,
  }) async {
    try {
      final Map<String, dynamic> body = {
        "latitude": latitude,
        "longitude": longitude,
        "timestamp": timestamp,
      };

      final response = await _apiService.postApiWithToken(
        body,
        "${AppUrl.panchOut}",
      );

      print('response: $response');

      if (response != null) {
        return PanchOutModel.fromJson(response);
      } else {
        throw Exception('Failed to load data: response is null');
      }
    } catch (e) {
      print('Error sending data: $e');
      rethrow;
    }
  }

  Future<TodayAttendanceModel> getTodayAttendance() async {
    try {
      final response = await _apiService.getApiWithToken(
        AppUrl.todayAttendance,
      );
      print('response: $response');
      if (response != null) {
        return TodayAttendanceModel.fromJson(response);
      } else {
        throw Exception('Failed to load data: response is null');
      }
    } catch (e) {
      print('Error fetching  data: $e');
      rethrow;
    }
  }




  Future<String> getPublicTime() async {
    const timeUrls = [
      'https://www.google.com',
      'https://www.cloudflare.com',
    ];

    for (final url in timeUrls) {
      final utcTime = await _fetchUtcFromDateHeader(url);
      if (utcTime != null) {
        final istString = _toIstIsoString(utcTime);
        debugPrint('Public IST time ($url): $istString');
        return istString;
      }
    }

    // 2. Fallback: timeapi.io (jab server wapas up ho)
    try {
      final response = await _apiService.getApi(
        'https://timeapi.io/api/time/current/zone?timeZone=Asia/Kolkata',
      );
      debugPrint('response: $response');
      if (response is Map && response['dateTime'] != null) {
        return response['dateTime'].toString();
      }
    } catch (e) {
      debugPrint('Error fetching timeapi.io data: $e');
    }

    final fallbackIst = _toIstIsoString(DateTime.now().toUtc());
    debugPrint('Fallback device IST time: $fallbackIst');
    return fallbackIst;
  }

  Future<DateTime?> _fetchUtcFromDateHeader(String url) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    try {
      final request = await client
          .headUrl(Uri.parse(url))
          .timeout(const Duration(seconds: 5));
      final response = await request.close().timeout(const Duration(seconds: 5));
      await response.drain<void>();

      final dateHeader = response.headers.value(HttpHeaders.dateHeader);
      if (dateHeader != null && dateHeader.isNotEmpty) {
        return HttpDate.parse(dateHeader).toUtc();
      }
    } catch (e) {
      debugPrint('Date header fetch failed ($url): $e');
    } finally {
      client.close(force: true);
    }
    return null;
  }

  String _toIstIsoString(DateTime utcTime) {
    final ist = utcTime.toUtc().add(const Duration(hours: 5, minutes: 30));
    return DateTime(
      ist.year,
      ist.month,
      ist.day,
      ist.hour,
      ist.minute,
      ist.second,
      ist.millisecond,
      ist.microsecond,
    ).toIso8601String();
  }


  ///panching Info
  Future<PanchingInfoModel> getPunchInInfo() async {
    try {
      final response = await _apiService.getApiWithToken(
        AppUrl.punchInInfo,
      );

      if (response == null) {
        throw Exception('Punch in info response is null');
      }

      return PanchingInfoModel.fromJson(response);
    } catch (e, stackTrace) {
      debugPrint("Punch In Info Error: $e");
      debugPrint("StackTrace: $stackTrace");
      rethrow;
    }
  }
}
