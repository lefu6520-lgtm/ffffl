//
//  ReminderListView.swift
//  StrongReminder
//

import SwiftUI

struct ReminderListView: View {

    @EnvironmentObject private var store: ReminderStore
    @State private var showingEditor = false
    @State private var editingReminder: Reminder?

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.reminders) { reminder in
                    ReminderRow(reminder: reminder)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            editingReminder = reminder
                        }
                }
                .onDelete { indexSet in
                    indexSet.map { store.reminders[$0] }.forEach(store.delete)
                }
            }
            .navigationTitle("强提醒")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        editingReminder = nil
                        showingEditor = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingEditor) {
                ReminderEditView(reminder: nil)
            }
            .sheet(item: $editingReminder) { reminder in
                ReminderEditView(reminder: reminder)
            }
            .overlay {
                if store.reminders.isEmpty {
                    ContentUnavailableView(
                        "还没有提醒",
                        systemImage: "bell.slash",
                        description: Text("点右上角 + 添加一个")
                    )
                }
            }
        }
    }
}

private struct ReminderRow: View {
    let reminder: Reminder

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(reminder.title).font(.headline)
                Text(reminder.fireDate.formatted(date: .abbreviated, time: .shortened))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if reminder.useStrongAlert {
                Label("强", systemImage: "phone.fill")
                    .labelStyle(.iconOnly)
                    .foregroundStyle(.red)
            }
            Image(systemName: reminder.isEnabled ? "bell.fill" : "bell.slash")
                .foregroundStyle(reminder.isEnabled ? .blue : .gray)
        }
    }
}
