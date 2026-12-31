import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "in.aadha/share",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "shareInvite",
            let arguments = call.arguments as? [String: Any],
            let url = arguments["url"] as? String,
            !url.isEmpty else {
        result(FlutterError(code: "INVALID_INVITE", message: "Invite URL is missing", details: nil))
        return
      }
      let message = (arguments["message"] as? String) ?? ""
      DispatchQueue.main.async {
        let presenter = UIApplication.shared.connectedScenes
          .compactMap { $0 as? UIWindowScene }
          .flatMap { $0.windows }
          .first { $0.isKeyWindow }?.rootViewController
        guard let presenter else {
          result(FlutterError(code: "NO_VIEW_CONTROLLER", message: "Unable to present share sheet", details: nil))
          return
        }
        let sheet = UIActivityViewController(activityItems: [message, url], applicationActivities: nil)
        presenter.present(sheet, animated: true)
        result(nil)
      }
    }
  }
}
