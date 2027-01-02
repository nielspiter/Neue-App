import CoreGraphics
import Foundation

/// Das Depot als Flächen (`LookVariant.bold`): je Position eine Säule, so breit wie das dafür bezahlte Geld und so hoch wie der heutige Wert
/// gegenüber dem Kaufpreis. Die Fläche ist damit der Wert heute. Rein, ohne Ansicht: reine Feststellung, keine Prognose.
struct Depotflaeche: Equatable {
    /// Ab der sechsten Position ein gemeinsamer Rest, wie in der Liste.
    static let hoechstens = 5
    /// So viel darf der Wert vom Kaufpreis abweichen, ohne dass etwas gezeichnet wird (Gebühren, Rundung).
    static let gleich = 0.005
    /// Auch das kleinste Stück bleibt zu sehen und zu treffen.
    static let mindestens = 0.012
    static let fuge: CGFloat = 3

    enum Lage: Equatable { case mehr, gleich, weniger, ohneKaufpreis }

    struct Saeule: Equatable, Identifiable {
        /// Rang in der Liste; `hoechstens` = der gemeinsame Rest.
        let id: Int
        let name: String
        let wert: Double
        /// `nil`, wenn der Kaufpreis nicht bekannt ist. Dann steht dort nie ein Gewinn oder Verlust.
        let bezahlt: Double?

        var verhaeltnis: Double {
            guard let bezahlt, bezahlt > 0 else { return 1 }
            return wert / bezahlt
        }

        var lage: Lage {
            guard bezahlt != nil else { return .ohneKaufpreis }
            if verhaeltnis > 1 + Depotflaeche.gleich { return .mehr }
            return verhaeltnis < 1 - Depotflaeche.gleich ? .weniger : .gleich
        }
    }

    let saeulen: [Saeule]

    /// Der Kaufpreis einer Position; `nil`, wenn er fehlt oder zu ihr ein Kaufbeleg fehlt (`ohne`, ISIN groß).
    static func bezahlt(_ p: PositionsDaten, ohne: Set<String>) -> Double? {
        guard p.einstandBekannt, p.einstand > 0, !ohne.contains(p.isin.uppercased()) else { return nil }
        return p.einstand
    }

    /// `sortiert`: größte Position zuerst, wie in der Liste. `namen` je ISIN.
    init(_ sortiert: [PositionsDaten], namen: [String: String], ohne: Set<String> = [], rest: String = "") {
        var liste: [Saeule] = []
        for (rang, p) in sortiert.prefix(Self.hoechstens).enumerated() where p.wert > 0 {
            liste.append(Saeule(id: rang, name: namen[p.isin.uppercased()] ?? p.name, wert: p.wert, bezahlt: Self.bezahlt(p, ohne: ohne)))
        }
        let uebrige = sortiert.dropFirst(Self.hoechstens).filter { $0.wert > 0 }
        if !uebrige.isEmpty {
            let kaufpreise: [Double] = uebrige.compactMap { Self.bezahlt($0, ohne: ohne) }
            // Fehlt im Rest auch nur ein Kaufpreis, gilt er für den ganzen Rest als unbekannt.
            let summe: Double? = kaufpreise.count == uebrige.count ? kaufpreise.reduce(0, +) : nil
            liste.append(Saeule(id: Self.hoechstens, name: rest, wert: uebrige.reduce(0) { $0 + $1.wert }, bezahlt: summe))
        }
        saeulen = liste
    }

    /// Eine einzelne Säule sagt nur etwas, wenn sich seit dem Kauf etwas geändert hat.
    var lohnt: Bool {
        if saeulen.count > 1 { return true }
        guard let eine = saeulen.first else { return false }
        return eine.lage == .mehr || eine.lage == .weniger
    }

    func enthaelt(_ lage: Lage) -> Bool { saeulen.contains { $0.lage == lage } }

    // MARK: Lage auf dem Bildschirm

    struct Feld: Equatable, Identifiable {
        let id: Int
        /// Kräftige Fläche, höchstens bis zur Linie „bezahlt“.
        let grund: CGRect
        /// Darüber hinaus: mehr als bezahlt.
        var mehr: CGRect?
        /// Bis zur Linie fehlend.
        var fehlt: CGRect?

