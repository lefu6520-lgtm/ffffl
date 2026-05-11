//
//  ReminderScheduler.swift
//  StrongReminder
//
//  Schedules local notifications as the *fallback* delivery path.
//  Strong alerts are delivered via CallKit (see CallKitService) triggered
//  by VoIP push from the server.
//

import Foundation
import UserNotifications

final class ReminderScheduler {

    static let shared = ReminderScheduler()
    private init() {}

    private let center = UNUserNotificationCenter.current()

    /// Schedule a local notification. For strong alerts we still register a
    /// local notification as backup in case VoIP push is delayed / missing.
    func schedule(_ reminder: Reminder) {
        guard reminder.isEnabled else { return }

        let content = UNMutableNotificationContent()
        content.title = reminder.title
        content.body  = reminder.body
        content.sound = SoundManager.notificationSound(for: reminder.soundName,
                                                       critical: reminder.useStrongAlert)
        if #available(iOS 15.0, *) {
            content.interruptionLevel = reminder.useStrongAlert ? .critical : .timeSensitive
        }
        content.userInfo = ["reminderId": reminder.id.uuidString]

        let trigger = makeTrigger(for: reminder)
        let request = UNNotificationRequest(identifier: reminder.id.uuidString,
                                            content: content,
                                            trigger: trigger)

        center.add(request) { error in
            if let error {
                print("Schedule failed: \(error)")
            }
        }
    }

    func cancel(_ reminder: Reminder) {
        center.removePendingNotificationRequests(withIdentifiers: [reminder.id.uuidString])
    }

    // MARK: - Trigger

    private func makeTrigger(for reminder: Reminder) -> UNNotificationTrigger {
        let calendar = Calendar.current
        switch reminder.repeatRule {
        case .none:
            let comps = calendar.dateComponents(
                [.year, .month, .day, .hour, .minute, .second],
                from: reminder.fireDate)
            return UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        case .daily:
            let comps = calendar.dateComponents([.hour, .minute], from: reminder.fireDate)
            return UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        case .weekly:
            let comps = calendar.dateComponents([.weekday, .hour, .minute], from: reminder.fireDate)
            return UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        }
    }
}
