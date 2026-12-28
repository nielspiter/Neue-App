import Foundation

/// Alle vergebenen Rechnungen als eine ZIP-Datei: je Rechnung das PDF, wie es verschickt wurde, und die XRechnung, wenn es eine gibt.
/// Entwürfe und Angebote sind nicht dabei. Die Datei entsteht nur auf dem Gerät; der Nutzer teilt sie selbst.
@MainActor
enum InvoiceArchive {
    static let fileName = "Rechnungen.zip"
    private static let folder = "alle"

    static func documents(in store: BillingStore) -> [BillingDocument] {
        store.documents.filter(CSVExport.belongs).sorted { ($0.issueDate, $0.number) < ($1.issueDate, $1.number) }
    }

    /// Schreibt die einzelnen Dateien in den Ordner zum Teilen und liefert ihre Adressen; `nil`, wenn eine sich nicht schreiben ließ.
    static func files(from store: BillingStore) -> [URL]? {
        try? FileManager.default.removeItem(at: SharedFiles.root.appendingPathComponent(folder, isDirectory: true))
        var urls: [URL] = []
        var names: Set<String> = []
        for doc in documents(in: store) {
            let company = store.issuer(for: doc)
            let checks = store.checks(for: doc)
            let sentXML = SentArchive.file("xml", for: doc.id) != nil
            let now = SendSituation(doc: doc, checks: checks, hasSentXML: sentXML)
            // Eine unvollständige XRechnung kommt auch hier nicht heraus.
            for file in SendFiles.contents(doc: doc, company: company, includeXML: sentXML || now.shareXML) {
                // „2026/17“ und „2026-17“ ergeben denselben Dateinamen: Keine Rechnung überschreibt eine andere.
                let isNew = names.insert(file.name.lowercased()).inserted
                let name = isNew ? file.name : String(doc.id.uuidString.prefix(8)) + "-" + file.name
                guard let url = SharedFiles.write(file.data, name: name, folder: folder + "/Rechnungen") else { return nil }
                urls.append(url)
            }
        }
        return urls
    }

    static func write(from store: BillingStore) -> URL? {
        guard let files = files(from: store), let source = files.first?.deletingLastPathComponent() else { return nil }
        let target = SharedFiles.root.appendingPathComponent(folder, isDirectory: true).appendingPathComponent(fileName)
        var result: URL?
        // Für einen Ordner liefert iOS hier selbst eine fertige ZIP-Datei; sie gilt nur innerhalb dieses Aufrufs.
        NSFileCoordinator().coordinate(readingItemAt: source, options: .forUploading, error: nil) { zip in
            try? FileManager.default.removeItem(at: target)
            if (try? FileManager.default.copyItem(at: zip, to: target)) != nil { result = target }
        }
        return result
    }
}
