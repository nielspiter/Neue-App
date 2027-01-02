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
    /// Oberkante der Beschriftung über der ersten Stufe; `nil`, wenn dort schon eine höhere beginnt: Dann steht der Betrag beim Tag darunter.
    let schildY: CGFloat?
    /// Fehlen nur Cents, bleibt zwischen Endpunkt und gelbem Band ein Spalt zu sehen. Jede größere Höhe ist die wahre.
    static let spalt: CGFloat = 7

    /// - Parameter ende: bis zu diesem Tag stimmt der letzte Preis.
    /// - Parameter schild: Größe der Beschriftung des ersten Preises; `.zero`, wenn es keine gibt.
    init(_ steps: [StairGeometry.Step], ziel: Double?, ende: Date, breite: CGFloat, hoehe: CGFloat, schild: CGSize) {
        let preise: [Double] = steps.map(\.price)
        let stellen: [CGFloat] = steps.map { StairLine.share($0.date, of: steps, now: ende) * breite }
        let anteile: [CGFloat] = Stufenmass.hoehen(preise, ziel: ziel, platz: 1000)
        // Der erste Preis steht nie über einer Stufe, die ihm nicht gehört.
        let erste: CGFloat = anteile.first ?? 0
        let verdeckt: Bool = zip(stellen, anteile).contains { $0.0 < schild.width + 8 && $0.1 > erste }
        let zeigt: Bool = schild.height > 0 && !verdeckt
        var platz: CGFloat = Stufenmass.platz(hoehe: hoehe, schild: zeigt ? schild.height : 0, anteil: erste / 1000)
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
        schildY = zeigt ? max(0, hoehe - (hoehen.first ?? 0) - Stufenmass.darueber - schild.height) : nil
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

/// Die Treppenlinie mit dem ersten und dem heutigen Preis auf dem schmalen gelben Band des Wunschpreises. Direkt darunter die beiden Tage
/// und rechts, in derselben Spalte wie der heutige Preis, der Wunschpreis.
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
    /// Der Wunschpreis ist da: Der Preis steht schon im Titel, neben dem Endpunkt steht dann nichts.
    var trifft = false
    @Binding var bodenHoch: CGFloat
    var mass = Mass()

    /// Zwischen Endpunkt und rechter Spalte: Der Tag steht mittig unter dem Endpunkt und braucht rechts davon noch die Hälfte seiner Breite.
    private var abstand: CGFloat { max(14, tagBreite / 2 + 8) }
    private var tagBreite: CGFloat { Typo.width(letzterTag, mass.size(.bild), .regular) * 1.06 }

    private static let flaeche = Palette.dynamic(0xDCEEEF, 0x12343A)
    private static let punkt: CGFloat = 5
    /// Höhe des gelben Bands.
    static let band: CGFloat = 10

    private var innen: CGFloat { breite - 2 * Stufenbild.rand }
    private var zeigtAnfang: Bool { Stufenwahl.staende(steps).count > 1 }

    var body: some View {
        let seite: CGFloat = seitenBreite
        let bild: CGFloat = innen - seite - abstand
        let schild: CGSize = zeigtAnfang ? CGSize(width: anfangBreite, height: mass.line(.griff)) : .zero
        let lage = Linienlage(steps, ziel: ziel, ende: ende, breite: bild, hoehe: hoehe, schild: schild)
        VStack(alignment: .leading, spacing: 0) {
            verlauf(lage, bild, seite)
            VStack(alignment: .leading, spacing: 0) {
                Rectangle().fill(ziel == nil ? Palette.line : Palette.mark).frame(height: Self.band)
                ZStack(alignment: .topLeading) {
                    tage(bild, mitPreis: zeigtAnfang && lage.schildY == nil)
                    if ziel != nil { wunsch(seite).offset(x: bild + abstand) }
                }
                .frame(width: innen, alignment: .topLeading)
                .padding(.horizontal, Stufenbild.rand).padding(.top, 4)
                if ziel == nil {
                    Text(T("target.clear")).schrift(.neben).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, Stufenbild.rand).padding(.top, 4)
                }
            }
            .hoehe($bodenHoch)
        }
        .accessibilityHidden(true)
    }

    private func verlauf(_ lage: Linienlage, _ bild: CGFloat, _ seite: CGFloat) -> some View {
        let farbe: Color = ungeprueft ? Palette.ghost : Palette.accent
        let schluss: CGPoint = lage.ecken.last ?? CGPoint(x: bild, y: hoehe)
        return ZStack(alignment: .topLeading) {
            lage.flaeche(hoehe).fill(ungeprueft ? Palette.hair : Self.flaeche)
            lage.linie.stroke(farbe, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            Circle().fill(farbe).frame(width: 2 * Self.punkt, height: 2 * Self.punkt)
                .offset(x: schluss.x - Self.punkt, y: schluss.y - Self.punkt)
            if let y = lage.schildY {
                Text(anfangPreis).schrift(.griff, .semibold).foregroundStyle(Palette.ink).lineLimit(1).fixedSize().offset(x: 0, y: y)
            }
            if !trifft { heute(seite).offset(x: bild + abstand, y: heuteY(schluss.y)) }
        }
        .frame(width: innen, height: hoehe, alignment: .topLeading)
        .padding(.horizontal, Stufenbild.rand)
        // Der Endpunkt eines erreichten Preises liegt auf dem gelben Band.
        .zIndex(1)
    }

    // MARK: Der erste Preis

    private var anfangPreis: String { steps.first?.price.money(currency) ?? "" }
    private var anfangTag: String { steps.first.map { Preisstand.beschriftung($0.date, now: now) } ?? "" }

    private var anfangBreite: CGFloat { Typo.width(anfangPreis, mass.size(.griff), .semibold) * 1.06 }

    // MARK: Der heutige Preis

    private var heutePreis: String { steps.last?.price.money(currency) ?? "" }

    /// „noch 1,90 €“. Liegt der Preis im Band oder fehlt der Wunschpreis, gibt es keinen Rest.
    private var rest: String? {
        guard let ziel, let letzter = steps.last?.price, letzter - ziel >= 0.005 else { return nil }
        return T("row.left", (letzter - ziel).money(currency))
    }

    private var zielPreis: String { ziel?.money(currency) ?? "" }

    /// Die rechte Spalte ist so breit wie ihre längste Zeile, über und unter dem Band gleich.
    private var seitenBreite: CGFloat {
        var breiten: [CGFloat] = []
        if !trifft {
            breiten.append(Typo.width(heutePreis, mass.size(.griff), .semibold))
            if let rest { breiten.append(Typo.width(rest, mass.size(.bildBetrag), .semibold)) }
        }
        if ziel != nil {
            breiten.append(Typo.width(T("empty.yours"), mass.size(.bild), .regular))
            breiten.append(Typo.width(zielPreis, mass.size(.griff), .semibold))
        }
        return min(innen * 0.45, ((breiten.max() ?? 0) * 1.06).rounded(.up))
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

    /// „Ihr Preis“ und darunter der Betrag, direkt unter dem gelben Band.
    private func wunsch(_ seite: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("empty.yours")).schrift(.bild)
            Text(zielPreis).schrift(.griff, .semibold)
        }
        .foregroundStyle(Palette.ink)
        .lineLimit(1).minimumScaleFactor(0.7)
        .frame(width: seite, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Die beiden Tage

    /// Links der Tag des ersten Preises, der letzte mittig unter dem Endpunkt. Ist beides derselbe Tag, steht er einmal da. Passt der Betrag
    /// nicht über die erste Stufe, steht er links beim Tag.
    private func tage(_ bild: CGFloat, mitPreis: Bool) -> some View {
        let einTag: Bool = steps.first.map { TextLanguage.calendar.isDate($0.date, inSameDayAs: ende) } ?? true
        let links: String = [einTag ? nil : anfangTag, mitPreis ? anfangPreis : nil].compactMap { $0 }.joined(separator: "  ")
        return ZStack(alignment: .topLeading) {
            Text(links).schrift(.bild, mitPreis ? .medium : .regular)
                .lineLimit(mitPreis ? 2 : 1).minimumScaleFactor(0.7)
                .frame(width: max(0, bild - tagBreite / 2 - 8), alignment: .leading)
            Text(letzterTag).schrift(.bild)
                .lineLimit(1).fixedSize()
                .frame(width: tagBreite)
                .offset(x: bild - tagBreite / 2)
        }
        .foregroundStyle(Palette.ink)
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
