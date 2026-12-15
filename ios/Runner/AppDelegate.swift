import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // flutter_local_notifications'ın bildirim taplamalarını/ön plan
    // gösterimini doğru işleyebilmesi için.
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }

  // GEÇİCİ DEBUG: widget dokunmasının (zikrquest://widget) bu metodu
  // tetikleyip tetiklemediğini görmek için. Sorun çözülünce kaldırılacak.
  override func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    NSLog("[widget-tap-native] application(open:) called with url=\(url.absoluteString)")
    return super.application(app, open: url, options: options)
  }
}
