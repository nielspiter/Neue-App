import Foundation

// Bildsprache „Die Menge ist das Bild“: Jede Zutat liegt von oben und aufgeschnitten da, Stücke in ihrer echten Zahl, Loses als ein
// Zeichen je Gramm, Flüssiges im Gefäß. Hier nur die Rechnung (was liegt wo); gezeichnet wird in Logic/MengenMaler.swift.
// Alles ohne `Hasher` und ohne Systemzufall: Dasselbe Rezept ergibt überall dasselbe Bild.

/// Fester Zufall (mulberry32): gleiche Saat, gleiche Folge.
final class Zufall {
    private var state: UInt32

    init(_ seed: UInt32) { state = seed }

    /// 0 ..< 1
    func next() -> Double {
        state = state &+ 0x6D2B79F5
        let a = state
        // In kleinen Schritten, sonst rechnet der Compiler an den Typen zu lange.
        let first: UInt32 = a ^ (a >> 15)
        let odd: UInt32 = a | 1
        let t: UInt32 = first &* odd
        let second: UInt32 = t ^ (t >> 7)
        let other: UInt32 = t | 61
        let product: UInt32 = second &* other
        let mixed: UInt32 = (t &+ product) ^ t
        let out: UInt32 = mixed ^ (mixed >> 14)
        return Double(out) / 4_294_967_296
    }

    /// FNV-1a über die ASCII-Namen der Formen.
    static func saat(_ text: String) -> UInt32 {
        var hash: UInt32 = 2_166_136_261
        for unit in text.utf16 {
            hash = (hash ^ UInt32(unit)) &* 16_777_619
        }
        return hash
    }
}

/// Wie weit eine Zutat beim Kochen ist: gerade dran, schon im Topf oder kommt erst noch.
enum ZutatStand: Equatable, Sendable { case jetzt, drin, kommt }

/// Rechteck im Feld, in dem keine losen Zeichen liegen (unter einem Schild).
struct FreieZone: Hashable, Sendable {
    var x: Double
    var y: Double
    var width: Double
    var height: Double
}

/// Wo alles liegt, im Feld 400 × 310.
struct MengenPlan: Equatable, Sendable {
    struct Stueck: Equatable, Sendable {
        /// Stelle in der Zutatenliste.
        var zutat: Int
        var form: ZutatForm
        /// Das wievielte Stück derselben Zutat (ab 0).
        var copy: Int
        var x: Double
        var y: Double
        var r: Double
    }

    struct Zeichen: Equatable, Sendable {
        var x: Double
        var y: Double
        /// Grad
        var turn: Double
    }

    struct Streu: Equatable, Sendable {
        var zutat: Int
        var form: ZutatForm
        var x: Double
        var y: Double
        /// Ungefährer Halbmesser des Haufens.
        var w: Double
        var zeichen: [Zeichen]
    }

    var grund: UInt32
    var stuecke: [Stueck]
    var streu: [Streu]
}

/// Findet Nachbarn, ohne alle zu vergleichen (Zellen 40 × 40, Feld −320 … 640).
struct Gitter {
    struct Punkt {
        var x: Double
        var y: Double
        var z: Double
        var abstand: Double
    }

    private static let seite = 24
    private var zellen = [[Punkt]](repeating: [], count: Gitter.seite * Gitter.seite)

    private static func zelle(_ value: Double) -> Int {
        min(seite - 2, max(1, Int((value / 40).rounded(.down)) + 8))
    }

    mutating func neu(_ punkt: Punkt) {
        zellen[Self.zelle(punkt.y) * Self.seite + Self.zelle(punkt.x)].append(punkt)
    }

    func nah(_ x: Double, _ y: Double, z: Double, abstand: Double) -> Bool {
        let column = Self.zelle(x), row = Self.zelle(y)
        for r in (row - 1)...(row + 1) {
            for c in (column - 1)...(column + 1) {
                for p in zellen[r * Self.seite + c] {
                    let need = p.z == z ? abstand : (p.abstand + abstand) / 2
                    let dx = x - p.x, dy = y - p.y
                    if dx * dx + dy * dy < need * need { return true }
                }
            }
        }
        return false
    }
}

enum MengenBild {
    static let breite: Double = 400
    static let hoehe: Double = 310
    /// So weit bleiben die obersten Zeichen unter der Oberkante des Feldes: Darüber liegen Uhr und Knöpfe.
    static let frei: Double = 7
    /// Mehr Zeichen je loser Zutat deckten das Bild zu.
    static let hoechstens = 600
    /// Grund ohne Zutaten.
    static let ruhig: UInt32 = 0xA9C6F2

    // MARK: Hauptzutat und Grund

