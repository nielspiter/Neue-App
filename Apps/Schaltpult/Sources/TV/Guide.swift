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
        /// Nichts zu lesen, aber mit einem Grund, wie ihn der Dienst liefert (Bildschirmfoto und Tests).
        static let blank = LabelResult(found: "tv_label", brand: "unknown", model: "", year: 0, year_basis: "unknown", platform: "unknown",
                                       wifi_control: "unknown", confidence: 0.2, reasons: ["Die Schrift auf dem Schild ist unscharf."], retake: "closer")
        static let exampleReasons = ["label.ex.1", "label.ex.2", "label.ex.3"]

        /// Systeme, mit denen es Fernseher dieser vier Marken gibt. Nennt der Dienst ein anderes, ist Marke oder System falsch gelesen.
        private static let systems = ["samsung": ["tizen"], "lg": ["webos", "netcast"], "sony": ["google_tv", "android_tv"],
                                      "philips": ["saphi", "google_tv", "android_tv", "roku_os"]]
        private var isForeignSystem: Bool {
            guard let own = Self.systems[brand], !["none", "unknown"].contains(platform) else { return false }
            return !own.contains(platform)
        }

        /// Marke, die Schaltpult steuern kann (nil = nicht unterstützt). Passen Marke und System nicht zusammen, gilt, was auf dem Schild steht.
        var tvBrand: TVBrand? {
            if isForeignSystem { return TVBrand(rawValue: brand) }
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

        /// Marke, wie sie auf dem Schild steht. Ist sie nicht zu lesen oder nicht in der Liste, der Steuerweg, sofern er feststeht; sonst leer.
        /// Ein TCL mit Google TV heißt „TCL“, auch wenn Zapuno ihn unter „Google TV“ sucht.
        var brandName: String {
            if ["", "unknown", "other"].contains(brand) { return tvBrand?.name ?? "" }
            return TVBrand(rawValue: brand)?.name ?? (brand == "tcl" ? "TCL" : brand.capitalized)
        }

        /// Hat der Dienst einen Fernseher erkannt und Marke oder Modell sicher genug gelesen? Nur das zählt als Gratis-Prüfung.
        var isRead: Bool {
            found != "other" && confidence >= 0.35 && !(brandName + model).trimmingCharacters(in: .whitespaces).isEmpty
        }

        /// Systeme, die Zapuno steuert.
        private static let fitting = ["tizen", "webos", "roku_os", "google_tv", "android_tv"]
        /// Systeme, die es sicher nicht steuert.
        private static let foreign = ["netcast", "fire_tv", "none"]
        /// Diese Systeme schließt der Dienst nur aus der Marke („Philips ohne Android“, „Hisense“). Ein Teil dieser Geräte lässt sich steuern.
        private static let guessed = ["saphi", "vidaa"]

        /// Philips mit Saphi ab 2016 verlangt eine Kopplung, die Zapuno noch nicht kann; ältere steuert es. Ein geratenes Jahr belegt nichts.
        private var isNewSaphi: Bool { platform == "saphi" && year >= 2016 && ["model_code", "printed_date"].contains(year_basis) }

        /// Steht der Fernseher selbst fest? Die alte Fernbedienung gibt es zu mehreren Reihen, und ohne Modell ist es nur eine Marke.
        private var isKnown: Bool { ["tv_label", "tv_screen"].contains(found) && !model.trimmingCharacters(in: .whitespaces).isEmpty }

        /// Die Auskunft widerspricht sich: ohne System und doch (vielleicht) steuerbar, ein System, das Zapuno steuert, und doch nicht,
        /// das System einer anderen Marke, oder NetCast in einem Baujahr, in dem LG es nicht mehr baute.
        private var isAtOdds: Bool {
            (platform == "none" && ["likely", "maybe"].contains(wifi_control)) || (Self.fitting.contains(platform) && wifi_control == "unlikely")
                || isForeignSystem || (platform == "netcast" && year >= 2016)
        }

        /// Passt er zu Zapuno? „Passt“ und „Passt nicht“ stehen nur da, wenn es belegt ist; sonst heißt es „Noch nicht sicher“.
        var verdict: Verdict {
            guard isRead else { return .unread }
            guard confidence >= 0.6, isKnown, !isAtOdds else { return .unsure }
            if Self.foreign.contains(platform) || isNewSaphi { return .no }
            if Self.guessed.contains(platform) { return .unsure }
            if wifi_control == "unlikely" { return .no }
            // Samsung bis 2015 spricht ein anderes Verfahren als das, das Zapuno kann; bei LG gab es bis dahin neben webOS noch NetCast.
            if ["tizen", "webos"].contains(platform) && (1..<2016).contains(year) { return .unsure }
            let isProven = Self.fitting.contains(platform) && wifi_control == "likely" && tvBrand?.supported == true
            return isProven ? .yes : .unsure
        }

        /// Marke, nach der zu suchen sich lohnt.
        var searchBrand: TVBrand? {
            guard verdict == .yes || verdict == .unsure, let b = tvBrand, b.supported else { return nil }
            return b
        }

        /// Die Marke ist sicher gelesen, Zapuno hat für sie aber keinen eigenen Weg: Ob er passt, zeigt die Suche nach allem im WLAN.
        var searchesAll: Bool {
            verdict == .unsure && searchBrand == nil && confidence >= 0.6 && (!brandName.isEmpty || platform == "vidaa")
        }

        /// „Nicht erkannt“: warum, und was beim nächsten Foto hilft.
        var unreadKey: String {
            if found == "other" { return "label.unread.other" }
            return switch retake {
            case "less_glare": "label.unread.less_glare"
            case "whole_label": "label.unread.whole_label"
            case "other_side": "label.unread.other_side"
            default: "label.unread.closer"
            }
        }
    }

    enum Verdict: String, CaseIterable {
        case yes, unsure, no, unread
        /// Die erste Zeile des Ergebnisses.
        var titleKey: String { self == .unread ? "label.verdict.unread" : "label.fit.\(rawValue)" }
    }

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
