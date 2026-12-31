import 'package:flutter_test/flutter_test.dart';
import 'package:shared_living/contracts/m3_discovery.dart';
import 'package:shared_living/core/api/api_failure.dart';
import 'package:shared_living/features/discovery/discovery_controller.dart';
import 'package:shared_living/features/discovery/discovery_repository.dart';

void main() {
  test('profile intents round-trip explicit FastAPI wire values', () {
    for (final intent in M3Intent.values) {
      expect(M3IntentWire.fromWire(intent.wireName), intent);
    }
  });

  test(
    'demo discovery works without HTTP and keeps listing IDs distinct',
    () async {
      final repository = DemoDiscoveryRepository();
      final controller = DiscoveryController(repository);
      await controller.load(filters: const M3Filters(city: 'Bengaluru'));
      expect(controller.state.listings.map((item) => item.id).toSet(), {
        'demo_blr_one',
        'demo_blr_two',
      });
      final first = await repository.listing('demo_blr_one');
      final second = await repository.listing('demo_blr_two');
      expect(first['locality'], isNot(second['locality']));
      controller.dispose();
    },
  );

  test(
    'demo cursor paging deduplicates and preserves unavailable saved IDs',
    () async {
      final repository = DemoDiscoveryRepository();
      final controller = DiscoveryController(repository);
      await controller.load();
      expect(controller.state.listings, hasLength(2));
      await controller.loadMore();
      expect(
        controller.state.listings.map((item) => item.id),
        contains('demo_pune_one'),
      );
      await controller.refreshSaved();
      expect(
        controller.state.unavailableSavedIds,
        contains('demo_unavailable'),
      );
      controller.dispose();
    },
  );

  test(
    'save failure rolls back the optimistic card and exposes a safe error',
    () async {
      final controller = DiscoveryController(_FailingSaveRepository());
      await controller.load();
      await controller.saveListing('demo_blr_one');
      expect(controller.state.savedListings, isEmpty);
      expect(controller.state.errorCode, 'unavailable');
      controller.dispose();
    },
  );
}

class _FailingSaveRepository extends DemoDiscoveryRepository {
  @override
  Future<void> save(String listingId) =>
      Future<void>.error(const ApiFailure(503, 'unavailable'));
}
