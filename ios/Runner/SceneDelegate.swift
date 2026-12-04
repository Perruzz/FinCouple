import Flutter
import UIKit
import UniformTypeIdentifiers
import WidgetKit

class SceneDelegate: FlutterSceneDelegate, UIDocumentPickerDelegate {
  private var privacyShieldEnabled = false
  private var shieldView: UIVisualEffectView?
  private var channelsConfigured = false
  private var widgetChannel: FlutterMethodChannel?
  private var pendingWidgetAction: String?
  private var pendingFileResult: FlutterResult?

  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    for context in connectionOptions.urlContexts {
      handleIncomingURL(context.url)
    }
    configureChannelsIfNeeded()
  }

  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    super.scene(scene, openURLContexts: URLContexts)
    for context in URLContexts {
      handleIncomingURL(context.url)
    }
  }

  override func sceneWillResignActive(_ scene: UIScene) {
    super.sceneWillResignActive(scene)
    if privacyShieldEnabled {
      showShield()
    }
  }

  override func sceneDidEnterBackground(_ scene: UIScene) {
    super.sceneDidEnterBackground(scene)
    if privacyShieldEnabled {
      showShield()
    }
  }

  override func sceneDidBecomeActive(_ scene: UIScene) {
    super.sceneDidBecomeActive(scene)
    configureChannelsIfNeeded()
    hideShield()
  }

  // MARK: - Canali nativi (Privacy Shield, WidgetKit, File Picker)

  private func configureChannelsIfNeeded() {
    guard !channelsConfigured,
          let controller = window?.rootViewController as? FlutterViewController
    else { return }
    channelsConfigured = true
    let messenger = controller.binaryMessenger

    // 1. Protezione schermata multitasking.
    let privacyChannel = FlutterMethodChannel(
      name: "com.fincouple.app/privacy",
      binaryMessenger: messenger
    )
    privacyChannel.setMethodCallHandler { [weak self] call, result in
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

    // 2. Ponte WidgetKit (Keychain condiviso + reload timelines + deep link).
    let wChannel = FlutterMethodChannel(
      name: "com.fincouple.app/widget",
      binaryMessenger: messenger
    )
    widgetChannel = wChannel
    wChannel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "updateSnapshot":
        guard let map = call.arguments as? [String: Any] else {
          result(FlutterError(code: "INVALID_ARGS", message: "Snapshot map required", details: nil))
          return
        }
        let snapshot = WidgetSnapshot(
          safeTodayText: map["safeTodayText"] as? String ?? "—",
          safeMonthText: map["safeMonthText"] as? String ?? "—",
          safeRatio: (map["safeRatio"] as? NSNumber)?.doubleValue ?? 1.0,
          statusTone: map["statusTone"] as? String ?? "ok",
          coupleStatusLabel: map["coupleStatusLabel"] as? String ?? "",
          coupleStatusAmount: map["coupleStatusAmount"] as? String ?? "",
          jointLabel: map["jointLabel"] as? String ?? "",
          jointAmount: map["jointAmount"] as? String ?? "",
          paletteName: map["paletteName"] as? String ?? "matchaSage",
          privacyMasked: (map["privacyMasked"] as? Bool) ?? false,
          titleToday: map["titleToday"] as? String ?? "",
          titleMonth: map["titleMonth"] as? String ?? "",
          quickAddLabel: map["quickAddLabel"] as? String ?? "",
          updatedAt: map["updatedAt"] as? String ?? ""
        )
        WidgetSharedStore.save(snapshot)
        WidgetCenter.shared.reloadAllTimelines()
        result(nil)
      case "clearSnapshot":
        WidgetSharedStore.clear()
        WidgetCenter.shared.reloadAllTimelines()
        result(nil)
      case "consumeInitialAction":
        let action = self?.pendingWidgetAction
        self?.pendingWidgetAction = nil
        result(action)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    // 3. Picker nativo File per estratti conto CSV / Excel (.xlsx).
    let pickerChannel = FlutterMethodChannel(
      name: "com.fincouple.app/file_picker",
      binaryMessenger: messenger
    )
    pickerChannel.setMethodCallHandler { [weak self] call, result in
      if call.method == "pickStatementFile" {
        self?.presentDocumentPicker(result: result)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func handleIncomingURL(_ url: URL) {
    guard url.scheme == "fincouple" else { return }
    if url.host == "quick-add" {
      if let channel = widgetChannel {
        channel.invokeMethod("onWidgetAction", arguments: "quick_add")
      } else {
        pendingWidgetAction = "quick_add"
      }
    }
  }

  // MARK: - UIDocumentPickerDelegate

  private func presentDocumentPicker(result: @escaping FlutterResult) {
    guard pendingFileResult == nil else {
      result(FlutterError(code: "ALREADY_ACTIVE", message: "Picker already active", details: nil))
      return
    }
    guard let presenter = topViewController() else {
      result(nil)
      return
    }
    pendingFileResult = result
    var types: [UTType] = [.commaSeparatedText, .spreadsheet, .plainText, .data]
    if let xlsx = UTType(filenameExtension: "xlsx") {
      types.insert(xlsx, at: 0)
    }
    let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
    picker.delegate = self
    picker.allowsMultipleSelection = false
    presenter.present(picker, animated: true)
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    let result = pendingFileResult
    pendingFileResult = nil
    guard let result = result else { return }
    guard let url = urls.first else {
      result(nil)
      return
    }
    let accessed = url.startAccessingSecurityScopedResource()
    defer {
      if accessed { url.stopAccessingSecurityScopedResource() }
    }
    do {
      let data = try Data(contentsOf: url)
      result([
        "name": url.lastPathComponent,
        "bytes": FlutterStandardTypedData(bytes: data),
      ])
    } catch {
      result(FlutterError(code: "FILE_READ_ERROR", message: error.localizedDescription, details: nil))
    }
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    let result = pendingFileResult
    pendingFileResult = nil
    result?(nil)
  }

  private func topViewController() -> UIViewController? {
    var top = window?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }

  // MARK: - Privacy Shield nel multitasking

  private func showShield() {
    guard let window = window else { return }
    if let existing = shieldView {
      window.bringSubviewToFront(existing)
      return
    }
    let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterial))
    blur.frame = window.bounds
    blur.autoresizingMask = [.flexibleWidth, .flexibleHeight]

    let tint = UIView(frame: blur.bounds)
    tint.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    tint.backgroundColor = UIColor.systemBackground.withAlphaComponent(0.72)
    blur.contentView.addSubview(tint)

    let stack = UIStackView()
    stack.axis = .vertical
    stack.alignment = .center
    stack.spacing = 10
    stack.translatesAutoresizingMaskIntoConstraints = false

    let lock = UIImageView(image: UIImage(systemName: "lock.fill"))
    lock.tintColor = UIColor.label.withAlphaComponent(0.75)
    lock.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 32, weight: .semibold)

    let label = UILabel()
    label.text = "FinCouple"
    label.font = UIFont.systemFont(ofSize: 20, weight: .bold)
    label.textColor = UIColor.label.withAlphaComponent(0.85)

    stack.addArrangedSubview(lock)
    stack.addArrangedSubview(label)
    blur.contentView.addSubview(stack)
    NSLayoutConstraint.activate([
      stack.centerXAnchor.constraint(equalTo: blur.contentView.centerXAnchor),
      stack.centerYAnchor.constraint(equalTo: blur.contentView.centerYAnchor),
    ])

    window.addSubview(blur)
    window.bringSubviewToFront(blur)
    shieldView = blur
  }

  private func hideShield() {
    shieldView?.removeFromSuperview()
    shieldView = nil
  }
}
