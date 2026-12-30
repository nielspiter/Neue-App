import Foundation
import Observation

/// Der eine Stand eines Postens. Budget, Einkaufsliste und Schritte rechnen alle hiermit, damit sie sich nie widersprechen.
enum Kaufstand: Equatable {
    /// Noch zu kaufen, es zählt die Schätzung.
    case offen
    /// Gekauft oder erledigt, der Betrag ist nicht bekannt: Es zählt weiter die Schätzung.
    case gekauft
    /// Gekauft und bezahlt, es zählt der eingetragene Betrag.
    case bezahlt
}

extension InteriorProposal.Change {
    func stand(isDone: Bool) -> Kaufstand {
        if paid != nil { return .bezahlt }
        return isBought || isDone ? .gekauft : .offen
    }
}

extension SavedRoom {
    /// Stand des Postens; `nil`, wenn es den Schritt nicht gibt.
    func stand(at index: Int) -> Kaufstand? {
        step(at: index)?.stand(isDone: done.contains(index))
    }

    func step(at index: Int) -> InteriorProposal.Change? {
        guard let changes = proposal?.changes, changes.indices.contains(index) else { return nil }
        return changes[index]
    }

    /// Einen erledigten Schritt wieder öffnen: Bei etwas Gekauftem ist offen, ob der Kauf bestehen bleibt. Das entscheidet der Nutzer.
    func asksBeforeReopening(_ index: Int) -> Bool {
        done.contains(index) && step(at: index)?.isPurchase ?? false
    }

    /// Aus „Gekauft“ zurück auf die Liste: Ein eingetragener Betrag geht dabei verloren, darum erst fragen.
    func asksBeforeUnbuying(_ index: Int) -> Bool { step(at: index)?.paid != nil }

    /// Doch nicht gekauft: Betrag und Haken weg, die Sache steht wieder unter „Noch zu kaufen“.
    func takeBack(at index: Int) {
        guard var change = step(at: index) else { return }
        change.paid = nil
        change.bought = nil
        replaceStep(at: index, with: change)
        reopen(index)
    }

    /// Nur die Arbeit wieder öffnen; gekauft bleibt gekauft.
    func reopenKeepingPurchase(at index: Int) {
        guard var change = step(at: index) else { return }
        if change.isPurchase, !change.isBought {
            change.bought = true
            replaceStep(at: index, with: change)
        }
        reopen(index)
    }

    private func reopen(_ index: Int) {
        guard done.contains(index) else { return }
        done.remove(index)
        finishedAt = nil
    }

    /// Bearbeiteten Schritt sichern; ohne `index` kommt er dazu. Haken und Kauf bleiben im Einklang: Was nicht mehr gekauft ist, ist auch
    /// nicht mehr erledigt, und ein erledigter Schritt, der erst jetzt einen Preis bekommt, gilt als gekauft.
    func saveStep(_ change: InteriorProposal.Change, at index: Int?) {
        guard let index else {
            addStep(change)
            attachPaint(at: stepCount - 1)
            return
        }
        guard let before = step(at: index) else { return }
        var change = change
        if done.contains(index), change.isPurchase, !change.isBought {
            if before.isPurchase { reopen(index) } else { change.bought = true }
        }
        replaceStep(at: index, with: change)
        attachPaint(at: index)
    }
}

/// Der zuletzt gelöschte Schritt. Statt vorher zu fragen, lässt er sich an seinen alten Platz zurückholen.
@MainActor
@Observable
final class SchrittPapierkorb {
    static let shared = SchrittPapierkorb()

    struct Eintrag {
        let roomID: UUID
        let change: InteriorProposal.Change
        let index: Int
        let isDone: Bool
    }

    private(set) var eintrag: Eintrag?

    func delete(at index: Int, in room: SavedRoom) {
        guard let change = room.step(at: index) else { return }
        eintrag = Eintrag(roomID: room.id, change: change, index: index, isDone: room.done.contains(index))
        room.removeStep(at: index)
    }

    func restore(to room: SavedRoom) {
        guard let item = eintrag, item.roomID == room.id else { return }
        eintrag = nil
        room.restoreStep(item.change, at: item.index, isDone: item.isDone)
    }

    func clear() { eintrag = nil }
}

