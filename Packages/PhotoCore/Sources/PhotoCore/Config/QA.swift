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
}
