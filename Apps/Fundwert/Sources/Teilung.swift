import Foundation
import SwiftData
import PhotoCore

/// Person, die beim Aufteilen eines Nachlasses oder Haushalts etwas bekommt. Liegt nur auf dem iPhone.
@Model
final class Heir {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var name: String = ""
    /// Zahl der Anteile (1 bis 12): Bekommt jemand doppelt so viel wie die anderen, steht hier 2.
    var weight: Int = 1

    init(name: String, weight: Int = 1) {
        self.name = name
        self.weight = min(max(weight, 1), 12)
    }
}

/// Aufteilen ohne Oberfläche und ohne KI (gut testbar): Wer bekommt was, wie viel ist das wert, und welcher Ausgleich macht es gerecht?
/// Gerechnet wird mit dem mittleren Schätzwert; ein Gutachten oder selbst nachgesehener Wert geht vor. Stücke mit unklarem Wert lassen
/// sich zuteilen; einen Ausgleich gibt es dann erst, wenn ihr Wert eingetragen ist.
enum Teilung {
    struct Item: Identifiable, Equatable {
        let id: UUID
        let title: String
        /// `nil` = zählt nicht mit; der Grund steht in `offen`.
        let value: PriceEstimate?
        var heir: String = ""
        var wishes: [String] = []
        /// Wertzeile für Listen („Geschätzt …“, „Gutachten …“).
        var valueLine = ""
        /// Währung der Schätzung, wenn das Stück deshalb nicht mitzählt; leer = Wert unklar.
        var fremdeWaehrung = ""

        /// Warum das Stück nicht mitzählt; `nil`, wenn es mitzählt.
        var offen: String? {
            guard value == nil else { return nil }
            return wertFehlt ? T("split.value.missing") : T("split.foreign", fremdeWaehrung)
        }

        /// Kein Wert, auch keiner in anderer Währung: Der Mensch kann ihn eintragen.
        var wertFehlt: Bool { value == nil && fremdeWaehrung.isEmpty }
    }

    struct Person: Identifiable, Equatable {
        let id: String
        let name: String
        let weight: Int
    }

    /// Stand einer Person: was sie bekommt und wie weit das vom gerechten Anteil weg ist.
    struct Line: Identifiable, Equatable {
        let person: Person
        var count = 0
        /// Davon ohne Wert in dieser Rechnung (unklar oder andere Währung).
        var openCount = 0
        /// Davon ganz ohne Wert (`Item.wertFehlt`).
        var missingCount = 0
        var low: Double = 0
        var typical: Double = 0
        var high: Double = 0
        /// Gerechter Anteil an allem, was schon zugeteilt ist (mittlerer Wert).
        var target: Double = 0
        var id: String { person.id }
        /// Über null: hat mehr bekommen, als ihr zusteht.
        var balance: Double { typical - target }
    }

    struct Transfer: Equatable {
        let from: Person
        let to: Person
        let amount: Double
    }

    // MARK: Aus der Sammlung

    static func ids(_ raw: String) -> [String] { raw.split(separator: ",").map(String.init) }

    static func people(_ heirs: [Heir]) -> [Person] {
        heirs.sorted { $0.createdAt < $1.createdAt }.map { Person(id: $0.id.uuidString, name: $0.name, weight: max($0.weight, 1)) }
    }

    /// Was sich aufteilen lässt: Stücke der Sammlung und Möbel, nichts Verkauftes und kein gesichertes Beispiel.
    static func available(finds: [Find]) -> [Find] {
        finds.filter { $0.inCollection && !$0.beispiel && $0.decision != .sold }
    }
    static func available(pieces: [Piece]) -> [Piece] { pieces.filter { !$0.beispiel && $0.decision != .sold } }

    static func currency(finds: [Find], pieces: [Piece]) -> String {
        let first: [String] = available(finds: finds).compactMap { reliable($0)?.currency }
        let second: [String] = available(pieces: pieces).compactMap { reliable($0)?.currency }
        return Valuation.mainCurrency(first + second)
    }

    static func items(finds: [Find], pieces: [Piece]) -> [Item] {
        let main = currency(finds: finds, pieces: pieces)
        func sameCurrency(_ value: PriceEstimate?) -> PriceEstimate? { value?.currency == main ? value : nil }
        func foreign(_ value: PriceEstimate?) -> String { value.map { $0.currency == main ? "" : $0.currency } ?? "" }
        let first = available(finds: finds).map { find in
            Item(id: find.id, title: find.title, value: sameCurrency(reliable(find)), heir: find.heirRaw,
                 wishes: ids(find.wishRaw), valueLine: Valuation.valueLine(for: find), fremdeWaehrung: foreign(reliable(find)))
        }
        let second = available(pieces: pieces).map { piece in
            Item(id: piece.id, title: piece.title, value: sameCurrency(reliable(piece)), heir: piece.heirRaw,
                 wishes: ids(piece.wishRaw), valueLine: Selling.valueLine(for: piece), fremdeWaehrung: foreign(reliable(piece)))
        }
        return first + second
    }

