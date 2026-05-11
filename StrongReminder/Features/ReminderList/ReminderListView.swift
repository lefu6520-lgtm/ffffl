//
//  ReminderListView.swift
//  StrongReminder
//
//  Redesigned list view with hero header + card-style rows.
//

import SwiftUI

struct ReminderListView: View {

    @EnvironmentObject private var store: ReminderStore
    @State private var showingEditor = false
    @State private var editingReminder: Reminder?

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.Colors.canvas.ignoresSafeArea()

                if store.reminders.isEmpty {
                    emptyState
                } else {
                    content
                }
            }
            .navigationTitle("强提醒")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        editingReminder = nil
                        showingEditor = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(Theme.Colors.accent)
                    }
                }
            }
            .sheet(isPresented: $showingEditor) {
                ReminderEditView(reminder: nil)
            }
            .sheet(item: $editingReminder) { reminder in
                ReminderEditView(reminder: reminder)
            }
        }
    }

    // MARK: - Content

    private var content: some View {
        ScrollView {
            VStack(spacing: 18) {
                HeroSummaryCard(count: store.reminders.count,
                                strongCount: store.reminders.filter(\.useStrongAlert).count)

                LazyVStack(spacing: 10) {
                    ForEach(store.reminders) { reminder in
                        ReminderCardRow(reminder: reminder)
                            .contentShape(Rectangle())
                            .onTapGesture { editingReminder = reminder }
                            .contextMenu {
                                Button(role: .destructive) {
                                    store.delete(reminder)
                                } label: {
                                    Label("删除", systemImage: "trash")
                                }
                            }
                    }
                }
            }
            .padding(.horizontal, Theme.Metrics.hPadding)
            .padding(.vertical, 12)
        }
    }

    private var emptyState: some View {
        EmptyPlaceholder(
            title: "还没有提醒",
            systemImage: "bell.slash",
            message: "点右上角 ＋ 添加第一个提醒\n开启强提醒后，静音/勿扰也会响。",
            action: (label: "添加提醒", handler: {
                editingReminder = nil
                showingEditor = true
            })
        )
    }
}

// MARK: - Hero

private struct HeroSummaryCard: View {
    let count: Int
    let strongCount: Int

    var body: some View {
        Card {
            HStack(spacing: 16) {
                IconBadge(systemName: "phone.connection.fill",
                          tint: Theme.Colors.accent,
                          size: 48)

                VStack(alignment: .leading, spacing: 4) {
                    Text("\(count) 条提醒")
                        .font(Theme.Typography.cardTitle)
                    Text(strongCount > 0
                         ? "其中 \(strongCount) 条强提醒已启用"
                         : "开启强提醒 = 静音也能响")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
        }
    }
}

// MARK: - Row

private struct ReminderCardRow: View {
    let reminder: Reminder

    var body: some View {
        Card {
            HStack(spacing: 12) {
                IconBadge(
                    systemName: reminder.useStrongAlert ? "phone.fill" : "bell.fill",
                    tint: reminder.useStrongAlert ? Theme.Colors.accent : Theme.Colors.wallet
                )

                VStack(alignment: .leading, spacing: 6) {
                    Text(reminder.title.isEmpty ? "未命名" : reminder.title)
                        .font(Theme.Typography.cardTitle)
                        .lineLimit(1)

                    HStack(spacing: 6) {
                        Image(systemName: "clock")
                        Text(reminder.fireDate.formatted(date: .abbreviated,
                                                        time: .shortened))
                        if reminder.repeatRule != .none {
                            Text("·")
                            Text(reminder.repeatRule.displayName)
                        }
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)

                    HStack(spacing: 6) {
                        if reminder.useStrongAlert {
                            Chip(text: "强提醒",
                                 tint: Theme.Colors.accent,
                                 systemImage: "exclamationmark.triangle.fill")
                        }
                        if !reminder.isEnabled {
                            Chip(text: "已暂停",
                                 tint: Theme.Colors.textSecondary,
                                 systemImage: "pause.fill")
                        }
                    }
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
    }
}
