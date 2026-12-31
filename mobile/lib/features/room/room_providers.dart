import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_living/contracts/room_api.dart';
import 'package:shared_living/contracts/room_ui.dart';
import 'package:shared_living/core/sharing/share_adapter.dart';

import 'demo_room_api.dart';
import 'room_controller.dart';

final roomApiProvider = Provider<RoomApi>((ref) => DemoRoomApi());
final shareAdapterProvider = Provider<ShareAdapter>((ref) => NoopShareAdapter());

final roomControllerProvider =
    StateNotifierProvider.autoDispose<RoomController, RoomUi>((ref) {
  return RoomController(
    api: ref.watch(roomApiProvider),
    shareAdapter: ref.watch(shareAdapterProvider),
  );
});
