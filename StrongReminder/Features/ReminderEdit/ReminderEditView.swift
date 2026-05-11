//
//  ReminderEditView.swift
//  StrongReminder
//

import SwiftUI

struct ReminderEditView: View {

    @EnvironmentObject private var store: ReminderStore
    @Environment(\.dismiss) private var dismiss

    private let editing: Reminder?

    @State private var title: String
    @State private var body_: String
    @State private var fireDate: Date
    @State private var soundName: String
    @State private var useStrongAlert: Bool
    @State private var repeatRule: Reminder.RepeatRule
    @State private var isEnabled: Bool

    @State private var showingSoundPicker = false

    init(reminder: Reminder?) {
        self.editing = reminder
        _title          = State(initialValue: reminder?.title ?? "")
        _body_          = State(initialValue: reminder?.body ?? "")
        _fireDate       = State(initialValue: reminder?.fireDate ?? Date().addingTimeInterval(60))
        _soundName      = State(initialValue: reminder?.soundName ?? SoundManager.defaultSoundKey)
        _useStrongAlert = State(initialValue: reminder?.useStrongAlert ?? false)
        _repeatRule     = State(initialValue: reminder?.repeatRule ?? .none)
        _isEnabled      = State(initialValue: reminder?.isEnabled ?? true)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("内容") {
                    TextField("标题", text: $title)
                    TextField("备注", text: $body_, axis: .vertical)
                        .lineLimit(3, reservesSpace: true)
                }

                Section("时间") {
                    DatePicker("提醒时间", selection: $fireDate)
                    Picker("重复", selection: $repeatRule) {
                        ForEach(Reminder.RepeatRule.allCases) { rule in
                            Text(rule.displayName).tag(rule)
                        }
                    }
                }

                Section("铃声") {
                    Button {
                        showingSoundPicker = true
                    } label: {
                        HStack {
                            IconBadge(systemName: "music.note",
                                      tint: Theme.Colors.wallet,
                                      size: 28)
                            Text("铃声")
                                .foregroundStyle(.primary)
                            Spacer()
                            Text(displaySoundName)
                                .foregroundStyle(.secondary)
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                    }
                }

                Section {
                    Toggle(isOn: $useStrongAlert) {
                        HStack {
                            IconBadge(systemName: "phone.fill",
                                      tint: Theme.Colors.accent,
                                      size: 28)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("强提醒（伪来电）")
                                Text("静音/勿扰下也会响铃振动")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                } header: {
                    Text("强度")
                } footer: {
                    if useStrongAlert {
                        Text("到点将以来电界面弹出，接听=已读，挂断=稍后提醒。")
                    }
                }

                Section {
                    Toggle("启用", isOn: $isEnabled)
                }

                if editing != nil {
                    Section {
                        Button("删除", role: .destructive) {
                            if let editing {
                                store.delete(editing)
                                dismiss()
                            }
                        }
                    }
                }
            }
            .tint(Theme.Colors.accent)
            .navigationTitle(editing == nil ? "新建提醒" : "编辑提醒")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("保存", action: save)
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                        .foregroundStyle(Theme.Colors.accent)
                }
            }
            .sheet(isPresented: $showingSoundPicker) {
                SoundPickerView(selected: $soundName)
            }
        }
    }

    private var displaySoundName: String {
        soundName == SoundManager.defaultSoundKey ? "系统默认" : soundName
    }

    private func save() {
        var reminder = editing ?? Reminder(title: "", body: "", fireDate: Date(),
                                           soundName: SoundManager.defaultSoundKey,
                                           useStrongAlert: false)
        reminder.title          = title
        reminder.body           = body_
        reminder.fireDate       = fireDate
        reminder.soundName      = soundName
        reminder.useStrongAlert = useStrongAlert
        reminder.repeatRule     = repeatRule
        reminder.isEnabled      = isEnabled

        if editing == nil {
            store.add(reminder)
        } else {
            store.update(reminder)
        }
        dismiss()
    }
}
