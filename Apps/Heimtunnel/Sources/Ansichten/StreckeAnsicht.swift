import SwiftUI

/// Markenzeichen „Der Tunnel“: eine große Röhre, bündig mit der Überschrift, in der linken Öffnung das iPhone, in der rechten das Haus.
/// Offen: gestrichelt, oben am WLAN gerissen, Punkte entweichen. Im Aufbau: Die Wand wächst in Grafit, der Rest ist grau gestrichelt.
/// Verbunden: grün, geschlossen, und zu Hause geht das Licht an. Gescheitert: abgebrochene Röhre, rotes Kreuz, graues Haus.
/// Jeder Zustand ist auch ohne Farbe und Bewegung erkennbar. Alle Maße kommen aus `TunnelMasse`, nichts ist nach Augenmaß gesetzt.
/// Regel: Grün und Licht gibt es nur, wenn der Tunnel wirklich steht (`RoehrenArt.von`), auch nicht während des Aufbaus.
struct StreckeAnsicht: View {
    let zustand: TunnelZustand
    let befund: WLANBefund?
    let zuhauseName: String?
    /// Nur das Heimnetz läuft durch den Tunnel, das Internet direkt: schmale Röhre und daneben der offene Weg.
    var nurHeimnetz = false
    /// Der letzte Versuch ist gescheitert.
    var fehler = false
    var hoehe: CGFloat = 176
    @Environment(\.accessibilityReduceMotion) private var wenigBewegung
    @Environment(\.dynamicTypeSize) private var schriftGroesse

    private var art: RoehrenArt { RoehrenArt.von(zustand, fehler: fehler) }

    private var wlanOffen: Bool {
        guard let b = befund else { return false }
        return b.sicherheit == .offen || b.sicherheit == .wep
    }

    /// Wie weit die Röhre gebaut ist (0 = gar nicht, 1 = bis nach Hause). Sagt nichts über Schutz: Der hängt nur an `RoehrenArt.steht`.
    static func fuellung(_ z: TunnelZustand) -> CGFloat {
        switch z {
        case .verbunden: return 1
        case .verbindet: return 0.5
        case .aus, .nichtEingerichtet, .trennt: return 0
        }
    }

    var body: some View {
        VStack(spacing: 8) {
            TimelineView(.animation(minimumInterval: 1 / 30, paused: wenigBewegung || art == .fehler)) { zeit in
                TunnelBild(art: art, zeit: art == .steht ? 1 : 0,
                           phase: wenigBewegung ? 0.3 : zeit.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 8) / 8,
                           bau: Self.fuellung(.verbindet), ruhig: wenigBewegung,
                           rand: art == .offen ? (wlanOffen ? HTStyle.Farbe.schlecht : HTStyle.Farbe.leise) : HTStyle.Farbe.offeneWand, schmal: nurHeimnetz, mitHaus: zuhauseName != nil)
            }
            // Nur das Schließen ist bewegt. Reißt der Tunnel ab, ist das Grün sofort weg.
            .animation(art == .steht && !wenigBewegung ? .linear(duration: TunnelBild.dauer) : nil, value: art)
            .frame(height: hoehe)
            // Bei sehr großer Schrift ohne Wörter: Der Name des WLANs steht dann direkt darunter in voller Größe.
            if !schriftGroesse.isAccessibilitySize {
                HStack(alignment: .top, spacing: 6) {
                    name(T("route.phone"), .leading)
                    name(befund?.name ?? T("route.network"), .center)
                    name(zuhauseName ?? T("route.home"), .trailing)
                }
                .padding(.horizontal, HTStyle.Mass.rand)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(vorleseText)
    }

    private var vorleseText: String {
        guard art == .steht else { return T(art == .baut ? "start.state.connecting" : "route.a11y.off") }
        if nurHeimnetz { return T("start.sentence.homeonly", zuhauseName ?? T("route.home")) }
        return T("route.a11y.on", zuhauseName ?? T("route.home"))
    }

    /// Lange Namen brechen um, statt kleiner zu werden als die Nachbarwörter.
    private func name(_ text: String, _ seite: Alignment) -> some View {
        Text(text)
            .font(HTStyle.Schrift.herkunft)
            .foregroundStyle(HTStyle.Farbe.text)
            .lineLimit(2)
            .truncationMode(.tail)
            .multilineTextAlignment(seite == .leading ? .leading : (seite == .trailing ? .trailing : .center))
            .frame(maxWidth: .infinity, alignment: seite)
    }
}

/// Was die Röhre zeigt.
enum RoehrenArt: Equatable, CaseIterable {
    case offen, baut, steht, fehler

