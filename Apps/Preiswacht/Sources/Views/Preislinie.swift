import SwiftUI
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`): der Verlauf der ersten Wache als Treppenlinie über der Zeit, bis auf das gelbe Band des Wunschpreises.

/// Wie der Verlauf gezeichnet wird. Zurück zu den Balken (`Stufenbild`): hier `.balken` eintragen; nur für Fotos genügt `-shotPreisbild balken`.
enum Preisbild: String {
    case linie, balken

    static var hier: Preisbild {
        guard ShotDemo.isShot, let wort = UserDefaults.standard.string(forKey: "shotPreisbild") else { return .linie }
        return Preisbild(rawValue: wort) ?? .linie
    }
}

/// Lage der Linie: waagrecht die Zeit, senkrecht der Preis. Unten ist der Wunschpreis, 1 € überall gleich hoch.
struct Linienlage: Equatable {
    /// Eckpunkte der Treppe vom ersten Preis bis zum letzten bekannten Tag.
    let ecken: [CGPoint]
    /// Oberkante der Beschriftung des ersten Preises.
    let schildY: CGFloat
    /// Fehlen nur Cents, bleibt zwischen Endpunkt und gelbem Band ein Spalt zu sehen. Jede größere Höhe ist die wahre.
    static let spalt: CGFloat = 7

    /// - Parameter ende: bis zu diesem Tag stimmt der letzte Preis.
    /// - Parameter schild: Größe der Beschriftung des ersten Preises; `.zero`, wenn es keine gibt.
    init(_ steps: [StairGeometry.Step], ziel: Double?, ende: Date, breite: CGFloat, hoehe: CGFloat, schild: CGSize) {
        let preise: [Double] = steps.map(\.price)
        let stellen: [CGFloat] = steps.map { StairLine.share($0.date, of: steps, now: ende) * breite }
        let anteile: [CGFloat] = Stufenmass.hoehen(preise, ziel: ziel, platz: 1000)
        // Steigt die Linie noch unter der Beschriftung, rückt diese mit nach oben.
        var unter: CGFloat = 0
        for (x, anteil) in zip(stellen, anteile) where x < schild.width + 8 { unter = max(unter, anteil) }
        var platz: CGFloat = Stufenmass.platz(hoehe: hoehe, schild: schild.height, anteil: unter / 1000)
        // Ein Preis, der sich nie geändert hat, klebt nicht an der Oberkante.
        if (preise.max() ?? 0) - (preise.min() ?? 0) < 0.005 { platz *= 0.6 }
        let hoehen: [CGFloat] = Stufenmass.hoehen(preise, ziel: ziel, platz: platz).map { $0 > 0 ? max(Self.spalt, $0) : 0 }
        var out: [CGPoint] = []
        for (x, hoch) in zip(stellen, hoehen) {
            let y: CGFloat = hoehe - hoch
            if let vorher = out.last { out.append(CGPoint(x: x, y: vorher.y)) }
            out.append(CGPoint(x: x, y: y))
        }
        if let letzte = out.last { out.append(CGPoint(x: breite, y: letzte.y)) }
        ecken = out
        let darunter: CGFloat = unter > 0 ? max(Self.spalt, unter / 1000 * platz) : 0
        schildY = max(0, hoehe - darunter - Stufenmass.darueber - schild.height)
    }

    var linie: Path {
        var p = Path()
        p.addLines(ecken)
        return p
    }

    /// Die Fläche zwischen Linie und gelbem Band.
    func flaeche(_ hoehe: CGFloat) -> Path {
        guard let erste = ecken.first, let letzte = ecken.last else { return Path() }
        var p = Path()
        p.addLines([CGPoint(x: erste.x, y: hoehe)] + ecken + [CGPoint(x: letzte.x, y: hoehe)])
        p.closeSubpath()
        return p
    }
}

/// Die Treppenlinie mit dem ersten und dem heutigen Preis, darunter das gelbe Band und die beiden Tage.
struct Preislinie: View {
    /// Alle Preise, der älteste zuerst.
    let steps: [StairGeometry.Step]
    let ziel: Double?
    let currency: String
    let now: Date
    /// Bis wann der letzte Preis stimmt, und dasselbe als Wort: „heute“ oder ein Tag.
    let ende: Date
    let letzterTag: String
    let breite: CGFloat
    let hoehe: CGFloat
    /// Die App prüft diese Wache nicht selbst: Die Linie ist grau.
    var ungeprueft = false
    /// Der Wunschpreis ist da: Der Preis steht schon im Titel, die Linie läuft über die ganze Breite auf das Band.
    var trifft = false
    let boden: Preisboden
    @Binding var bodenHoch: CGFloat
    var mass = Mass()

    private static let flaeche = Palette.dynamic(0xDCEEEF, 0x12343A)
    /// Zwischen Endpunkt und Beschriftung.
    private static let abstand: CGFloat = 12
    private static let punkt: CGFloat = 5

    private var innen: CGFloat { breite - 2 * Stufenbild.rand }
    private var zeigtAnfang: Bool { Stufenwahl.staende(steps).count > 1 }

    var body: some View {
        let seite: CGFloat = trifft ? 0 : seitenBreite
        let bild: CGFloat = trifft ? innen : innen - seite - Self.abstand
        VStack(alignment: .leading, spacing: 0) {
            verlauf(bild, seite)
            VStack(alignment: .leading, spacing: 0) {
                boden
                tage(bild).padding(.horizontal, Stufenbild.rand).padding(.top, 6)
            }
            .hoehe($bodenHoch)
        }
        .accessibilityHidden(true)
    }

    private func verlauf(_ bild: CGFloat, _ seite: CGFloat) -> some View {
        let schild: CGSize = zeigtAnfang ? CGSize(width: anfangBreite, height: mass.line(.griff) + mass.line(.bild)) : .zero
        let lage = Linienlage(steps, ziel: ziel, ende: ende, breite: bild, hoehe: hoehe, schild: schild)
        let farbe: Color = ungeprueft ? Palette.ghost : Palette.accent
        let schluss: CGPoint = lage.ecken.last ?? CGPoint(x: bild, y: hoehe)
        return ZStack(alignment: .topLeading) {
            lage.flaeche(hoehe).fill(ungeprueft ? Palette.hair : Self.flaeche)
            lage.linie.stroke(farbe, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            Circle().fill(farbe).frame(width: 2 * Self.punkt, height: 2 * Self.punkt)
                .offset(x: schluss.x - Self.punkt, y: schluss.y - Self.punkt)
            if zeigtAnfang { anfang.offset(x: 0, y: lage.schildY) }
            if !trifft { heute(seite).offset(x: bild + Self.abstand, y: heuteY(schluss.y)) }
        }
        .frame(width: innen, height: hoehe, alignment: .topLeading)
        .padding(.horizontal, Stufenbild.rand)
        // Der Endpunkt eines erreichten Preises liegt auf dem gelben Band.
        .zIndex(1)
    }

    // MARK: Der erste Preis

    private var anfangPreis: String { steps.first?.price.money(currency) ?? "" }
    private var anfangTag: String { steps.first.map { Preisstand.beschriftung($0.date, now: now) } ?? "" }

    private var anfangBreite: CGFloat {
        let preis: CGFloat = Typo.width(anfangPreis, mass.size(.griff), .semibold)
        let tag: CGFloat = Typo.width(anfangTag, mass.size(.bild), .regular)
        return max(preis, tag) * 1.06
    }

    private var anfang: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(anfangPreis).schrift(.griff, .semibold)
            Text(anfangTag).schrift(.bild)
        }
        .foregroundStyle(Palette.ink)
        .lineLimit(1).fixedSize()
    }

    // MARK: Der heutige Preis

    private var heutePreis: String { steps.last?.price.money(currency) ?? "" }

    /// „noch 1,90 €“. Liegt der Preis im Band oder fehlt der Wunschpreis, gibt es keinen Rest.
    private var rest: String? {
        guard let ziel, let letzter = steps.last?.price, letzter - ziel >= 0.005 else { return nil }
        return T("row.left", (letzter - ziel).money(currency))
    }

    private var seitenBreite: CGFloat {
        let preis: CGFloat = Typo.width(heutePreis, mass.size(.griff), .semibold)
        let fehlt: CGFloat = rest.map { Typo.width($0, mass.size(.bildBetrag), .semibold) } ?? 0
        return min(innen / 2, (max(preis, fehlt) * 1.06).rounded(.up))
    }

    /// Auf Höhe des Endpunkts, aber nie im gelben Band und nie über dem Bild.
    private func heuteY(_ punkt: CGFloat) -> CGFloat {
        let block: CGFloat = mass.line(.griff) + (rest == nil ? 0 : mass.line(.bildBetrag))
        return max(0, min(punkt - block / 2, hoehe - block - 4))
    }

    private func heute(_ seite: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(heutePreis).schrift(.griff, .semibold).foregroundStyle(Palette.ink)
            if let rest { Text(rest).schrift(.bildBetrag, .semibold).foregroundStyle(ungeprueft ? Palette.ink : Palette.accent) }
        }
        // Nur sehr lange Beträge in sehr großer Schrift werden etwas kleiner.
        .lineLimit(1).minimumScaleFactor(0.7)
        .frame(width: seite, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Die beiden Tage

    /// Links der Tag des ersten Preises, rechts genau unter dem Endpunkt der letzte. Ist beides derselbe Tag, steht er einmal da.
    private func tage(_ bild: CGFloat) -> some View {
        let links: CGFloat = Typo.width(anfangTag, mass.size(.bild), .regular)
        let rechts: CGFloat = Typo.width(letzterTag, mass.size(.bild), .regular)
        let einTag: Bool = steps.first.map { TextLanguage.calendar.isDate($0.date, inSameDayAs: ende) } ?? true
        // Passen beide nicht unter die Linie, nehmen sie die ganze Breite.
        let passt: Bool = (links + rechts) * 1.06 + 12 <= bild
        return HStack(spacing: 0) {
            if !einTag { Text(anfangTag) }
            Spacer(minLength: 0)
            Text(letzterTag)
        }
        .schrift(.bild)
        .foregroundStyle(Palette.muted)
        .lineLimit(1).minimumScaleFactor(0.7)
        .frame(width: passt ? bild : innen)
    }
}

/// Noch kein Preis: eine blasse Linie ohne Zahlen, wie es laufen soll, bis auf das Band.
struct LeereLinie: View {
    private static let anteile: [CGPoint] = [CGPoint(x: 0, y: 1), CGPoint(x: 0.24, y: 0.79), CGPoint(x: 0.5, y: 0.6), CGPoint(x: 0.72, y: 0.34),
                                             CGPoint(x: 0.9, y: 0.12)]

    var body: some View {
        GeometryReader { geo in
            let ecken: [CGPoint] = Self.ecken(geo.size)
            ZStack(alignment: .topLeading) {
                Path { p in
                    p.addLines([CGPoint(x: 0, y: geo.size.height)] + ecken + [CGPoint(x: geo.size.width, y: geo.size.height)])
                    p.closeSubpath()
                }
                .fill(Palette.hair)
                Path { $0.addLines(ecken) }
                    .stroke(Palette.ghost, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            }
        }
        .padding(.horizontal, Stufenbild.rand)
        .accessibilityHidden(true)
    }

    private static func ecken(_ size: CGSize) -> [CGPoint] {
        var out: [CGPoint] = []
        for anteil in anteile {
            let ort = CGPoint(x: anteil.x * size.width, y: (1 - anteil.y) * size.height)
            if let vorher = out.last { out.append(CGPoint(x: ort.x, y: vorher.y)) }
            out.append(ort)
        }
        if let letzte = out.last { out.append(CGPoint(x: size.width, y: letzte.y)) }
        return out
    }
}

/// Noch kein Preis, in der gewählten Zeichenart.
struct LeeresBild: View {
    var body: some View {
        if Preisbild.hier == .linie { LeereLinie() } else { LeereStufen() }
    }
}
