import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_living/contracts/room_ui.dart';
import 'package:shared_living/core/routing/app_router.dart';

import 'room_providers.dart';
import 'package:shared_living/presentation/room/room_screen.dart';

class RoomRoute extends ConsumerStatefulWidget {
  const RoomRoute({super.key});

  @override
  ConsumerState<RoomRoute> createState() => _RoomRouteState();
}

class _RoomRouteState extends ConsumerState<RoomRoute> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(ref.read(roomControllerProvider.notifier).load());
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(roomControllerProvider);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) ref.read(roomControllerProvider.notifier).back();
      },
      child: RoomScreen(
        state: state,
        onAction: (action) {
          final controller = ref.read(roomControllerProvider.notifier);
          switch (action) {
            case RoomAction.back:
              controller.back();
            case RoomAction.openCosts:
              controller.openCosts();
            case RoomAction.reviewInvite:
              controller.reviewInvite();
            case RoomAction.shareInvite:
              unawaited(controller.shareInvite());
            case RoomAction.openTuesday:
              Navigator.of(context).pushNamed(
                AppRoutes.tuesday,
                arguments: const {'roomId': 'room_pune_01'},
              );
            case RoomAction.retry:
              unawaited(controller.load());
          }
        },
      ),
    );
  }
}
