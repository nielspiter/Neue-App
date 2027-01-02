import CoreGraphics
import Foundation

/// Das Depot als Kacheln (`LookVariant.bold`): je Position eine, so groß wie ihr Anteil am Wert heute. Mehr sagt das Bild nicht; der Unterschied
/// zum Kaufpreis steht als Zahl darüber. Rein, ohne Ansicht: reine Feststellung, keine Prognose.
struct Depotflaeche: Equatable {
    /// Ab der sechsten Position ein gemeinsamer Rest, wie in der Liste.
    static let hoechstens = 5
    /// Auch das kleinste Stück bleibt zu sehen und zu treffen. Seinen wahren Anteil nennt die Zahl.
    static let mindestens = 0.03
    /// Trennt auch benachbarte Töne, die sich ähnlich sehen.
    static let fuge: CGFloat = 5

    struct Teil: Equatable, Identifiable {
        /// Rang in der Liste; `hoechstens` = der gemeinsame Rest.
        let id: Int
        let name: String
        let wert: Double
        /// Prozent am Wert des ganzen Depots (0 bis 100).
        let anteil: Double
    }

    let teile: [Teil]

    /// Der Kaufpreis einer Position; `nil`, wenn er fehlt oder zu ihr ein Kaufbeleg fehlt (`ohne`, ISIN groß).
    static func bezahlt(_ p: PositionsDaten, ohne: Set<String>) -> Double? {
        guard p.einstandBekannt, p.einstand > 0, !ohne.contains(p.isin.uppercased()) else { return nil }
        return p.einstand
    }

    /// `sortiert`: größte Position zuerst, wie in der Liste. `namen` je ISIN.
    init(_ sortiert: [PositionsDaten], namen: [String: String], rest: String = "") {
        let gesamt: Double = sortiert.reduce(0) { $0 + max(0, $1.wert) }
        var liste: [Teil] = []
        for (rang, p) in sortiert.prefix(Self.hoechstens).enumerated() where p.wert > 0 {
            liste.append(Teil(id: rang, name: namen[p.isin.uppercased()] ?? p.name, wert: p.wert, anteil: p.wert * 100 / gesamt))
        }
        let uebrige: Double = sortiert.dropFirst(Self.hoechstens).reduce(0) { $0 + max(0, $1.wert) }
        if uebrige > 0 { liste.append(Teil(id: Self.hoechstens, name: rest, wert: uebrige, anteil: uebrige * 100 / gesamt)) }
        teile = liste
    }

    /// Eine einzelne Kachel sagt nichts.
    var lohnt: Bool { teile.count > 1 }

    // MARK: Lage auf dem Bildschirm

    struct Kachel: Equatable, Identifiable {
        let id: Int
        let feld: CGRect
    }

    /// Die Kacheln füllen die Fläche, die größte links oben. `streckung`: So viel breiter als hoch sollen sie etwa sein, damit Namen Platz haben.
    func kacheln(_ flaeche: CGSize, streckung: CGFloat = 1.6) -> [Kachel] {
        let summe: Double = teile.reduce(0) { $0 + $1.wert }
        guard summe > 0, flaeche.width > 0, flaeche.height > 0, streckung > 0 else { return [] }
        let gewichte: [Double] = teile.map { max($0.wert, summe * Self.mindestens) }
        let gesamt: Double = gewichte.reduce(0, +)
        let ganz = CGSize(width: flaeche.width / streckung, height: flaeche.height)
        let inhalte: [CGFloat] = gewichte.map { CGFloat($0 / gesamt) * ganz.width * ganz.height }
        let felder: [CGRect] = Self.verteilt(inhalte, in: ganz)
        return zip(teile, felder).map { teil, feld in
            let echt = CGRect(x: feld.minX * streckung, y: feld.minY, width: feld.width * streckung, height: feld.height)
            return Kachel(id: teil.id, feld: Self.mitFuge(echt, in: flaeche))
        }
    }

