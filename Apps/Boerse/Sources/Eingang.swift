import SwiftUI
import UIKit

/// Aus einer anderen App geteilter Beleg, nur im Arbeitsspeicher.
struct GeteilteDatei: Equatable {
    let daten: Data
    let istPDF: Bool

    func lies() async -> DokumentLeser.GelesenesDokument {
        if istPDF { return await DokumentLeser.lies(ausPDFDaten: daten) }
        guard let bild = UIImage(data: daten) else { return .leer }
        return await DokumentLeser.lies(aus: [bild])
    }

    /// Was im Lesemoment zu sehen ist.
    func vorschau() -> UIImage? { Leseblick.ersteSeite(daten, istPDF: istPDF) }
}

/// Dateien, die nie liegen bleiben dürfen: iOS legt für jeden geteilten Beleg eine vollständige Kopie in den Eingangsordner der App
/// (mit Name, Adresse, IBAN). Sie wird sofort beim Öffnen in den Speicher geholt und gelöscht, nicht erst nach dem Lesen.
struct Eingang {
    let ordner: URL
    let export: URL

    static let app = Eingang(
        ordner: FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("Inbox", isDirectory: true),
        export: FileManager.default.temporaryDirectory.appendingPathComponent("Belego.csv")
    )

    /// Holt den Inhalt und löscht die Kopie. Dateien außerhalb des Eingangsordners bleiben unberührt (sie gehören dem Nutzer).
    func hole(_ url: URL) -> GeteilteDatei? {
        let zugriff = url.startAccessingSecurityScopedResource()
        defer { if zugriff { url.stopAccessingSecurityScopedResource() } }
        let daten = try? Data(contentsOf: url)
        if liegtImEingang(url) { try? FileManager.default.removeItem(at: url) }
        return daten.map { GeteilteDatei(daten: $0, istPDF: url.pathExtension.lowercased() == "pdf" || $0.starts(with: Data("%PDF".utf8))) }
    }

    func liegtImEingang(_ url: URL) -> Bool {
        url.resolvingSymlinksInPath().path.hasPrefix(ordner.resolvingSymlinksInPath().path + "/")
    }

    /// „Alle Depotdaten löschen“: Eingangsordner und Export-Datei weg.
    func leere() {
        leereOrdner()
        leereExport()
    }

    func leereOrdner() {
        let dateien = (try? FileManager.default.contentsOfDirectory(at: ordner, includingPropertiesForKeys: nil)) ?? []
        for datei in dateien { try? FileManager.default.removeItem(at: datei) }
    }

    func leereExport() { try? FileManager.default.removeItem(at: export) }
}

/// Was über eine geteilte Datei zu sagen ist.
enum Eingangsmeldung: String {
    /// Gerade ist noch ein Beleg offen; die Datei kommt danach dran.
    case wartet
    /// Die Datei ließ sich nicht öffnen.
    case unlesbar

    var titel: String { self == .wartet ? T("shared.waiting.title") : T("shared.unread.title") }
    var text: String { self == .wartet ? T("shared.waiting.text") : T("shared.unread.text") }
}

extension View {
    func eingangsHinweis(_ meldung: Binding<Eingangsmeldung?>) -> some View {
        alert(meldung.wrappedValue?.titel ?? "", isPresented: Binding(get: { meldung.wrappedValue != nil }, set: { if !$0 { meldung.wrappedValue = nil } }),
              presenting: meldung.wrappedValue) { _ in
            Button(T("common.done"), role: .cancel) {}
        } message: { Text($0.text) }
    }
}
