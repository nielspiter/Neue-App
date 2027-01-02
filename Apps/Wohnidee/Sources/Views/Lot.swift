import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung von „Start“ (`LookVariant.bold`), Raum in Arbeit: das Zimmer mit einer einzigen Stelle, dem nächsten Schritt.
// Davon getrennt darunter die Schrittleiste und in Worten, wie viele Schritte erledigt sind.

/// Wo die Stelle liegt, wie breit die Felder sind und was als Titel steht. Reine Rechnung, ohne Oberfläche.
enum LotRechnung {
    /// So weit bleibt die Stelle vom Rand des Fotos weg: Punkt und Linie sind immer ganz zu sehen.
    static let inset: CGFloat = 20

    /// Die Stelle im Foto.
    static func point(_ spot: PhotoSpot, image: CGSize, frame: CGSize, anchor: CGPoint) -> CGPoint {
        let place: CGPoint = SpotMap.position(spot, image: image, frame: frame, anchor: anchor)
        let x: CGFloat = min(max(place.x, inset), max(frame.width - inset, inset))
        let y: CGFloat = min(max(place.y, inset), max(frame.height - inset, inset))
        return CGPoint(x: x, y: y)
    }

    /// Platz der Fahne: schräg neben der Stelle, zur Seite mit mehr Platz und lieber darunter, damit der Gegenstand frei bleibt. Sie liegt ganz
    /// im Foto und weder sie noch ihre Linie berührt Uhr, Raumknopf oder Schild (`blocked`). `nil`, wenn nirgends Platz ist.
    static func flag(_ point: CGPoint, size: CGSize, frame: CGSize, blocked: [CGRect]) -> CGRect? {
        let inward: CGFloat = point.x <= frame.width / 2 + 1 ? 1 : -1
        let away: CGFloat = max(frame.width * 0.14, 40)
        var wanted: [CGRect] = []
        for side in [inward, -inward] {
            for share in [CGFloat(1), 0.75, 0.5, 1.4] {
                for drop in [CGFloat(30), -30, 0, 60, -60] {
                    let near: CGFloat = point.x + side * away * share
                    let x: CGFloat = side > 0 ? near : near - size.width
                    wanted.append(CGRect(x: x, y: point.y + drop - size.height / 2, width: size.width, height: size.height))
                }
            }
        }
        // Ein langer Name passt daneben nicht ganz ins Foto: Dann rückt er an den Rand und dafür weiter nach unten oder oben.
        for side in [inward, -inward] {
            let near: CGFloat = side > 0 ? point.x + away : point.x - away - size.width
            let x: CGFloat = max(8, min(near, frame.width - 8 - size.width))
            for drop in [CGFloat(48), -48, 66, -66] {
                wanted.append(CGRect(x: x, y: point.y + drop - size.height / 2, width: size.width, height: size.height))
            }
        }
        wanted += PreisAnordnung.candidates(point, size: size)
        let field: CGRect = CGRect(origin: .zero, size: frame).insetBy(dx: 8, dy: 8)
        return wanted.first { (rect: CGRect) -> Bool in
            guard field.contains(rect) else { return false }
            let wide: CGRect = rect.insetBy(dx: -6, dy: -6)
            return !blocked.contains { (area: CGRect) -> Bool in
                if area.intersects(wide) { return true }
                // Liegt die Stelle selbst dort (etwa unter der Uhr), lässt sich die Linie nicht vermeiden.
                let isInside: Bool = area.insetBy(dx: -4, dy: -4).contains(point)
                return !isInside && PreisAnordnung.hits(area, from: point, to: lineEnd(rect, point))
            }
        }
    }

    /// Ende der Linie, ein Stück unter der Fahne.
    static func lineEnd(_ rect: CGRect, _ point: CGPoint) -> CGPoint {
        PreisAnordnung.nearest(rect.insetBy(dx: min(12, rect.width / 2), dy: min(12, rect.height / 2)), to: point)
    }

    /// Nennt ein langer Schritt zwei Dinge, steht das erste als Titel und das zweite als „Dazu gehört: …“ darunter. Kurze Namen und solche,
    /// die mit einem einzelnen Eigenschaftswort beginnen („Große, helle Leuchte …“), bleiben ganz. Ebenso, wenn es nach dem Komma klein
    /// weitergeht: Dann ist es eine nähere Angabe („… aus Eiche, rund und niedrig“) und kein zweites Ding.
    static func parts(_ title: String) -> (first: String, rest: String?) {
        guard title.count > 44 else { return (title, nil) }
        var from: String.Index = title.startIndex
        while let comma = title.range(of: ", ", range: from..<title.endIndex) {
            let first = String(title[..<comma.lowerBound])
            let rest = String(title[comma.upperBound...])
            if first.count >= 12, first.contains(" "), rest.first?.isUppercase == true { return (first, rest) }
            from = comma.upperBound
        }
        return (title, nil)
    }

