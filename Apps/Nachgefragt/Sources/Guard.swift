import Foundation

/// Die festen Regeln der App über jeder Antwort der KI: Das strengere Urteil gewinnt, „sicher“ gibt es nicht, Notfall und Krise
/// verschwinden nicht. Mehrfach angewendet ändert sich nichts mehr; Gespeichertes bleibt, wie es ist (`NoteStore.shown`).
extension HelperNote {
    /// Betrugs-Prüfung mit dem Ergebnis des Netzes. Ist das Netz strenger als die KI, kommen Titel, Satz und Gründe aus der App.
    func guarded(by finding: ScamFinding) -> HelperNote {
        var copy = self
        copy.mode = AskMode.scam.rawValue
        if finding.level != .none, finding.verdict.strictness > verdict.strictness {
            let local = HelperNote.local(finding)
            copy.title = local.title
            copy.shortAnswer = local.shortAnswer
            copy.steps = []
            copy.more = ""
            copy.scam = local.scam
            return copy
        }
        copy.scam.verdict = verdict.rawValue
        copy.scam.reasons = scam.reasons.filter { !ScamNet.isAssurance($0) }
        // Hat der Vermittlungs-Dienst das Urteil verschärft, fehlen die Gründe der KI.
        if copy.scam.reasons.isEmpty { copy.scam.reasons = finding.reasonKeys.map { T("net.\($0)") } }
        // „Nichts zahlen und nichts antippen“ steht schon fest da, der Rat der KI sagt es nicht noch einmal.
        copy.scam.whatToDo = scam.whatToDo.filter { !ScamNet.isAssurance($0) && !ScamNet.repeatsFixedAdvice($0) }
        copy.steps = steps.filter { !ScamNet.isAssurance($0) }
        copy.more = ScamNet.withoutAssurances(more)
        copy.unsure = ScamNet.withoutAssurances(unsure)
        if ScamNet.isAssurance(title) { copy.title = T("net.title.\(verdict.textKey)") }
        if verdict == .likelyHarmless {
            // Ohne Fund spricht nur die App: Jeder Satz der KI klänge hier wie eine Entwarnung.
            copy.title = T("net.title.harmless")
            copy.shortAnswer = T("net.answer.harmless")
            copy.steps = []
            copy.more = ""
            copy.scam.reasons = []
            copy.scam.whatToDo = []
        } else {
            let answer = ScamNet.withoutAssurances(shortAnswer)
            copy.shortAnswer = answer.isEmpty ? T("net.answer.\(verdict.textKey)") : answer
        }
        return copy
    }

    /// Fertiges Ergebnis ohne KI: nur bei Verdacht, nie als Entwarnung.
    static func local(_ finding: ScamFinding) -> HelperNote {
        let key = finding.verdict.textKey
        var note = HelperNote(
            mode: AskMode.scam.rawValue, title: T("net.title.\(key)"), shortAnswer: T("net.answer.\(key)"), unsure: T("net.localOnly"),
            scam: ScamPart(
                verdict: finding.verdict.rawValue, reasons: finding.reasonKeys.map { T("net.\($0)") },
                whatToDo: [T("net.todo.trusted"), T("net.todo.bank"), T("net.todo.keep")]
            )
        )
        note.isLocal = true
        return note
    }

    /// Notfall und Krise aus der Frage selbst, gleich was die KI dazu sagt.
    func keepingAlerts(for question: String) -> HelperNote {
        var copy = self
        if EmergencyCheck.matches(question) {
            copy.carefulTopic = CarefulTopic.emergency.rawValue
        } else if topic != .emergency, CrisisCheck.matches(question) {
            copy.carefulTopic = CarefulTopic.crisis.rawValue
        }
        return copy
    }
}

extension ScamVerdict {
    /// Endung der festen Texte.
    var textKey: String {
        switch self {
        case .caution: return "caution"
        case .likelyHarmless: return "harmless"
        case .unclear, .none: return "unclear"
        }
    }

    /// Verdacht oder kein klares Zeichen. „Nichts zahlen und nichts antippen …“ steht bei beidem da.
    var isSuspicious: Bool { self != .likelyHarmless }
}

extension Zettel {
    /// So wird die Antwort gezeigt, vorgelesen und geschickt.
    func guarded(by finding: ScamFinding? = nil) -> Zettel {
        var copy = self
        if mode == .scam { copy.note = note.guarded(by: finding ?? ScamNet.check(question)) }
        // Eine verdächtige Nachricht („Oma, Hilfe, Unfall!“) ist kein eigener Notfall.
        if mode == .question || copy.note.verdict == .likelyHarmless {
            copy.note = copy.note.keepingAlerts(for: question)
            if mode == .question { copy.note = copy.note.markingCheckTopic(for: question) }
        } else if CrisisCheck.matches(question) {
            copy.note.carefulTopic = CarefulTopic.crisis.rawValue
        }
        return copy
    }

    /// „Andere Fassung zeigen“: nie zurück zu einem milderen Urteil.
    var canShowPrevious: Bool {
        guard let previous else { return false }
        return mode != .scam || previous.verdict.strictness >= note.verdict.strictness
    }

    /// „In Not? 112“ und Krisentelefon auf der Antwort: immer, wenn sie dort nicht schon groß stehen.
    var showsNeedLine: Bool { !note.isEmergency && !showsCrisisHelp }

    /// Krisentelefon zusätzlich zeigen, auch wenn die Antwort schon ein Notfall ist.
    var showsCrisisHelp: Bool { note.topic == .crisis || CrisisCheck.matches(question) }
}
