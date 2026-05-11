//
//  WalletWatchView.swift
//  StrongReminder
//
//  Wallet watchlist landing page. The concrete monitoring logic is not
//  implemented yet — this is the UI shell the team agreed to ship first.
//

import SwiftUI

struct WalletWatchView: View {

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Colors.canvas.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 18) {
                        HeroCard()

                        SectionHeader(title: "监控",
                                      subtitle: "关注任意钱包，异常买入时以强提醒通知你")

                        VStack(spacing: 10) {
                            NavigationLink {
                                WalletAddressListView()
                            } label: {
                                EntryRow(
                                    icon: "star.fill",
                                    tint: Theme.Colors.warning,
                                    title: "关注的钱包",
                                    subtitle: "添加并管理你关注的链上地址",
                                    trailing: "0"
                                )
                            }
                            .buttonStyle(.plain)

                            NavigationLink {
                                AbnormalBuyAlertSettingsView()
                            } label: {
                                EntryRow(
                                    icon: "exclamationmark.triangle.fill",
                                    tint: Theme.Colors.accent,
                                    title: "异常买入提醒",
                                    subtitle: "阈值、新币、链路等触发规则",
                                    trailing: "未配置"
                                )
                            }
                            .buttonStyle(.plain)
                        }

                        SectionHeader(title: "最近动态",
                                      subtitle: "被关注钱包的近期买入会出现在这里")

                        Card {
                            VStack(spacing: 10) {
                                Image(systemName: "chart.line.downtrend.xyaxis")
                                    .font(.title)
                                    .foregroundStyle(.secondary)
                                Text("暂无动态")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 20)
                        }
                    }
                    .padding(.horizontal, Theme.Metrics.hPadding)
                    .padding(.vertical, 12)
                }
            }
            .navigationTitle("钱包")
        }
    }
}

// MARK: - Hero

private struct HeroCard: View {
    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 12) {
                    IconBadge(systemName: "wallet.bifold.fill",
                              tint: Theme.Colors.wallet,
                              size: 48)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("钱包监控")
                            .font(Theme.Typography.cardTitle)
                        Text("功能开发中")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Chip(text: "Beta",
                         tint: Theme.Colors.wallet,
                         systemImage: "hammer.fill")
                }

                Text("关注钱包地址，当发生异常买入时自动触发强提醒（伪来电），避免错过关键信号。")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

// MARK: - Entry Row

private struct EntryRow: View {
    let icon: String
    let tint: Color
    let title: String
    let subtitle: String
    let trailing: String

    var body: some View {
        Card {
            HStack(spacing: 12) {
                IconBadge(systemName: icon, tint: tint)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Theme.Typography.cardTitle)
                    Text(subtitle).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Text(trailing)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
    }
}

// MARK: - Placeholder sub-pages

struct WalletAddressListView: View {
    var body: some View {
        ZStack {
            Theme.Colors.canvas.ignoresSafeArea()
            EmptyPlaceholder(
                title: "未关注任何钱包",
                systemImage: "star.slash",
                message: "即将上线：添加钱包地址并实时监控其链上活动。",
                action: (label: "添加钱包（即将开放）", handler: {})
            )
        }
        .navigationTitle("关注的钱包")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AbnormalBuyAlertSettingsView: View {
    var body: some View {
        ZStack {
            Theme.Colors.canvas.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 14) {
                    Card {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("触发规则", systemImage: "slider.horizontal.3")
                                .font(Theme.Typography.cardTitle)
                            RulePlaceholder(text: "买入金额 ≥ $10,000")
                            RulePlaceholder(text: "买入全新代币（首次持有）")
                            RulePlaceholder(text: "10 分钟内连续买入 ≥ 3 次")
                        }
                    }

                    Card {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("通知方式", systemImage: "bell.badge")
                                .font(Theme.Typography.cardTitle)
                            HStack {
                                Text("强提醒（伪来电）")
                                Spacer()
                                Chip(text: "默认开启",
                                     tint: Theme.Colors.accent,
                                     systemImage: "phone.fill")
                            }
                            .font(.subheadline)
                        }
                    }

                    Text("规则配置尚未实现，正在设计中。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(Theme.Metrics.hPadding)
            }
        }
        .navigationTitle("异常买入提醒")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct RulePlaceholder: View {
    let text: String
    var body: some View {
        HStack {
            Image(systemName: "circle.dashed")
                .foregroundStyle(.secondary)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
        }
    }
}