    /// Von wo bis wo jedes Feld der Schrittleiste reicht: alle gleich breit, unabhängig vom Preis.
    static func fields(_ count: Int, total: CGFloat, gap: CGFloat = 3) -> [ClosedRange<CGFloat>] {
        guard count > 0 else { return [] }
        let width: CGFloat = max((total - gap * CGFloat(count - 1)) / CGFloat(count), 0)
        return (0..<count).map { index in
            let start: CGFloat = CGFloat(index) * (width + gap)
            return start...(start + width)
        }
    }

    /// Schriftgröße, in der auch das längste Wort in die Zeile passt: Kein Wort bricht im Wort.
    static func wordSafe(_ text: String, wanted: CGFloat, width: CGFloat) -> CGFloat {
        let words: [String] = text.split { $0.isWhitespace || $0 == "-" }.map { String($0) + "-" }
        let widest: CGFloat = words.map { self.width($0, size: wanted) }.max() ?? 0
        guard widest * 1.06 > width else { return wanted }
        return max(wanted * width / (widest * 1.06), 15)
    }

    static func width(_ text: String, size: CGFloat) -> CGFloat {
        let font: UIFont = UIFont(name: Grundriss.strongFont, size: size) ?? .systemFont(ofSize: size, weight: .semibold)
        return (text as NSString).size(withAttributes: [.font: font]).width
    }
}

/// Was auf der Fahne im Foto steht: der Gegenstand des Schritts, wenn sein Name ihn eindeutig nennt, und was mit ihm geschieht, wenn der
/// Vorschlag es sagt.
enum LotWort {
    /// Ohne eindeutiges Wort steht dort, welcher Schritt es ist.
    static func text(_ change: InteriorProposal.Change, index: Int, count: Int, isNext: Bool) -> String {
        thing(change) ?? (isNext ? T("mark.next") : T("start.step", index + 1, count))
    }

    /// „Couchtisch ersetzen“, „Wand streichen“, „Neu hier: Pflanze“: Die Fahne zeigt auf den alten Zustand, der Name darunter nennt das Neue.
    /// Nur wenn es sicher im Vorschlag steht, und nicht mehr, wenn der Schritt erledigt ist; sonst `nil`.
    static func action(_ change: InteriorProposal.Change, isDone: Bool) -> String? {
        guard !isDone, let noun = thing(change) else { return nil }
        if change.kind == "paint" { return noun == T("mark.wall") ? T("mark.wall.paint") : nil }
        let title: [[String]] = replaced(LotRechnung.parts(change.title).first)
        let same: [String] = family(change.kind, noun)
        let isSame: Bool = (title + replaced(change.detail)).contains { (tail: [String]) -> Bool in isSameThing(tail, same) }
        if isSame { return filled("mark.replace", noun) }
        return change.kind == "plants" && !title.isEmpty ? filled("mark.new", noun) : nil
    }

    /// Mitten im Satz klein („Replace coffee table“), am Anfang und in Deutsch wie im Wörterbuch.
    private static func filled(_ key: String, _ noun: String) -> String {
        let isInside: Bool = !T(key).hasPrefix("%") && !T(key).contains(":")
        let small: String = noun.prefix(1).lowercased() + String(noun.dropFirst())
        let word: String = isInside ? small : noun
        return T(key, word)
    }

    /// Was laut Text wegkommt: je „ersetzt …“ oder „statt …“ die Wörter dahinter bis zum nächsten Satzzeichen. Verneinte Sätze zählen nicht.
    private static func replaced(_ text: String) -> [[String]] {
        let clauses: [String] = Musterstueck.plain(text).split { ".,;:!?()".contains($0) }.map(String.init)
        var found: [[String]] = []
        for clause in clauses {
            let words: [String] = clause.split { !$0.isLetter }.map(String.init)
            if words.contains(where: { negations.contains($0) }) { continue }
            for (index, word) in words.enumerated() {
                let before: String = index > 0 ? words[index - 1] : ""
                let isVerb: Bool = replacing.contains { word.hasPrefix($0) }
                let isInstead: Bool = instead.contains(word) || insteadPairs.contains(before + " " + word)
                if isVerb || isInstead { found.append(Array(words[(index + 1)...].prefix(6))) }
            }
        }
        return found
    }

