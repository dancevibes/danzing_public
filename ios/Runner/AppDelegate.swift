import UIKit
import Flutter

@main
@objc class AppDelegate: FlutterAppDelegate {

  var quickActionChannel: FlutterMethodChannel?
  var notificationTimeZoneChannel: FlutterMethodChannel?
  var pendingShortcutType: String?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    let controller = window?.rootViewController as! FlutterViewController
    quickActionChannel = FlutterMethodChannel(
      name: "com.danzing.app/quick_actions",
      binaryMessenger: controller.binaryMessenger
    )
    notificationTimeZoneChannel = FlutterMethodChannel(
      name: "danzing/notification_timezone",
      binaryMessenger: controller.binaryMessenger
    )
    notificationTimeZoneChannel?.setMethodCallHandler { call, result in
      if call.method == "getLocalIanaTimeZone" {
        result(TimeZone.autoupdatingCurrent.identifier)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }

    if let shortcutItem = launchOptions?[.shortcutItem] as? UIApplicationShortcutItem {
      pendingShortcutType = shortcutItem.type
    }

    quickActionChannel?.setMethodCallHandler { [weak self] (call, result) in
      if call.method == "getPendingShortcut" {
        result(self?.pendingShortcutType)
        self?.pendingShortcutType = nil
      } else {
        result(FlutterMethodNotImplemented)
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  override func application(
    _ application: UIApplication,
    performActionFor shortcutItem: UIApplicationShortcutItem,
    completionHandler: @escaping (Bool) -> Void
  ) {
    quickActionChannel?.invokeMethod("shortcutTapped", arguments: shortcutItem.type)
    completionHandler(true)
  }
}