    /// Die Zutat, nach der das Gericht heißt, sonst die schwerste, die nicht flüssig ist.
    static func hauptzutat(_ list: [RezeptZutat]) -> RezeptZutat? {
        if let named = list.first(where: { $0.inTitle && !Stoff.von($0.form).istLose }) { return named }
        if let named = list.first(where: \.inTitle) { return named }
        var best: RezeptZutat?
        for zutat in list where !Stoff.von(zutat.form).istFluss {
            if best.map({ zutat.grams > $0.grams }) ?? true { best = zutat }
        }
        return best ?? list.first
    }

    static func grund(_ list: [RezeptZutat]) -> UInt32 {
        hauptzutat(list).map { Stoff.von($0.form).grund } ?? ruhig
    }

    static func saat(_ list: [RezeptZutat]) -> UInt32 {
        Zufall.saat(list.map(\.form.rawValue).joined(separator: ","))
    }

    /// `step` nil: alles voll. Kommt eine Zutat mehrmals vor (Butter am Anfang und am Ende), ist sie jedes Mal wieder dran und
    /// dazwischen steht sie als Umriss da, weil noch etwas von ihr gebraucht wird. Blass wird sie erst nach ihrem letzten Schritt.
    static func stand(_ zutat: RezeptZutat, step: Int?) -> ZutatStand {
        guard let step else { return .jetzt }
        if zutat.steps.contains(step) { return .jetzt }
        return zutat.lastStep < step ? .drin : .kommt
    }

    /// Diese Zutaten färben den Topf; ohne sie bleibt ein Reisgericht hell.
    private static let faerbend: Set<ZutatForm> = [
        .tomate, .dose, .paprika, .chili, .moehre, .kuerbis, .rotebete, .rotweinGlas, .sojasosse, .senf, .linsen, .paprikapulver, .kurkuma,
        .fleisch, .hackfleisch
    ]

    /// Brühe in einem hellen Reisgericht (Zitronen-Risotto) ist cremig, sonst kräftig orange.
    static func helleBruehe(_ list: [RezeptZutat]) -> Bool {
        let formen = Set(list.map(\.form))
        return formen.contains(.reis) && formen.isDisjoint(with: faerbend)
    }

    /// Was heute noch fehlt, steht als leerer Platz da. Zeigen mit `.luecken`; die Anordnung bleibt gleich.
    static func mitLuecken(_ list: [RezeptZutat], fehlt: Set<Int>) -> [RezeptZutat] {
        list.enumerated().map { index, zutat -> RezeptZutat in
            var out = zutat
            out.steps = fehlt.contains(index) ? [1] : [0]
            return out
        }
    }

    /// Ausschnitt einer kleinen Kachel: nah an der größten Hauptzutat, ganz im Feld.
    static let fenster: Double = 190

    static func fensterEcke(_ plan: MengenPlan, zutaten: [RezeptZutat]) -> (x: Double, y: Double) {
        let haupt: Int? = hauptzutat(zutaten).flatMap { zutaten.firstIndex(of: $0) }
        var mitte = (x: breite / 2, y: hoehe / 2)
        if let stueck = plan.stuecke.filter({ $0.zutat == haupt }).max(by: { $0.r < $1.r }) {
            mitte = (stueck.x, stueck.y)
        } else if let haufen = plan.streu.first(where: { $0.zutat == haupt }) {
            mitte = (haufen.x, haufen.y)
        }
        let x: Double = min(breite - fenster, max(0, mitte.x - fenster / 2))
        let y: Double = min(hoehe - fenster, max(0, mitte.y - fenster / 2))
        return (x, y)
    }

    // MARK: Plan

    private struct Element {
        var zutat: Int
        var form: ZutatForm
        var copy: Int
        var r: Double
        var frei: Bool
        var block: Bool
    }

    private struct Platz {
        var x: Double
        var y: Double
        var element: Element
    }

    static func plan(_ list: [RezeptZutat], factor: Double = 1) -> MengenPlan {
        guard let titel = hauptzutat(list) else { return MengenPlan(grund: ruhig, stuecke: [], streu: []) }
        let seed = saat(list)
        let elemente = self.elemente(list, titel: titel.id, factor: factor)
        let plaetze = verteile(elemente, seed: seed)
        let streu = streue(list, factor: factor, um: plaetze, seed: seed)
        let stuecke = plaetze.map { platz in
            MengenPlan.Stueck(zutat: platz.element.zutat, form: platz.element.form, copy: platz.element.copy,
                              x: platz.x, y: platz.y, r: platz.element.r)
        }
        return MengenPlan(grund: Stoff.von(titel.form).grund, stuecke: stuecke, streu: streu)
    }