    /// Kommt dasselbe weg, das neu dazukommt? „den Glastisch“ beim Couchtisch, auch „the small one“ oder „zamiast małej“ ohne Hauptwort.
    private static func isSameThing(_ tail: [String], _ family: [String]) -> Bool {
        if tail.contains(where: { (word: String) -> Bool in family.contains { word.contains($0) } }) { return true }
        if tail.contains(where: { pronouns.contains($0) }) { return true }
        guard let last = tail.last else { return false }
        if tail.count == 1 { return last.hasSuffix("ego") || last.hasSuffix("ej") }
        return tail.count <= 3 && oldOnes.contains(last)
    }

    private static func family(_ kind: String, _ noun: String) -> [String] {
        switch kind {
        case "light": return lamp + ["lampara"]
        case "textile": return noun == T("mark.curtain") ? Musterstueck.curtain.map { $0.trimmingCharacters(in: .whitespaces) } : [Musterstueck.plain(noun)]
        case "furniture": return noun == PlanKind.coffee.title ? tables : [Musterstueck.plain(noun)]
        case "plants": return Musterstueck.plant
        default: return []
        }
    }

    static func thing(_ change: InteriorProposal.Change) -> String? {
        let title: String = change.title.trimmingCharacters(in: .whitespacesAndNewlines)
        if !title.isEmpty, title.count <= 16 { return title }
        let head: String = self.head(title)
        func has(_ parts: [String]) -> Bool { parts.contains { head.contains($0) } }
        switch change.kind {
        case "paint":
            return has(wall) ? T("mark.wall") : nil
        case "textile":
            if has(Musterstueck.curtain) { return has(rod) ? nil : T("mark.curtain") }
            return has([whole(PlanKind.rug.title)]) ? PlanKind.rug.title : nil
        case "furniture":
            if has(Musterstueck.table) { return PlanKind.coffee.title }
            let pieces: [PlanKind] = [.sofa, .armchair, .dresser, .wardrobe, .shelf]
            let named: [PlanKind] = pieces.filter { has([whole($0.title)]) }
            return named.count == 1 ? named[0].title : nil
        case "light":
            return has(lamp) ? T("mark.lamp") : nil
        case "plants":
            return has(Musterstueck.plant) ? PlanKind.plant.title : nil
        default:
            return nil
        }
    }

    /// Der Anfang des Namens bis zum ersten „neben“, „statt“, „für“ …: Was danach kommt, ist ein anderer Gegenstand.
    private static func head(_ title: String) -> String {
        let words: [String] = Musterstueck.plain(title).split { !$0.isLetter }.map(String.init)
        return " " + words.prefix(while: { !relations.contains($0) }).joined(separator: " ") + " "
    }

    private static func whole(_ text: String) -> String { " " + Musterstueck.plain(text) + " " }

    // Wörter in allen acht Sprachen, klein und ohne Akzente.
    private static let wall = [" wand ", " wande ", " wall ", " walls ", " mur ", " murs ", " pared ", " paredes ", " parete ", " pareti ", " parede ",
                               " muur ", " muren ", " sciane ", " sciana ", " sciany "]
    private static let lamp = ["leuchte", "lamp", "suspension", "luminaire", "candeeiro"]
    private static let rod = ["stange", " rod", "tringle", "barra", "baston", "varao", "roede", "karnisz"]
    private static let tables = ["tisch", "table", "mesa", "mesita", "tavol", "tafel", "stol"]
    private static let replacing = ["ersetz", "replac", "remplac", "sustitu", "reemplaz", "sostitu", "vervang", "substitu", "zastep", "zastap"]
    private static let instead: Set<String> = ["statt", "anstelle", "instead", "zamiast"]
    private static let insteadPairs: Set<String> = ["in place", "la place", "al posto", "en lugar", "em lugar", "em vez", "en vez", "in plaats"]
    private static let negations: Set<String> = ["nicht", "kein", "keine", "keinen", "not", "pas", "no", "non", "niet", "geen", "nie", "nao"]
    private static let pronouns: Set<String> = ["one", "ones", "quello", "quella", "quelli", "quelle"]
    private static let oldOnes: Set<String> = ["kleine", "oude", "pequena", "pequeno", "antigua", "antiguo", "antiga", "antigo", "vieja", "viejo", "velha", "velho"]
    private static let relations: Set<String> = [
        "neben", "am", "an", "auf", "vor", "hinter", "uber", "unter", "fur", "statt", "zum", "zur", "in", "mit", "bei",
        "beside", "near", "behind", "above", "below", "under", "over", "for", "with", "instead", "next", "at", "on",
        "cote", "derriere", "devant", "pour", "sous", "sur", "avec", "pres", "place",
        "junto", "detras", "delante", "para", "sobre", "bajo", "con", "lugar",
        "accanto", "dietro", "davanti", "per", "sopra", "sotto", "posto",
        "atras", "perto", "sob", "com", "em", "vez",
        "naast", "achter", "voor", "boven", "onder", "met", "op", "plaats",
        "obok", "za", "przed", "nad", "pod", "dla", "przy", "z", "na", "zamiast"
    ]
}

