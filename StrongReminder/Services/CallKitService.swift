//
//  CallKitService.swift
//  StrongReminder
//
//  Core of the "strong alert" feature: we present a fake incoming call so the
//  phone rings/vibrates even in silent / DND mode. iOS 13+ mandates that any
//  VoIP push MUST result in a CallKit incoming call, or the app loses its
//  VoIP entitlement. So we always report a call when triggered.
//

import Foundation
import CallKit
import Combine

@MainActor
final class CallKitService: NSObject, ObservableObject {

    static let shared = CallKitService()

    private let provider: CXProvider

    private override init() {
        let config = CXProviderConfiguration()
        config.supportsVideo = false
        config.maximumCallsPerCallGroup = 1
        config.supportedHandleTypes = [.generic]
        // Custom ringtone file name, bundled in app (.caf / .aiff / .wav).
        // Set nil to use system default.
        config.ringtoneSound = nil
        self.provider = CXProvider(configuration: config)
        super.init()
        provider.setDelegate(self, queue: nil)
    }

    /// Present an "incoming call" UI. Call this from PushKit callback or from
    /// a local timer when app is foregrounded.
    func reportIncomingReminder(id: UUID, title: String, ringtone: String?) {
        let update = CXCallUpdate()
        update.remoteHandle = CXHandle(type: .generic, value: title)
        update.hasVideo = false
        update.supportsDTMF = false
        update.supportsHolding = false
        update.supportsGrouping = false
        update.supportsUngrouping = false

        // Note: ringtone per-call isn't directly supported by CXCallUpdate;
        // iOS uses CXProviderConfiguration.ringtoneSound. We keep `ringtone`
        // here for future use (play via AVAudioPlayer after connect).
        _ = ringtone

        provider.reportNewIncomingCall(with: id, update: update) { error in
            if let error {
                print("CallKit reportNewIncomingCall failed: \(error)")
            }
        }
    }

    /// End an ongoing reminder call (e.g. user tapped "dismiss" in app).
    func endReminderCall(id: UUID) {
        provider.reportCall(with: id,
                            endedAt: Date(),
                            reason: .remoteEnded)
    }
}

// MARK: - CXProviderDelegate

extension CallKitService: CXProviderDelegate {

    nonisolated func providerDidReset(_ provider: CXProvider) {
        // Required. Clean up any ongoing call state here.
    }

    nonisolated func provider(_ provider: CXProvider, perform action: CXAnswerCallAction) {
        // User tapped "Accept" on the incoming-call UI.
        // TODO: deep-link into reminder detail view.
        action.fulfill()
    }

    nonisolated func provider(_ provider: CXProvider, perform action: CXEndCallAction) {
        // User tapped "Decline" or ended call.
        // TODO: optionally schedule a "snooze" reminder.
        action.fulfill()
    }
}
