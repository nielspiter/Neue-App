import SwiftUI

/// Markenzeichen „Der Tunnel“: eine große Röhre von Rand zu Rand, in der linken Öffnung das iPhone, in der rechten das Haus.
/// Offen: gestrichelt, oben am WLAN gerissen, Punkte entweichen. Im Aufbau: Die Wand wächst in Grafit, der Riss bleibt. Verbunden: grün
/// und geschlossen. Gescheitert: abgebrochene Röhre, rotes Kreuz, gestricheltes Haus. Jeder Zustand ist auch ohne Farbe und Bewegung erkennbar.
/// Regel: Grün gibt es nur, wenn der Tunnel wirklich steht (`RoehrenArt.von`), auch nicht während des Aufbaus.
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
                TunnelBild(art: art, zu: art == .steht ? 1 : 0,
                           phase: wenigBewegung ? 0.3 : zeit.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 8) / 8,
                           bau: Self.fuellung(.verbindet), ruhig: wenigBewegung,
                           rand: wlanOffen ? HTStyle.Farbe.schlecht : HTStyle.Farbe.leise, schmal: nurHeimnetz, mitHaus: zuhauseName != nil)
            }
            // Nur das Schließen ist bewegt. Reißt der Tunnel ab, ist das Grün sofort weg.
            .animation(art == .steht && !wenigBewegung ? .easeInOut(duration: 0.9) : nil, value: art)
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
        guard art == .steht else { return T("route.a11y.off") }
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

/// Zeichnung der Röhre. `zu` läuft beim Verbinden von 0 nach 1: Das Grün wächst vom iPhone zum Haus, zuletzt klappt der Riss zu.
private struct TunnelBild: View, Animatable {
    let art: RoehrenArt
    var zu: CGFloat
    /// 0…1, läuft im Kreis: Weg der Punkte und Wachsen der Wand im Aufbau.
    let phase: Double
    /// Länge der Wand im Aufbau, wenn sich nichts bewegen soll.
    let bau: CGFloat
    let ruhig: Bool
    let rand: Color
    let schmal: Bool
    let mitHaus: Bool

    var animatableData: CGFloat {
        get { zu }
        set { zu = newValue }
    }