/// Ein beschrifteter Betrag: wofür, wie viel und was dazu zu wissen ist.
struct GeldAngabe: Equatable {
    var label: String
    var value: String
    var note = ""

    /// Wofür der Betrag steht, in einer Schrift und Farbe: „Nach allen Schritten“, darunter „übrig von 800 € Budget“.
    var words: String { [label, note].filter { !$0.isEmpty }.joined(separator: "\n") }
    /// Dasselbe in einer Zeile: „Dieser Schritt, geschätzt“.
    var line: String { [label, note].filter { !$0.isEmpty }.joined(separator: ", ") }

    /// Was der gewählte Schritt kostet oder gekostet hat.
    init(step change: InteriorProposal.Change) {
        label = T("start.cost")
        value = change.paid?.euro ?? change.priceText
        note = change.paid != nil ? T("start.cost.paid") : (change.high > 0 ? T("start.cost.estimated") : "")
    }

    /// Was nach allen Schritten, zum höheren Preis gerechnet, vom Budget übrig bleibt. `nil` über dem Budget (das sagt `overLine`) und wenn es nichts
    /// zu sagen gibt.
    init?(rest stand: BudgetStand) {
        if stand.isOver { return nil }
        if let left = stand.leftText {
            self.init(label: T("start.left"), value: left, note: T("start.left.note", stand.budget.euro))
        } else if stand.budget > 0 {
            // Genau aufgebraucht: Was bezahlt ist, sagt hier mehr als „0 €“.
            self.init(label: T("step.paid"), value: stand.paid.euro, note: T("start.left.of", stand.budget.euro))
        } else if let open = stand.openText {
            self.init(label: T("start.planned"), value: open, note: stand.paid > 0 ? T("money.paid.sum", stand.paid.euro) : "")
        } else if stand.paid > 0 {
            self.init(label: T("step.paid"), value: stand.paid.euro)
        } else {
            return nil
        }
    }

    private init(label: String, value: String, note: String = "") {
        self.label = label
        self.value = value
        self.note = note
    }

    /// „Alle Schritte: mind. 30 € über dem Budget von 400 €“.
    static func overLine(_ stand: BudgetStand) -> String? {
        stand.overText.map { T("start.over.line", $0, stand.budget.euro) }
    }
}

/// Alles Geld in einem Kasten: links, was dieser Schritt kostet, rechts, was nach allen Schritten vom Budget übrig bleibt. Reicht es nicht, steht
/// darunter, um wie viel und von welchem Budget, mit dem Weg zu den Preisen aller Schritte.
struct GeldKasten: View {
    let step: GeldAngabe?
    let rest: GeldAngabe?
    let over: String?
    let onOver: () -> Void

