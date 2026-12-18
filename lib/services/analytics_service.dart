import 'package:firebase_analytics/firebase_analytics.dart';

/// Thin wrapper around [FirebaseAnalytics] — every usage event the app
/// logs goes through here, one place, instead of calling the Firebase SDK
/// directly from screens.
///
/// What this collects and why (see also the hosted Privacy Policy's
/// "Analytics" section): anonymous, aggregated usage events — which
/// screens are opened, whether a dhikr/goal/badge was completed, which
/// sign-in method was used, whether the support purchase succeeded — tied
/// to Firebase's own random installation identifier, never to a name,
/// email, or any other personal data. Advertising ID (IDFA/AAID)
/// collection is never enabled, so this never requires an App Tracking
/// Transparency prompt on iOS.
class AnalyticsService {
  AnalyticsService._();
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  /// Attach to `MaterialApp.navigatorObservers` for automatic screen-view
  /// logging on every push/pop.
  static final FirebaseAnalyticsObserver observer = FirebaseAnalyticsObserver(
    analytics: _analytics,
  );

  /// Lets the user opt out at runtime (e.g. a future "usage analytics"
  /// toggle in Settings); collection is on by default.
  static Future<void> setEnabled(bool enabled) =>
      _analytics.setAnalyticsCollectionEnabled(enabled);

  static Future<void> dhikrCompleted(String dhikrId, int target) => _analytics.logEvent(
        name: 'dhikr_completed',
        parameters: {'dhikr_id': dhikrId, 'target': target},
      );

  static Future<void> badgeEarned(String badgeId) => _analytics.logEvent(
        name: 'badge_earned',
        parameters: {'badge_id': badgeId},
      );

  static Future<void> signIn(String method) => _analytics.logLogin(loginMethod: method);

  static Future<void> signUp(String method) => _analytics.logSignUp(signUpMethod: method);

  static Future<void> accountDeleted() => _analytics.logEvent(name: 'account_deleted');

  static Future<void> supportPurchaseCompleted() => _analytics.logEvent(
        name: 'support_purchase_completed',
      );
}
