import CoreGraphics
import Foundation
import PhotoCore

/// Drei Klötze auf der Preisskala, je Zustand einer: Lage und Breite sind die Preisspanne, die Höhe sagt nur die Reihenfolge von schlecht
/// nach gut (jede Stufe gleich hoch, nie nach Betrag). Reine Rechnung (getestet).
struct Klotzplan: Equatable {
    struct Klotz: Identifiable, Equatable {
        let id: String
        /// 0, 1, 2 von schlecht nach gut.
        let stufe: Int
        /// Spanne als Anteil der Skala.
        let von: CGFloat
        let bis: CGFloat
        /// Der Teil der Spanne, den kein Nachbar mit ihm teilt. Dort steht das Stück, damit der Anfang des nächsten Klotzes frei bleibt.
        let frei: ClosedRange<CGFloat>

        var mitte: CGFloat { (frei.lowerBound + frei.upperBound) / 2 }
    }

    let kloetze: [Klotz]
    let skala: Preisskala

    /// Schmaler als dieser Anteil der Skala trägt ein Klotz kein Stück mehr.
    static let schmalste: CGFloat = 0.06
    /// So viel seiner Spanne muss ein Zustand für sich haben, sonst verdecken sich die Klötze.
    static let eigenanteil: CGFloat = 0.4

    /// `nil` = es bleibt beim Brett: nicht drei Zustände, andere Währung, zu schmale oder stark überlappende Spannen, keine Ordnung von schlecht nach gut.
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
            fertig.append(Klotz(id: stufen[index].id, stufe: index, von: teil.von, bis: teil.bis, frei: links...rechts))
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

    /// Welcher Klotz an einer Stelle liegt: vorn der niedrigere, daneben der nächste. `hoehe` = Abstand vom Boden.
    func treffer(_ x: CGFloat, hoehe: CGFloat, masse: Klotzmasse) -> String? {
        let getroffen = kloetze.first { klotz in
            x >= klotz.von && x <= klotz.bis && hoehe <= masse.hoehe(klotz.stufe) + masse.tiefe
        }
        if let getroffen { return getroffen.id }
        return kloetze.min { abs($0.mitte - x) < abs($1.mitte - x) }?.id
    }
}

/// Maße der Szene mit Klötzen und Stück zu ihrer ganzen Höhe.
struct Klotzmasse: Equatable {
    let szene: CGFloat

    /// So hoch, dass darunter „Noch dieses Foto machen“, „Nachbau“ und „So verkaufen“ ins erste Bild passen; auf dem kleinsten iPhone niedriger.
    static func szene(bildschirm: CGFloat) -> CGFloat { min(max(bildschirm - 660, 140), 262) }

    private var knapp: Bool { szene < 170 }
    /// Oberseite eines Klotzes.
    var tiefe: CGFloat { knapp ? 14 : 20 }
    private var kleinster: CGFloat { knapp ? 12 : 22 }
    /// Jede Stufe ist gleich viel höher, und immer mehr als eine Oberseite: So bleibt der Anfang des nächsten Klotzes zu sehen.
    private var schritt: CGFloat { knapp ? 22 : 32 }

    /// Höhe der Vorderseite.
    func hoehe(_ stufe: Int) -> CGFloat { kleinster + CGFloat(stufe) * schritt }

    /// So weit über dem Boden steht das Stück: auf der Oberseite, nicht an ihrer Kante.
    func stand(_ stufe: Int) -> CGFloat { hoehe(stufe) + tiefe * 0.35 }

    /// Höchste Höhe des Stücks, auf jedem Klotz dieselbe.
    var stueck: CGFloat { szene - stand(2) }
}