    /// Stücke und Gefäße mit ihrem Halbmesser: nach Gewicht, aber gestaucht, damit auch die Knoblauchzehe zu sehen ist.
    private static func elemente(_ list: [RezeptZutat], titel: Int, factor: Double) -> [Element] {
        var out: [Element] = []
        var hasLose = false
        for (index, zutat) in list.enumerated() {
            let stoff = Stoff.von(zutat.form)
            if stoff.istLose {
                hasLose = true
                continue
            }
            let count = anzahl(zutat, factor: factor)
            let grams = max(12, zutat.grams * factor / Double(count))
            var r = pow(grams, stoff.istFluss ? 0.36 : 0.33)
            if zutat.inTitle || zutat.id == titel { r *= 1.55 }
            if stoff.istBlock { r *= 1.12 }
            for copy in 0..<count {
                out.append(Element(zutat: index, form: zutat.form, copy: copy, r: r, frei: stoff.istFluss, block: stoff.istBlock))
            }
        }
        guard !out.isEmpty else { return [] }
        let area = out.reduce(0.0) { $0 + $1.r * $1.r * Double.pi }
        let share = hasLose ? 0.60 : 0.66
        let scale = (share * breite * hoehe / area).squareRoot()
        for index in out.indices { out[index].r = min(out[index].r * scale, hoehe * 0.4) }
        out.sort { a, b in
            if a.r != b.r { return a.r > b.r }
            if a.zutat != b.zutat { return a.zutat < b.zutat }
            return a.copy < b.copy
        }
        return out
    }

    /// Stückzahl im Bild: 1 bis 12, bei Mengen ohne Stückzahl eines.
    static func anzahl(_ zutat: RezeptZutat, factor: Double = 1) -> Int {
        guard let pieces = zutat.pieces else { return 1 }
        return min(12, max(1, Int(min(100, (pieces * factor).rounded()))))
    }

    /// Probiert 40 Anordnungen und nimmt die ruhigste: wenig Überdeckung, unten und seitlich leicht angeschnitten, oben ganz im Bild.
    private static func verteile(_ elemente: [Element], seed: UInt32) -> [Platz] {
        guard !elemente.isEmpty else { return [] }
        var best: [Platz] = []
        var bestCost = Double.infinity
        for versuch in 0..<40 {
            let zufall = Zufall(seed &+ UInt32(versuch * 7919))
            var cost = 0.0
            var plaetze: [Platz] = []
            for element in elemente {
                var least = Double.infinity
                var chosen = Platz(x: breite / 2, y: hoehe / 2, element: element)
                for _ in 0..<120 {
                    let x = zufall.next() * breite
                    let y = zufall.next() * hoehe
                    let c = kosten(element, x: x, y: y, neben: plaetze)
                    if c < least {
                        least = c
                        chosen = Platz(x: x, y: y, element: element)
                    }
                }
                plaetze.append(chosen)
                cost += least
            }
            if cost < bestCost {
                bestCost = cost
                best = plaetze
            }
        }
        return best
    }

    private static func kosten(_ element: Element, x: Double, y: Double, neben plaetze: [Platz]) -> Double {
        let r = element.r
        var cost = 0.0
        let seite = min(min(x, breite - x), hoehe - y)
        let oben = y - frei
        if oben < r { cost += (r - oben) * 9 }
        let innen = element.frei ? r * 0.6 : r * 0.93
        if seite < innen { cost += (innen - seite) * 6 }
        if element.frei && seite > r { cost += 6 }
        var nah = Double.infinity
        for platz in plaetze {
            let dx = x - platz.x, dy = y - platz.y
            let luft = (dx * dx + dy * dy).squareRoot() - (r + platz.element.r)
            nah = min(nah, luft)
            if luft < 4 { cost += (4 - luft) * (platz.element.frei || element.frei ? 3.2 : 5) }
        }
        if !plaetze.isEmpty { cost += max(0, nah - 9) * 0.35 }
        return cost
    }

    // MARK: Loses

    /// Abstand der Zeichen im Verhältnis zu ihrer Größe.
    static func abstand(_ korn: Stoff.Korn) -> Double {
        switch korn {
        case .korn: return 1.25
        case .kugel: return 1.95
        case .span: return 1.15
        case .stange: return 0.9
        case .faden: return 0.34
        case .wurm: return 1.35
        case .bogen: return 1.9
        case .staub, .wuerfel, .blatt: return 1.2
        }
    }

