import 'package:flutter/material.dart';

import 'package:shared_living/features/room/room_route.dart';

abstract final class AppRoutes {
  static const room = '/room';
}

abstract final class AppRouter {
  static Route<void> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.room:
      case '/':
        return MaterialPageRoute<void>(
          settings: const RouteSettings(name: AppRoutes.room),
          builder: (_) => const RoomRoute(),
        );
      default:
        return MaterialPageRoute<void>(builder: (_) => const RoomRoute());
    }
  }
}
