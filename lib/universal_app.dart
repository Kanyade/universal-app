import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// A mixin representing an app available in a store with a store link.
/// Used to provide a common interface for different app store classes.
mixin HasStoreLink {
  /// The URI link to the app in the respective store.
  Uri get storeLink;
}

/// A class representing a universal app that can be opened in different app stores
/// based on the platform and configuration provided.
@immutable
class UniversalApp {
  const UniversalApp({
    this.appleAppId,
    this.appleAppCountry,
    this.androidPackageName,
    this.huaweiAppId,
    this.windowsProductId,
    this.determineAndroidStore,
    this.fallbackFunction,
  });

  /// The Apple App Store ID of the app.
  final String? appleAppId;

  /// The country code for the Apple App Store.
  final String? appleAppCountry;

  /// The Android package name of the app.
  final String? androidPackageName;

  /// The Huawei App Gallery ID of the app.
  final String? huaweiAppId;

  /// The Microsoft Store product ID of the app.
  final String? windowsProductId;

  /// A function to determine which Android store to use (Play Store or Huawei App Gallery or your custom ones).
  final Future<HasStoreLink> Function(
    PlayStoreApp? playStore,
    HuaweiAppGalleryApp? huaweiApp,
  )?
  determineAndroidStore;

  /// A fallback function that is called when the platform is not supported or no store is configured for it.
  final HasStoreLink? Function(
    AppStoreApp? appStore,
    PlayStoreApp? playStore,
    HuaweiAppGalleryApp? huaweiApp,
    MicrosoftStoreApp? windowsApp,
  )?
  fallbackFunction;

  /// Opens the app in the appropriate store based on the platform and configuration.
  /// Returns true if the store link was successfully launched, false otherwise.
  /// Throws [UnsupportedError] if the platform is not supported and no fallback is provided.
  Future<bool> open() async {
    final appStoreApp = appleAppId != null && appleAppCountry != null
        ? AppStoreApp(appId: appleAppId!, country: appleAppCountry!)
        : null;
    final playStoreApp = androidPackageName != null ? PlayStoreApp(packageName: androidPackageName!) : null;
    final huaweiApp = huaweiAppId != null ? HuaweiAppGalleryApp(appId: huaweiAppId!) : null;
    final windowsApp = windowsProductId != null ? MicrosoftStoreApp(productId: windowsProductId!) : null;

    if (!kIsWeb) {
      if (appStoreApp != null && (Platform.isIOS || Platform.isMacOS)) {
        return launchUrl(appStoreApp.storeLink);
      } else if (Platform.isAndroid) {
        if (determineAndroidStore != null) {
          final androidStore = await determineAndroidStore!(playStoreApp, huaweiApp);
          return launchUrl(androidStore.storeLink);
        }
        if (playStoreApp != null) return launchUrl(playStoreApp.storeLink);
      } else if (Platform.isWindows && windowsApp != null) {
        return launchUrl(windowsApp.storeLink);
      }
    }
    if (fallbackFunction != null) {
      final fallbackStore = fallbackFunction!(appStoreApp, playStoreApp, huaweiApp, windowsApp);

      if (fallbackStore != null) {
        return launchUrl(fallbackStore.storeLink);
      } else {
        return false;
      }
    }

    throw UnsupportedError('Platform not supported');
  }
}

/// Represents an app available in the Apple App Store.
@immutable
class AppStoreApp with HasStoreLink {
  const AppStoreApp({
    this.country = 'us',
    required this.appId,
  });

  /// The country code for the Apple App Store.
  final String country;

  /// The Apple App Store ID of the app.
  final String appId;

  @override
  Uri get storeLink => !kIsWeb && (Platform.isIOS || Platform.isMacOS)
      ? Uri.parse(
          'itms-apps://itunes.apple.com'
          '/app/apple-store/id$appId',
        )
      : Uri.parse(
          'https://apps.apple.com'
          '/$country/app/id$appId',
        );
}

/// Represents an app available in the Google Play Store.
@immutable
class PlayStoreApp with HasStoreLink {
  const PlayStoreApp({required this.packageName});

  /// The Android package name of the app.
  final String packageName;

  @override
  Uri get storeLink => !kIsWeb && Platform.isAndroid
      ? Uri.parse('market://details?id=$packageName')
      : Uri.parse(
          'https://play.google.com/store'
          '/apps/details?id=$packageName',
        );
}

/// Represents an app available in the Huawei App Gallery.
@immutable
class HuaweiAppGalleryApp with HasStoreLink {
  const HuaweiAppGalleryApp({required this.appId});

  /// The Huawei App Gallery ID of the app.
  final String appId;

  @override
  Uri get storeLink => !kIsWeb && Platform.isAndroid
      ? Uri.parse('appmarket://details?id=$appId')
      : Uri.parse(
          'https://appgallery.huawei.com'
          '/app/C$appId',
        );
}

/// Represents an app available in the Microsoft Store.
@immutable
class MicrosoftStoreApp with HasStoreLink {
  const MicrosoftStoreApp({required this.productId});

  /// The Microsoft Store product ID of the app.
  final String productId;

  @override
  Uri get storeLink => !kIsWeb && Platform.isWindows
      ? Uri.parse('ms-windows-store://pdp/?ProductId=$productId')
      : Uri.parse(
          'https://www.microsoft.com/store'
          '/productId/$productId',
        );
}