    /// Reihe für Reihe an der kürzeren Seite des freien Rests. Eine Reihe wächst, solange ihre Kacheln dadurch nicht schmaler werden.
    private static func verteilt(_ inhalte: [CGFloat], in flaeche: CGSize) -> [CGRect] {
        var frei = CGRect(origin: .zero, size: flaeche)
        var felder: [CGRect] = []
        var i = 0
        while i < inhalte.count {
            let kurz: CGFloat = max(0.001, min(frei.width, frei.height))
            var ende: Int = i + 1
            while ende < inhalte.count, schlechteste(inhalte[i...ende], kurz) <= schlechteste(inhalte[i..<ende], kurz) { ende += 1 }
            let reihe: [CGFloat] = Array(inhalte[i..<ende])
            let tief: CGFloat = reihe.reduce(0, +) / kurz
            var weg: CGFloat = 0
            let links: Bool = frei.width >= frei.height
            for inhalt in reihe {
                let lang: CGFloat = inhalt / max(tief, 0.001)
                felder.append(links ? CGRect(x: frei.minX, y: frei.minY + weg, width: tief, height: lang)
                                    : CGRect(x: frei.minX + weg, y: frei.minY, width: lang, height: tief))
                weg += lang
            }
            frei = links ? CGRect(x: frei.minX + tief, y: frei.minY, width: max(0, frei.width - tief), height: frei.height)
                         : CGRect(x: frei.minX, y: frei.minY + tief, width: frei.width, height: max(0, frei.height - tief))
            i = ende
        }
        return felder
    }

    /// Das ungünstigste Seitenverhältnis in einer Reihe; 1 wäre ein Quadrat.
    private static func schlechteste(_ reihe: ArraySlice<CGFloat>, _ kurz: CGFloat) -> CGFloat {
        let summe: CGFloat = reihe.reduce(0, +)
        guard let groesste = reihe.max(), let kleinste = reihe.min(), summe > 0, kleinste > 0 else { return .infinity }
        let quadrat: CGFloat = kurz * kurz
        return max(quadrat * groesste / (summe * summe), summe * summe / (quadrat * kleinste))
    }

    /// Zwischen zwei Kacheln bleibt eine Fuge, außen schließen sie bündig ab.
    private static func mitFuge(_ r: CGRect, in g: CGSize) -> CGRect {
        let halb: CGFloat = fuge / 2
        let links: CGFloat = r.minX > 0.5 ? r.minX + halb : 0
        let oben: CGFloat = r.minY > 0.5 ? r.minY + halb : 0
        let rechts: CGFloat = r.maxX < g.width - 0.5 ? r.maxX - halb : g.width
        let unten: CGFloat = r.maxY < g.height - 0.5 ? r.maxY - halb : g.height
        return CGRect(x: links, y: oben, width: max(1, rechts - links), height: max(1, unten - oben))
    }

    /// Die Kachel am Finger, in der Fuge die nächste.
    static func treffer(_ kacheln: [Kachel], _ ort: CGPoint) -> Int? {
        func abstand(_ r: CGRect) -> CGFloat {
            let dx: CGFloat = max(0, r.minX - ort.x, ort.x - r.maxX), dy: CGFloat = max(0, r.minY - ort.y, ort.y - r.maxY)
            return hypot(dx, dy)
        }
        return kacheln.min { abstand($0.feld) < abstand($1.feld) }?.id
    }

    // MARK: Alter des Stands

    /// So alt darf der Stand sein, bevor die Seite nach einem neueren Auszug fragt.
    static let altAb = 60

    static func tage(_ stand: Date, jetzt: Date, calendar: Calendar = .app) -> Int {
        let von = calendar.startOfDay(for: stand), bis = calendar.startOfDay(for: jetzt)
        return calendar.dateComponents([.day], from: von, to: bis).day ?? 0
    }

    /// „84“, sobald der Stand zu alt ist, sonst `nil`.
    static func zuAlt(_ stand: Date?, jetzt: Date) -> Int? {
        guard let stand else { return nil }
        let alter: Int = tage(stand, jetzt: jetzt)
        return alter >= altAb ? alter : nil
    }
}
