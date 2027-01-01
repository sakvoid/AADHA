import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/routing/app_router.dart';
import 'presentation/theme/aadha_theme.dart';

void main() => runApp(const ProviderScope(child: AadhaApp()));

class AadhaApp extends StatelessWidget {
  const AadhaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rooms & flatmates',
      theme: AadhaTheme.light(),
      darkTheme: AadhaTheme.dark(),
      themeMode: ThemeMode.system,
      onGenerateRoute: AppRouter.onGenerateRoute,
      initialRoute: AppRoutes.journey,
    );
  }
}
