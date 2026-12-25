import SwiftUI

/// Markenzeichen „Der Tunnel“: eine große Röhre, bündig mit der Überschrift, in der linken Öffnung das iPhone, in der rechten das Haus.
/// Offen: gestrichelt, oben am WLAN gerissen, Punkte entweichen. Im Aufbau: Die Wand wächst in Grafit, der Rest ist grau gestrichelt.
/// Verbunden: grün, geschlossen, und zu Hause geht das Licht an. Unterbrochen: beide Enden stehen, in der Mitte klafft eine Lücke.
/// Gescheitert: abgebrochene Röhre, rotes Kreuz, graues Haus.
/// Anmeldeseite: Die Röhre endet am WLAN an einer geschlossenen Tür, dahinter wartet der Weg nach Hause gestrichelt.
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
    /// Der Tunnel stand und antwortet gerade nicht.
    var unterbrochen = false
    /// Das WLAN verlangt zuerst eine Anmeldung.
    var anmelden = false
    /// iPhone, WLAN und Ziel unter der Röhre.
    var mitNamen = true
    var hoehe: CGFloat = 176
    @Environment(\.accessibilityReduceMotion) private var wenigBewegung
    @Environment(\.dynamicTypeSize) private var schriftGroesse

    private var art: RoehrenArt { RoehrenArt.von(zustand, fehler: fehler, unterbrochen: unterbrochen, anmelden: anmelden) }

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
            TimelineView(.animation(minimumInterval: 1 / 30, paused: wenigBewegung || art == .fehler || art == .unterbrochen || art == .tuer)) { zeit in
                bild(phase: wenigBewegung ? 0.3 : zeit.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 8) / 8)
            }
            // Bewegt sind nur Aufbau und Schließen. Reißt der Tunnel ab, ist das Grün sofort weg.
            .animation(bewegung, value: art)
            .frame(height: hoehe)
            // Bei sehr großer Schrift ohne Wörter: Der Name des WLANs steht dann direkt darunter in voller Größe.
            if mitNamen, !schriftGroesse.isAccessibilitySize {
                NamenReihe {
                    name(T("route.phone"), .leading)
                    name(ortName, .center)
                    name(zuhauseName ?? T("route.home"), .trailing)
                }
                .padding(.horizontal, HTStyle.Mass.rand)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(vorleseText)
    }

    /// Name des WLANs, sonst was es ist: „WLAN“, „Mobilfunk“, „Kabel“, „Kein Netz“.
    private var ortName: String { befund?.name ?? T(befund?.netzKey ?? "route.network") }

    private var bewegung: Animation? {
        switch art {
        case .steht: return wenigBewegung ? .easeInOut(duration: 0.3) : .linear(duration: TunnelBild.dauer)
        case .baut: return .easeOut(duration: 0.35)
        case .offen, .unterbrochen, .fehler, .tuer: return nil
        }
    }

    /// Bei „Bewegung reduzieren“ ist jeder Zustand ein eigenes Bild, das überblendet; sonst wächst dasselbe Bild weiter.
    private func bild(phase: Double) -> some View {
        ZStack {
            TunnelBild(art: art, zeit: art == .steht ? 1 : 0, riss: art == .offen ? 1 : 0, phase: phase, ruhig: wenigBewegung,
                       rand: wlanOffen ? HTStyle.Farbe.schlecht : HTStyle.Farbe.leise, schmal: nurHeimnetz, mitHaus: zuhauseName != nil)
                .id(wenigBewegung ? "\(art)" : "bewegt")
                .transition(.opacity)
        }
    }

    private var vorleseText: String {
        if art == .tuer { return T("route.a11y.door", befund?.name ?? T("route.network")) }
        guard art == .steht else { return T(art == .baut ? "start.state.connecting" : (art == .unterbrochen ? "route.a11y.lost" : "route.a11y.off")) }
        if nurHeimnetz { return T("start.sentence.homeonly", zuhauseName ?? T("route.home")) }
        return T("route.a11y.on", zuhauseName ?? T("route.home"))
    }

    /// Lange Namen brechen am Leerzeichen um, statt kleiner zu werden als die Nachbarwörter.
    private func name(_ text: String, _ seite: Alignment) -> some View {
        Text(text.nurAmLeerzeichen)
            .font(HTStyle.Schrift.herkunft)
            .foregroundStyle(HTStyle.Farbe.text)
            .lineLimit(2)
            .truncationMode(.tail)
            .multilineTextAlignment(seite == .leading ? .leading : (seite == .trailing ? .trailing : .center))
    }
}

