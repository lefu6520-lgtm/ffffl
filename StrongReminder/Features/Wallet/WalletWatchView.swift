//
//  WalletWatchView.swift
//  StrongReminder
//
//  Wallet watchlist page. Placeholder — real logic to be implemented later.
//  Planned features:
//    - Add/remove watched wallet addresses (multi-chain)
//    - Poll on-chain activity and detect "abnormal buy" events
//    - Trigger strong alert (CallKit fake-call) when a watched wallet
//      makes a buy matching configured rules (token amount / USD threshold /
//      new token / etc.)
//

import SwiftUI

struct WalletWatchView: View {

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        WalletAddressListView()
                    } label: {
                        Label("关注的钱包", systemImage: "star")
                    }

                    NavigationLink {
                        AbnormalBuyAlertSettingsView()
                    } label: {
                        Label("异常买入提醒", systemImage: "exclamationmark.triangle")
                    }
                } header: {
                    Text("监控")
                } footer: {
                    Text("功能开发中。后续将支持多链钱包关注，当被关注地址发生异常买入时，通过强提醒（伪来电）通知你。")
                }
            }
            .navigationTitle("钱包")
        }
    }
}

// MARK: - Placeholder sub-pages

struct WalletAddressListView: View {
    var body: some View {
        ContentUnavailableView(
            "未关注任何钱包",
            systemImage: "star.slash",
            description: Text("即将上线：添加钱包地址并实时监控。")
        )
        .navigationTitle("关注的钱包")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AbnormalBuyAlertSettingsView: View {
    var body: some View {
        ContentUnavailableView(
            "异常买入提醒",
            systemImage: "exclamationmark.triangle",
            description: Text("即将上线：设定买入金额阈值、新币检测、链路过滤等规则，触发后以强提醒形式通知。")
        )
        .navigationTitle("异常买入提醒")
        .navigationBarTitleDisplayMode(.inline)
    }
}