    var body: some View {
        if step != nil || rest != nil || over != nil {
            VStack(alignment: .leading, spacing: 0) {
                if step != nil || rest != nil {
                    ViewThatFits(in: .horizontal) {
                        beside(Grundriss.note)
                        // Lange Sprachen auf schmalen iPhones: lieber etwas kleiner als untereinander, das Foto behält so seine Höhe.
                        beside(Grundriss.small)
                        VStack(alignment: .leading, spacing: 10) {
                            if let step { column(step, Grundriss.note, isOneLine: false) }
                            if let rest { column(rest, Grundriss.note, isOneLine: false) }
                        }
                    }
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14)
                    .padding(.vertical, rest == nil ? 9 : 7)
                }
                if let over {
                    if step != nil { line.frame(height: 1).padding(.horizontal, 14) }
                    UeberBudget(line: over, action: onOver)
                }
            }
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Grundriss.card))
        }
    }

    private var line: some View { Rectangle().fill(Grundriss.later).accessibilityHidden(true) }

    private func beside(_ font: Font) -> some View {
        HStack(alignment: .top, spacing: 16) {
            if let step {
                if rest == nil { row(step) } else { column(step, font, isOneLine: true).frame(maxWidth: .infinity, alignment: .leading) }
            }
            if step != nil, rest != nil { line.frame(width: 1) }
            if let rest { column(rest, font, isOneLine: true) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Steht der Schritt allein (über dem Budget), genügt eine Zeile: Der Platz gehört dem Hinweis darunter.
    private func row(_ item: GeldAngabe) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(item.line).font(Grundriss.note).foregroundStyle(Grundriss.ink).lineLimit(1).fixedSize()
            Spacer(minLength: 0)
            Text(item.value).font(Grundriss.strong).foregroundStyle(Grundriss.ink).lineLimit(1).fixedSize()
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    /// Zwei Ebenen: kräftig der Betrag, darunter wofür er steht.
    private func column(_ item: GeldAngabe, _ font: Font, isOneLine: Bool) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(item.value).font(Grundriss.strong)
            Text(item.words).font(font)
        }
        .foregroundStyle(Grundriss.ink)
        .multilineTextAlignment(.leading)
        .lineLimit(isOneLine ? 2 : nil)
        .fixedSize(horizontal: isOneLine, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

/// Name des Schritts, groß und immer in ganzen Wörtern. Mit Pfeil, wenn Antippen die Einzelheiten öffnet.
struct SchrittName: View {
    let title: String
    var hasArrow = false
    var isTight = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .title) private var unit: CGFloat = 32

    private var parts: (first: String, rest: String?) { LotRechnung.parts(title) }

    private var size: CGFloat {
        let isLarge: Bool = typeSize.isAccessibilitySize
        let isLong: Bool = parts.first.count > 44
        let base: CGFloat = isLarge ? 22 : (isTight ? (isLong ? 23 : 27) : (isLong ? 26 : 32))
        let width: CGFloat = UIScreen.main.bounds.width - Grundriss.gutter * 2 - (hasArrow ? 28 : 0)
        return LotRechnung.wordSafe(parts.first, wanted: unit * base / 32, width: width)
    }

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(parts.first).font(.custom(Grundriss.strongFont, fixedSize: size)).tracking(-0.5)
                if let rest = parts.rest { Text(T("start.with", rest)).font(Grundriss.body) }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            if hasArrow {
                Image(systemName: "chevron.right").font(.system(size: 16, weight: .semibold)).accessibilityHidden(true)
            }
        }
        .foregroundStyle(Grundriss.ink)
        .frame(minHeight: PremiumMetrics.tapTarget)
        .contentShape(Rectangle())
    }
}

/// Das eigene Zimmer mit einer Stelle, mit Abstand darunter die Schrittleiste. `height` gilt für beides zusammen.
struct RaumMitLot: View {
    let room: SavedRoom
    let selected: Int?
    let height: CGFloat
    let onSelect: (Int) -> Void
    let onOpen: () -> Void
    /// Zeigt das Foto einen alten Stand, führt das Schild darauf zum neuen Foto.
    var onPhoto: (() -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.uhrHoehe) private var clock
    // Schriftgrößen zum Ausmessen von Raumknopf, Schild und Fahne.
    @ScaledMetric(relativeTo: .body) private var pillUnit: CGFloat = 17
    @ScaledMetric(relativeTo: .footnote) private var signUnit: CGFloat = 13
    @ScaledMetric(relativeTo: .subheadline) private var flagUnit: CGFloat = 15

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var bar: CGFloat { isLarge ? 14 : 8 }
    /// Zwischen Foto und Leiste: Sie gehört zum Text darunter, nicht zum Bild.
    private static let gap: CGFloat = 14

    var body: some View {
        GeometryReader { geo in block(geo.size.width) }
            .frame(height: height)
    }

    /// Lage der gewählten Stelle: der Ausschnitt des Fotos, die Stelle darin und was auf ihrer Fahne steht. `nil` ohne Foto oder ohne Stelle.
    private struct Ziel {
        let anchor: CGPoint
        let point: CGPoint
        let isDone: Bool
        /// Was auf der Fahne stehen kann, das Liebste zuerst: „Couchtisch ersetzen“, sonst nur „Couchtisch“.
        let texts: [String]
    }

    private func ziel(_ changes: [InteriorProposal.Change], image: UIImage?, frame: CGSize) -> Ziel? {
        guard let image, let selected, changes.indices.contains(selected), let spot = changes[selected].spot, spot.isVisible else { return nil }
        let anchor: CGPoint = SpotMap.anchor(showing: spot, image: image.size, frame: frame, inset: 44)
        let point: CGPoint = LotRechnung.point(spot, image: image.size, frame: frame, anchor: anchor)
        let change: InteriorProposal.Change = changes[selected]
        let isDone: Bool = room.done.contains(selected)
        let name: String = LotWort.text(change, index: selected, count: changes.count, isNext: selected == room.nextIndex)
        let action: String? = LotWort.action(change, isDone: isDone)
        return Ziel(anchor: anchor, point: point, isDone: isDone, texts: [action, name].compactMap { $0 })
    }

