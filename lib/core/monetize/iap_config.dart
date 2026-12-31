import 'package:flutter/foundation.dart';

/// What this app sells: Pro, as weekly, monthly, yearly or lifetime,
/// with yearly/lifetime discount products for the welcome offer.
/// Free keeps unlimited logging, every guide page and every source;
/// Pro removes the ads and adds the appointment sheet.
///
/// The RevenueCat key arrives at build time (`RC_ANDROID_KEY` / `RC_IOS_KEY`).
/// No key here: an empty key leaves billing unconfigured, which fails closed —
/// the app runs, the ads are the only difference, and the paywall says so
/// instead of inventing a price.
class IapConfig {
  IapConfig._();

  static const String entitlementId = 'pro';
  static const String defaultOfferingId = 'default';

  /// Fleet naming: `pro_lifetime` on Google Play, the same id behind the bundle
  /// prefix on the App Store. Billing matches either shape.
  static const String weekly = 'pro_weekly';
  static const String monthly = 'pro_monthly';
  static const String yearly = 'pro_yearly';
  static const String lifetime = 'pro_lifetime';
  static const String yearlyDiscount = 'pro_yearly_discount';
  static const String lifetimeDiscount = 'pro_lifetime_discount';
  static const List<String> productIds = [weekly, monthly, yearly, lifetime];
  static const List<String> discountProductIds = [
    yearlyDiscount,
    lifetimeDiscount,
  ];

  static const String _androidKey = String.fromEnvironment('RC_ANDROID_KEY', defaultValue: 'goog_ZtbTQpFfBnbOzlcvGMmaYYfrsNx');
  static const String _iosKey = String.fromEnvironment('RC_IOS_KEY', defaultValue: 'appl_NOMmlmBoBuCvDZerxSEWmYEobJW');

  static String get revenueCatApiKey =>
      (defaultTargetPlatform == TargetPlatform.iOS ? _iosKey : _androidKey).trim();

  static bool get isConfigured => !kIsWeb && revenueCatApiKey.isNotEmpty;
}
