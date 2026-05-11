//
//  PushKitService.swift
//  StrongReminder
//
//  Receives VoIP pushes from the backend. iOS wakes the app for VoIP pushes
//  even when the app is killed, which is how we deliver "strong alerts".
//
//  IMPORTANT: when a VoIP push arrives, we MUST call CallKit.reportNewIncomingCall
//  BEFORE returning from didReceiveIncomingPushWith completion, otherwise iOS
//  will terminate the app and may revoke the VoIP entitlement.
//

import Foundation
import PushKit
import Combine

@MainActor
final class PushKitService: NSObject, ObservableObject {

    static let shared = PushKitService()

    private let registry = PKPushRegistry(queue: .main)
    @Published private(set) var voipToken: String?

    private override init() {
        super.init()
    }

    func start() {
        registry.delegate = self
        registry.desiredPushTypes = [.voIP]
    }
}

// MARK: - PKPushRegistryDelegate

extension PushKitService: PKPushRegistryDelegate {

    nonisolated func pushRegistry(_ registry: PKPushRegistry,
                                  didUpdate pushCredentials: PKPushCredentials,
                                  for type: PKPushType) {
        let token = pushCredentials.token
            .map { String(format: "%02x", $0) }
            .joined()
        Task { @MainActor in
            self.voipToken = token
            print("VoIP token: \(token)")
            // TODO: upload token to your backend.
        }
    }

    nonisolated func pushRegistry(_ registry: PKPushRegistry,
                                  didInvalidatePushTokenFor type: PKPushType) {
        Task { @MainActor in
            self.voipToken = nil
        }
    }

    nonisolated func pushRegistry(_ registry: PKPushRegistry,
                                  didReceiveIncomingPushWith payload: PKPushPayload,
                                  for type: PKPushType,
                                  completion: @escaping () -> Void) {
        // Expected payload shape from server:
        // {
        //   "reminderId": "UUID",
        //   "title": "吃药时间",
        //   "ringtone": "bell.caf"
        // }
        let dict = payload.dictionaryPayload
        let idString = dict["reminderId"] as? String ?? UUID().uuidString
        let title    = dict["title"] as? String ?? "提醒"
        let ringtone = dict["ringtone"] as? String
        let id = UUID(uuidString: idString) ?? UUID()

        Task { @MainActor in
            CallKitService.shared.reportIncomingReminder(id: id,
                                                         title: title,
                                                         ringtone: ringtone)
            completion()
        }
    }
}
