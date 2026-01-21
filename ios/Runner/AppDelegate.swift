import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate {

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        // 1. Log startup
        NSLog("Swift AppDelegate: didFinishLaunchingWithOptions called")

        // 2. Register Flutter Plugins
        GeneratedPluginRegistrant.register(with: self)
        NSLog("Swift AppDelegate: Plugins registered")

        // 3. Request Notification Permissions
        if #available(iOS 10.0, *) {
            UNUserNotificationCenter.current().delegate = self

            let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
            UNUserNotificationCenter.current().requestAuthorization(
                options: authOptions,
                completionHandler: { granted, error in
                    if granted {
                        NSLog("Notification permission granted.")
                    } else if let error = error {
                        NSLog("Notification permission error: \(error.localizedDescription)")
                    }
                }
            )
        } else {
            let settings: UIUserNotificationSettings =
                UIUserNotificationSettings(types: [.alert, .badge, .sound], categories: nil)
            application.registerUserNotificationSettings(settings)
        }

        application.registerForRemoteNotifications()

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    // --- Token Registration ---
    override func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)

        let tokenParts = deviceToken.map { data in String(format: "%02.2hhx", data) }
        let tokenString = tokenParts.joined()
        print("Device Token: \(tokenString)")
    }

    override func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        super.application(application, didFailToRegisterForRemoteNotificationsWithError: error)
        print("Failed to register: \(error.localizedDescription)")
    }

//    // --- Notification Handling (Moved Inside Class + Added 'override') ---
//
//    // This method is called when the app is in the FOREGROUND.
//    override func userNotificationCenter(
//        _ center: UNUserNotificationCenter,
//        willPresent notification: UNNotification,
//        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
//    ) {
//
//        let userInfo = notification.request.content.userInfo
//        print("Receive notification in the foreground \(userInfo)")
//
//        // 1. Save data to App Group
//        // Ensure "group.id..." matches your capabilities in Xcode exactly!
//        if let pref = UserDefaults(suiteName: "group.id.gits.notifserviceextension") {
//            pref.set(userInfo, forKey: "NOTIF_DATA")
//        } else {
//            print("Error: Could not access App Group UserDefaults. Check your Group ID.")
//        }
//
//        // 2. Call the completion handler to show the notification
//        // Note: In some Flutter versions, you might need to call super.userNotificationCenter(...)
//        // if you want Flutter plugins to handle it too, but usually calling completionHandler is enough here.
//        completionHandler([.alert, .badge, .sound])
//    }
}
