import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import PhotoCore

/// Profil, Abschnitt „Sicherung“ (G-28): verschlüsselte Datei erstellen und wieder einlesen. Steht direkt unter dem
/// lesbaren Export, damit der Unterschied sichtbar ist: Tabelle zum Lesen, Sicherung zum Wiederherstellen.
struct BackupSection: View {
    @State private var showCreate = false
    @State private var showImporter = false
    @State private var importFile: ImportedBackup?
    @State private var importError: String?

    struct ImportedBackup: Identifiable {
        let id = UUID()
        let data: Data
    }

    var body: some View {
        Section {
            Button {
                showCreate = true
            } label: {
                PurposeRow(title: T("bk9.create"), purpose: T("bk9.create.purpose"), systemImage: "lock.doc")
            }
            .buttonStyle(.plain)
            Button {
                showImporter = true
            } label: {
                PurposeRow(title: T("bk9.restore"), purpose: T("bk9.restore.purpose"), systemImage: "arrow.down.doc")
            }
            .buttonStyle(.plain)
            if let importError {
                Text(importError).font(.footnote).foregroundStyle(.secondary)
            }
        } header: {
            Text(T("bk9.section"))
        } footer: {
            Text(T("bk9.footer"))
        }
        .sheet(isPresented: $showCreate) { BackupCreateSheet() }
        .sheet(item: $importFile) { file in BackupRestoreSheet(file: file.data) }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.gainplateBackup, .data]) { result in
            importError = nil
            guard case .success(let url) = result else { return }
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            if let data = try? Data(contentsOf: url) {
                importFile = ImportedBackup(data: data)
            } else {
                importError = T("bk9.error.read")
            }
        }
        .onAppear {
            if ScreenshotSupport.showsBackup { showCreate = true }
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
                self.error = T("bk9.error.damaged")
            }
        }
    }
}

/// Passwort eingeben, Inhalt prüfen, dann nach Rückfrage alles ersetzen.
struct BackupRestoreSheet: View {
    let file: Data
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @State private var password = ""
    @State private var payload: BackupPayload?
    @State private var error: String?
    @State private var confirm = false
    @State private var done = false

    var body: some View {
        NavigationStack {
            Form {
                if done {
                    Section {
                        Label(T("bk9.done"), systemImage: "checkmark.circle")
                    }
                } else if let payload {
                    Section {
                        Text(summary(payload))
                    } header: {
                        Text(T("bk9.summary.title", payload.created.formatted(date: .abbreviated, time: .shortened)))
                    } footer: {
                        // Schutz gilt vor der ersten Anzeige (V3 Nr. 4): Vorschau nennt nur Mengen, eingelesene
                        // Einstellungen wie Bilanz und Abzeichen bleiben im Schutzfall aus.
                        if Protection(plan: planStore.plan).isActive {
                            Text(T("prot4.import.protected"))
                        }
                    }
                    Section {
                        Button(T("bk9.replace"), role: .destructive) { confirm = true }
                    } footer: {
                        Text(T("bk9.replace.confirm"))
                    }
                } else {
                    Section {
                        SecureField(T("bk9.password"), text: $password)
                            .textContentType(.password)
                        Button(T("bk9.check")) { check() }
                            .disabled(password.isEmpty)
                    } footer: {
                        Text(error ?? T("bk9.restore.purpose"))
                    }
                }
            }
            .navigationTitle(T("bk9.restore"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("bk9.close")) { dismiss() } }
            }
            // Die auffälligste Taste ist „Abbrechen“, nicht das Ersetzen (Lehre aus dem Video, Abschnitt 1).
            .confirmationDialog(T("bk9.replace"), isPresented: $confirm, titleVisibility: .visible) {
                Button(T("bk9.replace"), role: .destructive) { restore() }
                Button(T("bk9.cancel"), role: .cancel) {}
            } message: {
                Text(T("bk9.replace.confirm"))
            }
        }
    }

    private func summary(_ p: BackupPayload) -> String {
        let others = p.measures.count + p.ownDishes.count + p.favorites.count + p.bodyFat.count + p.cycleDays.count
            + p.ownFoods.count + p.plannedMeals.count
        return T("bk9.summary", p.meals.count, p.weights.count, p.progressPhotos.count, others)
    }

    private func check() {
        error = nil
        do {
            payload = try BackupArchive.read(file, password: password)
        } catch let failure as BackupError {
            error = failure.message
        } catch {
            self.error = T("bk9.error.damaged")
        }
    }

    private func restore() {
        guard let payload else { return }
        do {
            try BackupArchive.restore(payload, into: context)
            planStore.reloadFromStorage()
            Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
            Haptics.success()
            done = true
        } catch {
            self.error = T("bk9.error.damaged")
            self.payload = nil
        }
    }
}

extension ScreenshotSupport {
    /// `-showBackup YES`: im Profil ist „Sicherung erstellen“ gleich offen (Bild 9f).
    static var showsBackup: Bool { UserDefaults.standard.bool(forKey: "showBackup") }
}
