import Foundation

/// Einrichtungs-Anleitung je Marke/System (SOLL V1): die eine Einstellung, die am Fernseher an sein muss.
/// Texte über Schlüssel (`guide.<system>.<n>`), damit alle 8 Sprachen gleich gepflegt werden.
enum Guide {
    /// Ergebnis der Typenschild-Auswertung (Proxy-Rezept `schaltpult`).
    struct LabelResult: Codable, Equatable {
        var found: String
        var brand: String
        var model: String
        var year: Int
        var year_basis: String
        var platform: String
        var wifi_control: String
        var confidence: Double
        var reasons: [String]
        var retake: String

        /// Das mitgelieferte Beispiel.
        static var example: LabelResult? {
            Bundle.main.url(forResource: "DemoLabel", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
                .flatMap { try? JSONDecoder().decode(LabelResult.self, from: $0) }
        }
        /// Nichts zu lesen (Bildschirmfoto und Tests).
        static let blank = LabelResult(found: "tv_label", brand: "unknown", model: "", year: 0, year_basis: "unknown", platform: "unknown",
                                       wifi_control: "unknown", confidence: 0.1, reasons: [], retake: "closer")
        static let exampleReasons = ["label.ex.1", "label.ex.2", "label.ex.3"]

        /// Marke, die Schaltpult steuern kann (nil = nicht unterstützt).
        var tvBrand: TVBrand? {
            switch platform {
            case "tizen": return .samsung
            case "webos": return .lg
            case "roku_os": return .roku
            case "google_tv", "android_tv":
                return brand == "sony" ? .sony : .androidTV
            case "saphi": return .philips
            default:
                return TVBrand(rawValue: brand).flatMap { $0 == .demo ? nil : $0 }
            }
        }

        /// Marke, wie sie auf dem Schild steht; leer, wenn sie nicht zu lesen oder nicht in der Liste ist.
        var brandName: String { tvBrand?.name ?? (["", "unknown", "other"].contains(brand) ? "" : brand.capitalized) }

        /// Hat der Dienst einen Fernseher erkannt und Marke oder Modell sicher genug gelesen? Nur das zählt als Gratis-Prüfung.
        var isRead: Bool {
            found != "other" && confidence >= 0.35 && !(brandName + model).trimmingCharacters(in: .whitespaces).isEmpty
        }

        /// Ehrliche Aussage: geht / geht vielleicht / geht nicht / nicht erkannt.
        var verdict: Verdict {
            guard isRead else { return .unread }
            guard let b = tvBrand, b.supported else { return wifi_control == "unlikely" ? .no : .notYet }
            // Philips mit Saphi verlangt eine Kopplung, die Zapuno noch nicht kann.
            if platform == "saphi" { return .notYet }
            if wifi_control == "unlikely" || platform == "netcast" { return .no }
            return confidence >= 0.6 ? .yes : .unsure
        }
    }

    enum Verdict: String { case yes, unsure, notYet, no, unread }

    /// Schritt-Schlüssel je Marke, bei der am Fernseher erst etwas eingestellt werden muss (≤ 4).
    static func steps(for brand: TVBrand) -> [String] {
        switch brand {
        case .samsung: (1...3).map { "guide.samsung.\($0)" }
        case .roku: (1...2).map { "guide.roku.\($0)" }
        case .sony: (1...4).map { "guide.sony.\($0)" }
        case .philips: (1...2).map { "guide.philips.\($0)" }
        // LG und Google TV brauchen keine Einstellung: Was zu tun ist, steht beim Verbinden auf der Seite.
        case .lg, .androidTV, .demo: []
        }
    }

    /// Sicherheitsstufe in drei Worten für die Trust-Bausteine des Kerns.
    static func confidenceKey(_ c: Double) -> String { c >= 0.8 ? "conf.high" : (c >= 0.6 ? "conf.mid" : "conf.low") }
}
