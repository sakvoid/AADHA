import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_living/contracts/m3_discovery.dart';

import '../room/room_providers.dart';
import 'discovery_repository.dart';

final discoveryRepositoryProvider = Provider<DiscoveryRepository>((ref) {
  return DiscoveryRepository(ref.watch(apiClientProvider));
});

final discoveryControllerProvider =
    StateNotifierProvider<DiscoveryController, M3UiState>((ref) {
  return DiscoveryController(ref);
});

class DiscoveryController extends StateNotifier<M3UiState> {
  DiscoveryController(this._ref)
      : super(const M3UiState(page: M3Page.discover, status: M3Status.loading));

  final Ref _ref;

  Future<void> load({M3Filters filters = const M3Filters(), String? cursor}) async {
    state = M3UiState(page: M3Page.discover, status: M3Status.loading, filters: filters);
    try {
      final response = await _ref.read(discoveryRepositoryProvider).discover(filters, cursor: cursor);
      final items = _cards(response['items'] as List<dynamic>? ?? const []);
      state = M3UiState(
        page: M3Page.discover,
        status: items.isEmpty ? M3Status.empty : M3Status.ready,
        filters: filters,
        listings: items,
        nextCursor: response['nextCursor'] as String?,
      );
    } catch (_) {
      state = M3UiState(
        page: M3Page.discover,
        status: M3Status.offline,
        filters: filters,
        feedback: 'Could not load rooms. Try again.',
      );
    }
  }

  Future<void> saveListing(String listingId) async {
    await _ref.read(discoveryRepositoryProvider).save(listingId);
  }

  Future<void> unsaveListing(String listingId) async {
    await _ref.read(discoveryRepositoryProvider).unsave(listingId);
  }

  List<M3ListingCard> _cards(List<dynamic> items) {
    return items.map((item) {
      final json = item as Map<String, dynamic>;
      List<Map<String, Object?>> costs(String key) => (json[key] as List<dynamic>? ?? const [])
          .map((value) => Map<String, Object?>.from(value as Map))
          .toList(growable: false);
      return M3ListingCard(
        id: json['id'] as String,
        locality: json['locality'] as String,
        city: json['city'] as String,
        stateCode: json['stateCode'] as String,
        roomType: json['roomType'] as String,
        availableFrom: DateTime.parse(json['availableFrom'] as String),
        residents: json['residents'] as int,
        monthlyPaise: json['monthlyPaise'] as int?,
        moveInPaise: json['moveInPaise'] as int?,
        monthlyItems: costs('monthlyItems'),
        upfrontItems: costs('upfrontItems'),
        ownerAlias: json['ownerAlias'] as String? ?? 'Resident',
        matchStatus: json['matchStatus'] as String? ?? 'eligible',
        matchReasons: (json['matchReasons'] as List<dynamic>? ?? const []).cast<String>(),
        description: json['description'] as String?,
      );
    }).toList(growable: false);
  }
}
