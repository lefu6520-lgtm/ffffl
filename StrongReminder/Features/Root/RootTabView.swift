//
//  RootTabView.swift
//  StrongReminder
//
//  Top-level tab bar: Reminders | Wallet.
//

import SwiftUI

struct RootTabView: View {
    init() {
        // Accent the selected tab with the brand color.
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()
        UITabBar.appearance().scrollEdgeAppearance = appearance
        UITabBar.appearance().standardAppearance = appearance
    }

    var body: some View {
        TabView {
            ReminderListView()
                .tabItem {
                    Label("提醒", systemImage: "bell.badge.fill")
                }

            WalletWatchView()
                .tabItem {
                    Label("钱包", systemImage: "wallet.bifold.fill")
                }
        }
        .tint(Theme.Colors.accent)
    }
}
