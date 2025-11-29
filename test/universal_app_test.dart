import 'package:flutter_test/flutter_test.dart';
import 'package:universal_app/universal_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('AppStoreApp', () {
    test('creates instance with required appId', () {
      const app = AppStoreApp(appId: '123456789');
      expect(app.appId, '123456789');
      expect(app.country, 'us');
    });

    test('creates instance with custom country', () {
      const app = AppStoreApp(appId: '123456789', country: 'de');
      expect(app.appId, '123456789');
      expect(app.country, 'de');
    });

    test('storeLink returns correct URL format', () {
      const app = AppStoreApp(appId: '123456789');
      final uri = app.storeLink;

      expect(uri.toString(), contains('123456789'));

      expect(
        uri.scheme == 'https' || uri.scheme == 'itms-apps',
        isTrue,
        reason: 'Should use either web (https) or native (itms-apps) scheme',
      );
    });
  });

  group('PlayStoreApp', () {
    test('creates instance with required packageName', () {
      const app = PlayStoreApp(packageName: 'com.example.app');
      expect(app.packageName, 'com.example.app');
    });

    test('storeLink returns correct URL format', () {
      const app = PlayStoreApp(packageName: 'com.example.myapp');
      final uri = app.storeLink;

      expect(uri.toString(), contains('com.example.myapp'));

      expect(
        uri.scheme == 'https' || uri.scheme == 'market',
        isTrue,
        reason: 'Should use either web (https) or native (market) scheme',
      );
    });
  });

  group('UniversalApp', () {
    test('creates instance with optional fallback function', () {
      HasStoreLink? fallback(
        AppStoreApp? appStore,
        PlayStoreApp? playStore,
        HuaweiAppGalleryApp? huaweiApp,
        MicrosoftStoreApp? windowsApp,
      ) {
        // Custom fallback logic
        return null;
      }

      final app = UniversalApp(
        appleAppId: '123456789',
        appleAppCountry: 'us',
        androidPackageName: 'com.example.app',
        huaweiAppId: '987654321',
        windowsProductId: '11111111',
        fallbackFunction: fallback,
      );

      expect(app.appleAppId, '123456789');
      expect(app.appleAppCountry, 'us');
      expect(app.androidPackageName, 'com.example.app');
      expect(app.huaweiAppId, '987654321');
      expect(app.windowsProductId, '11111111');

      expect(app.fallbackFunction, isNotNull);
      expect(app.fallbackFunction, equals(fallback));
    });

    test('determineAndroidStore returns correct store', () async {
      Future<HasStoreLink> determineStore(
        PlayStoreApp? playStore,
        HuaweiAppGalleryApp? huaweiApp,
      ) async {
        // Return Huawei if available, otherwise Play Store
        return huaweiApp ?? playStore!;
      }

      final app = UniversalApp(
        androidPackageName: 'com.example.app',
        huaweiAppId: '987654321',
        determineAndroidStore: determineStore,
      );

      final playStore = PlayStoreApp(packageName: 'com.example.app');
      final huaweiApp = HuaweiAppGalleryApp(appId: '987654321');

      final result = await app.determineAndroidStore!(playStore, huaweiApp);
      expect(result, isA<HuaweiAppGalleryApp>());
      expect(result.storeLink.toString(), contains('987654321'));
    });

    test('determineAndroidStore falls back to Play Store when Huawei not available', () async {
      Future<HasStoreLink> determineStore(
        PlayStoreApp? playStore,
        HuaweiAppGalleryApp? huaweiApp,
      ) async {
        return huaweiApp ?? playStore!;
      }

      final app = UniversalApp(
        androidPackageName: 'com.example.app',
        determineAndroidStore: determineStore,
      );

      final playStore = PlayStoreApp(packageName: 'com.example.app');

      final result = await app.determineAndroidStore!(playStore, null);
      expect(result, isA<PlayStoreApp>());
      expect(result.storeLink.toString(), contains('com.example.app'));
    });
  });
}