/// Drei Wörter unter der Röhre: links unter dem iPhone, mittig unter dem WLAN, rechts unter dem Haus. Die Mitte bleibt auch bei langen Namen
/// die Mitte, und keiner reicht in den Nachbarn.
struct NamenReihe: Layout {
    static let anteile: [CGFloat] = [0.3, 0.29, 0.355]

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let breite = proposal.width ?? 335
        let hoehen = subviews.enumerated().map { $1.sizeThatFits(ProposedViewSize(width: breite * Self.anteile[min($0, 2)], height: nil)).height }
        return CGSize(width: breite, height: hoehen.max() ?? 0)
    }

    func placeSubviews(in rahmen: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let stellen: [(CGFloat, UnitPoint)] = [(rahmen.minX, .topLeading), (rahmen.midX, .top), (rahmen.maxX, .topTrailing)]
        for (i, wort) in subviews.enumerated() where i < 3 {
            wort.place(at: CGPoint(x: stellen[i].0, y: rahmen.minY), anchor: stellen[i].1,
                       proposal: ProposedViewSize(width: rahmen.width * Self.anteile[i], height: nil))
        }
    }
}

extension String {
    /// „FRITZ!Box Wien“ bricht nur am Leerzeichen, nie nach dem Ausrufezeichen und nie mitten im Wort.
    var nurAmLeerzeichen: String {
        split(separator: " ", omittingEmptySubsequences: false).map { wort in wort.map { String($0) }.joined(separator: "\u{2060}") }.joined(separator: " ")
    }
}

/// Was die Röhre zeigt.
enum RoehrenArt: Equatable, CaseIterable {
    case offen, baut, steht, unterbrochen, fehler, tuer

    /// Geschlossen und grün nur bei `.verbunden`: weder im Aufbau noch beim Trennen oder nach einem Fehler.
    static func von(_ z: TunnelZustand, fehler: Bool, unterbrochen: Bool = false, anmelden: Bool = false) -> RoehrenArt {
        switch z {
        case .verbunden: return .steht
        case .verbindet: return unterbrochen ? .unterbrochen : .baut
        case .trennt: return .offen
        case .aus, .nichtEingerichtet: return anmelden ? .tuer : (fehler ? .fehler : .offen)
        }
    }

    var istGruen: Bool { self == .steht }
}

/// Lage aller Teile der Zeichnung in pt, aus Breite und Höhe gerechnet. Getestet: Kein Zeichen und kein Punkt berührt eine Linie, und die
/// Röhre schließt links und rechts mit dem Text ab, auch auf dem kleinsten iPhone.
struct TunnelMasse {
    /// Fünf Größen: 176 pt (Unterwegs), 136 pt (Unterwegs auf dem kleinen iPhone), 112 pt (Bezahlseite), 84 pt (Unterwegs bei größter Schrift)
    /// und 68 pt (Bezahlseite auf dem kleinen iPhone). Unter 130 pt mit feineren Linien.
    let klein: Bool
    /// Halbe Breite und halbe Höhe einer Öffnung.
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
        let h = groesse.height, winzig = h < 90, mittel = h >= 130 && h < 150
        klein = h < 130
        halbBreit = winzig ? 14 : (klein ? 18 : (mittel ? 26 : 30))
        halbHoch = winzig ? 28 : (klein ? 42 : (mittel ? 55 : 75))
        let rand = HTStyle.Mass.rand + Self.strich / 2
        links = rand + halbBreit
        rechts = groesse.width - rand - halbBreit
        mitte = h - halbHoch - Self.strich / 2
        punkt = winzig ? 3.5 : (klein ? 4 : 5)
        riss = winzig ? 14 : (klein ? 16 : 24)
        kante = winzig ? 4 : (klein ? 5 : 9)
        telefon = winzig ? CGSize(width: 8, height: 15) : (klein ? CGSize(width: 11, height: 20) : (mittel ? CGSize(width: 18, height: 33) : CGSize(width: 22, height: 40)))
        haus = winzig ? 12.5 : (klein ? 18 : (mittel ? 28 : 34))
    }

    /// Geschlossene Tür mitten im Weg: linke Kante und Breite.
    var tuerBreite: CGFloat { halbBreit * 1.15 }
    var tuer: CGFloat { loch - tuerBreite / 2 }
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

