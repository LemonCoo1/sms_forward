import UIKit
import Flutter

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    override func application(
        _ app: UIApplication,
        open url: URL,
        options: [UIApplication.OpenURLOptionsKey: Any] = [:]
    ) -> Bool {
        if url.scheme == "smsforward" {
            let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
            let sender = components?.queryItems?.first(where: { $0.name == "sender" })?.value ?? ""
            let body = components?.queryItems?.first(where: { $0.name == "body" })?.value ?? ""

            let controller = window?.rootViewController as! FlutterViewController
            let channel = FlutterMethodChannel(
                name: "com.example.sms_forward/url",
                binaryMessenger: controller.binaryMessenger
            )
            channel.invokeMethod("onUrlReceived", arguments: ["sender": sender, "body": body])
        }
        return true
    }
}
