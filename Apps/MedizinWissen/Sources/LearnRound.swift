import Foundation

/// Was ein Tipp auf eine Antwort tut. Ausschließen geht per Wisch oder, sichtbar, über „Antworten ausschließen“.
enum AnswerTap {
    case pick, strike, unstrike

    static func of(isStruck: Bool, isStriking: Bool) -> AnswerTap {
        if isStruck { return .unstrike }
        return isStriking ? .strike : .pick
    }
}

/// Eine Lernrunde: Karten der Reihe nach, danach alles, was mit „Nochmal“ beantwortet wurde.
struct LearnRound {
    /// So oft steht eine Karte höchstens in der Runde.
    static let mostTurns = 3

    private(set) var queue: [StudyCard]
    var index = 0
    /// Beim ersten Versuch gewusst; gezählt werden Karten.
    private(set) var known: Set<UUID> = []
    private(set) var seen: Set<UUID> = []

    init(_ cards: [StudyCard]) { queue = cards }

    var card: StudyCard? { queue.indices.contains(index) ? queue[index] : nil }
    var isFinished: Bool { index >= queue.count }

    /// Was nach der jetzigen Karte noch kommt. Diese Antworten bleiben auf der Seite verdeckt.
    var coming: [StudyCard] { Array(queue.dropFirst(index + 1)) }

    /// Kommt die Karte nach „Nochmal“ in dieser Runde wieder?
    func returns(_ card: StudyCard) -> Bool { queue.filter { $0.id == card.id }.count < Self.mostTurns }

    /// Karten der Runde, jede einmal.
    var cards: [StudyCard] {
        var ids: Set<UUID> = []
        return queue.filter { ids.insert($0.id).inserted }
    }

    /// Antwort auf die jetzige Karte verbuchen und weitergehen.
    mutating func advance(_ answer: Repetition.Answer) {
        guard let card else { return }
        if !seen.contains(card.id), answer != .again { known.insert(card.id) }
        seen.insert(card.id)
        if answer == .again, returns(card) { queue.append(card) }
        index += 1
    }
}

/// Was VoiceOver beim Lernen vorliest. Vor dem Aufdecken steht die Antwort in keinem dieser Texte.
@MainActor
enum SpokenCard {
    /// Steht in derselben Zeile noch eine offene Antwort (`others`), wird nur die eigene vorgelesen.
    static func window(_ card: StudyCard, revealed: Bool, others: [PageMark] = []) -> String {
        guard revealed else { return T("learn.window.covered") }
        return T("learn.window.open", card.place?.sharesLine(with: others) == true ? card.shortAnswer : card.sourceQuote)
    }

    /// Eine Antwort einer Fallfrage. Ob sie richtig ist, folgt erst nach dem Aufdecken, die Begründung einer falschen Wahl gleich nach dieser.
    static func option(_ i: Int, of card: StudyCard, revealed: Bool, isStruck: Bool, isWrongPick: Bool) -> String {
        var parts = ["\(LetterDot.name(i)): \(card.options[i])"]
        if isStruck, !revealed { parts.append(T("learn.struck")) }
        if revealed, i == card.correctIndex { parts.append(T("exam.right")) }
        if isWrongPick {
            parts.append(T("learn.wrong"))
            if i < card.wrongExplanations.count, !card.wrongExplanations[i].isEmpty { parts.append(card.wrongExplanations[i]) }
        }
        return parts.joined(separator: ". ")
    }
}
