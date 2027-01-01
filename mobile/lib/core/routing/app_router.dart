import 'package:flutter/material.dart';

import 'package:shared_living/features/room/room_route.dart';
import 'package:shared_living/features/shared/feature_placeholder.dart';
import 'package:shared_living/features/tuesday/tuesday_route.dart';
import 'package:shared_living/features/journey/journey_route.dart';

abstract final class AppRoutes {
  static const journey = '/journey';
  static const room = '/room';
  static const discover = '/discover';
  static const saved = '/saved';
  static const profile = '/profile';
  static const tuesday = '/tuesday';
}

abstract final class AppRouter {
  static Route<void> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.journey:
      case '/':
        return MaterialPageRoute<void>(builder: (_) => const JourneyRoute());
      case AppRoutes.room:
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
          settings: settings,
          builder: (_) {
            final arguments = settings.arguments;
            final map = arguments is Map<String, String> ? arguments : const <String, String>{};
            return TuesdayRoute(
              roomId: map['roomId'] ?? 'room_pune_01',
              roundId: map['roundId'],
            );
          },
        );
      default:
        return MaterialPageRoute<void>(builder: (_) => const RoomRoute());
    }
  }
}
