import SwiftUI

/// Zwei Gestaltungen derselben Seiten: die bisherige und die neu gedachte. Umschalten lässt sich nur in Testversionen; in einer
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

    /// Mit Bedienungshilfen-Schriftgrößen bleibt der bisherige Aufbau.
    static func isBold(_ raw: String, _ size: DynamicTypeSize) -> Bool {
        shown(raw) == .bold && !size.isAccessibilitySize
    }
}
