import 'package:shared_living/contracts/m3_discovery.dart';
import 'package:shared_living/core/api/api_client.dart';

abstract interface class M3DiscoveryDataSource {
  Future<Map<String, dynamic>> locations(String query);
  Future<Map<String, dynamic>> preferenceTopics();
  Future<Map<String, dynamic>> discover(M3Filters filters, {String? cursor});
  Future<Map<String, dynamic>> listing(String listingId);
  Future<void> save(String listingId);
  Future<void> unsave(String listingId);
  Future<Map<String, dynamic>> saved();
  Future<Map<String, dynamic>> ownerListings();
  Future<Map<String, dynamic>> createListing(M3ListingDraft draft);
  Future<Map<String, dynamic>> updateListing(String id, M3ListingDraft draft);
  Future<Map<String, dynamic>> publishListing(String id);
  Future<Map<String, dynamic>> closeListing(String id);
}

class DiscoveryRepository implements M3DiscoveryDataSource {
  const DiscoveryRepository(this._api);
  final AadhaApiClient _api;

  @override
  Future<Map<String, dynamic>> locations(String query) =>
      _api.get('/v1/locations', query: {'query': query});

  @override
  Future<Map<String, dynamic>> preferenceTopics() =>
      _api.get('/v1/preferences/topics');

  @override
  Future<Map<String, dynamic>> discover(M3Filters filters, {String? cursor}) =>
      _api.get('/v1/discovery', query: _filterQuery(filters, cursor));

  @override
  Future<Map<String, dynamic>> listing(String listingId) =>
      _api.get('/v1/listings/$listingId');

  @override
  Future<void> save(String listingId) async {
    await _api.send('POST', '/v1/listings/$listingId/save');
  }

  @override
  Future<void> unsave(String listingId) async {
    await _api.send('DELETE', '/v1/listings/$listingId/save');
  }

  @override
  Future<Map<String, dynamic>> saved() => _api.get('/v1/me/saved-listings');

  @override
  Future<Map<String, dynamic>> ownerListings() => _api.get('/v1/me/listings');

  @override
  Future<Map<String, dynamic>> createListing(M3ListingDraft draft) =>
      _api.send('POST', '/v1/listings', body: _draftBody(draft));

  @override
  Future<Map<String, dynamic>> updateListing(String id, M3ListingDraft draft) =>
      _api.send(
        'PATCH',
        '/v1/listings/$id',
        body: {
          'revision': draft.revision,
          'availableFrom': _date(draft.availableFrom),
          'description': draft.description,
          'monthlyItems': _costs(draft.monthlyItems),
          'upfrontItems': _costs(draft.upfrontItems),
          'householdPreferences': _preferences(draft.householdPreferences),
        },
      );

  @override
  Future<Map<String, dynamic>> publishListing(String id) =>
      _api.send('POST', '/v1/listings/$id/publish');

  @override
  Future<Map<String, dynamic>> closeListing(String id) =>
      _api.send('POST', '/v1/listings/$id/close');

  static Map<String, String> _filterQuery(M3Filters filters, String? cursor) {
    final query = <String, String>{
      if (filters.city != null) 'city': filters.city!,
      if (filters.stateCode != null) 'stateCode': filters.stateCode!,
      if (filters.locality != null) 'locality': filters.locality!,
      if (filters.roomType != null) 'roomType': filters.roomType!,
      if (filters.monthlyCeilingPaise != null)
        'monthlyCeilingPaise': '${filters.monthlyCeilingPaise}',
      if (filters.upfrontCeilingPaise != null)
        'upfrontCeilingPaise': '${filters.upfrontCeilingPaise}',
      if (filters.moveInFrom != null) 'moveInFrom': _date(filters.moveInFrom!),
      if (filters.moveInTo != null) 'moveInTo': _date(filters.moveInTo!),
    };
    if (cursor != null) query['cursor'] = cursor;
    return query;
  }

