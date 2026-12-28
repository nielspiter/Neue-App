import PDFKit
import PhotoCore
import SwiftUI
import UniformTypeIdentifiers

/// Speisekarte als PDF, z. B. von der Webseite des Lokals: Die ersten drei Seiten werden auf dem iPhone zu Bildern und gehen
/// denselben Weg wie Fotos (Zustimmung, Gratis-Zähler, Auswertung). Die Datei selbst wird nicht verschickt und nicht behalten.
enum KartePDF {
    /// So viele Seiten wie mit der Kamera.
    static let maxSeiten = 3
    /// Lange Seite in Punkten, wie beim Senden mit kleiner Schrift (`sendsFineDetail`).
    static let langeSeite: CGFloat = 2048

    struct Karte {
        let seiten: [UIImage]
        /// Seiten in der Datei; gelesen werden nur die ersten drei.
        let seitenImPDF: Int
        var istGekuerzt: Bool { seitenImPDF > KartePDF.maxSeiten }
    }

    enum Fehler: String, Error, CaseIterable {
        /// Mit Kennwort geschützt.
        case gesperrt
        /// Keine Seiten, nur leere Seiten oder kein lesbares PDF.
        case leer

        var titel: String { T("pdf.\(rawValue).title") }
        var text: String { T("pdf.\(rawValue).d") }
    }

    /// Öffnet die gewählte Datei abseits der Oberfläche.
    static func laden(_ url: URL) async throws -> Karte {
        try await Task.detached(priority: .userInitiated) {
            let offen = url.startAccessingSecurityScopedResource()
            defer { if offen { url.stopAccessingSecurityScopedResource() } }
            guard let data = try? Data(contentsOf: url) else { throw Fehler.leer }
            return try lesen(data)
        }.value
    }

    static func lesen(_ data: Data) throws -> Karte {
        guard let pdf = PDFDocument(data: data) else { throw Fehler.leer }
        guard !pdf.isLocked else { throw Fehler.gesperrt }
        let bilder = (0..<min(pdf.pageCount, maxSeiten)).compactMap { pdf.page(at: $0).flatMap(bild) }.filter { !istLeer($0) }
        guard !bilder.isEmpty else { throw Fehler.leer }
        return Karte(seiten: bilder, seitenImPDF: pdf.pageCount)
    }

    /// Eine Seite auf weißem Grund, aufrecht (gedrehte Seiten dreht das System).
    private static func bild(_ seite: PDFPage) -> UIImage? {
        let rahmen = seite.bounds(for: .cropBox)
        guard rahmen.width > 0, rahmen.height > 0 else { return nil }
        let gedreht = seite.rotation % 180 != 0
        let groesse = gedreht ? CGSize(width: rahmen.height, height: rahmen.width) : rahmen.size
        let faktor = langeSeite / max(groesse.width, groesse.height)
        let ziel = CGSize(width: max(1, (groesse.width * faktor).rounded()), height: max(1, (groesse.height * faktor).rounded()))
        let vorschau = seite.thumbnail(of: ziel, for: .cropBox)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: ziel, format: format).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: ziel))
            vorschau.draw(in: CGRect(origin: .zero, size: ziel))
        }
    }

    /// Überall dieselbe Helligkeit: Auf der Seite steht nichts.
    static func istLeer(_ bild: UIImage) -> Bool {
        guard let inhalt = bild.cgImage else { return false }
        let seite = 96
        var werte = [UInt8](repeating: 255, count: seite * seite)
        let gezeichnet = werte.withUnsafeMutableBytes { speicher -> Bool in
            guard let context = CGContext(data: speicher.baseAddress, width: seite, height: seite, bitsPerComponent: 8, bytesPerRow: seite,
                                          space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            context.interpolationQuality = .high
            context.draw(inhalt, in: CGRect(x: 0, y: 0, width: seite, height: seite))
            return true
        }
        guard gezeichnet, let dunkel = werte.min(), let hell = werte.max() else { return false }
        return hell - dunkel < 3
    }
}

/// Datei wählen, lesen und die Seiten melden. Kennwort, leere Datei und mehr als drei Seiten werden vorher gesagt.
struct KartePDFWahl: ViewModifier {
    @Binding var istOffen: Bool
    let onSeiten: ([UIImage]) -> Void
    @State private var fehler: KartePDF.Fehler?
    @State private var lange: KartePDF.Karte?

    func body(content: Content) -> some View {
        content
            .fileImporter(isPresented: $istOffen, allowedContentTypes: [.pdf]) { wahl in
                switch wahl {
                case .success(let url): lesen(url)
                case .failure: fehler = .leer
                }
            }
            .alert(fehler?.titel ?? "", isPresented: Binding(get: { fehler != nil }, set: { if !$0 { fehler = nil } }), presenting: fehler) { _ in
                Button(T("common.close"), role: .cancel) {}
            } message: { Text($0.text) }
            .alert(T("pdf.long.title"), isPresented: Binding(get: { lange != nil }, set: { if !$0 { lange = nil } }), presenting: lange) { karte in
                Button(T("pdf.long.go")) {
                    Task { @MainActor in
                        try? await Task.sleep(nanoseconds: 400_000_000)
                        onSeiten(karte.seiten)
                    }
                }
                Button(T("common.cancel"), role: .cancel) {}
            } message: { Text(T("pdf.long.d", $0.seitenImPDF)) }
    }

    private func lesen(_ url: URL) {
        Task { @MainActor in
            do {
                let karte = try await KartePDF.laden(url)
                // Erst wenn die Dateiauswahl zu ist, kann die nächste Seite aufgehen.
                try? await Task.sleep(nanoseconds: 400_000_000)
                if karte.istGekuerzt { lange = karte } else { onSeiten(karte.seiten) }
            } catch {
                try? await Task.sleep(nanoseconds: 400_000_000)
                fehler = error as? KartePDF.Fehler ?? .leer
            }
        }
    }
}
