import CoreGraphics

/// Das Bild eines Rezepts: Die Hauptzutat steht sehr groß und vom Rand angeschnitten da, die übrigen kleiner davor und daneben.
/// Welche Anordnung ein Rezept bekommt, hängt nur an seinen Zutaten: Es sieht überall und an jedem Tag gleich aus.
/// Alle Maße in Anteilen der Bildbreite. Gezeichnet wird in Views/ZutatView.swift (`StilllebenBild`).
enum Stillleben {
    struct Stueck: Equatable, Sendable {
        var form: ZutatForm
        /// Feld der Zeichnung (100 × 100), nicht ihr sichtbarer Umriss.
        var field: CGRect
    }

    struct Bild: Equatable, Sendable {
        /// Von hinten nach vorn, die Hauptzutat zuerst.
        var pieces: [Stueck]
        /// Hauptzutat am linken Rand angeschnitten, sonst am rechten.
        var isLeft: Bool
    }

    /// Höhe zu Breite.
    static let ratio: CGFloat = 0.66
    /// So viele Zutaten stehen höchstens neben der Hauptzutat.
    static let companions = 6

    private struct Platz: Sendable {
        /// Mitte, Standlinie und längste Seite.
        let x: CGFloat
        let base: CGFloat
        let size: CGFloat
    }

    private struct Anordnung: Sendable {
        /// Anteil der Hauptzutat, den der Rand abschneidet.
        let crop: CGFloat
        let height: CGFloat
        let width: CGFloat
        let places: [Platz]
    }

    /// Hauptzutat jeweils rechts; links entsteht durch Spiegeln der Plätze.
    private static let layouts: [Anordnung] = [
        Anordnung(crop: 0.24, height: 0.62, width: 0.80, places: [
            Platz(x: 0.20, base: 0.58, size: 0.31), Platz(x: 0.43, base: 0.565, size: 0.24), Platz(x: 0.60, base: 0.625, size: 0.21),
            Platz(x: 0.31, base: 0.635, size: 0.17), Platz(x: 0.79, base: 0.635, size: 0.17), Platz(x: 0.10, base: 0.635, size: 0.13)
        ]),
        Anordnung(crop: 0.20, height: 0.60, width: 0.76, places: [
            Platz(x: 0.38, base: 0.57, size: 0.33), Platz(x: 0.16, base: 0.58, size: 0.25), Platz(x: 0.57, base: 0.63, size: 0.20),
            Platz(x: 0.27, base: 0.635, size: 0.17), Platz(x: 0.72, base: 0.635, size: 0.15), Platz(x: 0.88, base: 0.635, size: 0.15)
        ]),
        Anordnung(crop: 0.28, height: 0.62, width: 0.86, places: [
            Platz(x: 0.17, base: 0.58, size: 0.28), Platz(x: 0.38, base: 0.6, size: 0.27), Platz(x: 0.27, base: 0.635, size: 0.18),
            Platz(x: 0.53, base: 0.635, size: 0.18), Platz(x: 0.69, base: 0.635, size: 0.15), Platz(x: 0.10, base: 0.635, size: 0.12)
        ])
    ]

    /// Hauptzutat und Begleiter: zuerst, was im Titel steht, dann nach Gewicht. Gibt es von der Hauptzutat mehrere Stücke
    /// („2 Zitronen“), liegt eine ganze daneben.
    static func forms(_ list: [RezeptZutat]) -> [ZutatForm] {
        let ranked = Zutaten.rangfolge(list)
        guard let main = ranked.first else { return [] }
        var companions = ranked.dropFirst().map(\.form)
        if (main.pieces ?? 0) >= 2, let whole = uncut(main.form) { companions.insert(whole, at: 0) }
        return [main.form] + companions.prefix(Self.companions)
    }

    private static func uncut(_ form: ZutatForm) -> ZutatForm? {
        switch form {
        case .zitrone: return .zitroneGanz
        case .tomate: return .tomateGanz
        default: return nil
        }
    }

    /// Feste Nummer der Anordnung. Eigene Rechnung statt `Hasher`: Der liefert bei jedem App-Start andere Werte.
    static func variant(_ forms: [ZutatForm]) -> Int {
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in forms.map(\.rawValue).joined(separator: ",").utf8 {
            hash = (hash ^ UInt64(byte)) &* 0x100_0000_01b3
        }
        return Int((hash >> 14) % UInt64(layouts.count * 2))
    }

    /// `companions`: weniger Begleiter für kleine Bilder; die Anordnung bleibt dieselbe wie im großen Bild.
    /// `outline`: sichtbarer Umriss einer Zeichnung in ihrem Feld 100 × 100.
    static func place(_ forms: [ZutatForm], companions: Int = Stillleben.companions, outline: (ZutatForm) -> CGRect) -> Bild {
        let number = variant(forms)
        let layout = layouts[number / 2]
        let isLeft = number % 2 == 1
        guard let main = forms.first else { return Bild(pieces: [], isLeft: isLeft) }

        /// Setzt eine Zeichnung mit der Mitte `x` auf die Standlinie `base`; `scale` = Breite des ganzen Feldes.
        func piece(_ form: ZutatForm, _ box: CGRect, x: CGFloat, base: CGFloat, scale: CGFloat) -> Stueck {
            let middle = isLeft ? 1 - x : x
            let origin = CGPoint(x: middle - box.midX / 100 * scale, y: base - box.maxY / 100 * scale)
            return Stueck(form: form, field: CGRect(origin: origin, size: CGSize(width: scale, height: scale)))
        }

        let box = outline(main)
        let scale = min(layout.height / max(1, box.height), layout.width / max(1, box.width)) * 100
        let wide = box.width / 100 * scale
        let first = piece(main, box, x: 1 + layout.crop * wide - wide / 2, base: 0.62, scale: scale)

        let placed = zip(forms.dropFirst().prefix(companions), layout.places).map { form, place -> (base: CGFloat, piece: Stueck) in
            let box = outline(form)
            let scale = place.size / max(1, box.width, box.height) * 100
            // Nichts außer der Hauptzutat ist angeschnitten.
            let half = box.width / 200 * scale
            let x = min(max(place.x, 0.05 + half), 0.97 - half)
            return (place.base, piece(form, box, x: x, base: place.base, scale: scale))
        }
        // Was tiefer steht, steht weiter vorn.
        let ordered = placed.enumerated().sorted { ($0.element.base, $0.offset) < ($1.element.base, $1.offset) }
        return Bild(pieces: [first] + ordered.map(\.element.piece), isLeft: isLeft)
    }
}
