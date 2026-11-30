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
        if analysis.areaCm2 >= proAreaCm2 || analysis.mayExceedAreaLimit { return true }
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

    /// Ein Satz, warum diese Stufe gilt: die Regel der App, die angeschlagen hat, sonst die Beschreibung der Stufe.
    static func urgencyReason(_ analysis: MoldAnalysis, sensitive: Bool) -> String {
        let level = urgency(analysis, sensitive: sensitive)
        if analysis.areaCm2 >= proAreaCm2 && analysis.moldLikely && level == .actNow { return T("urg.reason.area") }
        if sensitive && analysis.moldLikely && analysis.aiUrgency < .actSoon && level == .actSoon { return T("urg.reason.sensitive") }
        if analysis.kind == .waterDamage && analysis.aiUrgency < .actSoon && level == .actSoon { return T("urg.reason.water") }
        return level.detail
    }

    /// Löst den scheinbaren Widerspruch zwischen Stufe und Entwicklung in einem Satz auf (nil, wenn keiner besteht).
    static func urgencyTrendNote(_ level: Urgency, trend: Growth.Trend) -> String? {
        switch trend {
        case .shrinking where level >= .actSoon: return T("urg.trend.shrinking")
        case .growing where level == .observe: return T("urg.trend.growing")
        default: return nil
        }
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

    /// Größenklasse aus dem Foto (0 nichts, 1 handgroß, 2 DIN A4, 3 Poster, 4 knapp ½ m², 5 darüber).
    /// Ein Foto ohne Maßstab liefert keine verlässliche Zahl in cm², nur diese grobe Klasse.
    static func sizeClass(_ cm2: Double) -> Int {
        switch cm2 {
        case ..<1: return 0
        case ..<130: return 1
        case ..<700: return 2
        case ..<2500: return 3
        case ..<Rules.proAreaCm2: return 4
        default: return 5
        }
    }

    /// Kurz in Worten, z. B. „etwa DIN A4“.
    static func sizeWord(_ cm2: Double) -> String { T("area.class.\(sizeClass(cm2))") }

    /// Fläche mit Herkunft: gemessen als Zahl, aus dem Foto nur als Größenklasse in Worten.
    static func label(_ cm2: Double, measured: Bool) -> String { measured ? value(cm2) : sizeWord(cm2) }

    /// Anteil an der 0,5-m²-Grenze (0 bis 1, für die Leiste).
    static func shareOfLimit(_ cm2: Double) -> Double { min(max(cm2 / Rules.proAreaCm2, 0), 1) }
}

/// Wächst die Stelle?
enum Growth {
    enum Trend: Equatable {
        case unknown, growing, stable, shrinking, gone
        /// Die beiden Flächen haben verschiedene Herkunft (eine geschätzt, eine nachgemessen): kein Vergleich.
        case notComparable

        var title: String {
            switch self {
            case .unknown: return T("trend.unknown")
            case .growing: return T("trend.growing")
            case .stable: return T("trend.stable")
            case .shrinking: return T("trend.shrinking")
            case .gone: return T("trend.gone")
            case .notComparable: return T("trend.notComparable")
            }
        }

        var symbol: String {
            switch self {
            case .unknown: return "questionmark.circle"
            case .growing: return "arrow.up.right.circle.fill"
            case .stable: return "equal.circle.fill"
            case .shrinking: return "arrow.down.right.circle.fill"
            case .gone: return "checkmark.circle.fill"
            case .notComparable: return "arrow.left.arrow.right.circle"
            }
        }
    }

    /// Schätzungen aus Fotos schwanken: erst ab 20 % Unterschied gilt etwas als größer oder kleiner.
    /// Wachsen oder Schrumpfen nur bei zwei Werten gleicher Herkunft (beide geschätzt oder beide nachgemessen, Messlatte Nr. 37).
    /// Zwei Schätzungen aus Fotos zählen nur, wenn sich die Größenklasse ändert (z. B. von „etwa DIN A4“ auf „handgroß“).
    static func trend(previous: Double, latest: Double, previousMeasured: Bool = false, latestMeasured: Bool = false) -> Trend {
        if latest <= 0 { return previous > 0 ? .gone : .unknown }
        if previous > 0, previousMeasured != latestMeasured { return .notComparable }
        if previous > 0, !previousMeasured {
            let before = AreaText.sizeClass(previous), now = AreaText.sizeClass(latest)
            return now > before ? .growing : (now < before ? .shrinking : .stable)
        }
        guard previous > 0 else { return .growing }
        let ratio = latest / previous
        if ratio >= 1.2 { return .growing }
        if ratio <= 0.8 { return .shrinking }
        return .stable
    }

    /// Veränderung in Prozent (gerundet), nil wenn kein Vergleich möglich.
    static func percentChange(previous: Double, latest: Double, previousMeasured: Bool = false, latestMeasured: Bool = false) -> Int? {
        // Prozent nur bei zwei selbst gemessenen Werten: Schätzungen aus Fotos sind dafür zu ungenau.
        guard previous > 0, previousMeasured, latestMeasured else { return nil }
        return Int(((latest - previous) / previous * 100).rounded())
    }
}
