import 'package:flutter/foundation.dart';

class AppConfig {
  const AppConfig({required this.apiBaseUrl, required this.demoEnabled});

  factory AppConfig.fromEnvironment() {
    return AppConfig(
      apiBaseUrl: const String.fromEnvironment(
        'AADHA_API_BASE_URL',
        defaultValue: 'http://10.0.2.2:8000',
      ),
      demoEnabled: !kReleaseMode && const bool.fromEnvironment(
        'AADHA_DEMO',
        defaultValue: true,
      ),
    );
  }

  final String apiBaseUrl;
  final bool demoEnabled;

  Uri get baseUri => Uri.parse(apiBaseUrl);
}
