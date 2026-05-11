//
//  RootTabView.swift
//  StrongReminder
//
//  Top-level tab bar: Reminders | Wallet.
//

import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            ReminderListView()
                .tabItem {
                    Label("提醒", systemImage: "bell.fill")
                }

            WalletWatchView()
                .tabItem {
                    Label("钱包", systemImage: "wallet.pass.fill")
                }
        }
    }
}
