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
    /// WW-0120: läuft gerade Erstellen oder Einlesen (Lade-Zustand, Knöpfe gesperrt).
    @State private var busy: String?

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
                    Label(BackupView.makeLabel(count: items.count), systemImage: "square.and.arrow.up")
                }
                .disabled(items.isEmpty || busy != nil)
                Button {
                    importing = true
                } label: {
                    Label(T("backup.read"), systemImage: "square.and.arrow.down")
                }
                .disabled(busy != nil)
            } footer: {
                Text(T("backup.read.note"))
            }
            if let busy {
                Section {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text(busy).textRole(.note).foregroundStyle(Color.quietText)
                    }
                    .accessibilityElement(children: .combine)
                }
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
            case .failure:
                note = T("backup.failed")
                Announce.say(T("backup.failed"))  // WW-0153
            }
        }
    }

    private func makeBackup() {
        Haptics.tap()
        note = nil
        busy = T("backup.making")
        // WW-0129: Lesen, Kodieren und Schreiben Teil für Teil im Hintergrund, mit eigenem Datenkontext.
        let container = context.container
        Task { @MainActor in
            do {
                shareURL = try await StackBackup.writeTemporary(container: container, now: .now)
            } catch {
                note = T("backup.makeFailed")
            }
            busy = nil
            Announce.say(note ?? T("backup.made"))
        }
    }

    private func readBackup(_ url: URL) {
        note = nil
        busy = T("backup.reading")
        Task { @MainActor in
            do {
                // WW-0142: Anlegen und Speichern im Hintergrund, in Schritten.
                let outcome = try await StackBackup.read(url, container: context.container)
                note = T("backup.read.done", outcome.added, outcome.skipped)
                Haptics.success()
                // WW-0192: Stapel und Einnahmen frisch lesen (iOS 17 übersieht sonst Teile aus dem Hintergrund-Kontext).
                StackReload.postIfNeeded(added: outcome.added)
            } catch StackBackup.Failure.tooNew {
                note = T("backup.tooNew")
            } catch StackBackup.Failure.partial(let saved) {
                // WW-0151: Teilerfolg ehrlich melden; ein zweiter Versuch ergänzt nur, was fehlt.
                note = BackupView.partialNote(saved: saved)
                StackReload.postIfNeeded(added: saved)
            } catch {
                note = T("backup.failed")
            }
            busy = nil
            Announce.say(note ?? "")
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

// WW-0169: Einzahl statt „1 Teile“ (Bewertung 22:24 Nr. 8).
extension BackupView {
    static func makeLabel(count: Int) -> String {
        count == 1 ? T("backup.make.one") : T("backup.make", count)
    }

    static func partialNote(saved: Int) -> String {
        saved == 1 ? T("backup.partial.one") : T("backup.partial", saved)
    }
}
