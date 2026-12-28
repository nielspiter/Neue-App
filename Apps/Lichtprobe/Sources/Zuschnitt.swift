import Foundation
import CoreGraphics

/// Was vom Foto bleibt, als Anteil (0…1) ab der oberen linken Ecke. Reine Rechnung, damit sie getestet werden kann.
struct Ausschnitt: Equatable, Codable, Sendable {
    var x: Double
    var y: Double
    var breite: Double
    var hoehe: Double

    static let ganz = Ausschnitt(x: 0, y: 0, breite: 1, hoehe: 1)
    /// Kleiner als ein Zehntel je Seite wird es nicht.
    static let kleinste = 0.1

    var istGanz: Bool { breite > 0.999 && hoehe > 0.999 }

    /// Der größte Ausschnitt mit diesem Seitenverhältnis (Breite durch Höhe), so nah wie möglich an der Mitte von `um`.
    static func groesster(_ verhaeltnis: Double, bild: CGSize, um alt: Ausschnitt = .ganz) -> Ausschnitt {
        let q = anteilig(verhaeltnis, bild: bild)
        let w = min(1, q), h = min(1, 1 / q)
        return Ausschnitt(x: min(1 - w, max(0, alt.x + alt.breite / 2 - w / 2)), y: min(1 - h, max(0, alt.y + alt.hoehe / 2 - h / 2)), breite: w, hoehe: h)
    }

    /// Dasselbe Verhältnis in Anteilen: 1 : 1 ist auf einem Querformat schmaler als hoch.
    static func anteilig(_ verhaeltnis: Double, bild: CGSize) -> Double {
        guard bild.width > 0, bild.height > 0, verhaeltnis > 0 else { return 1 }
        return verhaeltnis * Double(bild.height) / Double(bild.width)
    }

    /// In ganzen Bildpunkten, mit dem Ursprung unten links wie bei Core Image.
    func punkte(in e: CGRect) -> CGRect {
        let ganzW = max(1, e.width.rounded(.down)), ganzH = max(1, e.height.rounded(.down))
        let w = min(ganzW, max(1, (CGFloat(breite) * ganzW).rounded())), h = min(ganzH, max(1, (CGFloat(hoehe) * ganzH).rounded()))
        let links = min(ganzW - w, max(0, (CGFloat(x) * ganzW).rounded())), oben = min(ganzH - h, max(0, (CGFloat(y) * ganzH).rounded()))
        return CGRect(x: e.minX + links, y: e.minY + ganzH - oben - h, width: w, height: h)
    }

    /// Wo der Rahmen auf einer Fläche dieser Größe steht (Ursprung oben links).
    func rahmen(in g: CGSize) -> CGRect {
        CGRect(x: CGFloat(x) * g.width, y: CGFloat(y) * g.height, width: CGFloat(breite) * g.width, height: CGFloat(hoehe) * g.height)
    }

    // MARK: Ziehen

    /// Welche Seiten der Finger mitnimmt. Keine = der ganze Rahmen wandert.
    struct Griff: OptionSet, Sendable {
        let rawValue: Int
        static let links = Griff(rawValue: 1), rechts = Griff(rawValue: 2), oben = Griff(rawValue: 4), unten = Griff(rawValue: 8)
    }

    /// Was an dieser Stelle zu greifen ist: Ecke, Seite (nur ohne festes Verhältnis) oder das Innere; nil = daneben.
    static func griff(bei p: CGPoint, rahmen r: CGRect, seiten: Bool, nah: CGFloat = 28) -> Griff? {
        guard r.insetBy(dx: -nah, dy: -nah).contains(p) else { return nil }
        // In einem kleinen Rahmen bleibt die Mitte zum Verschieben frei.
        let quer = min(nah, r.width / 3), hoch = min(nah, r.height / 3)
        var g: Griff = []
        if p.x < r.minX + quer { g.insert(.links) } else if p.x > r.maxX - quer { g.insert(.rechts) }
        if p.y < r.minY + hoch { g.insert(.oben) } else if p.y > r.maxY - hoch { g.insert(.unten) }
        let ecke = !g.isDisjoint(with: [.links, .rechts]) && !g.isDisjoint(with: [.oben, .unten])
        return ecke || seiten ? g : []
    }

    /// Der Rahmen, nachdem `griff` um (dx, dy) gezogen wurde. Er bleibt immer im Foto. `q` = festes Verhältnis in Anteilen (`anteilig`).
    func gezogen(_ griff: Griff, dx: Double, dy: Double, verhaeltnis q: Double?) -> Ausschnitt {
        if griff.isEmpty {
            return Ausschnitt(x: min(1 - breite, max(0, x + dx)), y: min(1 - hoehe, max(0, y + dy)), breite: breite, hoehe: hoehe)
        }
        let rechts = x + breite, unten = y + hoehe
        guard let q, q > 0 else {
            var l = x, r = rechts, o = y, u = unten
            if griff.contains(.links) { l = min(r - Self.kleinste, max(0, l + dx)) }
            if griff.contains(.rechts) { r = max(l + Self.kleinste, min(1, r + dx)) }
            if griff.contains(.oben) { o = min(u - Self.kleinste, max(0, o + dy)) }
            if griff.contains(.unten) { u = max(o + Self.kleinste, min(1, u + dy)) }
            return Ausschnitt(x: l, y: o, breite: r - l, hoehe: u - o)
        }
        // Die gegenüberliegende Ecke bleibt stehen; die größere Bewegung bestimmt die Größe.
        let ausX = breite + (griff.contains(.links) ? -dx : dx), ausY = (hoehe + (griff.contains(.oben) ? -dy : dy)) * q
        let platz = min(griff.contains(.links) ? rechts : 1 - x, (griff.contains(.oben) ? unten : 1 - y) * q)
        let w = min(platz, max(Self.kleinste * max(1, q), abs(ausX - breite) > abs(ausY - breite) ? ausX : ausY)), h = w / q
        return Ausschnitt(x: griff.contains(.links) ? rechts - w : x, y: griff.contains(.oben) ? unten - h : y, breite: w, hoehe: h)
    }

    /// Um die Mitte größer oder kleiner, im selben Verhältnis (Vorlesen).
    func skaliert(_ faktor: Double) -> Ausschnitt {
        let f = min(1 / breite, 1 / hoehe, max(Self.kleinste / min(breite, hoehe), faktor)), w = breite * f, h = hoehe * f
        return Ausschnitt(x: min(1 - w, max(0, x + (breite - w) / 2)), y: min(1 - h, max(0, y + (hoehe - h) / 2)), breite: w, hoehe: h)
    }
}

/// Die Formate zum Zuschneiden.
enum ZuschnittForm: String, CaseIterable, Sendable {
    case frei, original, quadrat, hoch45, hoch916

    /// Breite durch Höhe; nil = beliebig.
    func verhaeltnis(_ bild: CGSize) -> Double? {
        switch self {
        case .frei: return nil
        case .original: return bild.height > 0 ? Double(bild.width) / Double(bild.height) : 1
        case .quadrat: return 1
        case .hoch45: return 4.0 / 5
        case .hoch916: return 9.0 / 16
        }
    }

    var name: String {
        switch self {
        case .frei: return T("zuschnitt.frei")
        case .original: return T("streifen.original")
        case .quadrat: return "1:1"
        case .hoch45: return "4:5"
        case .hoch916: return "9:16"
        }
    }
}
