import SwiftUI

/// Zwei Gestaltungen der Startseite: die bisherige und die neue mit Foto und Mäher (`MowHomeView`). Umschalten lässt sich nur in Testversionen; in einer
/// Fassung aus dem App Store gilt immer die bisherige, auch wenn auf dem Gerät noch etwas anderes gespeichert ist.
enum LookVariant: String, CaseIterable, Identifiable {
    case classic, bold

    var id: String { rawValue }

    /// Auch als Startargument für Bildschirmfotos: `-lookVariant bold`.
    static let storageKey = "lookVariant"

    /// Zweite Sperre: Die Prüfung bei Apple sieht denselben Beleg wie TestFlight. Vor dem Einreichen auf `false` stellen.
    static let inThisBuild = true

    var title: String {
        switch self {
        case .classic: return T("look.classic")
        case .bold: return T("look.bold")
        }
    }

    /// Reine Regel: Entwicklungs-Fassung oder TestFlight (Beleg „sandboxReceipt“).
    static func isTestBuild(receiptName: String?, debug: Bool, enabled: Bool = LookVariant.inThisBuild) -> Bool {
        enabled && (debug || receiptName == "sandboxReceipt")
    }

    static let isTestBuild: Bool = {
        let receipt = Bundle.main.appStoreReceiptURL?.lastPathComponent
        #if DEBUG
        return isTestBuild(receiptName: receipt, debug: true)
        #else
        return isTestBuild(receiptName: receipt, debug: false)
        #endif
    }()

    /// Was wirklich gezeigt wird.
    static func shown(_ raw: String, testBuild: Bool = LookVariant.isTestBuild) -> LookVariant {
        testBuild ? LookVariant(rawValue: raw) ?? .classic : .classic
    }

    /// Nur die bisherige Gestaltung hakt die Winterruhe ab.
    static func ticksRest(_ raw: String) -> Bool { shown(raw) == .classic }

    /// „Alles löschen“ setzt auch die Gestaltung zurück.
    static func reset(_ defaults: UserDefaults = .standard) { defaults.removeObject(forKey: storageKey) }
}