    /// Ein einzelnes Stück, für die Zuteilung direkt auf seiner Seite.
    static func item(_ find: Find) -> Item {
        Item(id: find.id, title: find.title, value: reliable(find), heir: find.heirRaw, wishes: ids(find.wishRaw))
    }

    static func item(_ piece: Piece) -> Item {
        Item(id: piece.id, title: piece.title, value: reliable(piece), heir: piece.heirRaw, wishes: ids(piece.wishRaw))
    }

    private static func reliable(_ find: Find) -> PriceEstimate? {
        guard let analysis = find.analysis else { return nil }
        let value = analysis.value.normalized
        let own = Valuation.ownValue(find)
        if own > 0 { return PriceEstimate(low: own, typical: own, high: own, currency: value.currency) }
        return Valuation.isValueUnclear(analysis) ? nil : value
    }

    private static func reliable(_ piece: Piece) -> PriceEstimate? {
        guard !Selling.isUnclear(piece), let value = Selling.wert(piece) else { return nil }
        return value.isZero ? nil : value
    }

    // MARK: Rechnen

    private static func sum(_ items: [Item]) -> Double {
        items.reduce(0.0) { partial, item in partial + (item.value?.typical ?? 0) }
    }

    private static func weight(_ people: [Person]) -> Double {
        people.reduce(0.0) { partial, person in partial + Double(max(person.weight, 1)) }
    }

    static func lines(_ items: [Item], _ people: [Person]) -> [Line] {
        let known = Set(people.map(\.id))
        let given = items.filter { known.contains($0.heir) }
        let total = sum(given)
        let weights = weight(people)
        return people.map { person in
            var line = Line(person: person)
            for item in given where item.heir == person.id {
                line.count += 1
                if item.value == nil { line.openCount += 1 }
                if item.wertFehlt { line.missingCount += 1 }
                line.low += item.value?.low ?? 0
                line.typical += item.value?.typical ?? 0
                line.high += item.value?.high ?? 0
            }
            line.target = weights > 0 ? total * Double(person.weight) / weights : 0
            return line
        }
    }

    /// Wer wem wie viel gibt, damit jeder seinen Anteil hat: möglichst wenige Zahlungen, Beträge unter 5 fallen weg
    /// (die Werte sind Schätzungen, kleinere Unterschiede wären scheingenau).
    static func transfers(_ lines: [Line]) -> [Transfer] {
        var over = lines.filter { $0.balance > 0 }.map { (person: $0.person, rest: $0.balance) }.sorted { $0.rest > $1.rest }
        var under = lines.filter { $0.balance < 0 }.map { (person: $0.person, rest: -$0.balance) }.sorted { $0.rest > $1.rest }
        var result: [Transfer] = []
        while let giver = over.first, let taker = under.first {
            let amount = min(giver.rest, taker.rest)
            if amount >= 5 { result.append(Transfer(from: giver.person, to: taker.person, amount: amount)) }
            over[0].rest -= amount
            under[0].rest -= amount
            if over[0].rest < 0.01 { over.removeFirst() }
            if under[0].rest < 0.01 { under.removeFirst() }
        }
        return result
    }

    /// Vorschlag für alle noch offenen Stücke; schon Zugeteiltes bleibt. Wünsche gehen vor. Wollen mehrere dasselbe oder niemand etwas,
    /// bekommt es, wer gerade am weitesten unter seinem Anteil liegt; die wertvollsten Stücke zuerst.
    /// Stücke ohne klaren Wert werden nur vorgeschlagen, wenn genau eine Person sie sich wünscht.
    static func suggestion(_ items: [Item], _ people: [Person]) -> [UUID: String] {
        guard !people.isEmpty else { return [:] }
        let known = Set(people.map(\.id))
        let weights = weight(people)
        let total = sum(items)
        var have: [String: Double] = [:]
        for item in items where known.contains(item.heir) { have[item.heir, default: 0] += item.value?.typical ?? 0 }
        func missing(_ person: Person) -> Double { total * Double(person.weight) / weights - (have[person.id] ?? 0) }

        var result: [UUID: String] = [:]
        let open = items.filter { !known.contains($0.heir) }
        let ordered = open.sorted { lhs, rhs in
            let l = lhs.value?.typical ?? -1, r = rhs.value?.typical ?? -1
            return l != r ? l > r : lhs.title.localizedStandardCompare(rhs.title) == .orderedAscending
        }
        for item in ordered {
            let wishing = people.filter { item.wishes.contains($0.id) }
            guard item.value != nil || wishing.count == 1 else { continue }
            var best: Person?
            for person in wishing.isEmpty ? people : wishing {
                guard let current = best else { best = person; continue }
                if missing(person) > missing(current) { best = person }
            }
            guard let winner = best else { continue }
            result[item.id] = winner.id
            have[winner.id, default: 0] += item.value?.typical ?? 0
        }
        return result
    }

