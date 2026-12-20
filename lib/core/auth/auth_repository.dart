import 'package:noq/core/api/api_endpoints.dart';
import 'package:noq/core/api/dio_client.dart';

class AuthRepository {
  final DioClient _dioClient;

  AuthRepository({DioClient? dioClient}) : _dioClient = dioClient ?? DioClient();

  /// Revokes the session on the server. [fcmToken] is this phone's Firebase token: when sent,
  /// the server also stops push to this device. Omitted when the phone has no token.
  Future<void> logout({required String refreshToken, String? fcmToken}) async {
    await _dioClient.post(
      ApiEndpoints.logout,
      data: {'refresh_token': refreshToken, 'fcm_token': ?fcmToken},
    );
  }
}