    private func block(_ width: CGFloat) -> some View {
        let changes: [InteriorProposal.Change] = room.proposal?.changes ?? []
        let strip: CGFloat = changes.isEmpty ? 0 : bar + Self.gap
        let frame = CGSize(width: width, height: max(height - strip, 1))
        let image: UIImage? = room.stageImage
        let ziel: Ziel? = self.ziel(changes, image: image, frame: frame)
        return ZStack(alignment: .topLeading) {
            VStack(spacing: 0) {
                photo(image, frame: frame, ziel: ziel)
                if !changes.isEmpty {
                    SchrittLeiste(changes: changes, stand: room.budgetStand, done: room.done, selected: selected, height: bar, onSelect: onSelect)
                        .padding(.horizontal, Grundriss.gutter)
                        .padding(.top, Self.gap)
                }
            }
            if let ziel { mark(ziel, frame: frame) }
            pill(ziel?.point, width: width)
        }
        .frame(width: width, height: height, alignment: .topLeading)
    }

    @ViewBuilder
    private func photo(_ image: UIImage?, frame: CGSize, ziel: Ziel?) -> some View {
        if let image {
            RaumFoto(image: image, marks: .none, height: frame.height, isUnderClock: true, crop: ziel?.anchor)
                .overlay(alignment: .bottom) { sign(ziel?.point, width: frame.width) }
        } else {
            RoomHero(room: room, marks: .none, height: frame.height, isUnderClock: true)
        }
    }

    /// Was das Foto zeigt („Vor dem Start“, „Farbprobe“), auf der Seite neben der Marke.
    @ViewBuilder
    private func sign(_ point: CGPoint?, width: CGFloat) -> some View {
        if let text = RoomHero.sign(for: room) {
            let isRight: Bool = (point?.x ?? width) < width / 2
            let free: CGFloat = point.map { isRight ? width - $0.x : $0.x } ?? width
            signLabel(text)
                .frame(maxWidth: max(free - Grundriss.gutter - LotMarke.clear - 6, 80), alignment: isRight ? .trailing : .leading)
                .padding(.horizontal, Grundriss.gutter)
                .padding(.bottom, 14)
                .frame(maxWidth: .infinity, alignment: isRight ? .trailing : .leading)
        }
    }

    @ViewBuilder
    private func signLabel(_ text: String) -> some View {
        if let onPhoto { StandPille(text: text, action: onPhoto) } else { FotoSchild(text: text, lines: 2) }
    }

    /// Name des Raums. Liegt die Stelle links oben, rückt er nach rechts und lässt sie frei.
    private func pill(_ point: CGPoint?, width: CGFloat) -> some View {
        let isHigh: Bool = point.map { $0.y < clock + UnterUhr.roomy(clock) + PremiumMetrics.tapTarget + LotMarke.clear + 4 } ?? false
        let x: CGFloat = point?.x ?? width
        let isRight: Bool = isHigh && x < width / 2
        let most: CGFloat = isHigh ? max(x, width - x) - LotMarke.clear : width
        return FotoPille(title: room.name, hint: T("ideas.open"), id: "ideas.active", gap: UnterUhr.roomy(clock), action: onOpen)
            .frame(maxWidth: max(most, 120), alignment: isRight ? .trailing : .leading)
            .frame(width: width, alignment: isRight ? .trailing : .leading)
    }

    // MARK: Fahne

    private func mark(_ ziel: Ziel, frame: CGSize) -> some View {
        let most: CGFloat = frame.width * 0.56
        let areas: [CGRect] = blocked(ziel.point, frame: frame)
        let flags: [LotMarke] = ziel.texts.map { (text: String) -> LotMarke in
            let size: CGFloat = LotMarke.fitting(text, wanted: min(flagUnit, 22), isDone: ziel.isDone, width: most)
            let box: CGSize = LotMarke.box(text, size: size, isDone: ziel.isDone, width: most)
            let rect: CGRect? = LotRechnung.flag(ziel.point, size: box, frame: frame, blocked: areas)
            return LotMarke(text: text, isDone: ziel.isDone, point: ziel.point, rect: rect, size: size)
        }
        // Hat die längere Fahne nirgends Platz, steht die kürzere.
        let shown: LotMarke? = flags.first { $0.rect != nil } ?? flags.last
        return ZStack { if let shown { shown } }
            .frame(width: frame.width, height: frame.height)
    }

