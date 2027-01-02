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

    /// Ecke oben links der Beschriftung des ersten Preises in der Fläche unter dem Anfang der Linie; `nil`, wenn sie dort nicht ganz frei steht.
    func unterDemAnfang(_ text: CGSize, hoehe: CGFloat) -> CGPoint? {
        guard let erste = ecken.first, let letzte = ecken.last else { return nil }
        let x: CGFloat = 8
        var tief: CGFloat = erste.y
        for (platz, hoch) in zip(stufen, hoehen) where platz.x < x + text.width + 6 { tief = max(tief, hoehe - hoch) }
        let y: CGFloat = tief + 6
        guard x + text.width + 6 <= letzte.x, y + text.height + 4 <= hoehe else { return nil }
        return CGPoint(x: x, y: y)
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

/// Die Treppenlinie mit dem ersten, dem höchsten und dem heutigen Preis, darunter das gelbe Band. Der erste Tag steht beim ersten Preis, der letzte
/// im Band genau unter dem Endpunkt.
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
    /// Der Wunschpreis ist da: Der Preis steht schon im Titel, die Linie läuft über die ganze Breite auf das Band. Rechts bleibt nur so viel frei,
    /// dass der Tag mittig unter dem Endpunkt steht.
    var trifft = false
    /// „Ihr Preis 75 €“ im Band; `nil` ohne Wunschpreis.
    let zielText: String?
    @Binding var bodenHoch: CGFloat
    var mass = Mass()

    private static let flaeche = Palette.dynamic(0xDCEEEF, 0x12343A)
    /// Zwischen Endpunkt und Beschriftung.
    private static let abstand: CGFloat = 12
    private static let punkt: CGFloat = 5

    private var innen: CGFloat { breite - 2 * Stufenbild.rand }
    private var zeigtAnfang: Bool { Stufenwahl.staende(steps).count > 1 }

    var body: some View {
        let tagBreit: CGFloat = Typo.width(letzterTag, mass.size(.bildBetrag), .semibold) * 1.06
        let seite: CGFloat = trifft ? 0 : seitenBreite
        let bild: CGFloat = trifft ? innen - Bandtag.einzug(tagBreit) : innen - seite - Self.abstand
        let tag = Bandtag(wort: letzterTag, breite: tagBreit, mitte: Stufenbild.rand + bild)
        VStack(alignment: .leading, spacing: 0) {
            verlauf(bild, seite)
            Preisboden(ziel: zielText, unterPunkt: tag, ganz: breite).hoehe($bodenHoch)
        }
        .accessibilityHidden(true)
    }

    private func lage(_ bild: CGFloat, schild: CGSize) -> Linienlage {
        Linienlage(steps, ziel: ziel, ende: ende, breite: bild, hoehe: hoehe, schild: schild, spitze: spitzeMass.height)
    }

    private func verlauf(_ bild: CGFloat, _ seite: CGFloat) -> some View {
        let zeilen: Bool = anfangEinzeilig(bild)
        let schild: CGSize = schildMass(einzeilig: zeilen)
        let darueber: Linienlage = self.lage(bild, schild: schild)
        // Steigt der Preis gleich nach dem Anfang, stünde der erste über der höheren Stufe: Dann steht er in der Fläche unter dem Anfang der Linie.
        // Ist dort kein Platz, bleibt er oben, und ein feiner Strich führt zum Anfang hinab.
        let ohne: Linienlage = self.lage(bild, schild: .zero)
        let drin: CGPoint? = darueber.verdeckt ? ohne.unterDemAnfang(schild, hoehe: hoehe) : nil
        let lage: Linienlage = drin == nil ? darueber : ohne
        let steht: Bool = schild.height > 0 && drin == nil
        let strich: CGFloat = steht && darueber.verdeckt ? max(0, (lage.ecken.first?.y ?? 0) - lage.schildY - schild.height) : 0
        let belegt: CGRect? = steht ? CGRect(origin: CGPoint(x: 0, y: lage.schildY), size: schild) : nil
        let spitzeOrt: CGPoint? = lage.spitzeOrt(steps.map(\.price), bild: CGSize(width: bild, height: hoehe), text: spitzeMass, belegt: belegt,
                                                 rechts: drin != nil)
        let farbe: Color = ungeprueft ? Palette.ghost : Palette.accent
        let schluss: CGPoint = lage.ecken.last ?? CGPoint(x: bild, y: hoehe)
        return ZStack(alignment: .topLeading) {
            lage.flaeche(hoehe).fill(ungeprueft ? Palette.hair : Self.flaeche)
            lage.linie.stroke(farbe, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            Circle().fill(farbe).frame(width: 2 * Self.punkt, height: 2 * Self.punkt)
                .offset(x: schluss.x - Self.punkt, y: schluss.y - Self.punkt)
            if strich > 0 { Rectangle().fill(Palette.ghost).frame(width: 1, height: strich).offset(x: 0, y: lage.schildY + schild.height) }
            if steht { anfang(einzeilig: zeilen).offset(x: 0, y: lage.schildY) }
            if let drin { anfang(einzeilig: zeilen).offset(x: drin.x, y: drin.y) }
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

    /// Leer, wenn es nur einen Preis gab: Er steht schon am Ende der Linie.
    private var anfangPreis: String { zeigtAnfang ? steps.first?.price.money(currency) ?? "" : "" }

    /// Leer, wenn die ganze Linie an einem Tag liegt: Der steht schon unter dem Endpunkt.
    private var anfangTag: String {
        guard let erster = steps.first, !TextLanguage.calendar.isDate(erster.date, inSameDayAs: ende) else { return "" }
        return Preisstand.beschriftung(erster.date, now: now)
    }

    private var anfangPreisBreit: CGFloat { Typo.width(anfangPreis, mass.size(.griff), .semibold) * 1.06 }
    private var anfangTagBreit: CGFloat { Typo.width(anfangTag, mass.size(.bildBetrag), .regular) * 1.06 }
    private static let anfangLuft: CGFloat = 6

    /// „93,90 € 18. Nov.“ in einer Zeile, sonst untereinander.
    private func anfangEinzeilig(_ bild: CGFloat) -> Bool { anfangPreisBreit + Self.anfangLuft + anfangTagBreit <= bild - 14 }

    private func schildMass(einzeilig: Bool) -> CGSize {
        let preis: CGFloat = anfangPreis.isEmpty ? 0 : mass.line(.griff)
        let tag: CGFloat = anfangTag.isEmpty ? 0 : mass.line(.bildBetrag)
        if einzeilig {
            let luft: CGFloat = preis > 0 && tag > 0 ? Self.anfangLuft : 0
            return CGSize(width: anfangPreisBreit + luft + anfangTagBreit, height: max(preis, tag))
        }
        return CGSize(width: max(anfangPreisBreit, anfangTagBreit), height: preis + tag)
    }

    private func anfang(einzeilig: Bool) -> some View {
        let form: AnyLayout = einzeilig ? AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Self.anfangLuft))
            : AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
        return form {
            if !anfangPreis.isEmpty { Text(anfangPreis).schrift(.griff, .semibold) }
            if !anfangTag.isEmpty { Text(anfangTag).schrift(.bildBetrag) }
        }
        .foregroundStyle(Palette.ink).lineLimit(1).fixedSize()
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
}

/// Der letzte Tag im gelben Band, mittig unter dem Endpunkt der Linie.
struct Bandtag: Equatable {
    let wort: String
    let breite: CGFloat
    /// Waagerechte Stelle des Endpunkts, vom Bildrand gemessen.
    let mitte: CGFloat
    /// So nah darf der Tag an den Bildrand.
    static let rand: CGFloat = 12
    static let luft: CGFloat = 12
    /// Linker und rechter Rand des Bilds, wie `Stufenbild.rand`.
    static let seite: CGFloat = 20

    /// So weit rückt ein Endpunkt am rechten Rand nach innen, damit der Tag mittig unter ihm steht.
    static func einzug(_ breite: CGFloat) -> CGFloat { max(0, breite / 2 + rand - seite) }

    func links(_ ganz: CGFloat) -> CGFloat { max(Self.rand, min(mitte - breite / 2, ganz - Self.rand - breite)) }

    /// Passt der Wunschpreis links daneben? Sonst steht er in einer eigenen Zeile darunter.
    func nebenWunsch(_ wunsch: CGFloat, ganz: CGFloat) -> Bool { Self.seite + wunsch + Self.luft <= links(ganz) }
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
