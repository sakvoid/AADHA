import 'package:shared_living/contracts/m3_discovery.dart';
import 'package:shared_living/core/api/api_client.dart';

class DiscoveryRepository {
  const DiscoveryRepository(this._api);

  final AadhaApiClient _api;

  Future<Map<String, dynamic>> locations(String query) =>
      _api.get('/v1/locations', query: {'query': query});

  Future<Map<String, dynamic>> discover(M3Filters filters, {String? cursor}) {
    final query = <String, String>{};
    if (filters.city != null) query['city'] = filters.city!;
    if (filters.stateCode != null) query['stateCode'] = filters.stateCode!;
    if (filters.locality != null) query['locality'] = filters.locality!;
    if (filters.roomType != null) query['roomType'] = filters.roomType!;
    if (filters.monthlyCeilingPaise != null) {
      query['monthlyCeilingPaise'] = '${filters.monthlyCeilingPaise}';
    }
    if (filters.upfrontCeilingPaise != null) {
      query['upfrontCeilingPaise'] = '${filters.upfrontCeilingPaise}';
    }
    if (filters.moveInFrom != null) {
      query['moveInFrom'] = filters.moveInFrom!.toIso8601String().split('T').first;
    }
    if (filters.moveInTo != null) {
      query['moveInTo'] = filters.moveInTo!.toIso8601String().split('T').first;
    }
    if (cursor != null) query['cursor'] = cursor;

    return _api.get(
      '/v1/discovery',
      query: query,
    );
  }

  Future<void> save(String listingId) async {
    await _api.send('POST', '/v1/listings/$listingId/save');
  }

  Future<void> unsave(String listingId) async {
    await _api.send('DELETE', '/v1/listings/$listingId/save');
  }

  Future<Map<String, dynamic>> saved() => _api.get('/v1/me/saved-listings');
}