    /// Uhrzeile, Raumknopf und Schild, so groß wie in `pill` und `sign`.
    private func blocked(_ point: CGPoint, frame: CGSize) -> [CGRect] {
        let top: CGFloat = clock + UnterUhr.roomy(clock)
        let isHigh: Bool = point.y < top + PremiumMetrics.tapTarget + LotMarke.clear + 4
        let isPillRight: Bool = isHigh && point.x < frame.width / 2
        let most: CGFloat = isHigh ? max(point.x, frame.width - point.x) - LotMarke.clear : frame.width
        let name: CGFloat = LotRechnung.width(room.name, size: min(pillUnit, 28)) + 52
        let pillWidth: CGFloat = min(name, max(most, 120) - Grundriss.gutter * 2)
        let pillX: CGFloat = isPillRight ? frame.width - Grundriss.gutter - pillWidth : Grundriss.gutter
        var areas: [CGRect] = [CGRect(x: 0, y: 0, width: frame.width, height: clock),
                               CGRect(x: pillX, y: top, width: pillWidth, height: PremiumMetrics.tapTarget)]
        if let text = RoomHero.sign(for: room) {
            let isRight: Bool = point.x < frame.width / 2
            let free: CGFloat = isRight ? frame.width - point.x : point.x
            let full: CGFloat = LotRechnung.width(text, size: min(signUnit, 17)) + (onPhoto == nil ? 22 : 56)
            let width: CGFloat = min(full, max(free - Grundriss.gutter - LotMarke.clear - 6, 80))
            let x: CGFloat = isRight ? frame.width - Grundriss.gutter - width : Grundriss.gutter
            let height: CGFloat = 14 + 46
            areas.append(CGRect(x: x, y: frame.height - height, width: width, height: height))
        }
        return areas
    }
}

/// „Vor dem Start“ mit Kamera: sagt, was das Foto zeigt, und macht beim Antippen ein neues vom heutigen Stand.
struct StandPille: View {
    let text: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                Text(text).font(Grundriss.smallStrong).lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.leading)
                Image(systemName: "camera").font(.system(size: 15, weight: .semibold)).accessibilityHidden(true)
            }
            .foregroundStyle(Color(hex: Grundriss.inkHex))
            .padding(.horizontal, 13)
            .frame(minHeight: PremiumMetrics.tapTarget)
            .background(Capsule().fill(Color.white).shadow(color: .black.opacity(0.16), radius: 6, y: 1))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityLabel(text + ", " + T("photo.progress"))
        .accessibilityIdentifier("ideas.progress")
    }
}

/// Ein gleich breites Feld je Schritt: blau erledigt, schwarz jetzt dran, grau kommt noch. Antippen wählt den Schritt.
/// Was die Felder zählen, steht darunter in Worten (`plan.progress`); VoiceOver liest beides hier.
struct SchrittLeiste: View {
    let changes: [InteriorProposal.Change]
    let stand: BudgetStand
    let done: Set<Int>
    let selected: Int?
    let height: CGFloat
    let onSelect: (Int) -> Void

