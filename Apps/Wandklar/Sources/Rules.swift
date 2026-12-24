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

    /// Hat jemand die Frage nach empfindlichen Menschen beantwortet? Ohne Antwort nimmt die App nicht an, dass niemand betroffen ist.
    static func householdKnown(_ answers: OnboardingAnswers) -> Bool { !answers.list("household").isEmpty }

    /// Steht Schimmel im Raum? Die KI nennt ihn auf zwei Wegen; einer reicht.
    static func moldSuspected(_ analysis: MoldAnalysis) -> Bool { analysis.moldLikely || analysis.kind == .mold }

    /// Ein neues Foto kann aus größerem Abstand oder in schlechterem Licht harmloser aussehen. Sah ein früheres Foto derselben Stelle
    /// nach Fachleuten aus, bleibt es dabei. Ausnahme: Die Größe ist jetzt selbst gemessen, dann ersetzt sie die alte Schätzung.
    static func earlierNeedsProfessional(_ earlier: [MoldAnalysis], now: MoldAnalysis, sensitive: Bool) -> Bool {
        earlier.contains { old in
            var old = old
            if now.isMeasured, !old.isMeasured {
                old.areaCm2 = now.areaCm2
                old.measuredRaw = true
            }
            return needsProfessional(old, sensitive: sensitive)
        }
    }

    /// Muss eine Fachfirma oder ein Fachmann ran?
    static func needsProfessional(_ analysis: MoldAnalysis, sensitive: Bool) -> Bool {
        if analysis.professional.needed { return true }
        // Die Fläche ist aus einem Foto ohne Maßstab nur geschätzt. Reicht die Spanne über die Grenze,
        // gibt die App keine Entwarnung (Freigabetest, Sperrfehler 1).
        if analysis.areaCm2 >= proAreaCm2 || analysis.mayExceedAreaLimit { return true }
        if analysis.isIntoMaterial && (moldSuspected(analysis) || analysis.kind == .dampStain) { return true }
        if sensitive && moldSuspected(analysis) { return true }
        if analysis.kind == .waterDamage { return true }
        // Ein feiner Riss im Putz ist Alltag; erst wenn die Einschätzung zum Handeln rät, muss jemand vom Fach schauen.
        if analysis.kind == .crack && analysis.aiUrgency >= .actSoon { return true }
        if let top = analysis.causes.max(by: { $0.likelihood < $1.likelihood }),
           ["leak", "rising_damp"].contains(top.cause), top.likelihood >= 40 { return true }
        return false
    }

    /// Darf die App eine Anleitung zum Selbst-Entfernen zeigen?
    /// Nur im klaren Fall: klein, sicher nur oberflächlich, gut erkennbar, und die Frage nach empfindlichen Menschen ist beantwortet.
    static func diyRemovalAllowed(_ analysis: MoldAnalysis, sensitive: Bool, householdKnown: Bool = true,
                                  earlier: [MoldAnalysis] = []) -> Bool {
        analysis.moldLikely
            && householdKnown
            && analysis.depth == "surface"
            && analysis.confidence != "low"
            && analysis.areaCm2 > 0 // ohne geschätzte Fläche keine Anleitung zum Selbst-Entfernen
            && analysis.removal.diyOk
            && !analysis.removal.steps.isEmpty
            && !needsProfessional(analysis, sensitive: sensitive)
            && !earlierNeedsProfessional(earlier, now: analysis, sensitive: sensitive)
    }

    /// Diese Sätze stehen immer über der Anleitung, egal was die KI schreibt.
    static var removalSafetyNotes: [String] { [T("guide.safety.fire"), T("guide.safety.people"), T("guide.safety.mix"), T("guide.material")] }

    /// Dringlichkeit nach KI, von der App nie nach unten, nur nach oben korrigiert.
    static func urgency(_ analysis: MoldAnalysis, sensitive: Bool) -> Urgency {
        var level = analysis.aiUrgency
        if analysis.areaCm2 >= proAreaCm2 && moldSuspected(analysis) { level = max(level, .actNow) }
        if sensitive && moldSuspected(analysis) { level = max(level, .actSoon) }
        if analysis.kind == .waterDamage { level = max(level, .actSoon) }
        return level
    }

    /// Ein Satz, warum diese Stufe gilt: die Regel der App, die angeschlagen hat, sonst die Beschreibung der Stufe.
    static func urgencyReason(_ analysis: MoldAnalysis, sensitive: Bool) -> String {
        let level = urgency(analysis, sensitive: sensitive)
        if analysis.areaCm2 >= proAreaCm2 && moldSuspected(analysis) && level == .actNow { return T("urg.reason.area") }
        if sensitive && moldSuspected(analysis) && analysis.aiUrgency < .actSoon && level == .actSoon { return T("urg.reason.sensitive") }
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

/// Wächst die Stelle? Die App misst nicht selbst. Es zählt, in dieser Reihenfolge:
/// 1. zwei eigene Messungen (Breite mal Höhe), 2. zwei selbst gezogene Umrisse, 3. zwei grobe Schätzungen aus Fotos.
enum Growth {
    enum Trend: Equatable {
        case unknown, growing, stable, shrinking, gone
        /// Nur grobe Schätzungen, der Unterschied ist zu klein, um etwas zu sagen.
        case unclear
        /// Eine Fläche geschätzt, die andere nachgemessen: kein Vergleich.
        case notComparable
    }

    /// Worauf das Urteil beruht (steht immer dabei).
    enum Basis: Equatable { case measured, outlines, estimate, none }

    struct Sample: Equatable {
        var areaCm2: Double
        var measured = false
        var outline: Outline? = nil
    }

    struct Comparison: Equatable {
        var trend: Trend
        var basis: Basis
    }

    /// Eigene Messungen schwanken um einige Zentimeter: ab 20 %.
    static let measuredFactor = 1.2
    /// Umrisse hängen vom Abstand der Kamera ab: 20 % näher ergibt schon 44 % mehr Fläche im Bild. Darum erst ab dem 1,5-Fachen.
    static let outlineFactor = 1.5
    /// Schätzungen aus Fotos ohne Maßstab irren leicht um die Hälfte: erst ab dem Doppelten und mindestens 100 cm² Unterschied.
    static let estimateFactor = 2.0
    static let estimateMinimumDifference: Double = 100

    static func compare(_ before: Sample, _ now: Sample) -> Comparison {
        if before.measured, now.measured, before.areaCm2 > 0, now.areaCm2 > 0 {
            return Comparison(trend: trend(now.areaCm2 / before.areaCm2, factor: measuredFactor, between: .stable), basis: .measured)
        }
        if let old = before.outline, let new = now.outline, old.isComparable(to: new) {
            return Comparison(trend: trend(new.share / old.share, factor: outlineFactor, between: .stable), basis: .outlines)
        }
        if before.measured != now.measured, before.areaCm2 > 0, now.areaCm2 > 0 {
            return Comparison(trend: .notComparable, basis: .none)
        }
        guard before.areaCm2 > 0 else { return Comparison(trend: .unknown, basis: .none) }
        guard now.areaCm2 > 0 else { return Comparison(trend: .gone, basis: .estimate) }
        guard abs(now.areaCm2 - before.areaCm2) >= estimateMinimumDifference else {
            return Comparison(trend: .unclear, basis: .estimate)
        }
        return Comparison(trend: trend(now.areaCm2 / before.areaCm2, factor: estimateFactor, between: .unclear), basis: .estimate)
    }

    private static func trend(_ ratio: Double, factor: Double, between: Trend) -> Trend {
        if ratio >= factor { return .growing }
        if ratio <= 1 / factor { return .shrinking }
        return between
    }

    /// Veränderung in Prozent (gerundet), nur bei zwei selbst gemessenen Werten. Schätzungen sind dafür zu ungenau.
    static func percentChange(_ before: Sample, _ now: Sample) -> Int? {
        guard before.measured, now.measured, before.areaCm2 > 0 else { return nil }
        return Int(((now.areaCm2 - before.areaCm2) / before.areaCm2 * 100).rounded())
    }
}
