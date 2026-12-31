import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import PhotoCore

/// Daten sichern, einlesen und als Tabelle mitnehmen. Alles gratis und ohne Konto.
struct BackupScreen: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]

    @State private var backupURL: URL?
    /// Es gibt etwas zu sichern, die Datei ließ sich aber nicht schreiben.
    @State private var backupFailed = false
    @State private var tableURL: URL?
    @State private var importing = false
    @State private var message: Message?

    struct Message: Identifiable {
        let id = UUID()
        let title: String
        let text: String
    }

    var body: some View {
        List {
            Section {
                if let backupURL {
                    ShareLink(item: backupURL) { row(T("backup.save")) }
                } else {
                    Text(T(backupFailed ? "edit.failed.msg" : "backup.empty")).foregroundStyle(Brand.muted)
                }
                Button { importing = true } label: { row(T("backup.load")) }
            } footer: {
                Text(T("backup.footer"))
            }
            if let tableURL {
                Section {
                    ShareLink(item: tableURL) { row(T("me.export")) }
                } footer: {
                    Text(T("backup.table.footer"))
                }
            }
        }
        .navigationTitle(T("backup.title"))
        .navigationBarTitleDisplayMode(.inline)
        .task(id: workouts.count) { refresh() }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
            load(result)
        }
        .alert(item: $message) { message in
            Alert(title: Text(message.title), message: Text(message.text), dismissButton: .default(Text(T("common.close"))))
        }
    }

    private func row(_ title: String) -> some View {
        Text(title)
            .font(Brand.font(.body, weight: .medium))
            .foregroundStyle(Brand.ink)
            .frame(maxWidth: .infinity, minHeight: 32, alignment: .leading)
    }

    private func refresh() {
        do {
            backupURL = try LogBackup.writeFile(from: context)
            backupFailed = false
        } catch {
            backupURL = nil
            backupFailed = true
        }
        tableURL = LogExport.writeCSV(workouts, custom: custom)
    }

    private func load(_ result: Swift.Result<URL, Error>) {
        // Abbrechen ist kein Fehler; iOS meldet dann nichts.
        guard case let .success(url) = result else { return }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        do {
            let backup = try LogBackup.read((try? Data(contentsOf: url)) ?? Data())
            let added = try backup.restore(into: context)
            message = added.total == 0
                ? Message(title: T("backup.loaded"), text: T("backup.loaded.nothing"))
                : Message(title: T("backup.loaded"), text: T("backup.loaded.msg", added.workouts, added.routines, added.lifts, added.measures))
            refresh()
        } catch LogBackup.Failure.newer {
            message = Message(title: T("backup.failed"), text: T("backup.failed.newer"))
        } catch LogBackup.Failure.unreadable {
            message = Message(title: T("backup.failed"), text: T("backup.failed.msg"))
        } catch {
            // Datei in Ordnung, aber das Speichern ging nicht (Speicher voll).
            message = Message(title: T("backup.failed"), text: T("edit.failed.msg"))
        }
    }
}