    /// Geschlossen und grün nur bei `.verbunden`: weder im Aufbau noch beim Trennen oder nach einem Fehler.
    static func von(_ z: TunnelZustand, fehler: Bool) -> RoehrenArt {
        switch z {
        case .verbunden: return .steht
        case .verbindet: return .baut
        case .trennt: return .offen
        case .aus, .nichtEingerichtet: return fehler ? .fehler : .offen
        }
    }

    var istGruen: Bool { self == .steht }
}

/// Lage aller Teile der Zeichnung in pt, aus Breite und Höhe gerechnet. Getestet: Kein Zeichen und kein Punkt berührt eine Linie, und die
/// Röhre schließt links und rechts mit dem Text ab, auch auf dem kleinsten iPhone.
struct TunnelMasse {
    /// Unter 150 pt Höhe gilt die kleine Ausführung (Bezahlseite).
    let klein: Bool
    /// Halbe Breite und halbe Höhe einer Öffnung (groß 60 × 150, klein 36 × 84).
    let halbBreit: CGFloat
    let halbHoch: CGFloat
    /// Mitte der linken und rechten Öffnung und ihre Höhe im Bild.
    let links: CGFloat
    let rechts: CGFloat
    let mitte: CGFloat
    let punkt: CGFloat
    /// Halbe Lücke im Dach, durch die ohne Tunnel alles entweicht, und wie weit die gerissenen Kanten hineinragen.
    let riss: CGFloat
    let kante: CGFloat
    /// iPhone und Haus.
    let telefon: CGSize
    let haus: CGFloat

    static let strich: CGFloat = 3

    init(_ groesse: CGSize) {
        klein = groesse.height < 150
        halbBreit = klein ? 18 : 30
        halbHoch = klein ? 42 : 75
        let rand = HTStyle.Mass.rand + Self.strich / 2
        links = rand + halbBreit
        rechts = groesse.width - rand - halbBreit
        mitte = groesse.height - halbHoch - Self.strich / 2
        punkt = klein ? 4 : 5
        riss = klein ? 16 : 24
        kante = klein ? 5 : 9
        telefon = klein ? CGSize(width: 11, height: 20) : CGSize(width: 22, height: 40)
        haus = klein ? 18 : 34
    }

    var oben: CGFloat { mitte - halbHoch }
    var unten: CGFloat { mitte + halbHoch }
    /// Mitte des Risses.
    var loch: CGFloat { (links + rechts) / 2 }
    /// Mitte des ersten und letzten Punkts: 12 pt Luft zu jeder Öffnung.
    var ersterPunkt: CGFloat { links + halbBreit + 12 + punkt }
    var letzterPunkt: CGFloat { rechts - halbBreit - 12 - punkt }

