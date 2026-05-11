//
//  ReminderStore.swift
//  StrongReminder
//
//  Simple JSON-file backed store. Replace with Core Data / SwiftData later.
//

import Foundation
import Combine

@MainActor
final class ReminderStore: ObservableObject {

    @Published private(set) var reminders: [Reminder] = []

    private let fileURL: URL

    init() {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        self.fileURL = dir.appendingPathComponent("reminders.json")
        load()
    }

    // MARK: - CRUD

    func add(_ reminder: Reminder) {
        reminders.append(reminder)
        save()
        ReminderScheduler.shared.schedule(reminder)
    }

    func update(_ reminder: Reminder) {
        guard let idx = reminders.firstIndex(where: { $0.id == reminder.id }) else { return }
        reminders[idx] = reminder
        save()
        ReminderScheduler.shared.cancel(reminder)
        if reminder.isEnabled {
            ReminderScheduler.shared.schedule(reminder)
        }
    }

    func delete(_ reminder: Reminder) {
        reminders.removeAll { $0.id == reminder.id }
        save()
        ReminderScheduler.shared.cancel(reminder)
    }

    // MARK: - Persistence

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode([Reminder].self, from: data) else {
            reminders = []
            return
        }
        reminders = decoded
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(reminders)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("ReminderStore save failed: \(error)")
        }
    }
}
