import CoreGraphics
import Foundation
import PhotoCore

/// Drei gleich hohe Klötze auf der Preisskala, je Zustand einer: Lage und Breite sind die Preisspanne. Sie liegen hintereinander wie drei
/// Leisten auf einem Tisch, vorn der schlechteste Zustand, hinten der beste. So sind alle Kanten frei, auch wo sich zwei Spannen
/// überschneiden. Reine Rechnung (getestet).
struct Klotzplan: Equatable {
    /// Wo Name und Spanne stehen: auf der Vorderseite oder, wenn der Klotz dafür zu schmal ist, rechts daneben.
    enum Schriftort: Equatable {
        case auf, rechts
    }

    struct Klotz: Identifiable, Equatable {
        let id: String
        let titel: String
        let wert: PriceEstimate
        /// 0, 1, 2 von schlecht nach gut, zugleich die Reihe von vorn nach hinten.
        let stufe: Int
        /// Spanne als Anteil der Skala.
        let von: CGFloat
        let bis: CGFloat
        /// Der Teil der Spanne, den kein Nachbar mit ihm teilt. Dort steht das Stück.
        let frei: ClosedRange<CGFloat>
        /// Hier beginnt der nächste Klotz (sonst Ende der Skala): Weiter nach rechts darf das Stück nicht reichen, sonst verdeckt es dessen Anfang.
        let grenze: CGFloat
        let schrift: Schriftort

        var mitte: CGFloat { (frei.lowerBound + frei.upperBound) / 2 }

        /// Größte Breite des Stücks und seine Mitte als Anteile der Skala: ganz links von `grenze`, möglichst mitten auf dem freien Teil.
        var stueckplatz: (mitte: CGFloat, breite: CGFloat) {
            let halb: CGFloat = min(mitte, grenze - mitte)
            let breite: CGFloat = min(max(halb * 2, Klotzplan.kleinstesStueck), grenze)
            let ort: CGFloat = min(max(mitte, breite / 2), grenze - breite / 2)
            return (ort, breite)
        }
    }

    let kloetze: [Klotz]
    let skala: Preisskala

    /// Schmaler als dieser Anteil der Skala trägt ein Klotz kein Stück mehr.
    static let schmalste: CGFloat = 0.06
    /// So viel seiner Spanne muss ein Zustand für sich haben, sonst hat das Stück keinen eigenen Platz.
    static let eigenanteil: CGFloat = 0.4
    /// So breit darf das Stück immer sein, auch auf einem schmalen Klotz am linken Rand.
    static let kleinstesStueck: CGFloat = 0.2
    /// Weniger Platz links vom nächsten Klotz, und man erkennt das Stück nicht mehr.
    static let engsteGrenze: CGFloat = 0.15

    /// Platz für Name und Spanne; `nil` = weder auf dem Klotz noch rechts daneben.
    static func schriftort(breite: CGFloat, rechts: CGFloat) -> Schriftort? {
        if breite >= 0.35 { return .auf }
        if rechts >= 0.3 { return .rechts }
        return breite >= 0.2 ? .auf : nil
    }

    /// `nil` = es bleibt beim Brett: nicht drei Zustände, andere Währung, zu schmale oder stark überlappende Spannen, keine Ordnung von schlecht nach gut,
    /// kein Platz für Name oder Stück.
    init?(stufen: [Brettstufe], skala: Preisskala) {
        let teile: [Preisteil] = stufen.compactMap { skala.teil($0.wert) }
        guard stufen.count == 3, teile.count == 3 else { return nil }
        var fertig: [Klotz] = []
        for index in teile.indices {
            let teil = teile[index]
            let breite: CGFloat = teil.bis - teil.von
            var links: CGFloat = teil.von
            var rechts: CGFloat = teil.bis
            if index > 0 {
                let davor = teile[index - 1]
                guard davor.von <= teil.von, davor.bis <= teil.bis else { return nil }
                links = max(links, davor.bis)
            }
            if index + 1 < teile.count { rechts = min(rechts, teile[index + 1].von) }
            let eigen: CGFloat = rechts - links
            guard breite >= Self.schmalste, eigen >= Self.schmalste, eigen >= breite * Self.eigenanteil else { return nil }
            let grenze: CGFloat = index + 1 < teile.count ? teile[index + 1].von : 1
            guard grenze >= Self.engsteGrenze, let schrift = Self.schriftort(breite: breite, rechts: 1 - teil.bis) else { return nil }
            let stufe: Brettstufe = stufen[index]
            fertig.append(Klotz(id: stufe.id, titel: stufe.titel, wert: stufe.wert.normalized, stufe: index, von: teil.von, bis: teil.bis,
                                frei: links...rechts, grenze: grenze, schrift: schrift))
        }
        kloetze = fertig
        self.skala = skala
    }

