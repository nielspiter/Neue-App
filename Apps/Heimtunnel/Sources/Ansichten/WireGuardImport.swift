import AVFoundation
import SwiftUI
import VisionKit

/// WireGuard einlesen (Teil von `EinrichtenAnsicht`, TECHNIK.md „WireGuard“ Nr. 3): Einstellungen der FRITZ!Box per QR-Code (Kamera, VisionKit)
/// oder als Datei (.conf) einlesen und mit `WireGuardKonfig` prüfen. Das Kamerabild verlässt das iPhone nicht.
/// Die Verbindung läuft über die Packet-Tunnel-Erweiterung (Tunnel/, WireGuardVerwaltung).
enum WireGuardFreigabe {
    /// An seit WireGuard Nr. 3 (Erweiterung + Weiche im TunnelController). Aus = Weg im Einrichten verborgen.
    static let sichtbar = true
}

/// Sucherrahmen mit grauem Muster: zeigt, was gleich gescannt wird. Kein lesbarer Code.
struct SucherBild: View {
    @Environment(\.htPlatz) private var platz

    var body: some View {
        let innen: CGFloat = platz.klein ? 84 : 116
        Canvas { ctx, groesse in
            Self.muster(ctx, in: CGRect(x: 28, y: 28, width: groesse.width - 56, height: groesse.height - 56))
            Self.ecken(ctx, groesse)
        }
        .frame(width: innen + 56, height: innen + 56)
        .accessibilityHidden(true)
    }

    private static func muster(_ ctx: GraphicsContext, in feld: CGRect) {
        let n = 21, s = feld.width / CGFloat(n)
        var form = Path()
        func kasten(_ x: Int, _ y: Int, _ b: Int) -> CGRect {
            CGRect(x: feld.minX + CGFloat(x) * s, y: feld.minY + CGFloat(y) * s, width: CGFloat(b) * s + 0.2, height: CGFloat(b) * s + 0.2)
        }
        // Immer dasselbe Muster, ohne Bedeutung.
        var zahl: UInt32 = 7
        for y in 0..<n {
            for x in 0..<n {
                zahl = zahl &* 1_103_515_245 &+ 12_345
                let ecke = (x < 8 && y < 8) || (x > 12 && y < 8) || (x < 8 && y > 12)
                if !ecke, (zahl >> 16) % 100 < 46 { form.addRect(kasten(x, y, 1)) }
            }
        }
        for (x, y) in [(0, 0), (14, 0), (0, 14)] {
            var ring = Path()
            ring.addRect(kasten(x, y, 7))
            ring.addRect(kasten(x + 1, y + 1, 5))
            ctx.fill(ring, with: .color(HTStyle.Farbe.fern), style: FillStyle(eoFill: true))
            form.addRect(kasten(x + 2, y + 2, 3))
        }
        ctx.fill(form, with: .color(HTStyle.Farbe.fern))
    }

    private static func ecken(_ ctx: GraphicsContext, _ g: CGSize) {
        let r: CGFloat = 18, l: CGFloat = 28, w = g.width - 2, stil = StrokeStyle(lineWidth: 2.4, lineCap: .round)
        for viertel in 0..<4 {
            var p = Path()
            p.move(to: CGPoint(x: 2, y: 2 + l))
            p.addLine(to: CGPoint(x: 2, y: 2 + r))
            p.addArc(center: CGPoint(x: 2 + r, y: 2 + r), radius: r, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
            p.addLine(to: CGPoint(x: 2 + l, y: 2))
            let mitte = (w + 2) / 2
            let drehung = CGAffineTransform(translationX: mitte, y: mitte).rotated(by: CGFloat(viertel) * .pi / 2).translatedBy(x: -mitte, y: -mitte)
            ctx.stroke(p.applying(drehung), with: .color(HTStyle.Farbe.text), style: stil)
        }
    }
}

/// Die gewählte Datei lesen. Zwei Gründe, zwei Sätze: Sie kam nicht an (etwa noch in iCloud), oder es steht kein Text darin.
enum WireGuardDatei {
    enum Fehler: String, Error {
        case nichtGeoeffnet = "wg.error.file"
        case keinText = "wg.error.empty"
    }

    static func lesen(_ url: URL) -> Result<String, Fehler> {
        let zugriff = url.startAccessingSecurityScopedResource()
        defer { if zugriff { url.stopAccessingSecurityScopedResource() } }
        guard let daten = try? Data(contentsOf: url) else { return .failure(.nichtGeoeffnet) }
        guard let text = String(data: daten, encoding: .utf8) else { return .failure(.keinText) }
        return .success(text)
    }
}

/// QR-Sucher mit `DataScannerViewController` (nur QR-Codes, Erkennung auf dem Gerät). Meldet den ersten gelesenen Text.
struct WireGuardQRSucher: UIViewControllerRepresentable {
    /// Die Kamera startet nicht oder fällt aus: Sonst bliebe nur ein schwarzes Bild.
    let gescheitert: () -> Void
    let gelesen: (String) -> Void

    /// Kamera vorhanden, Gerät unterstützt die Texterkennung und der Zugriff ist nicht gesperrt.
    @MainActor static var moeglich: Bool {
        DataScannerViewController.isSupported && DataScannerViewController.isAvailable
    }

    /// Die Kamera ist für Homevia ausgeschaltet: Dann hilft nur der Weg in die iPhone-Einstellungen oder die Datei.
    static var kameraAus: Bool { istAus(AVCaptureDevice.authorizationStatus(for: .video)) }

    static func istAus(_ erlaubnis: AVAuthorizationStatus) -> Bool { erlaubnis == .denied || erlaubnis == .restricted }

    func makeCoordinator() -> Koordinator { Koordinator(gescheitert: gescheitert, gelesen: gelesen) }

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let sucher = DataScannerViewController(
            recognizedDataTypes: [.barcode(symbologies: [.qr])],
            qualityLevel: .balanced,
            recognizesMultipleItems: false,
            isHighFrameRateTrackingEnabled: false,
            isHighlightingEnabled: true
        )
        sucher.delegate = context.coordinator
        do {
            try sucher.startScanning()
        } catch {
            let melden = context.coordinator
            // Erst muss das Blatt ganz offen sein, sonst schließt es sich nicht.
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 600_000_000)
                melden.aufgeben()
            }
        }
        return sucher
    }

    func updateUIViewController(_ sucher: DataScannerViewController, context: Context) {}

    static func dismantleUIViewController(_ sucher: DataScannerViewController, coordinator: Koordinator) {
        sucher.stopScanning()
    }

    final class Koordinator: NSObject, DataScannerViewControllerDelegate {
        let gescheitert: () -> Void
        let gelesen: (String) -> Void
        private var fertig = false

        init(gescheitert: @escaping () -> Void, gelesen: @escaping (String) -> Void) {
            self.gescheitert = gescheitert
            self.gelesen = gelesen
        }

        func aufgeben() {
            guard !fertig else { return }
            fertig = true
            gescheitert()
        }

        func dataScanner(_ dataScanner: DataScannerViewController, becameUnavailableWithError error: DataScannerViewController.ScanningUnavailable) {
            aufgeben()
        }

        func dataScanner(_ dataScanner: DataScannerViewController, didAdd addedItems: [RecognizedItem], allItems: [RecognizedItem]) {
            guard !fertig else { return }
            for item in addedItems {
                if case .barcode(let code) = item, let text = code.payloadStringValue {
                    fertig = true
                    gelesen(text)
                    return
                }
            }
        }
    }
}
