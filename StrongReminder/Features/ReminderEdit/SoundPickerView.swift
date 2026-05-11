//
//  SoundPickerView.swift
//  StrongReminder
//
//  Lets the user pick a reminder sound. Supports:
//    - System default
//    - Bundled sounds (under Resources/Sounds/)
//    - User-imported sounds (via document picker)
//

import SwiftUI
import AVFoundation
import UniformTypeIdentifiers

struct SoundPickerView: View {

    @Binding var selected: String
    @Environment(\.dismiss) private var dismiss

    @State private var userSounds: [String] = []
    @State private var showImporter = false
    @State private var player: AVAudioPlayer?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    row(name: SoundManager.defaultSoundKey, display: "系统默认")
                }

                if !SoundManager.bundledSounds.isEmpty {
                    Section("内置") {
                        ForEach(SoundManager.bundledSounds, id: \.self) { name in
                            row(name: name, display: name)
                        }
                    }
                }

                Section("自定义") {
                    ForEach(userSounds, id: \.self) { name in
                        row(name: name, display: name)
                    }
                    Button {
                        showImporter = true
                    } label: {
                        Label("从文件导入…", systemImage: "plus")
                    }
                }
            }
            .navigationTitle("选择铃声")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
            .fileImporter(isPresented: $showImporter,
                          allowedContentTypes: [.audio],
                          allowsMultipleSelection: false) { result in
                handleImport(result)
            }
            .onAppear(perform: loadUserSounds)
        }
    }

    private func row(name: String, display: String) -> some View {
        Button {
            selected = name
            preview(name: name)
        } label: {
            HStack {
                Text(display)
                    .foregroundStyle(.primary)
                Spacer()
                if selected == name {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.blue)
                }
            }
        }
    }

    private func loadUserSounds() {
        let fm = FileManager.default
        guard let dir = try? fm.url(for: .libraryDirectory,
                                    in: .userDomainMask,
                                    appropriateFor: nil,
                                    create: false)
            .appendingPathComponent("Sounds", isDirectory: true),
              fm.fileExists(atPath: dir.path) else {
            userSounds = []
            return
        }
        let files = (try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)) ?? []
        userSounds = files
            .filter { ["caf", "aiff", "wav"].contains($0.pathExtension.lowercased()) }
            .map { $0.lastPathComponent }
            .sorted()
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let source = urls.first else { return }
            // gain access to security-scoped resource
            let needsStop = source.startAccessingSecurityScopedResource()
            defer { if needsStop { source.stopAccessingSecurityScopedResource() } }
            do {
                let fileName = try SoundManager.importUserSound(from: source)
                loadUserSounds()
                selected = fileName
            } catch {
                print("Import sound failed: \(error)")
            }
        case .failure(let error):
            print("File picker failed: \(error)")
        }
    }

    private func preview(name: String) {
        guard name != SoundManager.defaultSoundKey else { return }
        let fm = FileManager.default
        // user sounds first
        if let libSounds = try? fm.url(for: .libraryDirectory,
                                       in: .userDomainMask,
                                       appropriateFor: nil,
                                       create: false)
            .appendingPathComponent("Sounds")
            .appendingPathComponent(name),
           fm.fileExists(atPath: libSounds.path) {
            play(url: libSounds)
            return
        }
        // bundled
        if let bundleURL = Bundle.main.url(forResource: (name as NSString).deletingPathExtension,
                                           withExtension: (name as NSString).pathExtension) {
            play(url: bundleURL)
        }
    }

    private func play(url: URL) {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback)
            try AVAudioSession.sharedInstance().setActive(true)
            player = try AVAudioPlayer(contentsOf: url)
            player?.play()
        } catch {
            print("Preview failed: \(error)")
        }
    }
}