    var body: some View {
        Canvas { ctx, groesse in
            // Oben ist Platz für die entweichenden Punkte. Alles wächst mit der Höhe (176 pt = Maßstab 1).
            let luft: CGFloat = 26, mass = (groesse.height - luft - 3) / 147
            let mitte = luft + (groesse.height - luft) / 2 - 1
            let halb = ((groesse.height - luft) / 2 - 2) * (schmal && art == .steht ? 0.62 : 1), oeffnung = 26 * mass
            let links = oeffnung + 8, rechts = groesse.width - oeffnung - 8, laenge = rechts - links
            let loch = groesse.width / 2, riss = 24 * mass * (1 - max(0, (zu - 0.8) / 0.2))
            let oben = mitte - halb, unten = mitte + halb, fertig = art == .steht && zu > 0.99
            let farbe = art.istGruen ? HTStyle.Farbe.gut : HTStyle.Farbe.text
            let innen = art.istGruen ? HTStyle.Farbe.roehreInnen : HTStyle.Farbe.roehreBau
            let voll = StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
            let duenn = StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
            let gestrichelt = StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [8, 8])

            /// Bis hierher steht die Wand.
            let ende: CGFloat
            switch art {
            case .offen: ende = links
            case .baut: ende = links + laenge * (ruhig ? bau * 0.8 : 0.12 + 0.5 * CGFloat((phase * 3).truncatingRemainder(dividingBy: 1)))
            case .steht: ende = links + laenge * zu
            case .fehler: ende = links + laenge * 0.62
            }

            func strich(_ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat) -> Path {
                var p = Path()
                p.move(to: CGPoint(x: x1, y: y1))
                p.addLine(to: CGPoint(x: x2, y: y2))
                return p
            }
            func ellipse(_ x: CGFloat) -> Path {
                Path(ellipseIn: CGRect(x: x - oeffnung, y: oben, width: 2 * oeffnung, height: 2 * halb))
            }
            func punkt(_ x: CGFloat, _ y: CGFloat, _ farbe: Color) {
                ctx.fill(Path(ellipseIn: CGRect(x: x - 5.5, y: y - 5.5, width: 11, height: 11)), with: .color(farbe))
            }

            // Innenraum, so weit die Röhre schon reicht.
            if art == .fehler {
                var bruch = Path()
                bruch.move(to: CGPoint(x: ende, y: oben))
                bruch.addLine(to: CGPoint(x: ende - 9 * mass, y: oben + halb * 0.5))
                bruch.addLine(to: CGPoint(x: ende + 3 * mass, y: oben + halb * 0.9))
                bruch.addLine(to: CGPoint(x: ende - 11 * mass, y: oben + halb * 1.35))
                bruch.addLine(to: CGPoint(x: ende, y: unten))
                var flaeche = bruch
                flaeche.addLine(to: CGPoint(x: links, y: unten))
                flaeche.addLine(to: CGPoint(x: links, y: oben))
                flaeche.closeSubpath()
                ctx.fill(flaeche, with: .color(innen))
                ctx.stroke(bruch, with: .color(farbe), style: duenn)
            } else if ende > links + 1 {
                ctx.fill(ellipse(ende), with: .color(innen))
                ctx.fill(Path(CGRect(x: links, y: oben, width: ende - links, height: 2 * halb)), with: .color(innen))
            }
            // Noch offener Teil: gestrichelt, oben mit Riss am WLAN.
            if art != .fehler, !fertig {
                if ende < loch - riss { ctx.stroke(strich(ende, oben, loch - riss, oben), with: .color(rand), style: gestrichelt) }
                ctx.stroke(strich(max(ende, loch + riss), oben, rechts, oben), with: .color(rand), style: gestrichelt)
                ctx.stroke(strich(ende, unten, rechts, unten), with: .color(rand), style: gestrichelt)
                if riss > 2 {
                    ctx.stroke(strich(loch - riss, oben, loch - riss + 9 * mass, oben - 15 * mass), with: .color(rand), style: duenn)
                    ctx.stroke(strich(loch + riss, oben, loch + riss - 9 * mass, oben - 15 * mass), with: .color(rand), style: duenn)
                }
            }
            // Stehende Wand; über dem Riss bleibt sie offen, bis er zuklappt.
            if ende > links + 1 {
                if art == .fehler || riss < 2 || ende < loch - riss {
                    ctx.stroke(strich(links, oben, ende, oben), with: .color(farbe), style: voll)
                } else {
                    ctx.stroke(strich(links, oben, loch - riss, oben), with: .color(farbe), style: voll)
                    if ende > loch + riss { ctx.stroke(strich(loch + riss, oben, ende, oben), with: .color(farbe), style: voll) }
                }
                ctx.stroke(strich(links, unten, ende, unten), with: .color(farbe), style: voll)
            }
            // Öffnungen an beiden Enden.
            ctx.fill(ellipse(links), with: .color(HTStyle.Farbe.grund))
            ctx.stroke(ellipse(links), with: .color(art == .offen ? rand : farbe), style: art == .offen ? gestrichelt : voll)
            if art != .fehler {
                ctx.fill(ellipse(rechts), with: .color(HTStyle.Farbe.grund))
                ctx.stroke(ellipse(rechts), with: .color(fertig ? farbe : rand), style: fertig ? voll : gestrichelt)
            }

            switch art {
            case .offen:
                // Drei Punkte laufen bis zum WLAN und entweichen durch den Riss nach oben.
                for i in 0..<3 {
                    let t = (phase * 2 + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                    if t < 0.6 {
                        punkt(links + oeffnung + (loch - links - oeffnung) * CGFloat(t / 0.6), mitte, rand)
                    } else {
                        let weg = CGFloat((t - 0.6) / 0.4)
                        punkt(loch + weg * 6, mitte - weg * (mitte - 7), rand.opacity(1 - Double(weg) * 0.7))
                    }
                }
            case .baut:
                break
            case .steht where fertig:
                for i in 0..<4 {
                    let t = (phase + Double(i) / 4).truncatingRemainder(dividingBy: 1)
                    punkt(links + oeffnung + 8 + (laenge - 2 * oeffnung - 16) * CGFloat(t), mitte, HTStyle.Farbe.gut)
                }
                if schmal {
                    // Das Internet nimmt den offenen Weg daneben.
                    let y = oben - 13 * mass
                    var weg = Path()
                    weg.move(to: CGPoint(x: links, y: y))
                    weg.addLine(to: CGPoint(x: loch - 14, y: y))
                    weg.addQuadCurve(to: CGPoint(x: loch, y: y - 14), control: CGPoint(x: loch, y: y))
                    weg.addLine(to: CGPoint(x: loch, y: 4))
                    ctx.stroke(weg, with: .color(rand), style: gestrichelt)
                }
            case .steht:
                break
            case .fehler:
                let x = (ende + rechts - oeffnung) / 2, s = 11 * mass
                let kreuz = StrokeStyle(lineWidth: 4, lineCap: .round)
                ctx.stroke(strich(x - s, mitte - s, x + s, mitte + s), with: .color(HTStyle.Farbe.schlecht), style: kreuz)
                ctx.stroke(strich(x - s, mitte + s, x + s, mitte - s), with: .color(HTStyle.Farbe.schlecht), style: kreuz)
            }

            // iPhone und Haus in einem Zeichenstil: 2-pt-Linie ohne Füllung.
            let linie = StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
            let geraet = Path(roundedRect: CGRect(x: links - 12 * mass, y: mitte - 22 * mass, width: 24 * mass, height: 44 * mass), cornerRadius: 6 * mass)
            ctx.fill(geraet, with: .color(HTStyle.Farbe.grund))
            ctx.stroke(geraet, with: .color(HTStyle.Farbe.text), style: linie)
            ctx.stroke(strich(links - 3 * mass, mitte + 16 * mass, links + 3 * mass, mitte + 16 * mass), with: .color(HTStyle.Farbe.text), style: linie)
            var haus = Path()
            let teile: [[(x: CGFloat, y: CGFloat)]] = [[(-20, -1), (0, -19), (20, -1)], [(-14, -6), (-14, 19), (14, 19), (14, -6)],
                                                       [(-5, 19), (-5, 8), (5, 8), (5, 19)]]
            for teil in teile {
                haus.addLines(teil.map { p in CGPoint(x: rechts + p.x * mass, y: mitte + p.y * mass) })
            }
            // Gestrichelt: nicht erreicht oder noch nicht eingerichtet.
            ctx.stroke(haus, with: .color(mitHaus ? HTStyle.Farbe.text : HTStyle.Farbe.leise),
                       style: mitHaus && art != .fehler ? linie : StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round, dash: [5, 5]))
        }
    }
}
