import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import PhotoCore

/// WW-0110 (nur mit `NewSurface.isOn`): Profil › „Sicherung“. Ganzen Stapel als Datei sichern und wieder einlesen.
/// Regeln in `StackBackup`. Ohne eigene Animation.
struct BackupView: View {
    @Environment(\.modelContext) private var context
    @Query private var items: [ClosetItem]

    @State private var shareURL: URL?
    @State private var importing = false
    @State private var note: String?

    var body: some View {
        Form {
            Section {
                Text(T("backup.lead")).textRole(.body).fixedSize(horizontal: false, vertical: true)
                Text(T("backup.privacy")).textRole(.note).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Section {
                Button {
                    makeBackup()
                } label: {
                    Label(T("backup.make", items.count), systemImage: "square.and.arrow.up")
                }
                .disabled(items.isEmpty)
                Button {
                    importing = true
                } label: {
                    Label(T("backup.read"), systemImage: "square.and.arrow.down")
                }
            } footer: {
                Text(T("backup.read.note"))
            }
            if let note {
                Section { Text(note).textRole(.note) }
            }
        }
        .navigationTitle(T("backup.title"))
        .sheet(item: Binding(get: { shareURL.map(SharedFile.init) }, set: { if $0 == nil { shareURL = nil } })) { file in
            ShareSheet(items: [file.url]) { _ in
                try? FileManager.default.removeItem(at: file.url)
                shareURL = nil
            }
        }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
            switch result {
            case .success(let url): readBackup(url)
            case .failure: note = T("backup.failed")
            }
        }
    }

    private func makeBackup() {
        do {
            shareURL = try StackBackup.writeTemporary(items, now: .now)
            note = nil
        } catch {
            note = T("backup.failed")
        }
        Haptics.tap()
    }

    private func readBackup(_ url: URL) {
        do {
            let outcome = try StackBackup.read(url, into: context)
            note = T("backup.read.done", outcome.added, outcome.skipped)
            Haptics.success()
        } catch StackBackup.Failure.tooNew {
            note = T("backup.tooNew")
        } catch {
            note = T("backup.failed")
        }
    }
}

/// Datei für das Teilen-Blatt.
private struct SharedFile: Identifiable {
    let url: URL
    var id: String { url.path }
}

/// Zeile im Profil.
struct BackupSettingRow: View {
    var body: some View {
        NavigationLink {
            BackupView()
        } label: {
            ProfileToggleLabel(title: T("backup.title"), note: T("backup.profile.note"))
        }
    }
}
