import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {

  // GEÇİCİ DEBUG: widget dokunmasının (zikrquest://widget) bu Scene
  // metotlarını tetikleyip tetiklemediğini görmek için.
  // Sorun çözülünce kaldırılacak.
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    NSLog(
      "[widget-tap-native] scene(willConnectTo:) urlContexts=\(connectionOptions.urlContexts.map { $0.url.absoluteString })"
    )
    super.scene(scene, willConnectTo: session, options: connectionOptions)
  }

  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    NSLog(
      "[widget-tap-native] scene(openURLContexts:) urls=\(URLContexts.map { $0.url.absoluteString })"
    )
    super.scene(scene, openURLContexts: URLContexts)
  }

}