  static Map<String, dynamic> _draftBody(M3ListingDraft draft) => {
    'city': draft.city,
    'stateCode': draft.stateCode,
    'locality': draft.locality,
    'roomType': draft.roomType,
    'availableFrom': _date(draft.availableFrom),
    'residents': draft.residents,
    'monthlyItems': _costs(draft.monthlyItems),
    'upfrontItems': _costs(draft.upfrontItems),
    'description': draft.description,
    'householdPreferences': _preferences(draft.householdPreferences),
  };
  static List<Map<String, dynamic>> _costs(List<M3CostInput> values) => values
      .map((value) => {'key': value.key, 'amountPaise': value.amountPaise})
      .toList();
  static List<Map<String, dynamic>> _preferences(List<M3Preference> values) =>
      values
          .map(
            (value) => {
              'topicKey': value.topicKey,
              'doesKey': value.doesKey,
              'acceptsKey': value.acceptsKey,
              'hardLimit': value.hardLimit,
              'note': value.note,
            },
          )
          .toList();
  static String _date(DateTime value) =>
      value.toIso8601String().split('T').first;
}

/// Fictional, in-memory data source. It never creates an HTTP client or reads a token.
class DemoDiscoveryRepository implements M3DiscoveryDataSource {
  DemoDiscoveryRepository() : _listings = _demoListings();
  final List<Map<String, dynamic>> _listings;
  final Set<String> _saved = {'demo_blr_two'};

  @override
  Future<Map<String, dynamic>> locations(String query) async {
    final needle = query.trim().toLowerCase();
    final items = [
      {
        'code': 'blr',
        'city': 'Bengaluru',
        'stateCode': 'IN-KA',
        'localities': ['Whitefield', 'Sarjapur Road'],
        'aliases': ['Bangalore'],
        'pinCodes': ['560066'],
        'assistedReviewAvailable': true,
      },
      {
        'code': 'pune',
        'city': 'Pune',
        'stateCode': 'IN-MH',
        'localities': ['Baner'],
        'aliases': <String>[],
        'pinCodes': ['411045'],
        'assistedReviewAvailable': false,
      },
    ];
    return {
      'items': items
          .where(
            (item) =>
                needle.isEmpty ||
                item.values.join(' ').toLowerCase().contains(needle),
          )
          .toList(),
    };
  }

  @override
  Future<Map<String, dynamic>> preferenceTopics() async => {'items': const []};

  @override
  Future<Map<String, dynamic>> discover(
    M3Filters filters, {
    String? cursor,
  }) async {
    final offset = int.tryParse(cursor ?? '0') ?? 0;
    final values = _listings
        .where(
          (item) =>
              item['status'] == 'live' &&
              (filters.city == null || item['city'] == filters.city),
        )
        .toList();
    final page = values.skip(offset).take(2).toList();
    return {
      'items': page,
      'nextCursor': offset + page.length < values.length
          ? '${offset + page.length}'
          : null,
    };
  }

  @override
  Future<Map<String, dynamic>> listing(String listingId) async =>
      _find(listingId);

  @override
  Future<void> save(String listingId) async {
    final item = _find(listingId);
    if (item['status'] != 'live') throw StateError('listing_unavailable');
    _saved.add(listingId);
  }

  @override
  Future<void> unsave(String listingId) async {
    _saved.remove(listingId);
  }

  @override
  Future<Map<String, dynamic>> saved() async => {
    'items': _listings
        .where(
          (item) => _saved.contains(item['id']) && item['status'] == 'live',
        )
        .toList(),
    'unavailableSavedIds': ['demo_unavailable'],
  };

  @override
  Future<Map<String, dynamic>> ownerListings() async => {
    'items': _listings.where((item) => item['ownerAlias'] == 'You').toList(),
  };

  @override
  Future<Map<String, dynamic>> createListing(M3ListingDraft draft) async {
    final item = _fromDraft(draft, 'demo_owner_${_listings.length}');
    _listings.add(item);
    return item;
  }

  @override
  Future<Map<String, dynamic>> updateListing(
    String id,
    M3ListingDraft draft,
  ) async {
    final item = _find(id)..addAll(_fromDraft(draft, id));
    item['revision'] = (item['revision'] as int? ?? 1) + 1;
    return item;
  }