    /// Ausgleich gerundet, weil die Werte Schätzungen sind.
    static func rounded(_ amount: Double) -> Double { max(RestoreMath.rounded(amount), 5) }

    // MARK: Was noch offen ist

    /// Zugeteilte Stücke, die in der Rechnung fehlen, je eine Zeile: „Gemälde: noch ohne Wert, bei Bernd“.
    static func openLines(_ items: [Item], _ people: [Person]) -> [String] {
        items.compactMap { item in
            guard let person = people.first(where: { $0.id == item.heir }), item.value == nil else { return nil }
            return item.fremdeWaehrung.isEmpty ? T("split.missing", item.title, person.name)
                : T("split.missing.foreign", item.title, item.fremdeWaehrung, person.name)
        }
    }

    /// Zugeteilte Stücke ohne Wert. Solange es welche gibt, wäre jeder Ausgleichsbetrag falsch: Dann steht keiner da.
    static func ohneWert(_ items: [Item], _ people: [Person]) -> [Item] {
        let known = Set(people.map(\.id))
        return items.filter { known.contains($0.heir) && $0.wertFehlt }
    }

    /// Fertig verteilt heißt: Jedes Stück hat eine Person und einen Wert. Nur dann darf „gerecht verteilt“ dastehen.
    static func isComplete(_ items: [Item], _ people: [Person]) -> Bool {
        let known = Set(people.map(\.id))
        return !items.isEmpty && items.allSatisfy { known.contains($0.heir) && $0.value != nil }
    }

    /// Der Satz, wenn niemand etwas zahlen muss.
    static func evenText(_ items: [Item], _ people: [Person]) -> String {
        isComplete(items, people) ? T("split.even") : T("split.even.open")
    }

    /// Band und Strich einer Person in Worten. Fehlt ein Wert oder zählt keiner, steht nur der gerechte Anteil da.
    static func fairText(_ line: Line, currency: String) -> String {
        let fair = Geld.grob(line.target, currency: currency)
        if line.missingCount > 0 || (line.openCount > 0 && line.typical <= 0) { return T("split.fair.open", fair) }
        return T("split.fair", Geld.format(line.typical, currency: currency), fair)
    }

    /// Warum kleine Unterschiede nicht genannt sind.
    static func roundedText(currency: String) -> String { T("split.rounded", Geld.format(5, currency: currency)) }

    // MARK: Liste zum Teilen

    /// Die ganze Aufteilung als Text, für alle Beteiligten.
    static func text(_ items: [Item], _ people: [Person], currency: String, now: Date = .now) -> String {
        var result = [T("split.list.title", Datum.lang(now))]
        let lines = Self.lines(items, people)
        for line in lines {
            result.append("")
            result.append(line.person.name + (line.person.weight > 1 ? " (" + T("split.shares.short", line.person.weight) + ")" : ""))
            let own = items.filter { $0.heir == line.person.id }
            if own.isEmpty { result.append("• " + T("split.nothing")) }
            result += own.map { "• \($0.title). \($0.valueLine)" }
            if line.high > 0 {
                result.append(T("split.sum", Money.span(estimate(line, currency))))
            }
            if line.missingCount > 0 { result.append(T("split.value.missing")) }
        }
        let known = Set(people.map(\.id))
        let open = items.filter { !known.contains($0.heir) }
        if !open.isEmpty {
            result.append("")
            result.append(T("split.open"))
            result += open.map { "• \($0.title). \($0.valueLine)" }
        }
        let moves = transfers(lines)
        let missing = openLines(items, people)
        let wartet = !ohneWert(items, people).isEmpty
        let counted = !wartet && lines.contains { $0.high > 0 }
        if people.count > 1, counted || !missing.isEmpty {
            result.append("")
            result.append(T("split.balance"))
            if counted {
                result += moves.isEmpty ? [evenText(items, people)] : moves.map { transferText($0, currency: currency) }
            }
            if wartet { result.append(T("split.wait")) }
            if !missing.isEmpty {
                result.append(T("split.missing.head"))
                result += missing.map { "• " + $0 }
            }
            if counted { result.append(roundedText(currency: currency)) }
        }
        result.append("")
        result.append(T("split.note"))
        return result.joined(separator: "\n")
    }

    static func estimate(_ line: Line, _ currency: String) -> PriceEstimate {
        PriceEstimate(low: line.low, typical: line.typical, high: line.high, currency: currency)
    }

    static func transferText(_ move: Transfer, currency: String) -> String {
        T("split.transfer", move.from.name, move.to.name, Geld.format(rounded(move.amount), currency: currency))
    }
}