    /// Jede lose Zutat bekommt einen Haufen an der freiesten Stelle; er wächst um Stücke und andere Haufen herum.
    private static func streue(_ list: [RezeptZutat], factor: Double, um plaetze: [Platz], seed: UInt32) -> [MengenPlan.Streu] {
        let zufall = Zufall(seed ^ 77)
        var gitter = Gitter()
        var out: [MengenPlan.Streu] = []
        let lose = list.enumerated().filter { Stoff.von($0.element.form).istLose }.sorted { a, b in
            a.element.grams == b.element.grams ? a.offset < b.offset : a.element.grams > b.element.grams
        }
        for (index, zutat) in lose {
            guard case let .lose(korn, z, je) = Stoff.von(zutat.form).form else { continue }
            let wanted = min(Double(hoechstens), (zutat.grams * factor / je).rounded())
            let count = max(3, Int(wanted))
            let mitte = freieMitte(plaetze, out, zufall)
            let breit = korn == .kugel ? 1.15 : (korn == .faden ? 0.4 : 0.95)
            let w = Double(count).squareRoot() * z * breit + z
            let abstand = z * Self.abstand(korn)
            let lang = korn == .faden ? z * 0.35 : z
            var zeichen: [MengenPlan.Zeichen] = []
            zeichen.reserveCapacity(count)
            var tries = 0
            var sigma = w * 0.75
            while zeichen.count < count && tries < count * 120 {
                tries += 1
                if tries % (count * 10) == 0 { sigma *= 1.18 }
                let angle = zufall.next() * 2 * Double.pi
                let weit = sigma * (-2 * log(1 - zufall.next() * 0.98)).squareRoot() * 0.8
                let x = mitte.x + cos(angle) * weit
                let y = mitte.y + sin(angle) * weit
                if x < -4 || y < frei + z * 0.5 || x > breite + 4 || y > hoehe + 40 { continue }
                if liegtAuf(plaetze, x: x, y: y, rand: lang * 0.8) { continue }
                if gitter.nah(x, y, z: z, abstand: abstand) { continue }
                zeichen.append(MengenPlan.Zeichen(x: x, y: y, turn: zufall.next() * 360))
                gitter.neu(Gitter.Punkt(x: x, y: y, z: z, abstand: abstand))
            }
            out.append(MengenPlan.Streu(zutat: index, form: zutat.form, x: mitte.x, y: mitte.y, w: w, zeichen: zeichen))
        }
        return out
    }

    private static func liegtAuf(_ plaetze: [Platz], x: Double, y: Double, rand: Double) -> Bool {
        for platz in plaetze {
            let r = platz.element.r * (platz.element.block ? 0.95 : 1) + rand
            let dx = x - platz.x, dy = y - platz.y
            if dx * dx + dy * dy < r * r { return true }
        }
        return false
    }

    /// Die Stelle mit der meisten Luft zu allem, was schon liegt.
    private static func freieMitte(_ plaetze: [Platz], _ streu: [MengenPlan.Streu], _ zufall: Zufall) -> (x: Double, y: Double) {
        var best = (x: breite / 2, y: hoehe / 2)
        guard !plaetze.isEmpty || !streu.isEmpty else { return best }
        var most = -Double.infinity
        for _ in 0..<260 {
            let x = breite * (0.08 + 0.84 * zufall.next())
            let y = hoehe * (0.1 + 0.82 * zufall.next())
            var luft = Double.infinity
            for platz in plaetze {
                let dx = x - platz.x, dy = y - platz.y
                luft = min(luft, (dx * dx + dy * dy).squareRoot() - platz.element.r)
            }
            for haufen in streu {
                let dx = x - haufen.x, dy = y - haufen.y
                luft = min(luft, (dx * dx + dy * dy).squareRoot() - haufen.w * 0.8)
            }
            if luft > most {
                most = luft
                best = (x, y)
            }
        }
        return best
    }

    // MARK: Fertiges Gericht

    enum Gericht: Equatable, Sendable { case gebaeck, suppe, teller }

    /// Gebäck: Mehl mit Süßem oder Backpulver, sonst viel Mehl. Suppe: viel Flüssiges und wenig Körner. Sonst ein Teller.
    static func gericht(_ list: [RezeptZutat]) -> Gericht {
        var mehl = 0.0, suess = 0.0, nass = 0.0, korn = 0.0
        for zutat in list {
            switch zutat.form {
            case .mehl: mehl += zutat.grams
            case .zucker, .backpulver, .honig: suess += zutat.grams
            case .bruehe, .wasser, .milch: nass += zutat.grams
            default: break
            }
            if Stoff.von(zutat.form).rolle == .korn && zutat.form != .olive { korn += zutat.grams }
        }
        if mehl >= 100 && (suess > 0 || mehl >= 300) { return .gebaeck }
        if nass >= 400 && nass > korn * 3.6 { return .suppe }
        return .teller
    }
}