    /// Abstand einer Stelle zur Linie der Öffnung um `x` (innen positiv), waagrecht gemessen.
    func luft(x: CGFloat, y: CGFloat, um oeffnung: CGFloat) -> CGFloat {
        let anteil = min(1, abs(y - mitte) / halbHoch)
        return halbBreit * (1 - anteil * anteil).squareRoot() - abs(x - oeffnung) - Self.strich / 2
    }
}

/// Das Haus der App: Dach, Wände und ein Fenster. Licht brennt nur, wenn der Tunnel dorthin steht. Kantenlänge 34 Einheiten.
enum HausForm {
    /// Umriss und Fenster, mittig um `mitte`, `breite` pt breit (Dachüberstand eingerechnet).
    static func umriss(_ mitte: CGPoint, breite: CGFloat) -> Path {
        let s = breite / 34
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: mitte.x + x * s, y: mitte.y + y * s) }
        var haus = Path()
        haus.addLines([p(-16, -1), p(0, -16), p(16, -1)])
        haus.addLines([p(-12, -4), p(-12, 16), p(12, 16), p(12, -4)])
        return haus
    }

    static func fenster(_ mitte: CGPoint, breite: CGFloat) -> CGRect {
        let s = breite / 34
        return CGRect(x: mitte.x - 5.5 * s, y: mitte.y - 1 * s, width: 11 * s, height: 11 * s)
    }

    static func zeichnen(_ ctx: GraphicsContext, mitte: CGPoint, breite: CGFloat, linie: CGFloat, farbe: Color, licht: CGFloat) {
        let stil = StrokeStyle(lineWidth: linie, lineCap: .round, lineJoin: .round)
        ctx.stroke(umriss(mitte, breite: breite), with: .color(farbe), style: stil)
        let glas = fenster(mitte, breite: breite), scheibe = Path(roundedRect: glas, cornerRadius: glas.width * 0.12)
        if licht > 0 { ctx.fill(scheibe, with: .color(HTStyle.Farbe.licht.opacity(licht))) }
        ctx.stroke(scheibe, with: .color(farbe), style: StrokeStyle(lineWidth: linie * 0.8, lineJoin: .round))
    }
}

/// Dasselbe Haus klein in Listen, mit Licht nur bei bestehender Verbindung.
struct HausBild: View {
    let licht: Bool
    var groesse: CGFloat = 28

    var body: some View {
        Canvas { ctx, platz in
            HausForm.zeichnen(ctx, mitte: CGPoint(x: platz.width / 2, y: platz.height / 2), breite: groesse, linie: 1.8,
                              farbe: HTStyle.Farbe.text, licht: licht ? 1 : 0)
        }
        .frame(width: groesse + 2, height: groesse + 2)
        .accessibilityHidden(true)
    }
}

/// Zeichnung der Röhre. `zeit` läuft beim Verbinden von 0 nach 1: Erst wächst das Grün in 0,9 s vom iPhone zum Haus, dann geht dort in
/// 0,4 s das Licht an.
struct TunnelBild: View, Animatable {
    let art: RoehrenArt
    var zeit: CGFloat
    /// 0…1, läuft im Kreis: Weg der Punkte und Wachsen der Wand im Aufbau.
    let phase: Double
    /// Länge der Wand im Aufbau, wenn sich nichts bewegen soll.
    let bau: CGFloat
    let ruhig: Bool
    let rand: Color
    let schmal: Bool
    let mitHaus: Bool

    static let dauer = 1.3

    var animatableData: CGFloat {
        get { zeit }
        set { zeit = newValue }
    }

    /// Wie weit das Grün ist und wie hell das Licht, zu jedem Zeitpunkt der Bewegung.
    static func stand(_ zeit: CGFloat) -> (zu: CGFloat, licht: CGFloat) {
        let sekunden = zeit * CGFloat(dauer)
        let t = min(1, max(0, sekunden / 0.9))
        return (zu: t * t * (3 - 2 * t), licht: min(1, max(0, (sekunden - 0.9) / 0.4)))
    }

