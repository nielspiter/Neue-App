import Foundation

/// Die einzige Stelle, die entscheidet, ob jemand den Fleck selbst entfernen darf. Befund, Stelle, Fahrplan, Anleitung, Start,
/// Rückfrage und Mängelanzeige lesen nur dieses Ergebnis. Jede Angabe kann die Empfehlung strenger machen, keine lockert sie.
struct RemovalDecision: Equatable {
    struct Facts {
        var analysis: MoldAnalysis
        /// Befunde früherer Fotos derselben Stelle.
        var earlier: [MoldAnalysis] = []
        /// Antworten im Ursachen-Check.
        var answers: [String: CauseCheck.Answer] = [:]
        /// Frühere Antworten haben schon auf Wasser gedeutet, und niemand hat angegeben, dass sie falsch waren oder die Ursache behoben ist.
        var waterNoted = false
        var sensitive: Bool
        var householdKnown: Bool = true
        /// Die Stelle war schon einmal weg und ist wieder da.
        var returned = false
        /// Das neueste Foto ist noch nicht ausgewertet: Bis dahin gibt es keine Anleitung.
        var unratedPhoto = false
        /// Der Schritt „Fachleute“ ist abgehakt, und seither ist kein neuer oder schlimmerer Grund dazugekommen (`Spot.decision`).
        var professionalDone = false
    }

    let analysis: MoldAnalysis
    let sensitive: Bool
    let step: Rules.NextStep
    /// Alle ernsten Gründe aus Foto, früheren Fotos, Antworten und Verlauf.
    let reasons: Set<Rules.Reason>
    /// Ein Wasserschaden, zu dem niemand „Ursache ist behoben“ angegeben hat.
    let hasOpenWaterDamage: Bool
    let needsProfessional: Bool
    let allowsSelfRemoval: Bool
    let urgency: Urgency
    /// Begründung der App, wenn nicht das Foto, sondern eine andere Angabe den Ausschlag gibt.
    let appReason: String?
    let householdKnown: Bool

    init(_ facts: Facts) {
        let analysis = facts.analysis
        // Befunde aus derselben Prüfung (vor dem nachgeforderten Foto) zählen wie frühere Fotos.
        let earlier = facts.earlier + (facts.earlier + [analysis]).flatMap(\.earlierInScan)
        let byPhoto = Rules.reasons(analysis, sensitive: facts.sensitive)
        var reasons = byPhoto.union(Rules.earlierReasons(earlier, now: analysis, sensitive: facts.sensitive))
        // Der Wasser-Hinweis jedes Fotos zählt für sich; Antworten können nur einen dazubringen.
        if facts.waterNoted || ([analysis] + earlier).contains(where: { $0.pointsToWater(with: facts.answers) }) { reasons.insert(.water) }
        if facts.returned { reasons.insert(.returned) }
        let needsProfessional = !reasons.isEmpty
        let allows = !needsProfessional && !facts.unratedPhoto
            && Rules.diyRemovalAllowed(analysis, sensitive: facts.sensitive, householdKnown: facts.householdKnown, earlier: earlier)
        let mold = Rules.moldSuspected(analysis)
        let done = facts.professionalDone

        if needsProfessional {
            step = done ? .professionalDone : .professional(sensitive: facts.sensitive && mold)
        } else if mold {
            if !facts.householdKnown { step = .askHousehold }
            else if facts.unratedPhoto { step = .unratedPhoto }
            else { step = allows ? .selfRemoval : .notSelf }
        } else {
            step = analysis.kind == .crack ? .watchCrack : .watch
        }
        self.analysis = analysis
        sensitive = facts.sensitive
        householdKnown = facts.householdKnown
        self.reasons = reasons
        hasOpenWaterDamage = ([analysis] + earlier).contains { $0.kind == .waterDamage && $0.causeFixedRaw != true }
        self.needsProfessional = needsProfessional
        allowsSelfRemoval = allows
        // „Beobachten“ neben „Fachfirma holen“ wäre ein Widerspruch.
        // Waren Fachleute da, zählt wieder die Einschätzung des Fotos.
        urgency = needsProfessional && done ? analysis.aiUrgency
            : max(Rules.urgency(analysis, sensitive: facts.sensitive), needsProfessional ? .actSoon : .observe,
                  // Das nachgeforderte Foto gehört zur selben Prüfung: „Jetzt handeln“ vom ersten Foto gilt weiter.
                  analysis.earlierInScan.map(\.aiUrgency).max() ?? .observe)
        appReason = facts.returned ? T("result.pro.returned")
            : (reasons.contains(.water) && byPhoto.subtracting([.water]).isEmpty ? T("result.pro.water") : nil)
    }

    var text: (title: String, body: String) { Rules.nextStepText(analysis, step: step, sensitive: sensitive, appReason: appReason) }

    /// Fachleute stehen noch aus (nötig und noch nicht da gewesen).
    var awaitsProfessional: Bool { needsProfessional && step != .professionalDone }
    /// Vor einer Antwort der KI steht der Satz der App: nicht selbst entfernen.
    var warnsBeforeAnswer: Bool { needsProfessional || step.isWarning }

    /// „Heute tun“ mit Wasser, Strom und Notdienst, solange ein Wasserschaden offen und seine Ursache nicht als behoben angegeben ist.
    func todaySteps(isTenant: Bool) -> [String] {
        Rules.todaySteps(analysis, needsProfessional: awaitsProfessional, isTenant: isTenant, waterDamage: hasOpenWaterDamage)
    }

    var urgencyReason: String {
        if step == .professionalDone { return urgency.detail }
        return urgency == Rules.urgency(analysis, sensitive: sensitive) ? Rules.urgencyReason(analysis, sensitive: sensitive) : T("urg.reason.pro")
    }

    /// Satz an der Stelle der Anleitung, wenn es keine gibt.
    var blockedText: String {
        if !householdKnown && !needsProfessional { return T("guide.unknownHousehold") }
        if step == .unratedPhoto { return T("result.next.unrated.body") }
        return appReason ?? T("guide.none")
    }

    /// Geht bei einer Rückfrage mit, wenn die Anleitung gesperrt ist: Die Antwort der KI soll der App nicht widersprechen.
    /// Ohne Gründe, damit keine weitere Angabe über den Haushalt übertragen wird.
    var noteForAI: String? {
        guard !allowsSelfRemoval else { return nil }
        let note = "Safety decision of the app for this spot: no do-it-yourself removal. "
            + "Do not describe or suggest removing, wiping, cleaning or treating it oneself."
        return needsProfessional ? note + " A professional has to look at it on site." : note
    }
}
