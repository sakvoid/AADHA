import 'package:shared_living/core/api/api_client.dart';

class AuthRepository {
  const AuthRepository(this._api);

  final AadhaApiClient _api;

  Future<Map<String, dynamic>> requestOtp(String phone) {
    return _api.send('POST', '/v1/auth/otp/request', body: {'phone': phone});
  }

  Future<Map<String, dynamic>> verifyOtp({
    required String challengeId,
    required String code,
    required DateTime birthDate,
    required String displayName,
  }) {
    return _api.send(
      'POST',
      '/v1/auth/otp/verify',
      body: {
        'challengeId': challengeId,
        'code': code,
        'birthDate': birthDate.toIso8601String().split('T').first,
        'displayName': displayName,
      },
    );
  }
}
