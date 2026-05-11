//
//  StrongReminderApp.swift
//  StrongReminder
//
//  App entry point. Sets up global services (CallKit, PushKit, Notifications).
//

import SwiftUI
import UserNotifications

@main
struct StrongReminderApp: App {

    // Global services held as @StateObject so their lifecycle matches the App.
    @StateObject private var store = ReminderStore()
    @StateObject private var callKitService = CallKitService.shared
    @StateObject private var pushKitService = PushKitService.shared

    init() {
        // Request notification permission on launch. We request Critical Alert
        // in the entitlement (requires Apple approval); fallback to Time Sensitive.
        Task {
            await NotificationPermission.request()
        }
    }

    var body: some Scene {
        WindowGroup {
            ReminderListView()
                .environmentObject(store)
                .environmentObject(callKitService)
                .onAppear {
                    pushKitService.start()
                }
        }
    }
}

/// Thin wrapper that requests notification authorization.
enum NotificationPermission {
    static func request() async {
        let center = UNUserNotificationCenter.current()
        do {
            // .criticalAlert requires special entitlement from Apple.
            // Include it here; if not granted, user still gets alert+sound.
            let granted = try await center.requestAuthorization(
                options: [.alert, .sound, .badge, .criticalAlert]
            )
            print("Notification authorization granted: \(granted)")
        } catch {
            print("Notification authorization failed: \(error)")
        }
    }
}
