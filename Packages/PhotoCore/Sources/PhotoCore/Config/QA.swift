import UIKit

/// Das „Jetzt" der App. Apps und Kern fragen hier nach dem aktuellen Zeitpunkt (statt `Date()`),
/// damit Tests den Kalender verschieben können: Startargument `-qaDateOffset <Tage>`.
/// Die Verschiebung wirkt nur in Debug-Builds, nie in der App aus dem App Store.
public enum CoreClock {
    /// Verschiebung in Tagen (0 außerhalb von Tests).
    public static var offsetDays: Int {
        #if DEBUG
        return UserDefaults.standard.integer(forKey: "qaDateOffset")
        #else
        return 0
        #endif
    }

    public static var now: Date {
        let days = offsetDays
        guard days != 0 else { return Date() }
        return Calendar.current.date(byAdding: .day, value: days, to: Date()) ?? Date()
    }
}

/// Hilfen für automatische Tests im Simulator. Nur in Debug-Builds wirksam.
enum QA {
    /// Startargument `-qaPhoto <Name>`: Der Analyse-Ablauf nimmt dieses Foto statt der Kamera
    /// (im Simulator gibt es keine Kamera). `<Name>` ist ein Bild aus der App (Name im Bilder-Katalog
    /// oder Dateiname) oder ein vollständiger Dateipfad; mehrere Fotos mit Komma trennen (höchstens vier).
    static var photos: [UIImage] {
        #if DEBUG
        guard let value = UserDefaults.standard.string(forKey: "qaPhoto"), !value.isEmpty else { return [] }
        let names = value.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        return Array(names.compactMap { name -> UIImage? in
            if name.hasPrefix("/") { return UIImage(contentsOfFile: name) }
            if let image = UIImage(named: name) { return image }
            let file = name as NSString
            guard let path = Bundle.main.path(forResource: file.deletingPathExtension, ofType: file.pathExtension.isEmpty ? "jpg" : file.pathExtension) else { return nil }
            return UIImage(contentsOfFile: path)
        }.prefix(4))
        #else
        return []
        #endif
    }

    /// Startargument `-qaShutter YES` (nur Debug-Bauten, z. B. Simulator und UI-Tests): Der Auslöser ist ohne echte Kamera
    /// bedienbar und liefert das Beispielfoto (`shotPhoto`, sonst einen Platzhalter) wie ein aufgenommenes Bild. Es wird
    /// keine Kamera-Erlaubnis abgefragt. In Release-Bauten immer `false`.
    static var simulatedShutter: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "qaShutter")
        #else
        return false
        #endif
    }

    /// Das „aufgenommene“ Foto bei `simulatedShutter`.
    static var simulatedShot: UIImage { shotPhoto ?? ImagePrep.placeholder(color: .darkGray) }

    /// Foto für das automatische Ergebnis-Bildschirmfoto (`-shotScan YES`): zuerst `-qaPhoto`, sonst das
    /// Beispielfoto der App. Die App legt dafür ein freies Foto mit dem Namen `demo-scan` (jpg, png oder
    /// Bilder-Katalog) in ihre Resources, z. B. `Resources/DemoPhotos/demo-scan.jpg`. `nil` = keines da.
    static var shotPhoto: UIImage? {
        #if DEBUG
        if let first = photos.first { return first }
        for name in ["demo-scan", "demo-photo"] {
            if let image = UIImage(named: name) { return image }
            for type in ["jpg", "jpeg", "png", "heic"] {
                if let path = Bundle.main.path(forResource: name, ofType: type), let image = UIImage(contentsOfFile: path) {
                    return image
                }
            }
        }
        #endif
        return nil
    }
}

extension QA {
    /// Für Bildschirmfotos der Fehlerseite, zusammen mit `-shotScan YES`: `-shotOffline YES` zeigt „ohne Netz",
    /// `-shotError YES` einen Fehler des Dienstes. Es wird nichts verschickt. `nil` = normaler Ablauf.
    static var shotFailure: AnalysisError? {
        if UserDefaults.standard.bool(forKey: "shotOffline") { return .offline }
        if UserDefaults.standard.bool(forKey: "shotError") { return .server(retryable: true) }
        return nil
    }
}

/// Kennzeichen für automatische Bildschirmfotos (`-shotScan YES`): Sobald das Ergebnis zu sehen ist, legt die App
/// eine leere Datei in ihren temporären Ordner. `scripts/screenshots.sh` wartet darauf, statt auf Zeit zu vertrauen.
/// Ohne das Startargument geschieht nichts.
enum ShotMarker {
    static let fileName = "shot-result-ready"

    static func resultReady() {
        guard UserDefaults.standard.bool(forKey: "shotScan") else { return }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        FileManager.default.createFile(atPath: url.path, contents: Data())
    }
}
