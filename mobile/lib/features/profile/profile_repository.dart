import 'package:shared_living/core/api/api_client.dart';
import 'package:shared_living/contracts/m3_discovery.dart';

class ProfileRepository {
  const ProfileRepository(this._api);

  final AadhaApiClient _api;

  Future<Map<String, dynamic>> read() => _api.get('/v1/me/profile');

  Future<Map<String, dynamic>> update({
    required String displayName,
    required M3Intent intent,
    String? homeCity,
    DateTime? moveInDate,
  }) {
    return _api.send(
      'PUT',
      '/v1/me/profile',
      body: {
        'displayName': displayName,
        'intent': intent.wireName,
        'homeCity': homeCity,
        'moveInDate': moveInDate?.toIso8601String().split('T').first,
      },
    );
  }

  Future<Map<String, dynamic>> updatePreferences(
    List<M3Preference> preferences,
  ) {
    return _api.send(
      'PUT',
      '/v1/me/preferences',
      body: {
        'preferences': preferences
            .map(
              (preference) => {
                'topicKey': preference.topicKey,
                'doesKey': preference.doesKey,
                'acceptsKey': preference.acceptsKey,
                'hardLimit': preference.hardLimit,
                'note': preference.note,
              },
            )
            .toList(),
      },
    );
  }
}
