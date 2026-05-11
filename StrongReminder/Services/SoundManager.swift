//
//  SoundManager.swift
//  StrongReminder
//
//  Provides the list of available reminder sounds and converts a sound
//  name into a UNNotificationSound for local notifications.
//
//  Rules for custom sounds (iOS):
//    - File formats: .caf / .aiff / .wav
//    - Max 30 seconds
//    - Must be bundled under the app target OR copied into
//      Library/Sounds of the app container at runtime.
//

import Foundation
import UserNotifications

enum SoundManager {

    /// Built-in sounds shipped inside the app bundle (Resources/Sounds/).
    /// Add your .caf files there and they'll be picked up automatically.
    static let bundledSounds: [String] = {
        guard let url = Bundle.main.resourceURL else { return [] }
        let fm = FileManager.default
        let candidates = (try? fm.contentsOfDirectory(at: url,
                                                     includingPropertiesForKeys: nil))
            ?? []
        return candidates
            .filter { ["caf", "aiff", "wav"].contains($0.pathExtension.lowercased()) }
            .map { $0.lastPathComponent }
            .sorted()
    }()

    /// "default" means use system default; anything else is a file name.
    static let defaultSoundKey = "default"

    /// Returns a UNNotificationSound for a given sound name.
    static func notificationSound(for name: String, critical: Bool) -> UNNotificationSound {
        if name == defaultSoundKey {
            return critical ? .defaultCritical : .default
        }
        if critical {
            return UNNotificationSound.criticalSoundNamed(
                UNNotificationSoundName(rawValue: name))
        } else {
            return UNNotificationSound(named: UNNotificationSoundName(rawValue: name))
        }
    }

    /// Copy a user-picked audio file into the app's sound directory so that
    /// UNNotificationSound can find it by name. Returns final file name.
    @discardableResult
    static func importUserSound(from source: URL) throws -> String {
        let fm = FileManager.default
        let dir = try fm.url(for: .libraryDirectory,
                             in: .userDomainMask,
                             appropriateFor: nil,
                             create: true)
            .appendingPathComponent("Sounds", isDirectory: true)
        if !fm.fileExists(atPath: dir.path) {
            try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        let destination = dir.appendingPathComponent(source.lastPathComponent)
        if fm.fileExists(atPath: destination.path) {
            try fm.removeItem(at: destination)
        }
        try fm.copyItem(at: source, to: destination)
        return destination.lastPathComponent
    }
}
