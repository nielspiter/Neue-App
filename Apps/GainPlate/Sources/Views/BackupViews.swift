import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import PhotoCore

/// App und Daten › Sicherung (`AD-SICH`, G-28/G-30): verschlüsselte Datei erstellen; „Sicherung einlesen“ öffnet den
/// einen Import (`AD-SICH-EIN`, `BackupImportFlow`) mit Vorschau, Fehlern und Ersetzen oder Abbrechen.
/// Steht direkt unter dem lesbaren Export, damit der Unterschied sichtbar ist: Tabelle zum Lesen, Sicherung zum
/// Wiederherstellen.
struct BackupSection: View {
    @State private var showCreate = false
    @State private var showImport = false

    var body: some View {
        Section {
            Button {
                showCreate = true
            } label: {
                PurposeRow(title: T("bk9.create"), purpose: T("bk9.create.purpose"), systemImage: "lock.doc")
            }
            .buttonStyle(.plain)
            Button {
                showImport = true
            } label: {
                PurposeRow(title: T("bk9.restore"), purpose: T("own4.backup.restore.d"), systemImage: "arrow.down.doc")
            }
            .buttonStyle(.plain)
        } header: {
            Text(T("bk9.section"))
        } footer: {
            Text(T("bk9.footer"))
        }
        .sheet(isPresented: $showCreate) { BackupCreateSheet() }
        .sheet(isPresented: $showImport) { BackupImportFlow(mode: .running) }
        .onAppear {
            if ScreenshotSupport.showsBackup { showCreate = true }
            if ScreenshotSupport.restoreShot != nil { showImport = true }
        }
    }
}

/// Passwort wählen, verschlüsseln, Datei teilen oder in „Dateien“ sichern.
struct BackupCreateSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var password = ""
    @State private var repeated = ""
    @State private var fileURL: URL?
    @State private var error: String?
    @State private var working = false

    private var tooShort: Bool { password.count < BackupCrypto.minPasswordLength }
    private var mismatch: Bool { !repeated.isEmpty && repeated != password }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField(T("bk9.password"), text: $password)
                        .textContentType(.newPassword)
                    SecureField(T("bk9.password.repeat"), text: $repeated)
                        .textContentType(.newPassword)
                } footer: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("bk9.password.hint", BackupCrypto.minPasswordLength))
                        if mismatch { Text(T("bk9.password.mismatch")).foregroundStyle(.red) }
                    }
                }
                Section {
                    if let fileURL {
                        ShareLink(item: fileURL) {
                            Label(T("bk9.share"), systemImage: "square.and.arrow.up")
                        }
                    } else {
                        Button {
                            make()
                        } label: {
                            HStack {
                                Text(working ? T("bk9.making") : T("bk9.make"))
                                Spacer()
                                if working { ProgressView() }
                            }
                        }
                        .disabled(tooShort || repeated != password || working)
                    }
                } footer: {
                    if let error {
                        Text(error)
                    } else if let fileURL {
                        Text(T("bk9.ready", fileURL.lastPathComponent) + " " + T("bk9.ready.hint"))
                    } else {
                        Text(T("bk9.create.purpose"))
                    }
                }
            }
            .navigationTitle(T("bk9.create"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("bk9.close")) { dismiss() } }
            }
        }
    }

    private func make() {
        error = nil
        working = true
        // Erst „Wird verschlüsselt …“ zeigen, dann rechnen (auf dem iPhone, ohne Netz).
        Task { @MainActor in
            await Task.yield()
            defer { working = false }
            do {
                let data = try BackupArchive.make(context: context, password: password)
                let url = FileManager.default.temporaryDirectory.appendingPathComponent(BackupArchive.fileName())
                try data.write(to: url, options: [.atomic, .completeFileProtection])
                fileURL = url
                Haptics.success()
            } catch let failure as BackupError {
                error = failure.message
            } catch {
                // Hier scheitert nur noch das Schreiben der Datei.
                self.error = T("export.failed")
            }
        }
    }
}

extension ScreenshotSupport {
    /// `-showBackup YES`: im Profil ist „Sicherung erstellen“ gleich offen (Bild 9f).
    static var showsBackup: Bool { UserDefaults.standard.bool(forKey: "showBackup") }
}