        var links: CGFloat { grund.minX }
        var rechts: CGFloat { grund.maxX }
    }

    /// Höhe der Linie „bezahlt“ von oben.
    func linie(hoehe: CGFloat) -> CGFloat { hoehe - einheit(hoehe) }

    private func einheit(_ hoehe: CGFloat) -> CGFloat {
        let hoechste: Double = saeulen.map(\.verhaeltnis).max() ?? 1
        return hoehe / CGFloat(max(1, hoechste))
    }

    /// `verborgen`: Beträge sind ausgeblendet. Dann sind alle Säulen gleich hoch und nur so breit wie ihr Anteil am Depotwert.
    func felder(breite: CGFloat, hoehe: CGFloat, verborgen: Bool = false) -> [Feld] {
        let roh: [Double] = saeulen.map { verborgen ? $0.wert : $0.bezahlt ?? $0.wert }
        let summe: Double = roh.reduce(0, +)
        guard summe > 0, breite > 0, hoehe > 0 else { return [] }
        let gewichte: [Double] = roh.map { max($0, summe * Self.mindestens) }
        let gesamt: Double = gewichte.reduce(0, +)
        let platz: CGFloat = max(0, breite - Self.fuge * CGFloat(saeulen.count - 1))
        let eins: CGFloat = einheit(hoehe)
        var x: CGFloat = 0
        var liste: [Feld] = []
        for (saeule, gewicht) in zip(saeulen, gewichte) {
            let b: CGFloat = platz * CGFloat(gewicht / gesamt)
            if verborgen {
                liste.append(Feld(id: saeule.id, grund: CGRect(x: x, y: 0, width: b, height: hoehe)))
            } else {
                let v: CGFloat = saeule.lage == .gleich ? 1 : CGFloat(saeule.verhaeltnis)
                let unten: CGFloat = eins * min(1, v)
                var feld = Feld(id: saeule.id, grund: CGRect(x: x, y: hoehe - unten, width: b, height: unten))
                if saeule.lage == .mehr { feld.mehr = CGRect(x: x, y: hoehe - eins * v, width: b, height: eins * (v - 1)) }
                if saeule.lage == .weniger { feld.fehlt = CGRect(x: x, y: hoehe - eins, width: b, height: eins * (1 - v)) }
                liste.append(feld)
            }
            x += b + Self.fuge
        }
        return liste
    }

    // MARK: Nummern

    static let nummernBreite: CGFloat = 16

    /// „1“ bis „5“ in der Reihenfolge der Liste, „+“ für den gemeinsamen Rest.
    static func nummer(_ rang: Int) -> String { rang < hoechstens ? String(rang + 1) : "+" }

    /// Mitte jeder Nummer: unter ihrer Säule, bei sehr schmalen Säulen so weit gerückt, dass sich keine zwei berühren und alle in `breite` bleiben.
    static func nummernLagen(_ felder: [Feld], breite: CGFloat) -> [CGFloat] {
        let halb: CGFloat = nummernBreite / 2
        var mitten: [CGFloat] = felder.map { max(halb, $0.grund.midX) }
        for i in mitten.indices.dropFirst() { mitten[i] = max(mitten[i], mitten[i - 1] + nummernBreite) }
        var grenze: CGFloat = breite - halb
        for i in mitten.indices.reversed() {
            mitten[i] = min(mitten[i], grenze)
            grenze = mitten[i] - nummernBreite
        }
        return mitten
    }

    /// Die Säule am Finger; daneben die nächste, damit auch schmale zu treffen sind.
    static func treffer(_ felder: [Feld], x: CGFloat) -> Int? {
        func abstand(_ f: Feld) -> CGFloat { max(0, f.links - x, x - f.rechts) }
        // Bei einer sehr schmalen Säule zählt ihre Mitte, sonst gewänne immer die breite daneben.
        if let schmal = felder.filter({ $0.grund.width < 28 }).min(by: { abs($0.grund.midX - x) < abs($1.grund.midX - x) }), abs(schmal.grund.midX - x) <= 14 {
            return schmal.id
        }
        return felder.min { abstand($0) < abstand($1) }?.id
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