    var body: some View {
        GeometryReader { geo in
            let fields: [ClosedRange<CGFloat>] = LotRechnung.fields(changes.count, total: geo.size.width)
            HStack(spacing: 3) {
                ForEach(changes.indices, id: \.self) { index in
                    field(index).frame(width: fields[index].upperBound - fields[index].lowerBound)
                }
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("plan.progress", done.count, changes.count))
        .accessibilityValue(value)
        .accessibilityAdjustableAction { step($0) }
    }

    private func field(_ index: Int) -> some View {
        let isDone: Bool = done.contains(index)
        let isNow: Bool = selected == index
        let color: Color = isDone ? Grundriss.done : (isNow ? Grundriss.ink : Grundriss.later)
        return Capsule().fill(color)
            .overlay {
                // Ein erledigter Schritt, der gerade angesehen wird, bekommt einen Rahmen.
                if isDone, isNow { Capsule().strokeBorder(Grundriss.ink, lineWidth: 2) }
            }
            .contentShape(TippForm())
            .onTapGesture { onSelect(index) }
    }

    /// VoiceOver nennt zuerst den gewählten Schritt.
    private var value: String {
        guard let selected, changes.indices.contains(selected) else { return stand.spoken }
        return [T("start.step", selected + 1, changes.count), changes[selected].title, stand.spoken].joined(separator: ", ")
    }

    private func step(_ direction: AccessibilityAdjustmentDirection) {
        let now: Int = selected ?? 0
        switch direction {
        case .increment: onSelect(min(now + 1, changes.count - 1))
        case .decrement: onSelect(max(now - 1, 0))
        @unknown default: break
        }
    }
}

/// Die Felder sind flach, antippen lassen sie sich trotzdem auf mindestens 44 Punkt Höhe: das meiste davon über dem Foto.
private struct TippForm: Shape {
    func path(in rect: CGRect) -> Path {
        let area = CGRect(x: rect.minX, y: rect.minY - 24, width: rect.width, height: rect.height + 36)
        return Path(area)
    }
}

/// Über dem Budget, unterer Teil von `GeldKasten`: um wie viel und von welchem Budget, mit Warnzeichen; darunter der Weg zu den Preisen aller Schritte.
struct UeberBudget: View {
    let line: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(Grundriss.warn).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(line).font(Grundriss.strong).foregroundStyle(Grundriss.warn)
                    // Blau wie der Hauptknopf: Hier geht es weiter.
                    Text(T("start.over.fix")).font(Grundriss.strong).foregroundStyle(Grundriss.action)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right").foregroundStyle(Grundriss.action).accessibilityHidden(true)
            }
            .font(.system(size: 16, weight: .semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityIdentifier("ideas.over")
    }
}

/// Kleine Fahne mit dem Gegenstand und was mit ihm geschieht, daneben statt darauf. Eine feine Linie führt zu einem Punkt genau an der Stelle. Schwarz heißt
/// jetzt dran, Blau mit Haken erledigt, wie in der Schrittleiste. Sie ist kein Knopf; der weiße Saum hebt sie von dunklen Fotos ab.
struct LotMarke: View {
    /// So viel bleibt um die Stelle frei von Raumknopf und Schild.
    static let clear: CGFloat = 16
    private static let inset: CGFloat = 11
    private static let sign: CGFloat = 1.1

    let text: String
    let isDone: Bool
    let point: CGPoint
    /// Platz der Fahne; ohne Platz bleibt der Punkt, der Name steht groß unter dem Foto.
    let rect: CGRect?
    let size: CGFloat

    /// Breite des Hakens mit seinem Abstand.
    private static func extra(_ size: CGFloat, isDone: Bool) -> CGFloat { isDone ? size * sign + 5 : 0 }

    /// Schriftgröße, in der das Wort in eine Zeile der Breite passt.
    static func fitting(_ text: String, wanted: CGFloat, isDone: Bool, width: CGFloat) -> CGFloat {
        let room: CGFloat = width - inset * 2 - extra(wanted, isDone: isDone)
        let full: CGFloat = LotRechnung.width(text, size: wanted) * 1.06
        return full > room ? max(wanted * room / full, 13) : wanted
    }

    static func box(_ text: String, size: CGFloat, isDone: Bool, width: CGFloat) -> CGSize {
        let full: CGFloat = LotRechnung.width(text, size: size) * 1.06 + inset * 2 + extra(size, isDone: isDone)
        return CGSize(width: min(full.rounded(.up), width), height: (size + 14).rounded(.up))
    }

    var body: some View {
        let fill: Color = isDone ? Grundriss.done : Color(hex: Grundriss.inkHex)
        ZStack {
            if let rect { StellenStrich(from: point, to: LotRechnung.lineEnd(rect, point)) }
            Circle().fill(Color(hex: Grundriss.inkHex))
                .overlay(Circle().strokeBorder(Color.white, lineWidth: 1.5))
                .frame(width: 10, height: 10)
                .position(point)
            if let rect { flag(fill, rect) }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func flag(_ fill: Color, _ rect: CGRect) -> some View {
        let shape = RoundedRectangle(cornerRadius: 8, style: .continuous)
        return HStack(spacing: 5) {
            if isDone {
                Image(systemName: "checkmark").font(.system(size: size * 0.8, weight: .bold)).frame(width: size * Self.sign)
            }
            Text(text).font(.custom(Grundriss.strongFont, fixedSize: size)).lineLimit(1).minimumScaleFactor(0.8)
        }
        .foregroundStyle(Color.white)
        .padding(.horizontal, Self.inset)
        .frame(width: rect.width, height: rect.height)
        .background(shape.fill(fill))
        .overlay(shape.strokeBorder(Color.white, lineWidth: 1.5))
        .position(x: rect.midX, y: rect.midY)
    }
}
