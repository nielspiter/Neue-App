import SwiftUI
import UniformTypeIdentifiers

/// „Sichern und Einlesen“: alles in eine Datei, die der Nutzer selbst ablegt, und daraus wieder zurück.
struct BackupView: View {
    @Environment(BillingStore.self) private var store
    @State private var work: Work?
    @State private var file: BackupFile?
    @State private var picks = false
    @State private var report: BusinessBackup.Report?
    @State private var saveProblem: BusinessBackup.Problem?
    @State private var readProblem: BusinessBackup.Problem?

    private enum Work { case saving, reading }

    private struct BackupFile: Identifiable {
        let id = UUID()
        let url: URL
    }

    private static let folder = "sicherung"

    var body: some View {
        List {
            Section {
                row(T("backup.save"), isWorking: work == .saving, action: save)
                    .sheet(item: $file, onDismiss: { Self.removeFile() }) { item in
                        ShareSheet(items: [item.url], subject: item.url.lastPathComponent, message: nil) { _ in file = nil }
                            .ignoresSafeArea()
                            .presentationDetents([.medium, .large])
                    }
            } footer: {
                Text(saveProblem.map { text($0) } ?? T("backup.save.footer"))
            }
            Section {
                row(T("backup.read"), isWorking: work == .reading) { picks = true }
                    .fileImporter(isPresented: $picks, allowedContentTypes: [.data]) { result in
                        switch result {
                        case .success(let url): read(url)
                        case .failure:
                            report = nil
                            readProblem = .unopened
                        }
                    }
            } footer: {
                Text(readProblem.map { text($0) } ?? T("backup.read.footer"))
            }
            if let report {
                Section {
                    ForEach(Self.lines(report), id: \.self) { Text($0) }
                } header: {
                    Text(T("backup.result"))
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Palette.soft.ignoresSafeArea())
    }

    private func row(_ title: String, isWorking: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                Spacer(minLength: 8)
                if isWorking { ProgressView() }
            }
        }
        .disabled(work != nil)
    }

    private func save() {
        work = .saving
        saveProblem = nil
        Task { @MainActor in
            defer { work = nil }
            guard store.loadProblem != .unavailable else {
                saveProblem = .unavailable
                return
            }
            let data = store.data, name = BusinessBackup.fileName(.now), folder = Self.folder
            let result = await Task.detached { () -> Result<URL, BusinessBackup.Problem> in
                do {
                    let content = try BusinessBackup.collect(data).encoded()
                    // Nur eine Datei herausgeben, die sich auch wieder einlesen lässt.
                    _ = try BusinessBackup.read(content)
                    guard let url = SharedFiles.write(content, name: name, folder: folder) else { return .failure(.notSaved) }
                    return .success(url)
                } catch {
                    return .failure(error as? BusinessBackup.Problem ?? .unreadable)
                }
            }.value
            switch result {
            case .success(let url): file = BackupFile(url: url)
            case .failure(let problem): saveProblem = problem
            }
        }
    }

    private func read(_ url: URL) {
        work = .reading
        readProblem = nil
        report = nil
        Task { @MainActor in
            defer { work = nil }
            let result = await Task.detached { () -> Result<BusinessBackup, BusinessBackup.Problem> in
                let isScoped = url.startAccessingSecurityScopedResource()
                defer { if isScoped { url.stopAccessingSecurityScopedResource() } }
                do {
                    return .success(try BusinessBackup.open(url))
                } catch {
                    return .failure(error as? BusinessBackup.Problem ?? .damaged)
                }
            }.value
            do {
                report = try result.get().restore(into: store)
            } catch {
                readProblem = error as? BusinessBackup.Problem ?? .damaged
            }
        }
    }

    /// Die Kopie im Zwischenspeicher verschwindet, sobald sie weitergegeben ist.
    private static func removeFile() {
        try? FileManager.default.removeItem(at: SharedFiles.root.appendingPathComponent(folder, isDirectory: true))
    }

    private func text(_ problem: BusinessBackup.Problem) -> String {
        switch problem {
        case .damaged: T("backup.error.damaged")
        case .unopened: T("backup.error.unopened")
        case .newer: T("backup.error.newer")
        case .unreadable: T("backup.error.unreadable")
        case .notSaved: T("backup.error.space")
        case .unavailable: T("storage.unavailable.title")
        }
    }

    /// Das Ergebnis in Zeilen; was nicht übernommen wurde, steht mit Nummer da.
    static func lines(_ report: BusinessBackup.Report) -> [String] {
        var lines = [T("backup.result.added", report.added)]
        if report.unchanged > 0 { lines.append(T("backup.result.unchanged", report.unchanged)) }
        if report.customers > 0 { lines.append(T("backup.result.customers", report.customers)) }
        if report.articles > 0 { lines.append(T("backup.result.articles", report.articles)) }
        if report.tookCompany { lines.append(T("backup.result.company")) }
        if !report.kept.isEmpty { lines.append(T("backup.result.kept", report.kept.joined(separator: ", "))) }
        if !report.skipped.isEmpty { lines.append(T("backup.result.skipped", report.skipped.joined(separator: ", "))) }
        if !report.renumbered.isEmpty {
            lines.append(T("backup.result.renumbered", report.renumbered.map { $0.old + " → " + $0.new }.joined(separator: ", ")))
        }
        return lines
    }
}