/// Zeichnung der Röhre. Beim Verbinden schließt sich zuerst die undichte Stelle (`riss` 1 → 0) und die Wand steht ein Stück weit. Weiter wächst
/// sie erst, wenn der Tunnel wirklich steht: `zeit` läuft dann von 0 nach 1, in 0,9 s vom iPhone zum Haus, dann geht dort in 0,4 s das Licht an.
struct TunnelBild: View, Animatable {
    let art: RoehrenArt
    var zeit: CGFloat
    /// 1 = undichte Stelle offen, 0 = zu.
    var riss: CGFloat
    /// 0…1, läuft im Kreis: Weg der Punkte und Lauf der Striche im Aufbau.
    let phase: Double
    let ruhig: Bool
    let rand: Color
    let schmal: Bool
    let mitHaus: Bool

    static let dauer = 1.3
    /// So weit steht die Wand im Aufbau. Kein Fortschritt: Wie weit iOS ist, erfährt die App nicht.
    static let bau: CGFloat = 0.38
    /// Lücke des unterbrochenen Tunnels.
    static let luecke: CGFloat = 40

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(zeit, riss) }
        set {
            zeit = newValue.first
            riss = newValue.second
        }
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
            // Im Aufbau wandern die Striche zum Haus: Es tut sich etwas, ohne einen Fortschritt vorzugeben.
            let takt: CGFloat = m.klein ? 6 : 8, lauf = art == .baut && !ruhig ? -CGFloat(phase) * takt * 2 * 10 : 0
            let gestrichelt = StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [takt, takt], dashPhase: lauf)
            /// Wie weit die undichte Stelle offen ist. Sie schließt sich vor allem anderen.
            let spalt = max(0, 1 - (1 - riss) * 4)

            /// Bis hierher steht die Wand.
            let ende: CGFloat
            switch art {
            case .offen: ende = m.links
            case .baut: ende = m.links + laenge * Self.bau
            case .steht: ende = m.links + laenge * (Self.bau + (1 - Self.bau) * stand.zu)
            case .unterbrochen: ende = m.loch - Self.luecke / 2
            case .fehler: ende = m.links + laenge * 0.62
            case .tuer: ende = m.tuer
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

            /// Abgerissene Kante bei `x`; `seite` 1: nach rechts offen, -1: nach links.
            func bruchkante(_ x: CGFloat, _ seite: CGFloat) -> Path {
                let zacke = m.halbHoch / 7.5 * seite
                var p = Path()
                p.addLines([CGPoint(x: x, y: oben), CGPoint(x: x - 0.9 * zacke, y: oben + hoch * 0.5),
                            CGPoint(x: x + 0.3 * zacke, y: oben + hoch * 0.9), CGPoint(x: x - 1.1 * zacke, y: oben + hoch * 1.35),
                            CGPoint(x: x, y: unten)])
                return p
            }
            func stueck(von anfang: CGFloat, bis x: CGFloat, _ seite: CGFloat) {
                let kante = bruchkante(x, seite)
                var flaeche = kante
                flaeche.addLine(to: CGPoint(x: anfang, y: unten))
                flaeche.addLine(to: CGPoint(x: anfang, y: oben))
                flaeche.closeSubpath()
                ctx.fill(flaeche, with: .color(innen))
                ctx.stroke(kante, with: .color(farbe), style: duenn)
            }

            // Innenraum, so weit die Röhre schon reicht.
            if art == .fehler {
                stueck(von: m.links, bis: ende, 1)
            } else if art == .unterbrochen {
                let drueben = m.loch + Self.luecke / 2
                stueck(von: m.links, bis: ende, 1)
                stueck(von: m.rechts, bis: drueben, -1)
                ctx.stroke(strich(drueben, oben, m.rechts, oben), with: .color(farbe), style: voll)
                ctx.stroke(strich(drueben, unten, m.rechts, unten), with: .color(farbe), style: voll)
            } else if ende > m.links + 1 {
                // An der Tür endet die Röhre gerade, sonst rund.
                if art != .tuer { ctx.fill(oeffnung(ende), with: .color(innen)) }
                ctx.fill(Path(CGRect(x: m.links, y: oben, width: ende - m.links, height: 2 * hoch)), with: .color(innen))
            }
            // Noch offener Teil: gestrichelt, mit der undichten Stelle, solange nicht gebaut wird.
            if art == .offen || ((art == .baut || art == .steht) && !fertig) {
                let weit = m.riss * spalt
                if spalt > 0.01, ende < m.loch - weit {
                    ctx.stroke(strich(ende, oben, m.loch - weit, oben), with: .color(rand), style: gestrichelt)
                    ctx.stroke(strich(m.loch + weit, oben, m.rechts, oben), with: .color(rand), style: gestrichelt)
                    for seite in [CGFloat(-1), 1] {
                        ctx.stroke(strich(m.loch + seite * weit, oben, m.loch + seite * (weit - m.kante * spalt), oben - m.kante * 1.6 * spalt),
                                   with: .color(rand), style: duenn)
                    }
                } else {
                    ctx.stroke(strich(ende, oben, m.rechts, oben), with: .color(rand), style: gestrichelt)
                }
                ctx.stroke(strich(ende, unten, m.rechts, unten), with: .color(rand), style: gestrichelt)
            }
            if ende > m.links + 1 {
                ctx.stroke(strich(m.links, oben, ende, oben), with: .color(farbe), style: voll)
                ctx.stroke(strich(m.links, unten, ende, unten), with: .color(farbe), style: voll)
            }
            if art == .tuer {
                let blatt = CGRect(x: ende, y: oben, width: m.tuerBreite, height: 2 * hoch), r = m.punkt * 0.75
                ctx.stroke(Path(blatt), with: .color(farbe), style: voll)
                ctx.fill(Path(ellipseIn: CGRect(x: blatt.minX + m.tuerBreite * 0.3 - r, y: m.mitte + hoch * 0.07 - r, width: 2 * r, height: 2 * r)), with: .color(farbe))
                for y in [oben, unten] {
                    ctx.stroke(strich(blatt.maxX + takt * 1.6, y, m.rechts, y), with: .color(HTStyle.Farbe.fern), style: gestrichelt)
                }
            }
            // Öffnungen an beiden Enden.
            ctx.fill(oeffnung(m.links), with: .color(HTStyle.Farbe.grund))
            ctx.stroke(oeffnung(m.links), with: .color(art == .offen ? rand : farbe), style: art == .offen ? gestrichelt : voll)
            if art != .fehler {
                ctx.fill(oeffnung(m.rechts), with: .color(HTStyle.Farbe.grund))
                let zu = fertig || art == .unterbrochen
                ctx.stroke(oeffnung(m.rechts), with: .color(zu ? farbe : (art == .tuer ? HTStyle.Farbe.fern : rand)), style: zu ? voll : gestrichelt)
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
            case .baut, .unterbrochen, .tuer:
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
                    ctx.stroke(weg, with: .color(HTStyle.Farbe.offeneWand), style: gestrichelt)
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
