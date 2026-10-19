import 'package:flutter_test/flutter_test.dart';
import 'package:smart_swatcher/config/app_environment.dart';

void main() {
  test('production build targets the Smart Swatcher deployment', () {
    if (AppEnvironment.name != 'production') {
      expect(AppEnvironment.name, 'development');
      return;
    }

    expect(AppEnvironment.apiBaseUrl, 'https://api.smartswatcher.com');
    expect(AppEnvironment.uploadBaseUrl, 'https://api.smartswatcher.com');
    expect(AppEnvironment.mediaBaseUrl, 'https://api.smartswatcher.com');
    expect(AppEnvironment.websocketBaseUrl, 'wss://api.smartswatcher.com');
    expect(AppEnvironment.validate, returnsNormally);
  });
}