  @override
  Future<Map<String, dynamic>> publishListing(String id) async {
    final item = _find(id)..['status'] = 'live';
    return item;
  }

  @override
  Future<Map<String, dynamic>> closeListing(String id) async {
    final item = _find(id)..['status'] = 'closed';
    return item;
  }

  Map<String, dynamic> _find(String id) => _listings.firstWhere(
    (item) => item['id'] == id,
    orElse: () => throw StateError('listing_unavailable'),
  );
  static Map<String, dynamic> _fromDraft(M3ListingDraft draft, String id) => {
    'id': id,
    'revision': draft.revision ?? 1,
    'status': draft.stage == M3ListingStage.live ? 'live' : 'draft',
    'locality': draft.locality,
    'city': draft.city,
    'stateCode': draft.stateCode,
    'roomType': draft.roomType,
    'availableFrom': _date(draft.availableFrom),
    'residents': draft.residents,
    'monthlyItems': draft.monthlyItems
        .map((value) => {'key': value.key, 'amountPaise': value.amountPaise})
        .toList(),
    'upfrontItems': draft.upfrontItems
        .map((value) => {'key': value.key, 'amountPaise': value.amountPaise})
        .toList(),
    'monthlyPaise': _total(draft.monthlyItems),
    'moveInPaise': _total(draft.upfrontItems),
    'ownerAlias': 'You',
    'matchStatus': 'eligible',
    'matchReasons': <String>[],
    'description': draft.description,
  };
  static String _date(DateTime value) =>
      value.toIso8601String().split('T').first;
  static int? _total(List<M3CostInput> values) =>
      values.any((value) => value.amountPaise == null)
      ? null
      : values.fold<int>(0, (sum, value) => sum + value.amountPaise!);
  static List<Map<String, dynamic>> _demoListings() => [
    {
      'id': 'demo_blr_one',
      'revision': 1,
      'status': 'live',
      'locality': 'Whitefield',
      'city': 'Bengaluru',
      'stateCode': 'IN-KA',
      'roomType': 'private_room',
      'availableFrom': '2027-06-10',
      'residents': 2,
      'monthlyItems': [
        {'key': 'rent', 'amountPaise': 1800000},
      ],
      'upfrontItems': [
        {'key': 'deposit', 'amountPaise': 3600000},
      ],
      'monthlyPaise': 1800000,
      'moveInPaise': 3600000,
      'ownerAlias': 'Ananya',
      'matchStatus': 'eligible',
      'matchReasons': ['sleep: aligned'],
      'description': 'A sunny room near Whitefield.',
    },
    {
      'id': 'demo_blr_two',
      'revision': 1,
      'status': 'live',
      'locality': 'Sarjapur Road',
      'city': 'Bengaluru',
      'stateCode': 'IN-KA',
      'roomType': 'shared_room',
      'availableFrom': '2027-07-01',
      'residents': 3,
      'monthlyItems': [
        {'key': 'rent', 'amountPaise': null},
      ],
      'upfrontItems': [
        {'key': 'deposit', 'amountPaise': 3000000},
      ],
      'monthlyPaise': null,
      'moveInPaise': 3000000,
      'ownerAlias': 'Ravi',
      'matchStatus': 'needs_details',
      'matchReasons': ['noise: discuss'],
      'description': 'Monthly amount is still being confirmed.',
    },
    {
      'id': 'demo_pune_one',
      'revision': 1,
      'status': 'live',
      'locality': 'Baner',
      'city': 'Pune',
      'stateCode': 'IN-MH',
      'roomType': 'entire_flat',
      'availableFrom': '2027-08-01',
      'residents': 2,
      'monthlyItems': [
        {'key': 'rent', 'amountPaise': 2200000},
      ],
      'upfrontItems': [
        {'key': 'deposit', 'amountPaise': 4400000},
      ],
      'monthlyPaise': 2200000,
      'moveInPaise': 4400000,
      'ownerAlias': 'Dev',
      'matchStatus': 'eligible',
      'matchReasons': [],
      'description': 'Two-bedroom flat.',
    },
  ];
}
