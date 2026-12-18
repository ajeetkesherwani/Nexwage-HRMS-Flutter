// import '../../../../WebServices/app_url.dart';
// import '../../../../WebServices/network/network_api_services.dart';
//
// class LoginRepository {
//   final _apiService = NetworkApiServices();
//   Future<dynamic> sendOtp(String username,String password) async {
//     try {
//       Map<String, dynamic> body = {
//         "username": username,
//         "password": password,
//       };
//       print("Send OTP API URL: ${AppUrl.sendOtp}");
//       print("Send OTP Request Body: $body");
//       dynamic response = await _apiService.postApi(body, AppUrl.sendOtp);
//       print("Send OTP Response: $response");
//       return response;
//     } catch (e) {
//       print("Send OTP Error: $e");
//       rethrow;
//     }
//   }
// }
//


import '../../../../WebServices/app_url.dart';
import '../../../../WebServices/network/network_api_services.dart';

class LoginRepository {
  final _apiService = NetworkApiServices();

  Future<dynamic> sendOtp({
    required String username,
    required String password,
    required String fcmToken,
    required String deviceId,
    required String deviceModel,
  }) async {
    try {
      Map<String, dynamic> body = {
        "username": username,
        "password": password,
        "fcm_token": fcmToken,
        "device_id": deviceId,
        "device_model": deviceModel,
      };
      print("Send OTP API URL: ${AppUrl.sendOtp}");
      print("Send OTP Request Body: $body");
      dynamic response = await _apiService.postApi(body, AppUrl.sendOtp);
      print("Send OTP Response: $response");
      return response;
    } catch (e) {
      print("Send OTP Error: $e");
      rethrow;
    }
  }
}
