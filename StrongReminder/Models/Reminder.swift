//
//  Reminder.swift
//  StrongReminder
//
//  Core reminder model.
//

import Foundation

struct Reminder: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var body: String
    var fireDate: Date
    var soundName: String           // file name under Resources/Sounds or "default"
    var useStrongAlert: Bool        // true => CallKit fake-call path
    var isEnabled: Bool = true
    var repeatRule: RepeatRule = .none

    enum RepeatRule: String, Codable, CaseIterable, Identifiable {
        case none
        case daily
        case weekly
        var id: String { rawValue }

        var displayName: String {
            switch self {
            case .none:   return "不重复"
            case .daily:  return "每天"
            case .weekly: return "每周"
            }
        }
    }
}
