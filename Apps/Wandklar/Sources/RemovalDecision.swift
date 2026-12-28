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
        var sensitive: Bool
        var householdKnown: Bool = true
        /// Die Stelle war schon einmal weg und ist wieder da.
        var returned = false
        /// Das neueste Foto ist noch nicht ausgewertet: Bis dahin gibt es keine Anleitung.
        var unratedPhoto = false
        /// Der Schritt „Fachleute“ ist abgehakt und die Stelle seither nicht gewachsen.
        var professionalDone = false
    }

    let analysis: MoldAnalysis
    let sensitive: Bool
    let step: Rules.NextStep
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
        let byPhoto = Rules.needsProfessional(analysis, sensitive: facts.sensitive)
        let byEarlier = Rules.earlierNeedsProfessional(earlier, now: analysis, sensitive: facts.sensitive)
        let byWater = CauseCheck.pointsToWater(ai: analysis.causes, answers: facts.answers)
        let needsProfessional = byPhoto || byEarlier || byWater || facts.returned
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
        self.needsProfessional = needsProfessional
        allowsSelfRemoval = allows
        // „Beobachten“ neben „Fachfirma holen“ wäre ein Widerspruch.
        // Waren Fachleute da, zählt wieder die Einschätzung des Fotos.
        urgency = needsProfessional && done ? analysis.aiUrgency
            : max(Rules.urgency(analysis, sensitive: facts.sensitive), needsProfessional ? .actSoon : .observe)
        appReason = facts.returned ? T("result.pro.returned") : (byWater && !byPhoto ? T("result.pro.water") : nil)
    }

    var text: (title: String, body: String) { Rules.nextStepText(analysis, step: step, sensitive: sensitive, appReason: appReason) }

    /// Fachleute stehen noch aus (nötig und noch nicht da gewesen).
    var awaitsProfessional: Bool { needsProfessional && step != .professionalDone }
    /// Vor einer Antwort der KI steht der Satz der App: nicht selbst entfernen.
    var warnsBeforeAnswer: Bool { needsProfessional || step.isWarning }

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
