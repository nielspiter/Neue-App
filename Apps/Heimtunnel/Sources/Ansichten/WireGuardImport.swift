import SwiftUI
import UniformTypeIdentifiers
import VisionKit

/// WireGuard Schritt 2 (Oberfläche, TECHNIK.md „WireGuard“ Nr. 3): Einstellungen der FRITZ!Box per QR-Code (Kamera, VisionKit)
/// oder als Datei (.conf) einlesen und mit `WireGuardKonfig` prüfen. Das Kamerabild verlässt das iPhone nicht.
/// Die Verbindung läuft über die Packet-Tunnel-Erweiterung (Tunnel/, WireGuardVerwaltung).
enum WireGuardFreigabe {
    /// An seit WireGuard Nr. 3 (Erweiterung + Weiche im TunnelController). Aus = Weg im Einrichten verborgen.
    static let sichtbar = true
}

struct WireGuardImportAnsicht: View {
    /// Gibt die geprüften Einstellungen und den gewählten Namen zurück (privater Schlüssel kommt danach in den Schlüsselbund).
    let fertig: (WireGuardKonfig, String) -> Void
    /// Läuft das Anlegen gerade (Knopf gesperrt).
    var speichert = false
    /// Beim Bearbeiten: die gespeicherten Einstellungen, damit sich auch nur der Name ändern lässt.
    var vorhanden: WireGuardKonfig?
    var vorhandenerName = ""
    @State private var sucherOffen = false
    @State private var dateiOffen = false
    @State private var fehler: String?
    @State private var gelesen: WireGuardKonfig?
    @State private var name = ""

    var body: some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.abstand) {
            Text(T(vorhandenerName.isEmpty ? "wg.import.title" : "homes.edit.title"))
                .font(HTStyle.Schrift.titel)
                .foregroundStyle(HTStyle.Farbe.text)
                .accessibilityAddTraits(.isHeader)
            if gelesen == nil {
                Text(T("wg.import.help"))
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let k = gelesen {
                zusammenfassung(k)
                namensFeld
                Text(T("setup.name.ios"))
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T(vorhandenerName.isEmpty ? "wg.import.use" : "homes.edit.save")) { fertig(k, name) }
                    .buttonStyle(HTHauptKnopf(aktiv: !speichert))
                    .disabled(speichert)
                Button(T("wg.import.again")) {
                    gelesen = nil
                    fehler = nil
                }
                .font(HTStyle.Schrift.zeileMittel)
                .foregroundStyle(HTStyle.Farbe.leise)
                .frame(minHeight: HTStyle.Mass.minZiel)
            } else {
                Button(T("wg.import.scan")) { sucherOffen = true }
                    .buttonStyle(HTHauptKnopf(aktiv: WireGuardQRSucher.moeglich))
                    .disabled(!WireGuardQRSucher.moeglich)
                Button(T("wg.import.file")) { dateiOffen = true }
                    .buttonStyle(HTNebenKnopf())
            }
            if let fehler {
                Text(fehler)
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.schlecht)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(HTStyle.Mass.rand)
        .onAppear {
            if gelesen == nil, let vorhanden {
                gelesen = vorhanden
                name = vorhandenerName
            }
        }
        .sheet(isPresented: $sucherOffen) {
            WireGuardQRSucher { text in
                sucherOffen = false
                pruefen(text)
            }
            .ignoresSafeArea()
        }
        .fileImporter(isPresented: $dateiOffen, allowedContentTypes: [.data, .plainText]) { ergebnis in
            switch ergebnis {
            case .success(let url):
                let zugriff = url.startAccessingSecurityScopedResource()
                defer { if zugriff { url.stopAccessingSecurityScopedResource() } }
                if let text = try? String(contentsOf: url, encoding: .utf8) {
                    pruefen(text)
                } else {
                    fehler = T("wg.error.empty")
                }
            case .failure:
                fehler = T("wg.error.empty")
            }
        }
    }

    private func pruefen(_ text: String) {
        switch WireGuardKonfig.lesen(text) {
        case .success(let k):
            gelesen = k
            fehler = nil
        case .failure(let f):
            gelesen = nil
            fehler = T(f.rawValue)
        }
    }

    private var namensFeld: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("setup.name.field"))
                .font(HTStyle.Schrift.kleinStark)
                .foregroundStyle(HTStyle.Farbe.text)
            TextField(T("wg.name.default"), text: $name)
                .font(HTStyle.Schrift.zeile)
                .padding(.horizontal, HTStyle.Mass.eng)
                .frame(minHeight: HTStyle.Mass.minZiel)
                .background(HTStyle.Farbe.flaeche)
                .clipShape(RoundedRectangle(cornerRadius: HTStyle.Mass.radius))
                .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius).stroke(HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.rahmen))
                .accessibilityLabel(T("setup.name.field"))
        }
    }

    private func zusammenfassung(_ k: WireGuardKonfig) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Haarlinie()
            zeile(T("wg.import.server"), k.serverName ?? "–")
            Haarlinie()
            zeile(T("wg.import.address"), k.schnittstelle.adressen.joined(separator: ", "))
            Haarlinie()
            zeile(T("wg.import.route"), k.allesUeberZuhause ? T("wg.import.route.all") : T("wg.import.route.home"))
            Haarlinie()
        }
    }

    private func zeile(_ titel: String, _ wert: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
            Text(titel)
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.leise)
            Spacer(minLength: HTStyle.Mass.eng)
            Text(wert)
                .font(HTStyle.Schrift.zeileMittel)
                .foregroundStyle(HTStyle.Farbe.text)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 11)
        .accessibilityElement(children: .combine)
    }
}

/// QR-Sucher mit `DataScannerViewController` (nur QR-Codes, Erkennung auf dem Gerät). Meldet den ersten gelesenen Text.
struct WireGuardQRSucher: UIViewControllerRepresentable {
    let gelesen: (String) -> Void

    /// Kamera vorhanden, Gerät unterstützt die Texterkennung und der Zugriff ist nicht gesperrt.
    @MainActor static var moeglich: Bool {
        DataScannerViewController.isSupported && DataScannerViewController.isAvailable
    }

    func makeCoordinator() -> Koordinator { Koordinator(gelesen: gelesen) }

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let sucher = DataScannerViewController(
            recognizedDataTypes: [.barcode(symbologies: [.qr])],
            qualityLevel: .balanced,
            recognizesMultipleItems: false,
            isHighFrameRateTrackingEnabled: false,
            isHighlightingEnabled: true
        )
        sucher.delegate = context.coordinator
        try? sucher.startScanning()
        return sucher
    }

    func updateUIViewController(_ sucher: DataScannerViewController, context: Context) {}

    static func dismantleUIViewController(_ sucher: DataScannerViewController, coordinator: Koordinator) {
        sucher.stopScanning()
    }

    final class Koordinator: NSObject, DataScannerViewControllerDelegate {
        let gelesen: (String) -> Void
        private var fertig = false

        init(gelesen: @escaping (String) -> Void) {
            self.gelesen = gelesen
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
