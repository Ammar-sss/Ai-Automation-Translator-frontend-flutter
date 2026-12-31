    import Flutter
import GoogleSignIn
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  override func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    if GIDSignIn.sharedInstance.handle(url) {
      return true
    }
    return super.application(app, open: url, options: options)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SmartTranslatorSocialAuth") else { return }
    let channel = FlutterMethodChannel(
      name: "smart_translator/social_auth",
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
      guard call.method == "googleSignIn" else {
        result(FlutterMethodNotImplemented)
        return
      }
      self?.signInWithGoogle(call: call, result: result)
    }
  }

  private func signInWithGoogle(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard
      let arguments = call.arguments as? [String: String],
      let nonce = arguments["nonce"],
      let clientID = arguments["clientId"],
      let serverClientID = arguments["serverClientId"]
    else {
      result(FlutterError(code: "GOOGLE_SIGN_IN_CONFIGURATION", message: "Google sign-in is not configured.", details: nil))
      return
    }

    let windowScene = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .first
    let presentingViewController = windowScene?.windows
      .first(where: { $0.isKeyWindow })?.rootViewController
    guard let presentingViewController else {
      result(FlutterError(code: "GOOGLE_SIGN_IN_FAILED", message: "Google sign-in could not be started.", details: nil))
      return
    }

    GIDSignIn.sharedInstance.configuration = GIDConfiguration(
      clientID: clientID,
      serverClientID: serverClientID
    )
    GIDSignIn.sharedInstance.signIn(
      withPresenting: presentingViewController,
      hint: nil,
      additionalScopes: nil,
      nonce: nonce
    ) { signInResult, error in
      if let error {
        let cancelled = error.localizedDescription.localizedCaseInsensitiveContains("cancel")
        result(FlutterError(
          code: cancelled ? "GOOGLE_SIGN_IN_CANCELLED" : "GOOGLE_SIGN_IN_FAILED",
          message: "Google sign-in could not be completed.",
          details: nil
        ))
        return
      }
      guard let idToken = signInResult?.user.idToken?.tokenString else {
        result(FlutterError(code: "GOOGLE_SIGN_IN_FAILED", message: "Google did not return an ID token.", details: nil))
        return
      }
      result(idToken)
    }
  }
}
