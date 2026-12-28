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
        !earlierReasons(earlier, now: now, sensitive: sensitive).isEmpty
    }

    /// Gründe der früheren Fotos, die mit dem neuen Foto weiter gelten.
    static func earlierReasons(_ earlier: [MoldAnalysis], now: MoldAnalysis, sensitive: Bool) -> Set<Reason> {
        earlier.reduce(into: []) { all, old in
            var old = old
            if now.isMeasured, !old.isMeasured {
                old.areaCm2 = now.areaCm2
                old.measuredRaw = true
            }
            all.formUnion(reasons(old, sensitive: sensitive))
        }
    }

    /// Ernste Gründe, wegen denen Fachleute kommen sollen. Als Menge, damit der Haken „Fachleute waren da“ nur für die Gründe gilt,
    /// die beim Setzen bekannt waren.
    enum Reason: String, CaseIterable {
        /// Die KI rät dazu.
        case advised
        case area, depth, sensitive, waterDamage, actNow, crack
        /// Foto oder Antworten deuten auf ein Leck oder Feuchte von unten.
        case water
        case returned

        /// Kann mit jedem Foto neu eintreten, auch wenn es das schon einmal gab.
        static let acute: Set<Reason> = [.waterDamage, .actNow]
    }

    /// Muss eine Fachfirma oder ein Fachmann ran?
    static func needsProfessional(_ analysis: MoldAnalysis, sensitive: Bool) -> Bool { !reasons(analysis, sensitive: sensitive).isEmpty }

    /// Alle Gründe, die ein einzelner Befund nennt, ohne die Antworten im Ursachen-Check.
    static func reasons(_ analysis: MoldAnalysis, sensitive: Bool) -> Set<Reason> {
        var found: Set<Reason> = []
        if analysis.professional.needed { found.insert(.advised) }
        // Die Fläche ist aus einem Foto ohne Maßstab nur geschätzt. Reicht die Spanne über die Grenze,
        // gibt die App keine Entwarnung (Freigabetest, Sperrfehler 1).
        if analysis.areaCm2 >= proAreaCm2 || analysis.mayExceedAreaLimit { found.insert(.area) }
        if analysis.isIntoMaterial && (moldSuspected(analysis) || analysis.kind == .dampStain) { found.insert(.depth) }
        if sensitive && moldSuspected(analysis) { found.insert(.sensitive) }
        if analysis.kind == .waterDamage { found.insert(.waterDamage) }
        // „Jetzt handeln“ und „weiter beobachten“ widersprechen sich: Was nicht warten kann, sieht sich jemand vom Fach an.
        if analysis.aiUrgency == .actNow { found.insert(.actNow) }
        // Ein feiner Riss im Putz ist Alltag; erst wenn die Einschätzung zum Handeln rät, muss jemand vom Fach schauen.
        if analysis.kind == .crack && analysis.aiUrgency >= .actSoon { found.insert(.crack) }
        if analysis.pointsToWater { found.insert(.water) }
        return found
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
    static var removalSafetyNotes: [String] { [T("guide.safety.gear"), T("guide.safety.fire"), T("guide.safety.people"), T("guide.safety.mix"), T("guide.material")] }

    /// Dringlichkeit nach KI, von der App nie nach unten, nur nach oben korrigiert.
    static func urgency(_ analysis: MoldAnalysis, sensitive: Bool) -> Urgency {
        var level = analysis.aiUrgency
        if analysis.areaCm2 >= proAreaCm2 && moldSuspected(analysis) { level = max(level, .actNow) }
        if sensitive && moldSuspected(analysis) { level = max(level, .actSoon) }
        if needsProfessional(analysis, sensitive: sensitive) { level = max(level, .actSoon) }
        return level
    }

    /// Was als Nächstes wichtig ist, in einem Satz und einer Begründung. Steht auf dem Befund und auf der Seite der Stelle.
    enum NextStep: Equatable {
        /// Fachleute holen; mit empfindlichen Menschen im Haushalt zusätzlich: Raum möglichst wenig nutzen.
        case professional(sensitive: Bool)
        /// Fachleute waren da: weiter beobachten, keine Entwarnung.
        case professionalDone
        /// Schimmel möglich, aber niemand hat gesagt, wer im Haushalt lebt: erst einmal nicht selbst entfernen.
        case askHousehold
        /// Schimmel möglich, Selbst-Entfernen nicht freigegeben (zu groß, tief, unsicher).
        case notSelf
        /// Das neueste Foto wartet noch auf die Auswertung.
        case unratedPhoto
        /// Riss ohne Eile: beobachten, mit den Zeichen, bei denen jemand vom Fach schauen muss.
        case watchCrack
        /// Alles andere bleibt unter Beobachtung; ausdrücklich keine Entwarnung.
        case watch
        /// Kleine Stelle, für die es unten eine Anleitung gibt.
        case selfRemoval
    }

    static func nextStep(_ analysis: MoldAnalysis, sensitive: Bool, householdKnown: Bool, earlier: [MoldAnalysis] = []) -> NextStep {
        RemovalDecision(.init(analysis: analysis, earlier: earlier, sensitive: sensitive, householdKnown: householdKnown)).step
    }

    /// Warum Fachleute: zuerst die Regel der App (Größe, früheres Foto), sonst die Begründung der KI, aber nur, wenn auch sie dazu rät.
    /// `nil`, wenn der Satz zu den empfindlichen Menschen schon alles sagt.
    /// `appReason`: Grund der App außerhalb des Fotos (Wiederkehr, Antworten im Ursachen-Check).
    static func professionalReason(_ analysis: MoldAnalysis, sensitive: Bool, appReason: String? = nil) -> String? {
        if analysis.areaCm2 >= proAreaCm2 { return T("result.pro.area") }
        if analysis.mayExceedAreaLimit { return T("result.pro.areaMaybe") }
        if let appReason { return appReason }
        if !needsProfessional(analysis, sensitive: sensitive) { return T("result.pro.earlier") }
        if analysis.professional.needed, !analysis.professional.reason.isEmpty { return analysis.professional.reason }
        return sensitive && moldSuspected(analysis) ? nil : T("result.pro.body")
    }

    /// Überschrift und Begründung zum nächsten Schritt.
    static func nextStepText(_ analysis: MoldAnalysis, step: NextStep, sensitive: Bool, appReason: String? = nil) -> (title: String, body: String) {
        switch step {
        case .professional(let people):
            let trade = analysis.professional.needed ? analysis.professional.trade : ""
            let mold = moldSuspected(analysis)
            let title = mold ? T("result.next.mold") : (trade.isEmpty ? T("result.next.pro") : T("result.pro.trade", trade))
            var parts: [String] = []
            if people { parts.append(T("result.next.sensitive")) }
            if let reason = professionalReason(analysis, sensitive: sensitive, appReason: appReason) { parts.append(reason) }
            if mold, !trade.isEmpty { parts.append(T("result.pro.trade", trade) + ".") }
            if analysis.kind == .crack { parts.append(T("result.next.crack")) }
            return (title, parts.joined(separator: " "))
        case .professionalDone: return (T("result.next.proDone"), T("result.next.proDone.body"))
        case .unratedPhoto: return (T("result.next.ask"), T("result.next.unrated.body"))
        case .askHousehold: return (T("result.next.ask"), T("guide.unknownHousehold"))
        case .notSelf: return (T("result.next.notSelf"), T("result.next.notSelf.body"))
        case .watchCrack: return (T("result.next.watch"), T("result.next.crack"))
        case .watch: return (T("result.next.watch"), T("result.next.watch.body"))
        case .selfRemoval: return (T("result.next.self"), T("result.next.self.body"))
        }
    }

    /// „Heute tun“: bis zu drei Schritte der KI. Sind Fachleute nötig, steht der Weg zu ihnen immer dabei. Bei Wasserschaden steht davor,
    /// was sofort zählt (Wasser, Strom, Notdienst); zur Miete heißt es dort: erst anrufen, dann schreiben.
    /// `waterDamage`: Ist ein Wasserschaden offen, auch von einem früheren Foto? `nil` = nur dieser Befund zählt.
    static func todaySteps(_ analysis: MoldAnalysis, needsProfessional: Bool, isTenant: Bool, waterDamage: Bool? = nil) -> [String] {
        let steps = analysis.immediateSteps.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        guard needsProfessional else { return Array(steps.prefix(3)) }
        var result = Array(steps.prefix(3))
        let call = isTenant ? T("result.today.tenant") : T("result.today.owner")
        guard waterDamage ?? (analysis.kind == .waterDamage) else { return [call] + result }
        result.insert(contentsOf: [T("result.today.water"), isTenant ? T("result.today.water.tenant") : call], at: 0)
        return result
    }

    /// Ein Satz, warum diese Stufe gilt: die Regel der App, die angeschlagen hat, sonst die Beschreibung der Stufe.
    static func urgencyReason(_ analysis: MoldAnalysis, sensitive: Bool) -> String {
        let level = urgency(analysis, sensitive: sensitive)
        if analysis.areaCm2 >= proAreaCm2 && moldSuspected(analysis) && level == .actNow { return T("urg.reason.area") }
        if sensitive && moldSuspected(analysis) && analysis.aiUrgency < .actSoon && level == .actSoon { return T("urg.reason.sensitive") }
        if analysis.kind == .waterDamage && analysis.aiUrgency < .actSoon && level == .actSoon { return T("urg.reason.water") }
        if analysis.aiUrgency < .actSoon && level == .actSoon { return T("urg.reason.pro") }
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

/// Welche Stelle auf „Prüfen“ groß oben steht: zuerst, was nicht warten kann, dann was wächst, dann was fällig ist.
enum HomeHero {
    enum Reason: Equatable { case growing, now, returned, due, watching }

    static func pick(_ spots: [Spot], sensitive: Bool) -> Spot? {
        spots.filter { !$0.isResolved }.max { rank($0, sensitive).lexicographicallyPrecedes(rank($1, sensitive)) }
    }

    /// Je weiter vorn die Zahl steht, desto wichtiger; bei Gleichstand gewinnt das jüngste Foto.
    private static func rank(_ spot: Spot, _ sensitive: Bool) -> [Double] {
        let level = urgency(spot, sensitive: sensitive)
        let now: Double = level == .actNow ? 1 : 0
        let grows: Double = spot.trend == .growing ? 1 : 0
        let due: Double = spot.isCheckDue ? 1 : 0
        let step = Double(level?.rank ?? 0)
        let date = spot.latest?.date.timeIntervalSinceReferenceDate ?? 0
        return [now, grows, due, step, date]
    }

    static func urgency(_ spot: Spot, sensitive: Bool) -> Urgency? {
        spot.decision(sensitive: sensitive)?.urgency
    }

    static func reason(_ spot: Spot, sensitive: Bool) -> Reason {
        if spot.trend == .growing { return .growing }
        if urgency(spot, sensitive: sensitive) == .actNow { return .now }
        if spot.showsReturn { return .returned }
        return spot.isCheckDue ? .due : .watching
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
        /// Auf dem früheren Foto war nichts zu sehen, jetzt wieder etwas.
        case returned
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
        /// `false`: Foto ohne Auswertung, die Fläche ist unbekannt (nicht null).
        var rated = true
    }

    struct Comparison: Equatable {
        var trend: Trend
        var basis: Basis
    }

    /// Eigene Messungen schwanken um einige Zentimeter: ab 20 %.
    static let measuredFactor = 1.2
    /// Umrisse hängen vom Abstand der Kamera ab: 20 % näher ergibt schon 44 % mehr Fläche im Bild. Darum erst ab dem 1,5-Fachen.
    static let outlineFactor = 1.5
    /// Bis hierhin gelten zwei Umrisse als gleich groß, dazwischen heißt es „kein klarer Unterschied“.
    static let outlineSame = 1.25
    /// Schätzungen aus Fotos ohne Maßstab irren leicht um die Hälfte: erst ab dem Doppelten und mindestens 100 cm² Unterschied.
    static let estimateFactor = 2.0
    static let estimateMinimumDifference: Double = 100

    static func compare(_ before: Sample, _ now: Sample) -> Comparison {
        if before.measured, now.measured, before.areaCm2 > 0, now.areaCm2 > 0 {
            return Comparison(trend: trend(now.areaCm2 / before.areaCm2, factor: measuredFactor, between: .stable), basis: .measured)
        }
        if let old = before.outline, let new = now.outline, old.isComparable(to: new) {
            let ratio = new.share / old.share
            let same = ratio < outlineSame && ratio > 1 / outlineSame
            return Comparison(trend: trend(ratio, factor: outlineFactor, between: same ? .stable : .unclear), basis: .outlines)
        }
        guard before.rated, now.rated else { return Comparison(trend: .unknown, basis: .none) }
        if before.areaCm2 <= 0, now.areaCm2 > 0 { return Comparison(trend: .returned, basis: .estimate) }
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

    /// Neuestes Foto gegen das vorige und gegen das erste; das strengere Urteil gilt. Sonst fiele langsames Wachstum nie auf.
    /// `base`: Stelle des Fotos in der Reihe, auf dem das Urteil beruht.
    /// `zeroMeansGone`: Bei Rissen heißt die Fläche 0 nicht „weg“.
    static func strictest(_ samples: [Sample], zeroMeansGone: Bool = true) -> (comparison: Comparison, base: Int)? {
        guard samples.count >= 2, let now = samples.last else { return nil }
        let usable = samples.indices.dropLast().filter { samples[$0].rated || samples[$0].outline != nil }
        // Verglichen wird mit dem ersten Foto, auf dem etwas zu sehen war: Eine 0 am Anfang verdeckte sonst langsames Wachstum.
        guard let first = usable.first(where: { samples[$0].areaCm2 > 0 || samples[$0].outline != nil }) ?? usable.first,
              let previous = usable.last else { return (Comparison(trend: .unknown, basis: .none), samples.count - 2) }
        let recent = compare(samples[previous], now), whole = compare(samples[first], now)
        // „Wieder da“ gilt nur dem Foto nach dem leeren; später zählt wieder der Vergleich (gemerkt bleibt es an der Stelle).
        // „Wieder da“ geht vor „größer geworden“ und braucht eine Stelle, die vorher schon zu sehen war.
        if zeroMeansGone, recent.trend == .returned {
            return hasReturned(samples) ? (recent, previous) : (Comparison(trend: .unknown, basis: .none), previous)
        }
        guard whole.trend != .returned else { return (recent, previous) }
        return weight(whole.trend) > weight(recent.trend) ? (whole, first) : (recent, previous)
    }

    private static func weight(_ trend: Trend) -> Int {
        switch trend {
        case .growing: return 3
        case .returned: return 2
        case .stable, .shrinking, .gone, .unclear: return 1
        case .unknown, .notComparable: return 0
        }
    }

    /// War die Stelle auf einem Foto zu sehen, auf einem späteren weg und danach wieder da?
    static func hasReturned(_ samples: [Sample]) -> Bool {
        guard let seen = samples.firstIndex(where: { $0.rated && $0.areaCm2 > 0 }),
              let gone = samples[seen...].firstIndex(where: { $0.rated && $0.areaCm2 <= 0 }) else { return false }
        return samples[gone...].contains { $0.rated && $0.areaCm2 > 0 }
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
