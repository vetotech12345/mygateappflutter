import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/core/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('release builds without APP_ENV are production', () {
      expect(AppConfig.parseEnvironment('', isReleaseBuild: true), AppEnvironment.prod);
      expect(AppConfig.parseEnvironment('', isReleaseBuild: false), AppEnvironment.dev);
    });

    test('unknown environment names fail safe to production', () {
      expect(AppConfig.parseEnvironment('qa-typo', isReleaseBuild: false), AppEnvironment.prod);
      expect(AppConfig.parseEnvironment('STAGING', isReleaseBuild: true), AppEnvironment.staging);
    });

    test('mock data can never be enabled in production', () {
      expect(AppConfig.resolveUseMock(requested: true, environment: AppEnvironment.prod), isFalse);
      expect(AppConfig.resolveUseMock(requested: true, environment: AppEnvironment.dev), isTrue);
      expect(AppConfig.resolveUseMock(requested: false, environment: AppEnvironment.dev), isFalse);

      const config = AppConfig(
        environment: AppEnvironment.dev,
        apiBaseUrl: 'x',
        useMockData: true,
        enablePushNotifications: false,
      );
      expect(config.copyWith(environment: AppEnvironment.prod).useMockData, isFalse);
    });
  });
}
