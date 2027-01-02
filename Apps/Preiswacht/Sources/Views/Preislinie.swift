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
    /// Oberkante der Beschriftung des ersten Preises, über allem, was unter ihr liegt.
    let schildY: CGFloat
    /// Unter dieser Beschriftung beginnt schon eine höhere Stufe: Sie gehörte dort scheinbar zu ihr.
    let verdeckt: Bool
    /// Lage und Höhe jeder Stufe, für die Beschriftung der höchsten.
    let stufen: [Stufenlage.Platz]
    let hoehen: [CGFloat]
    /// Fehlen nur Cents, bleibt zwischen Endpunkt und gelbem Band ein Spalt zu sehen. Jede größere Höhe ist die wahre.
    static let spalt: CGFloat = 7
    /// So weit rechts vom Strich am Anfang der Linie steht der erste Preis in der Fläche.
    static let fahne: CGFloat = 6

    /// - Parameter ende: bis zu diesem Tag stimmt der letzte Preis.
    /// - Parameter schild: Größe der Beschriftung des ersten Preises; `.zero`, wenn es keine gibt.
    /// - Parameter spitze: Höhe der Beschriftung über der höchsten Stufe; 0, wenn es keine gibt.
    init(_ steps: [StairGeometry.Step], ziel: Double?, ende: Date, breite: CGFloat, hoehe: CGFloat, schild: CGSize, spitze: CGFloat = 0) {
        let preise: [Double] = steps.map(\.price)
        let stellen: [CGFloat] = steps.map { StairLine.share($0.date, of: steps, now: ende) * breite }
        let anteile: [CGFloat] = Stufenmass.hoehen(preise, ziel: ziel, platz: 1000)
        // Steigt die Linie noch unter der Beschriftung, rückt diese mit nach oben.
        var unter: CGFloat = 0
        for (x, anteil) in zip(stellen, anteile) where x < schild.width + 8 { unter = max(unter, anteil) }
        var platz: CGFloat = Stufenmass.platz(hoehe: hoehe, schild: schild.height, anteil: unter / 1000)
        if spitze > 0 { platz = min(platz, max(0, hoehe - spitze - Stufenmass.darueber)) }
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
        verdeckt = schild.height > 0 && unter > (anteile.first ?? 0)
        self.hoehen = hoehen
        stufen = stellen.indices.map { (i: Int) -> Stufenlage.Platz in
            let bis: CGFloat = i + 1 < stellen.count ? stellen[i + 1] : breite
            return Stufenlage.Platz(x: stellen[i], breite: max(0, bis - stellen[i]))
        }
    }

    /// Platz für den ersten Preis, wenn gleich nach ihm eine höhere Stufe kommt: in der Fläche unter dem Anfang der Linie, sonst neben der
    /// ersten Stufe. `nil`, wenn er dort die Linie oder das gelbe Band berührte.
    func anfangOrt(_ text: CGSize, hoehe: CGFloat) -> CGPoint? {
        guard let erste = ecken.first, let stufe = stufen.first else { return nil }
        let daneben: CGFloat = min(erste.y - text.height / 2, hoehe - text.height - 4)
        // Fällt die Linie über der Beschriftung schon wieder, rückt diese mit nach unten.
        var oben: CGFloat = erste.y
        for (platz, hoch) in zip(stufen, hoehen) where platz.x < Self.fahne + text.width + 2 { oben = max(oben, hoehe - hoch) }
        let orte: [CGPoint] = [CGPoint(x: Self.fahne, y: oben + 5), CGPoint(x: stufe.x + stufe.breite + 6, y: daneben)]
        return orte.first { (ort: CGPoint) -> Bool in
            let rechts: CGFloat = ort.x + text.width
            guard ort.y + text.height <= hoehe - 2, let ganz = ecken.last?.x, rechts <= ganz else { return false }
            return zip(stufen, hoehen).allSatisfy { platz, hoch in
                let beruehrt: Bool = platz.x < rechts + 2 && platz.x + platz.breite > ort.x - 2
                return !beruehrt || hoehe - hoch + 4 <= ort.y
            }
        }
    }

    /// Ecke oben links der Beschriftung des höchsten Preises; `nil`, wenn er als erster oder letzter schon beschriftet ist.
    /// - Parameter belegt: die Beschriftung des ersten Preises, falls sie über der Linie steht.
    /// - Parameter rechts: zuerst rechts neben der Spitze; ganz links darüber sähe er wie der erste Preis aus.
    func spitzeOrt(_ preise: [Double], bild: CGSize, text: CGSize, belegt: CGRect?, rechts: Bool = false) -> CGPoint? {
        guard let i = Stufenspitze.stufe(preise), hoehen.indices.contains(i) else { return nil }
        if rechts {
            let ort = CGPoint(x: stufen[i].x + stufen[i].breite + 6, y: bild.height - hoehen[i])
            let unten: CGFloat = ort.y + text.height + 3
            let frei: Bool = zip(stufen, hoehen).dropFirst(i + 1).allSatisfy { platz, hoch in
                platz.x >= ort.x + text.width + 4 || bild.height - hoch >= unten
            }
            if frei, ort.x + text.width <= bild.width, unten <= bild.height { return ort }
        }
        let andere: [CGRect] = belegt.map { [$0] } ?? []
        if let ort = Stufenspitze.ort(i, hoehen: hoehen, plaetze: stufen, bild: bild, text: text, belegt: andere) { return ort }
        // Steht der erste Preis im Weg, rückt sie über der Spitze daneben.
        guard let belegt else { return nil }
        let ort = CGPoint(x: belegt.maxX + 10, y: bild.height - hoehen[i] - 4 - text.height)
        return ort.x + text.width <= bild.width && ort.y >= 0 ? ort : nil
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

/// Die Treppenlinie mit dem ersten, dem höchsten und dem heutigen Preis, darunter das gelbe Band und der letzte Tag.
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
        let spitze: CGSize = spitzeMass
        let darueber = Linienlage(steps, ziel: ziel, ende: ende, breite: bild, hoehe: hoehe, schild: schild, spitze: spitze.height)
        // Steigt der Preis gleich nach dem Anfang, stünde der erste über der höheren Stufe: Dann steht er in der Fläche am Anfang der Linie.
        let frei = Linienlage(steps, ziel: ziel, ende: ende, breite: bild, hoehe: hoehe, schild: .zero, spitze: spitze.height)
        let innenOrt: CGPoint? = darueber.verdeckt ? frei.anfangOrt(schild, hoehe: hoehe) : nil
        let lage: Linienlage = innenOrt == nil ? darueber : frei
        let anfangOrt: CGPoint = innenOrt ?? CGPoint(x: 0, y: lage.schildY)
        let belegt: CGRect? = zeigtAnfang && innenOrt == nil ? CGRect(origin: anfangOrt, size: schild) : nil
        let spitzeOrt: CGPoint? = lage.spitzeOrt(steps.map(\.price), bild: CGSize(width: bild, height: hoehe), text: spitze, belegt: belegt,
                                                 rechts: innenOrt != nil)
        let farbe: Color = ungeprueft ? Palette.ghost : Palette.accent
        let schluss: CGPoint = lage.ecken.last ?? CGPoint(x: bild, y: hoehe)
        return ZStack(alignment: .topLeading) {
            lage.flaeche(hoehe).fill(ungeprueft ? Palette.hair : Self.flaeche)
            // Steigt der Preis gleich, verbindet ein feiner Strich den Anfang der Linie mit seiner Beschriftung, darunter oder darüber.
            if darueber.verdeckt, anfangOrt.x <= Linienlage.fahne, let erste = lage.ecken.first {
                Path { p in
                    p.move(to: CGPoint(x: 0.5, y: erste.y))
                    p.addLine(to: CGPoint(x: 0.5, y: anfangOrt.y + (innenOrt == nil ? 0 : schild.height)))
                }
                .stroke(Palette.ink, lineWidth: 1)
            }
            lage.linie.stroke(farbe, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            Circle().fill(farbe).frame(width: 2 * Self.punkt, height: 2 * Self.punkt)
                .offset(x: schluss.x - Self.punkt, y: schluss.y - Self.punkt)
            if zeigtAnfang { anfang.offset(x: anfangOrt.x, y: anfangOrt.y) }
            if let spitzeOrt {
                Text(spitzePreis).schrift(.bildBetrag, .semibold).foregroundStyle(Palette.ink).lineLimit(1).fixedSize()
                    .offset(x: spitzeOrt.x, y: spitzeOrt.y)
            }
            if !trifft { heute(seite).offset(x: bild + Self.abstand, y: heuteY(schluss.y)) }
        }
        .frame(width: innen, height: hoehe, alignment: .topLeading)
        .padding(.horizontal, Stufenbild.rand)
        // Der Endpunkt eines erreichten Preises liegt auf dem gelben Band.
        .zIndex(1)
    }

    // MARK: Der erste und der höchste Preis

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

    /// Der höchste Preis, wenn er weder der erste noch der letzte ist; sonst leer.
    private var spitzePreis: String {
        let preise: [Double] = steps.map(\.price)
        return Stufenspitze.stufe(preise).map { preise[$0].money(currency) } ?? ""
    }

    private var spitzeMass: CGSize {
        let text: String = spitzePreis
        guard !text.isEmpty else { return .zero }
        return CGSize(width: Typo.width(text, mass.size(.bildBetrag), .semibold) * 1.06, height: mass.line(.bildBetrag))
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

    // MARK: Der letzte Tag

    /// Genau unter dem Endpunkt der letzte Tag. Der erste steht schon bei seinem Preis; nur wenn es bloß einen Preis gibt, steht er hier links.
    private func tage(_ bild: CGFloat) -> some View {
        let rechts: CGFloat = Typo.width(letzterTag, mass.size(.bild), .regular)
        let einTag: Bool = steps.first.map { TextLanguage.calendar.isDate($0.date, inSameDayAs: ende) } ?? true
        let zeigtErsten: Bool = !zeigtAnfang && !einTag
        let links: CGFloat = zeigtErsten ? Typo.width(anfangTag, mass.size(.bild), .regular) : 0
        // Passen beide nicht unter die Linie, nehmen sie die ganze Breite.
        let passt: Bool = (links + rechts) * 1.06 + 12 <= bild
        return HStack(spacing: 0) {
            if zeigtErsten { Text(anfangTag) }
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
