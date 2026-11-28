import Foundation
import PhotoCore

/// Sicherheitsregeln, die die App selbst prüft, auch wenn die KI etwas anderes meint.
/// Grundlage: Schimmelleitfaden des Umweltbundesamts (kleine Flächen unter 0,5 m², nur oberflächlich,
/// keine empfindlichen Personen: selbst entfernen möglich; sonst Fachfirma).
enum Rules {
    /// 0,5 m² in cm².
    static let proAreaCm2: Double = 5000
    /// Stand der Regeln (Umweltbundesamt, Schimmelleitfaden 2017 und Ratgeber). Bei Änderungen anpassen.
    static let asOf = "11/2026"

    /// Wohnen empfindliche Menschen im Haushalt (Kinder, Asthma, Allergie, Schwangerschaft, schwaches Immunsystem)?
    static func isSensitive(_ answers: OnboardingAnswers) -> Bool {
        answers.list("household").contains { $0 != "none" }
    }

    /// Muss eine Fachfirma oder ein Fachmann ran?
    static func needsProfessional(_ analysis: MoldAnalysis, sensitive: Bool) -> Bool {
        if analysis.professional.needed { return true }
        // Die Fläche ist aus einem Foto ohne Maßstab nur geschätzt. Reicht die Spanne über die Grenze,
        // gibt die App keine Entwarnung (Freigabetest, Sperrfehler 1).
        if analysis.areaCm2 >= proAreaCm2 || AreaText.mayExceedLimit(analysis.areaCm2) { return true }
        if analysis.isIntoMaterial && (analysis.moldLikely || analysis.kind == .dampStain) { return true }
        if sensitive && analysis.moldLikely { return true }
        if [.waterDamage, .crack].contains(analysis.kind) { return true }
        if let top = analysis.causes.max(by: { $0.likelihood < $1.likelihood }),
           ["leak", "rising_damp"].contains(top.cause), top.likelihood >= 40 { return true }
        return false
    }

    /// Darf die App eine Anleitung zum Selbst-Entfernen zeigen?
    static func diyRemovalAllowed(_ analysis: MoldAnalysis, sensitive: Bool) -> Bool {
        analysis.moldLikely
            && analysis.areaCm2 > 0 // ohne geschätzte Fläche keine Anleitung zum Selbst-Entfernen
            && analysis.removal.diyOk
            && !analysis.removal.steps.isEmpty
            && !needsProfessional(analysis, sensitive: sensitive)
    }

    /// Dringlichkeit nach KI, von der App nie nach unten, nur nach oben korrigiert.
    static func urgency(_ analysis: MoldAnalysis, sensitive: Bool) -> Urgency {
        var level = analysis.aiUrgency
        if analysis.areaCm2 >= proAreaCm2 && analysis.moldLikely { level = max(level, .actNow) }
        if sensitive && analysis.moldLikely { level = max(level, .actSoon) }
        if analysis.kind == .waterDamage { level = max(level, .actSoon) }
        return level
    }

    /// Wann wieder fotografieren (zwischen 2 und 30 Tagen).
    static func recheckDays(_ analysis: MoldAnalysis, sensitive: Bool) -> Int {
        let suggested = analysis.recheckDays > 0 ? analysis.recheckDays : 7
        let cap = urgency(analysis, sensitive: sensitive) == .actNow ? 3 : 30
        return min(max(suggested, 2), cap)
    }
}

/// Größe einer Fläche, alltagsnah erklärt.
enum AreaText {
    static func value(_ cm2: Double) -> String {
        if cm2 >= 10_000 { return T("area.m2", (cm2 / 10_000).oneDecimal) }
        return T("area.cm2", cm2.whole)
    }

    /// Spanne statt scheinbar genauer Zahl: Fotos ohne Maßstab irren leicht um ein Drittel und mehr.
    static func bounds(_ cm2: Double) -> (low: Double, high: Double) {
        func nice(_ v: Double) -> Double {
            let step: Double = v >= 10_000 ? 1_000 : (v >= 1_000 ? 100 : 10)
            return max(step, (v / step).rounded() * step)
        }
        return (nice(cm2 * 0.7), nice(cm2 * 1.4))
    }

    static func range(_ cm2: Double) -> String {
        guard cm2 > 0 else { return value(0) }
        let b = bounds(cm2)
        if b.high >= 10_000 { return T("area.range.m2", (b.low / 10_000).oneDecimal, (b.high / 10_000).oneDecimal) }
        return T("area.range.cm2", b.low.whole, b.high.whole)
    }

    /// Die Schätzung liegt unter der Grenze, die Spanne reicht aber darüber.
    static func mayExceedLimit(_ cm2: Double) -> Bool { cm2 < Rules.proAreaCm2 && bounds(cm2).high >= Rules.proAreaCm2 }

    static func comparison(_ cm2: Double) -> String {
        switch cm2 {
        case ..<1: return T("area.cmp.none")
        case ..<130: return T("area.cmp.palm")
        case ..<700: return T("area.cmp.a4")
        case ..<2500: return T("area.cmp.poster")
        case ..<Rules.proAreaCm2: return T("area.cmp.half")
        default: return T("area.cmp.large")
        }
    }

    /// Anteil an der 0,5-m²-Grenze (0 bis 1, für die Leiste).
    static func shareOfLimit(_ cm2: Double) -> Double { min(max(cm2 / Rules.proAreaCm2, 0), 1) }
}

/// Wächst die Stelle?
enum Growth {
    enum Trend: Equatable {
        case unknown, growing, stable, shrinking, gone

        var title: String {
            switch self {
            case .unknown: return T("trend.unknown")
            case .growing: return T("trend.growing")
            case .stable: return T("trend.stable")
            case .shrinking: return T("trend.shrinking")
            case .gone: return T("trend.gone")
            }
        }

        var symbol: String {
            switch self {
            case .unknown: return "questionmark.circle"
            case .growing: return "arrow.up.right.circle.fill"
            case .stable: return "equal.circle.fill"
            case .shrinking: return "arrow.down.right.circle.fill"
            case .gone: return "checkmark.circle.fill"
            }
        }
    }

    /// Schätzungen aus Fotos schwanken: erst ab 20 % Unterschied gilt etwas als größer oder kleiner.
    static func trend(previous: Double, latest: Double) -> Trend {
        if latest <= 0 { return previous > 0 ? .gone : .unknown }
        guard previous > 0 else { return .growing }
        let ratio = latest / previous
        if ratio >= 1.2 { return .growing }
        if ratio <= 0.8 { return .shrinking }
        return .stable
    }

    /// Veränderung in Prozent (gerundet), nil wenn kein Vergleich möglich.
    static func percentChange(previous: Double, latest: Double) -> Int? {
        guard previous > 0 else { return nil }
        return Int(((latest - previous) / previous * 100).rounded())
    }
}
