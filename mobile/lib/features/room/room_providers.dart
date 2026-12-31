import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_living/core/api/api_client.dart';
import 'package:shared_living/core/api/http_room_api.dart';
import 'package:shared_living/core/config/app_config.dart';
import 'package:shared_living/contracts/room_api.dart';
import 'package:shared_living/contracts/room_ui.dart';
import 'package:shared_living/core/sharing/share_adapter.dart';

import 'demo_room_api.dart';
import 'room_controller.dart';

final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);

final sessionTokenProvider = StateProvider<String?>((ref) => null);
final sessionExpiryProvider = StateProvider<DateTime?>((ref) => null);

final apiClientProvider = Provider<AadhaApiClient>((ref) {
  final config = ref.watch(appConfigProvider);
  return AadhaApiClient(
    baseUri: config.baseUri,
    tokenProvider: () => ref.read(sessionTokenProvider),
  );
});

final roomApiProvider = Provider<RoomApi>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.demoEnabled) return DemoRoomApi();
  return HttpRoomApi(
    baseUri: config.baseUri,
    tokenProvider: () => ref.read(sessionTokenProvider),
  );
});

final shareAdapterProvider = Provider<ShareAdapter>((ref) {
  final config = ref.watch(appConfigProvider);
  return config.demoEnabled ? NoopShareAdapter() : PlatformShareAdapter();
});

final roomControllerProvider =
    StateNotifierProvider.autoDispose<RoomController, RoomUi>((ref) {
      return RoomController(
        api: ref.watch(roomApiProvider),
        shareAdapter: ref.watch(shareAdapterProvider),
      );
    });
