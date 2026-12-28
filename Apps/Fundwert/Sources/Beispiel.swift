import CryptoKit
import Foundation
import SwiftData
import PhotoCore

/// Beispiel-Ergebnisse gibt es nur für Bildschirmfotos und nur in der Entwicklerfassung. Zu einem eigenen Foto darf nie ein fremdes
/// Ergebnis erscheinen: Fehlt die Adresse des KI-Dienstes, sagt die App das und zählt nichts.
enum Beispiel {
    /// Startargumente der Bildschirmfotos.
    static func erlaubt(defaults: UserDefaults = .standard) -> Bool {
        #if DEBUG
        return defaults.bool(forKey: "seedDemo") || defaults.bool(forKey: "shotScan")
        #else
        return false
        #endif
    }

    static func daten(_ name: String, defaults: UserDefaults = .standard) -> Data? {
        guard erlaubt(defaults: defaults) else { return nil }
        return FundLanguage.resource(name, "json").flatMap { try? Data(contentsOf: $0) }
    }

    // MARK: Schon gesicherte Beispiele aus früheren Fassungen

    /// Kennungen aller Beispiele, die je in der App lagen: Prüfsumme aus Name und Begründung des Werts. Beides zusammen wortgleich
    /// kommt bei einer echten Einschätzung nicht vor.
    static let kennungen: Set<String> = {
        guard let url = Bundle.main.url(forResource: "BeispielKennungen", withExtension: "json"), let data = try? Data(contentsOf: url),
              let list = try? JSONDecoder().decode([String].self, from: data) else { return [] }
        return Set(list)
    }()

    static func kennung(_ name: String, _ grund: String) -> String {
        SHA256.hash(data: Data((name + "\u{1F}" + grund).utf8)).map { String(format: "%02x", $0) }.joined()
    }

    static func ist(_ analysis: AntiqueAnalysis) -> Bool {
        let basis = analysis.valueBasis ?? ""
        let grund = basis.isEmpty ? analysis.checklist.first?.why ?? "" : basis
        return !grund.isEmpty && kennungen.contains(kennung(analysis.object.title, grund))
    }

    static func ist(_ analysis: FurnitureAppraisal) -> Bool {
        !analysis.valueReason.isEmpty && kennungen.contains(kennung(analysis.piece.title, analysis.valueReason))
    }

    /// Kennzeichnet gesicherte Beispiele, die frühere Fassungen wie eigene Stücke abgelegt haben. Läuft beim Start und nach dem
    /// Einspielen einer Sicherung; gelöscht wird nichts. Bei den Bildschirmfotos bleibt alles, wie es angelegt ist.
    @MainActor
    @discardableResult
    static func markiere(context: ModelContext, defaults: UserDefaults = .standard) -> Int {
        guard !erlaubt(defaults: defaults) else { return 0 }
        var count = 0
        for find in (try? context.fetch(FetchDescriptor<Find>())) ?? [] where !find.beispiel {
            guard let analysis = find.analysis, ist(analysis) else { continue }
            find.beispiel = true
            count += 1
        }
        for piece in (try? context.fetch(FetchDescriptor<Piece>())) ?? [] where !piece.beispiel {
            guard let analysis = piece.analysis, ist(analysis) else { continue }
            piece.beispiel = true
            count += 1
        }
        if count > 0 { try? context.save() }
        return count
    }
}
