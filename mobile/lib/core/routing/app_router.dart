import 'package:flutter/material.dart';

import 'package:shared_living/features/room/room_route.dart';
import 'package:shared_living/features/shared/feature_placeholder.dart';

abstract final class AppRoutes {
  static const room = '/room';
  static const discover = '/discover';
  static const saved = '/saved';
  static const profile = '/profile';
  static const tuesday = '/tuesday';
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
      case AppRoutes.discover:
        return MaterialPageRoute<void>(
          builder: (_) => const FeaturePlaceholder(
            title: 'Discover',
            message: 'Discovery is connected to the M3 API. The reviewed presentation will be integrated next.',
          ),
        );
      case AppRoutes.saved:
        return MaterialPageRoute<void>(
          builder: (_) => const FeaturePlaceholder(
            title: 'Saved rooms',
            message: 'Saved rooms are connected to the M3 API. The reviewed presentation will be integrated next.',
          ),
        );
      case AppRoutes.profile:
        return MaterialPageRoute<void>(
          builder: (_) => const FeaturePlaceholder(
            title: 'Me',
            message: 'Profile and preferences are connected to the M3 API. The reviewed presentation will be integrated next.',
          ),
        );
      case AppRoutes.tuesday:
        return MaterialPageRoute<void>(
          builder: (_) => const FeaturePlaceholder(
            title: 'Tuesday Test',
            message: 'The M2 controller is connected to the API. The reviewed presentation will be integrated next.',
          ),
        );
      default:
        return MaterialPageRoute<void>(builder: (_) => const RoomRoute());
    }
  }
}