    var body: some View {
        Canvas { ctx, groesse in
            let m = TunnelMasse(groesse), stand = Self.stand(zeit), fertig = art == .steht && stand.zu > 0.99
            // „Nur Heimnetz“: niedrigere Röhre, daneben der offene Weg des Internets.
            let hoch = m.halbHoch * (schmal && art == .steht ? 0.62 : 1), oben = m.mitte - hoch, unten = m.mitte + hoch
            let laenge = m.rechts - m.links
            let farbe = art.istGruen ? HTStyle.Farbe.gut : HTStyle.Farbe.text
            let innen = art.istGruen ? HTStyle.Farbe.roehreInnen : HTStyle.Farbe.roehreBau
            let voll = StrokeStyle(lineWidth: TunnelMasse.strich, lineCap: .round, lineJoin: .round)
            let duenn = StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
            let gestrichelt = StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: m.klein ? [6, 6] : [8, 8])

            /// Bis hierher steht die Wand.
            let ende: CGFloat
            switch art {
            case .offen: ende = m.links
            case .baut: ende = m.links + laenge * (ruhig ? bau * 0.8 : 0.12 + 0.5 * CGFloat((phase * 3).truncatingRemainder(dividingBy: 1)))
            case .steht: ende = m.links + laenge * stand.zu
            case .fehler: ende = m.links + laenge * 0.62
            }

            func strich(_ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat) -> Path {
                var p = Path()
                p.move(to: CGPoint(x: x1, y: y1))
                p.addLine(to: CGPoint(x: x2, y: y2))
                return p
            }
            func oeffnung(_ x: CGFloat) -> Path {
                Path(ellipseIn: CGRect(x: x - m.halbBreit, y: oben, width: 2 * m.halbBreit, height: 2 * hoch))
            }
            func punkt(_ x: CGFloat, _ y: CGFloat, _ farbe: Color) {
                ctx.fill(Path(ellipseIn: CGRect(x: x - m.punkt, y: y - m.punkt, width: 2 * m.punkt, height: 2 * m.punkt)), with: .color(farbe))
            }

            // Innenraum, so weit die Röhre schon reicht.
            if art == .fehler {
                let zacke = m.halbHoch / 7.5
                var bruch = Path()
                bruch.addLines([CGPoint(x: ende, y: oben), CGPoint(x: ende - 0.9 * zacke, y: oben + hoch * 0.5),
                                CGPoint(x: ende + 0.3 * zacke, y: oben + hoch * 0.9), CGPoint(x: ende - 1.1 * zacke, y: oben + hoch * 1.35),
                                CGPoint(x: ende, y: unten)])
                var flaeche = bruch
                flaeche.addLine(to: CGPoint(x: m.links, y: unten))
                flaeche.addLine(to: CGPoint(x: m.links, y: oben))
                flaeche.closeSubpath()
                ctx.fill(flaeche, with: .color(innen))
                ctx.stroke(bruch, with: .color(farbe), style: duenn)
            } else if ende > m.links + 1 {
                ctx.fill(oeffnung(ende), with: .color(innen))
                ctx.fill(Path(CGRect(x: m.links, y: oben, width: ende - m.links, height: 2 * hoch)), with: .color(innen))
            }
            // Noch offener Teil: gestrichelt. Gerissen ist er nur ohne Tunnel, nicht mehr, sobald gebaut wird.
            if art == .offen {
                ctx.stroke(strich(m.links, oben, m.loch - m.riss, oben), with: .color(rand), style: gestrichelt)
                ctx.stroke(strich(m.loch + m.riss, oben, m.rechts, oben), with: .color(rand), style: gestrichelt)
                ctx.stroke(strich(m.links, unten, m.rechts, unten), with: .color(rand), style: gestrichelt)
                for seite in [CGFloat(-1), 1] {
                    ctx.stroke(strich(m.loch + seite * m.riss, oben, m.loch + seite * (m.riss - m.kante), oben - m.kante * 1.6), with: .color(rand), style: duenn)
                }
            } else if art != .fehler, !fertig {
                ctx.stroke(strich(ende, oben, m.rechts, oben), with: .color(rand), style: gestrichelt)
                ctx.stroke(strich(ende, unten, m.rechts, unten), with: .color(rand), style: gestrichelt)
            }
            if ende > m.links + 1 {
                ctx.stroke(strich(m.links, oben, ende, oben), with: .color(farbe), style: voll)
                ctx.stroke(strich(m.links, unten, ende, unten), with: .color(farbe), style: voll)
            }
            // Öffnungen an beiden Enden.
            ctx.fill(oeffnung(m.links), with: .color(HTStyle.Farbe.grund))
            ctx.stroke(oeffnung(m.links), with: .color(art == .offen ? rand : farbe), style: art == .offen ? gestrichelt : voll)
            if art != .fehler {
                ctx.fill(oeffnung(m.rechts), with: .color(HTStyle.Farbe.grund))
                ctx.stroke(oeffnung(m.rechts), with: .color(fertig ? farbe : rand), style: fertig ? voll : gestrichelt)
            }

            switch art {
            case .offen:
                // Drei Punkte laufen bis zum WLAN und entweichen genau durch die Mitte des Risses nach oben.
                for i in 0..<3 {
                    let t = (phase * 2 + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                    if t < 0.6 {
                        punkt(m.ersterPunkt + (m.loch - m.ersterPunkt) * CGFloat(t / 0.6), m.mitte, rand)
                    } else {
                        let weg = CGFloat((t - 0.6) / 0.4)
                        punkt(m.loch, m.mitte - weg * (m.mitte - m.punkt - 1), rand.opacity(1 - Double(weg) * 0.7))
                    }
                }
            case .baut:
                break
            case .steht where fertig:
                for i in 0..<4 {
                    let t = (phase + Double(i) / 4).truncatingRemainder(dividingBy: 1)
                    punkt(m.ersterPunkt + (m.letzterPunkt - m.ersterPunkt) * CGFloat(t), m.mitte, HTStyle.Farbe.gut)
                }
                if schmal {
                    // Das Internet nimmt den offenen Weg daneben.
                    let y = oben - 13
                    var weg = Path()
                    weg.move(to: CGPoint(x: m.links, y: y))
                    weg.addLine(to: CGPoint(x: m.loch - 14, y: y))
                    weg.addQuadCurve(to: CGPoint(x: m.loch, y: y - 14), control: CGPoint(x: m.loch, y: y))
                    weg.addLine(to: CGPoint(x: m.loch, y: 4))
                    ctx.stroke(weg, with: .color(rand), style: gestrichelt)
                }
            case .steht:
                break
            case .fehler:
                let x = (ende + m.rechts - m.haus / 2) / 2, s: CGFloat = m.klein ? 6 : 11
                let kreuz = StrokeStyle(lineWidth: m.klein ? 3 : 4, lineCap: .round)
                ctx.stroke(strich(x - s, m.mitte - s, x + s, m.mitte + s), with: .color(HTStyle.Farbe.schlecht), style: kreuz)
                ctx.stroke(strich(x - s, m.mitte + s, x + s, m.mitte - s), with: .color(HTStyle.Farbe.schlecht), style: kreuz)
            }

            // iPhone und Haus in einem Zeichenstil: 2-pt-Linie, mittig in ihrer Öffnung.
            let linie: CGFloat = m.klein ? 1.5 : 2, t = m.telefon
            let geraet = Path(roundedRect: CGRect(x: m.links - t.width / 2, y: m.mitte - t.height / 2, width: t.width, height: t.height), cornerRadius: t.width / 4)
            ctx.stroke(geraet, with: .color(HTStyle.Farbe.text), lineWidth: linie)
            ctx.stroke(strich(m.links - t.width * 0.14, m.mitte + t.height * 0.35, m.links + t.width * 0.14, m.mitte + t.height * 0.35),
                       with: .color(HTStyle.Farbe.text), style: StrokeStyle(lineWidth: linie, lineCap: .round))
            // Grau: nicht erreicht oder noch nicht eingerichtet.
            HausForm.zeichnen(ctx, mitte: CGPoint(x: m.rechts, y: m.mitte), breite: m.haus, linie: linie,
                              farbe: mitHaus && art != .fehler ? HTStyle.Farbe.text : HTStyle.Farbe.fern, licht: art == .steht ? stand.licht : 0)
        }
    }
}