extension SavedRoom {
    /// Gelöschten Schritt an seinem alten Platz einfügen; die Haken der späteren rücken mit.
    func restoreStep(_ change: InteriorProposal.Change, at index: Int, isDone: Bool) {
        guard var value = proposal else { return }
        let place = min(max(index, 0), value.changes.count)
        var change = change
        // Steht die Farbprobe inzwischen an einem anderen Schritt, soll sie nicht doppelt auf die Einkaufsliste.
        if value.changes.contains(where: { $0.paint != nil }) { change.paint = nil }
        value.changes.insert(change, at: place)
        var next = Set(done.map { $0 >= place ? $0 + 1 : $0 })
        if isDone { next.insert(place) }
        proposal = value
        done = next
        finishedAt = isFinished ? (finishedAt ?? Date()) : nil
    }
}

/// Beträge und Maße aus einem Eingabefeld, unabhängig von Sprache und Region des iPhones.
enum Eingabe {
    static let highest = 1_000_000

    /// Ganze Euro; Cent werden gerundet. `nil` ohne Ziffern, höchstens eine Million.
    static func euro(_ text: String) -> Int? {
        guard let value = number(text) else { return nil }
        return Int(min(value.rounded(), Double(highest)))
    }

    /// Länge in cm aus „392“, „392 cm“, „3,92“, „3.92 m“ oder „4“ (dann Meter, wenn 4 cm nicht möglich sind); immer innerhalb der Grenzen.
    /// `nil` ohne Ziffern.
    static func centimetres(_ text: String, in range: ClosedRange<Int>) -> Int? {
        guard let value = number(text) else { return nil }
        let lower = text.lowercased()
        let isBelow = value < Double(range.lowerBound) && value * 100 <= Double(range.upperBound)
        let isMetres = !lower.contains("cm") && (lower.contains("m") || isBelow)
        let result = Int(min((isMetres ? value * 100 : value).rounded(), 100_000))
        return min(max(result, range.lowerBound), range.upperBound)
    }

    /// Punkt und Komma heißen je nach Land Verschiedenes („1.234,50“, „1,234.50“, „1’234.50“, „1 234,50“): Entscheidend ist, wie viele
    /// Ziffern hinter dem letzten Zeichen stehen und ob beide vorkommen.
    static func number(_ text: String) -> Double? {
        let kept = text.filter { $0 == "." || $0 == "," || ("0"..."9").contains($0) }
        guard kept.contains(where: \.isNumber) else { return nil }
        let whole = kept.filter(\.isNumber)
        guard let last = kept.lastIndex(where: { !$0.isNumber }) else { return Double(whole.prefix(12)) }
        let mark = kept[last]
        let before = kept[..<last].filter(\.isNumber)
        let after = kept[kept.index(after: last)...]
        let other: Character = mark == "." ? "," : "."
        let isRepeated = kept.filter { $0 == mark }.count > 1
        let isFraction: Bool
        if isRepeated {
            isFraction = false
        } else if kept.contains(other) {
            isFraction = true
        } else {
            // „1.234“ ist eine Tausenderstelle, „0,500“ und „12,5“ nicht.
            isFraction = after.count != 3 || before.isEmpty || before == "0"
        }
        guard isFraction else { return Double(whole.prefix(12)) }
        return Double((before.isEmpty ? "0" : String(before.prefix(12))) + "." + (after.isEmpty ? "0" : String(after.prefix(6))))
    }
}

extension InteriorProposal {
    /// Was die Spanne für das Budget heißt, in einem Satz; `nil` ohne Budget oder ohne Preise.
    func budgetLine(_ budget: Int) -> String? {
        guard budget > 0, totalMax > 0 else { return nil }
        if totalMax <= budget { return T("strip.fits") }
        return totalMin > budget ? T("strip.above", (totalMin - budget).euro) : T("strip.over", (totalMax - budget).euro)
    }
}

/// Zwei Wohnzimmer sollen in Listen zu unterscheiden sein: „Wohnzimmer“, „Wohnzimmer 2“.
enum RaumName {
    static func free(_ base: String, taken: [String]) -> String {
        guard taken.contains(base) else { return base }
        var number = 2
        while taken.contains("\(base) \(number)") { number += 1 }
        return "\(base) \(number)"
    }
}