    /// Plan zu einer Einschätzung; `nil` auch bei unklarem Wert.
    static func von(_ analysis: AntiqueAnalysis) -> Klotzplan? {
        guard Valuation.hasStages(analysis), !Valuation.isValueUnclear(analysis) else { return nil }
        let skala = Preisskala(ende: Valuation.scaleMax(for: analysis), currency: analysis.value.normalized.currency)
        return Klotzplan(stufen: Valuation.stufen(analysis), skala: skala)
    }

    /// Alle Beträge, an denen ein Klotz beginnt oder endet, jeder einmal.
    var kanten: [Double] {
        let alle: [Double] = kloetze.flatMap { [$0.wert.low, $0.wert.high] }
        return Array(Set(alle)).sorted()
    }
}

/// Maße der Szene mit Klötzen und Stück.
struct Klotzmasse: Equatable {
    let bildschirm: CGFloat
    /// So viel größer als üblich ist die Schrift auf den Klötzen (1 = übliche Größe).
    var schrift: CGFloat = 1

    private var knapp: Bool { bildschirm < 830 }
    /// Oberseite eines Klotzes.
    var tiefe: CGFloat { knapp ? 14 : 20 }
    /// Vorderseite, bei allen gleich hoch: Name und Spanne in zwei Zeilen.
    var vorn: CGFloat { (knapp ? 32 : 36) * schrift }
    /// Eine Reihe mit etwas Tisch dahinter. Sie ist zugleich die Tippfläche.
    var reihe: CGFloat { vorn + tiefe + (knapp ? 2 : 4) }

    /// So weit über dem vorderen Rand steht das Stück: auf der Oberseite, nicht an ihrer Kante.
    func stand(_ stufe: Int) -> CGFloat { CGFloat(stufe) * reihe + vorn + tiefe * 0.35 }

    /// Platz für das Stück über der hintersten Reihe: So hoch, dass darunter „So verkaufen“ ins erste Bild passt.
    private var darueber: CGFloat {
        if bildschirm < 750 { return 75 }
        return knapp ? 100 : min(max(bildschirm - 743, 105), 165)
    }

    var szene: CGFloat { stand(2) + darueber }

    /// Höchste Höhe des Stücks in seiner Reihe.
    func stueck(_ stufe: Int) -> CGFloat { szene - stand(stufe) }
}

/// Wo die Beträge unter den Klötzen stehen: die beiden Kanten des gewählten Zustands zuerst, die übrigen nur, wo Platz bleibt. Nichts überlappt.
struct Kantenorte: Equatable {
    struct Betrag: Equatable {
        /// Ort auf der Skala als Anteil.
        let ort: CGFloat
        /// Breite der Schrift in Punkten.
        let breite: CGFloat
    }

    /// Linke Kanten in Punkten: zwei Beträge, oder einer, wenn die Spanne zu schmal für beide ist (dann steht sie als „40–100 €“ mitten darunter).
    let fett: [CGFloat]
    /// Linke Kanten der übrigen in ihrer Reihenfolge; `nil` = kein Platz.
    let leise: [CGFloat?]

    static let luft: CGFloat = 6
    /// So weit darf ein leiser Betrag zur Seite rücken, ohne dass man es sieht.
    static let ruecken: [CGFloat] = [0, 3, -3, 6, -6]

    init(klein: Betrag, gross: Betrag, spanne: CGFloat, leise uebrige: [Betrag], breite: CGFloat) {
        let links: CGFloat = Self.links(klein, breite)
        let rechts: CGFloat = Self.links(gross, breite)
        var belegt: [ClosedRange<CGFloat>]
        if links + klein.breite + Self.luft <= rechts {
            fett = [links, rechts]
            belegt = [links...(links + klein.breite), rechts...(rechts + gross.breite)]
        } else {
            let start: CGFloat = Self.links(Betrag(ort: (klein.ort + gross.ort) / 2, breite: spanne), breite)
            fett = [start]
            belegt = [start...(start + spanne)]
        }
        var orte: [CGFloat?] = []
        for betrag in uebrige {
            let ort: CGFloat = Self.links(betrag, breite)
            var platz: CGFloat?
            for schritt in Self.ruecken where platz == nil {
                let start: CGFloat = ort + schritt
                let ende: CGFloat = start + betrag.breite
                guard start >= 0, ende <= max(breite, betrag.breite) else { continue }
                let frei: Bool = belegt.allSatisfy { ende + Self.luft <= $0.lowerBound || start >= $0.upperBound + Self.luft }
                if frei { platz = start }
            }
            if let platz { belegt.append(platz...(platz + betrag.breite)) }
            orte.append(platz)
        }
        leise = orte
    }

    /// Mittig unter seinem Ort, am Rand der Skala bündig.
    private static func links(_ betrag: Betrag, _ breite: CGFloat) -> CGFloat {
        let mittig: CGFloat = betrag.ort * breite - betrag.breite / 2
        return max(min(mittig, breite - betrag.breite), 0)
    }
}
