import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  private var privacyShieldEnabled = false
  private var shieldView: UIVisualEffectView?

  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: "com.fincouple.app/privacy",
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { [weak self] call, result in
        if call.method == "setEnabled" {
          self?.privacyShieldEnabled = (call.arguments as? Bool) ?? false
          if self?.privacyShieldEnabled == false {
            self?.hideShield()
          }
          result(nil)
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }

  override func sceneWillResignActive(_ scene: UIScene) {
    super.sceneWillResignActive(scene)
    if privacyShieldEnabled {
      showShield()
    }
  }

  override func sceneDidBecomeActive(_ scene: UIScene) {
    super.sceneDidBecomeActive(scene)
    hideShield()
  }

  private func showShield() {
    guard shieldView == nil, let window = window else { return }
    let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterial))
    blur.frame = window.bounds
    blur.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    let tint = UIView(frame: blur.bounds)
    tint.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    tint.backgroundColor = UIColor.systemBackground.withAlphaComponent(0.75)
    blur.contentView.addSubview(tint)
    window.addSubview(blur)
    shieldView = blur
  }

  private func hideShield() {
    shieldView?.removeFromSuperview()
    shieldView = nil
  }
}
