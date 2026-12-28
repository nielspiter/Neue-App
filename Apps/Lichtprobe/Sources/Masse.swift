import Foundation

/// Rechnung eines Reglers mit sichtbarem Nullpunkt (das Original). Ohne Ansicht, damit sie getestet werden kann.
struct ReglerMass: Equatable {
    /// Kleinster und größter Wert, unabhängig davon, welcher links liegt.
    let bereich: ClosedRange<Double>
    /// −1: Der größte Wert liegt links.
    let richtung: Double
    let schritt: Double
    /// Vorschlag von Gradino; 0 = keiner.
    var vorschlag: Double = 0
    /// So nah an null rastet der Zeiger auf dem Original ein.
    var fang: Double = 0

    /// Stelle eines Werts auf dem Weg, 0 = links, 1 = rechts.
    func anteil(_ wert: Double) -> Double {
        let weite = bereich.upperBound - bereich.lowerBound
        guard weite > 0 else { return 0 }
        let w = min(bereich.upperBound, max(bereich.lowerBound, wert))
        return richtung < 0 ? (bereich.upperBound - w) / weite : (w - bereich.lowerBound) / weite
    }

    var null: Double { anteil(0) }

    /// Wert an einer Stelle, auf den Schritt gerundet: Die Mitte ist genau 0, der Vorschlag genau der Vorschlag.
    func wert(an stelle: Double) -> Double {
        let a = min(1, max(0, stelle)), weite = bereich.upperBound - bereich.lowerBound
        let neu = gerundet(richtung < 0 ? bereich.upperBound - a * weite : bereich.lowerBound + a * weite)
        return abs(neu) <= fang ? 0 : neu
    }

    /// Ein paar Schritte weiter nach rechts oder links (Vorlesen).
    func weiter(_ wert: Double, rechts: Bool) -> Double {
        gerundet(wert + (rechts ? 5 : -5) * schritt * (richtung < 0 ? -1 : 1))
    }

    private func gerundet(_ roh: Double) -> Double {
        // In Zehnteln gezählt, sonst bliebe statt 0 ein winziger Rest, und das Original gälte als geändert.
        let zehntel = ((roh / schritt).rounded() * schritt * 10).rounded() / 10
        if vorschlag != 0, abs(zehntel - vorschlag) < schritt / 2 { return vorschlag }
        return min(bereich.upperBound, max(bereich.lowerBound, zehntel == 0 ? 0 : zehntel))
    }

    /// Von wo bis wo der Weg gefüllt ist: immer vom Original bis zum Griff.
    func fuellung(_ wert: Double) -> ClosedRange<Double> {
        let a = anteil(wert)
        return min(a, null)...max(a, null)
    }

    /// Welcher dieser Werte am nächsten liegt.
    static func naechster(_ wert: Double, _ werte: [Double]) -> Int {
        werte.indices.min { abs(werte[$0] - wert) < abs(werte[$1] - wert) } ?? 0
    }

    /// Ende der Winkelskala: durch vier teilbar, damit unter jedem langen Strich eine ganze Zahl steht.
    static func winkelEnde(_ ende: Double) -> Double { max(8, (ende / 4).rounded(.up) * 4) }
}

/// Raster der Fotos, während eine Serie geprüft oder gesichert wird.
enum SerienFelder {
    enum Stand { case fertig, dran, wartet }

    /// Wenige Fotos stehen größer.
    static func spalten(_ zahl: Int) -> Int {
        switch zahl {
        case ...4: return 2
        case 5...9: return 3
        case 10...16: return 4
        default: return 5
        }
    }

    /// `fortschritt` zählt das Foto mit, das gerade dran ist.
    static func stand(_ i: Int, fortschritt: Int) -> Stand {
        if i < fortschritt - 1 { return .fertig }
        return i == fortschritt - 1 ? .dran : .wartet
    }
}
