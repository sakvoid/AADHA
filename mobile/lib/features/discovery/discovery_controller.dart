import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_living/core/api/api_failure.dart';
import 'package:shared_living/contracts/m3_discovery.dart';

import '../room/room_providers.dart';
import 'discovery_repository.dart';

final discoveryDataSourceProvider = Provider<M3DiscoveryDataSource>((ref) {
  final config = ref.watch(appConfigProvider);
  return config.demoEnabled
      ? DemoDiscoveryRepository()
      : DiscoveryRepository(ref.watch(apiClientProvider));
});

final discoveryControllerProvider =
    StateNotifierProvider<DiscoveryController, M3UiState>(
      (ref) => DiscoveryController(ref.watch(discoveryDataSourceProvider)),
    );

class DiscoveryController extends StateNotifier<M3UiState> {
  DiscoveryController(this._data)
    : super(const M3UiState(page: M3Page.discover, status: M3Status.loading));
  final M3DiscoveryDataSource _data;
  Timer? _searchDebounce;
  int _searchGeneration = 0;
  M3Filters _lastFilters = const M3Filters();

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }

  Future<void> load({
    M3Filters filters = const M3Filters(),
    bool retain = false,
  }) async {
    _lastFilters = filters;
    final old = state;
    state = M3UiState(
      page: M3Page.discover,
      status: M3Status.loading,
      filters: filters,
      listings: retain ? old.listings : const [],
      savedListings: old.savedListings,
      unavailableSavedIds: old.unavailableSavedIds,
    );
    try {
      final response = await _data.discover(filters);
      final items = _cards(response['items']);
      state = M3UiState(
        page: M3Page.discover,
        status: items.isEmpty ? M3Status.empty : M3Status.ready,
        filters: filters,
        listings: items,
        savedListings: old.savedListings,
        nextCursor: response['nextCursor'] as String?,
        unavailableSavedIds: old.unavailableSavedIds,
      );
    } on ApiFailure catch (error) {
      state = M3UiState(
        page: M3Page.discover,
        status: error.statusCode == 401
            ? M3Status.unavailable
            : M3Status.offline,
        filters: filters,
        listings: old.listings,
        savedListings: old.savedListings,
        feedback: error.code,
        errorCode: error.code,
        unavailableSavedIds: old.unavailableSavedIds,
      );
    } catch (_) {
      state = M3UiState(
        page: M3Page.discover,
        status: M3Status.offline,
        filters: filters,
        listings: old.listings,
        savedListings: old.savedListings,
        feedback: 'Could not load rooms. Try again.',
        unavailableSavedIds: old.unavailableSavedIds,
      );
    }
  }

  void searchDestinations(String query) {
    final generation = ++_searchGeneration;
    _searchDebounce?.cancel();
    if (query.trim().isEmpty) {
      state = M3UiState(
        page: state.page,
        status: state.status,
        locations: const [],
        listings: state.listings,
        savedListings: state.savedListings,
        filters: state.filters,
        nextCursor: state.nextCursor,
        unavailableSavedIds: state.unavailableSavedIds,
      );
      return;
    }
    state = M3UiState(
      page: state.page,
      status: state.status,
      locations: state.locations,
      listings: state.listings,
      savedListings: state.savedListings,
      filters: state.filters,
      nextCursor: state.nextCursor,
      searchingLocations: true,
      unavailableSavedIds: state.unavailableSavedIds,
    );
    _searchDebounce = Timer(const Duration(milliseconds: 250), () async {
      try {
        final response = await _data.locations(query);
        if (generation != _searchGeneration) return;
        state = M3UiState(
          page: state.page,
          status: state.status,
          locations: _locations(response['items']),
          listings: state.listings,
          savedListings: state.savedListings,
          filters: state.filters,
          nextCursor: state.nextCursor,
          unavailableSavedIds: state.unavailableSavedIds,
        );
      } catch (_) {
        if (generation == _searchGeneration) {
          state = M3UiState(
            page: state.page,
            status: M3Status.offline,
            locations: state.locations,
            listings: state.listings,
            savedListings: state.savedListings,
            filters: state.filters,
            nextCursor: state.nextCursor,
            searchingLocations: false,
            feedback: 'Could not search destinations.',
            unavailableSavedIds: state.unavailableSavedIds,
          );
        }
      }
    });
  }

  Future<void> loadMore() async {
    final cursor = state.nextCursor;
    if (cursor == null || state.loadingMore) return;
    state = M3UiState(
      page: state.page,
      status: state.status,
      locations: state.locations,
      listings: state.listings,
      savedListings: state.savedListings,
      filters: state.filters,
      nextCursor: cursor,
      loadingMore: true,
      unavailableSavedIds: state.unavailableSavedIds,
    );
    try {
      final response = await _data.discover(_lastFilters, cursor: cursor);
      final merged = <String, M3ListingCard>{
        for (final item in state.listings) item.id: item,
        for (final item in _cards(response['items'])) item.id: item,
      };
      state = M3UiState(
        page: M3Page.discover,
        status: merged.isEmpty ? M3Status.empty : M3Status.ready,
        filters: _lastFilters,
        listings: merged.values.toList(),
        savedListings: state.savedListings,
        nextCursor: response['nextCursor'] as String?,
        unavailableSavedIds: state.unavailableSavedIds,
      );
    } catch (_) {
      state = M3UiState(
        page: state.page,
        status: state.status,
        filters: state.filters,
        listings: state.listings,
        savedListings: state.savedListings,
        nextCursor: state.nextCursor,
        feedback: 'Could not load more rooms.',
        unavailableSavedIds: state.unavailableSavedIds,
      );
    }
  }

  Future<void> refreshSaved() async {
    try {
      final response = await _data.saved();
      state = M3UiState(
        page: M3Page.saved,
        status: M3Status.ready,
        filters: state.filters,
        listings: state.listings,
        savedListings: _cards(response['items']),
        unavailableSavedIds:
            (response['unavailableSavedIds'] as List<dynamic>? ?? const [])
                .cast<String>(),
      );
    } catch (_) {
      state = M3UiState(
        page: M3Page.saved,
        status: M3Status.offline,
        filters: state.filters,
        listings: state.listings,
        savedListings: state.savedListings,
        unavailableSavedIds: state.unavailableSavedIds,
        feedback: 'Saved rooms are unavailable.',
      );
    }
  }

  Future<void> saveListing(String id) async {
    if (state.savingIds.contains(id)) return;
    final saving = {...state.savingIds, id};
    state = M3UiState(
      page: state.page,
      status: state.status,
      filters: state.filters,
      listings: state.listings,
      savedListings: [
        ...state.savedListings,
        ...state.listings.where((item) => item.id == id),
      ],
      nextCursor: state.nextCursor,
      savingIds: saving,
      unavailableSavedIds: state.unavailableSavedIds,
    );
    try {
      await _data.save(id);
      state = M3UiState(
        page: state.page,
        status: state.status,
        filters: state.filters,
        listings: state.listings,
        savedListings: state.savedListings,
        nextCursor: state.nextCursor,
        unavailableSavedIds: state.unavailableSavedIds,
      );
    } catch (error) {
      state = M3UiState(
        page: state.page,
        status: M3Status.unavailable,
        filters: state.filters,
        listings: state.listings,
        savedListings: state.savedListings
            .where((item) => item.id != id)
            .toList(),
        nextCursor: state.nextCursor,
        feedback: error is ApiFailure
            ? error.code
            : 'Could not save this room.',
        errorCode: error is ApiFailure ? error.code : 'save_failed',
        unavailableSavedIds: state.unavailableSavedIds,
      );
    }
  }

  Future<void> unsaveListing(String id) async {
    final old = state.savedListings;
    state = M3UiState(
      page: state.page,
      status: state.status,
      filters: state.filters,
      listings: state.listings,
      savedListings: old.where((item) => item.id != id).toList(),
      nextCursor: state.nextCursor,
      unavailableSavedIds: state.unavailableSavedIds
          .where((value) => value != id)
          .toList(),
    );
    try {
      await _data.unsave(id);
    } catch (error) {
      state = M3UiState(
        page: state.page,
        status: M3Status.offline,
        filters: state.filters,
        listings: state.listings,
        savedListings: old,
        nextCursor: state.nextCursor,
        feedback: error is ApiFailure
            ? error.code
            : 'Could not remove this room.',
        unavailableSavedIds: state.unavailableSavedIds,
      );
    }
  }

  List<M3LocationChoice> _locations(
    dynamic raw,
  ) => (raw as List<dynamic>? ?? const []).map((value) {
    final item = value as Map<String, dynamic>;
    return M3LocationChoice(
      code: item['code'] as String,
      city: item['city'] as String,
      stateCode: item['stateCode'] as String,
      localities: (item['localities'] as List<dynamic>? ?? const [])
          .cast<String>(),
      aliases: (item['aliases'] as List<dynamic>? ?? const []).cast<String>(),
      pinCodes: (item['pinCodes'] as List<dynamic>? ?? const []).cast<String>(),
      assistedReviewAvailable:
          item['assistedReviewAvailable'] as bool? ?? false,
    );
  }).toList();
  List<M3ListingCard> _cards(dynamic raw) =>
      (raw as List<dynamic>? ?? const []).map((value) {
        final json = value as Map<String, dynamic>;
        List<Map<String, Object?>> costs(String key) =>
            (json[key] as List<dynamic>? ?? const [])
                .map((value) => Map<String, Object?>.from(value as Map))
                .toList();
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
          matchReasons: (json['matchReasons'] as List<dynamic>? ?? const [])
              .cast<String>(),
          description: json['description'] as String?,
          revision: json['revision'] as int?,
          status: json['status'] as String? ?? 'live',
          canEdit: json['canEdit'] as bool? ?? false,
        );
      }).toList();
}
