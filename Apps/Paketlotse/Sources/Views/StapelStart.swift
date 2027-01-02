import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung des Starts (`LookVariant.bold`): ein echtes, großes Paket, darunter flache. Reihenfolge und Worte: `Stapel.swift`.

/// Farben eines Pakets im Stapel: oben kräftig, die Abholung heller, alles Weitere blass.
struct StapelFarbe {
    let vorn: Color
    let deckel: Color
    let seite: Color

    static let oben = StapelFarbe(vorn: Palette.dynamic(0x86AFF8, 0x2F56A6), deckel: Palette.dynamic(0xA9C8FC, 0x4A72C4), seite: Palette.dynamic(0x6E9AEA, 0x24468A))
    static let abholung = StapelFarbe(vorn: Palette.dynamic(0xB9D1FB, 0x24427F), deckel: Palette.dynamic(0xD3E2FD, 0x34569B), seite: Palette.dynamic(0x9DBBF1, 0x1B3365))
    static let zeile = StapelFarbe(vorn: Palette.dynamic(0xDCE8FC, 0x1A2D54), deckel: Palette.dynamic(0xEDF3FE, 0x27407A), seite: Palette.dynamic(0xC6D8F6, 0x142342))

    /// Nebentext auf allen drei Blautönen.
    static let neben = Palette.dynamic(0x33415C, 0xC9D6EC)
}

/// Maße des Stapels. Alle Pakete haben dieselbe Breite und Tiefe: eine Kante, ein Stapel.
@MainActor
struct StapelMass {
    let gross: Bool
    let niedrig: Bool

    init(_ stufe: DynamicTypeSize) {
        gross = stufe.isAccessibilitySize
        niedrig = Mass.niedrig
    }

    /// Breite der Seitenfläche rechts und Höhe des Deckels. Bei sehr großer Schrift gehört der Platz dem Text.
    var tiefe: CGFloat { gross ? 14 : niedrig ? 24 : 38 }
    var deckel: CGFloat { gross ? 18 : niedrig ? 32 : 50 }
    /// Text aller Pakete beginnt an derselben Linie.
    var rand: CGFloat { gross || niedrig ? 14 : 20 }
    /// Breite für Text und Knopf.
    var inhalt: CGFloat { Mass.textBreite - tiefe - 2 * rand }

    var zeile: CGFloat { niedrig ? 56 : 68 }
    var abholung: CGFloat { niedrig ? 70 : 92 }
    var knopf: CGFloat { niedrig ? 48 : 54 }
    /// Schichten unter dem großen Paket, die ohne Rollen noch Platz haben.
    var plaetze: Int { niedrig ? 3 : 4 }

    /// Mindesthöhe des großen Pakets: gerade so viel, dass unter dem Klebeband kein leeres Feld bleibt. Ab drei Schichten darunter entscheidet
    /// allein der Inhalt.
    func vorn(mitKnopf: Bool, darunter: Int) -> CGFloat {
        guard !gross else { return 0 }
        let voll: CGFloat = niedrig ? 196 : 244
        let ohneKnopf: CGFloat = mitKnopf ? 0 : knopf + 16
        return max(0, voll - ohneKnopf - zeile * CGFloat(max(0, darunter - 2)))
    }

    var bandBreite: CGFloat { gross ? 44 : niedrig ? 52 : 62 }

    /// So weit hängt das Klebeband vorn herunter.
    func bandHoch(kurz: Bool) -> CGFloat {
        if gross { return 20 }
        return kurz ? (niedrig ? 28 : 42) : (niedrig ? 34 : 52)
    }
}

/// Vorderseite, Deckel oder rechte Seite eines Pakets. Deckel und Seite ragen nach oben über den Rahmen hinaus.
private struct PaketFlaeche: Shape {
    enum Teil { case vorn, deckel, seite }

    let teil: Teil
    let tiefe: CGFloat
    let hoch: CGFloat

    func path(in r: CGRect) -> Path {
        let kante: CGFloat = r.maxX - tiefe
        var p = Path()
        switch teil {
        case .vorn:
            p.addRect(CGRect(x: r.minX, y: r.minY, width: r.width - tiefe, height: r.height))
        case .deckel:
            p.move(to: CGPoint(x: r.minX, y: r.minY))
            p.addLine(to: CGPoint(x: r.minX + tiefe, y: r.minY - hoch))
            p.addLine(to: CGPoint(x: r.maxX, y: r.minY - hoch))
            p.addLine(to: CGPoint(x: kante, y: r.minY))
            p.closeSubpath()
        case .seite:
            p.move(to: CGPoint(x: kante, y: r.minY))
            p.addLine(to: CGPoint(x: r.maxX, y: r.minY - hoch))
            p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - hoch))
            p.addLine(to: CGPoint(x: kante, y: r.maxY))
            p.closeSubpath()
        }
        return p
    }
}

/// Klebeband über Deckel und Vorderseite, unten abgerissen.
private struct PaketBand: Shape {
    enum Teil { case deckel, vorn }

    let teil: Teil
    let tiefe: CGFloat
    let hoch: CGFloat
    let breite: CGFloat
    let lang: CGFloat

    func path(in r: CGRect) -> Path {
        let links: CGFloat = r.minX + (r.width - tiefe - breite) / 2
        let rechts: CGFloat = links + breite
        var p = Path()
        p.move(to: CGPoint(x: links, y: r.minY))
        switch teil {
        case .deckel:
            p.addLine(to: CGPoint(x: links + tiefe, y: r.minY - hoch))
            p.addLine(to: CGPoint(x: rechts + tiefe, y: r.minY - hoch))
            p.addLine(to: CGPoint(x: rechts, y: r.minY))
        case .vorn:
            p.addLine(to: CGPoint(x: rechts, y: r.minY))
            let zacken = 8
            for i in 0...zacken {
                let x: CGFloat = rechts - breite * CGFloat(i) / CGFloat(zacken)
                let kerbe: CGFloat = i.isMultiple(of: 2) ? 0 : 6
                p.addLine(to: CGPoint(x: x, y: r.minY + lang - kerbe))
            }
        }
        p.closeSubpath()
        return p
    }
}

private struct PaketGrund: View {
    let farbe: StapelFarbe
    let mass: StapelMass
    /// So weit hängt das Klebeband vorn herunter. `nil`: keins, dann ist das Paket flach oder leer.
    var band: CGFloat? = nil

    var body: some View {
        let tiefe = mass.tiefe, hoch = mass.deckel
        ZStack(alignment: .bottomLeading) {
            PaketFlaeche(teil: .deckel, tiefe: tiefe, hoch: hoch).fill(farbe.deckel)
            PaketFlaeche(teil: .seite, tiefe: tiefe, hoch: hoch).fill(farbe.seite)
            PaketFlaeche(teil: .vorn, tiefe: tiefe, hoch: hoch).fill(farbe.vorn)
            if let band {
                PaketBand(teil: .deckel, tiefe: tiefe, hoch: hoch, breite: mass.bandBreite, lang: band).fill(Self.bandDeckel)
                PaketBand(teil: .vorn, tiefe: tiefe, hoch: hoch, breite: mass.bandBreite, lang: band).fill(Palette.band)
            }
            Rectangle().fill(Palette.grund).frame(height: 1.5).padding(.trailing, tiefe)
        }
        .accessibilityHidden(true)
    }

    /// Auf dem Deckel fällt Licht auf das Band.
    private static let bandDeckel = Palette.dynamic(0xFF8468, 0xFF8468)
}

/// Hauptknopf auf dem obersten Paket, auf dem kleinen iPhone flacher.
private struct StapelKnopfStil: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { Flaeche(configuration: configuration) }

    private struct Flaeche: View {
        let configuration: ButtonStyleConfiguration
        @Environment(\.dynamicTypeSize) private var stufe

        var body: some View {
            configuration.label
                .schrift(.knopf)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20).padding(.vertical, 6)
                .frame(maxWidth: .infinity, minHeight: StapelMass(stufe).knopf)
                .foregroundStyle(Palette.grund)
                .background(Palette.text, in: RoundedRectangle(cornerRadius: StapelMass(stufe).knopf / 2, style: .circular))
                .opacity(configuration.isPressed ? 0.8 : 1)
                .contentShape(Rectangle())
        }
    }
}

/// Überschrift und Stapel, in jeder Schriftgröße. Ohne offene Sendung ein leeres Paket mit dem Weg zur ersten.
struct StapelStart: View {
    /// Alle offenen Sendungen.
    let offen: [Shipment]
    /// So weit ist das Klebeband der obersten Abholung abgerissen.
    var riss: CGFloat = 0
    let angekommen: (Shipment) -> Void
    let abgeholt: (Shipment) -> Void
    let anlegen: () -> Void
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var stufe
    @Environment(\.openURL) private var openURL

    private var mass: StapelMass { StapelMass(stufe) }

    var body: some View {
        let pakete = Stapel.pakete(offen, plaetze: mass.plaetze, now: nav.heute)
        let titel = StapelTitel(StartInhalt.make(open: offen, now: nav.heute).kopf, now: nav.heute)
        VStack(alignment: .leading, spacing: 0) {
            ueberschrift(titel)
                .padding(.bottom, (mass.niedrig ? 14 : 20) + mass.deckel)
            if pakete.isEmpty { leer }
            ForEach(Array(pakete.enumerated()), id: \.element.id) { i, paket in
                kiste(paket, darunter: pakete.count - 1)
                    // Jedes Paket steht auf dem nächsten und verdeckt dessen Deckel.
                    .zIndex(Double(pakete.count - i))
            }
        }
    }

    // MARK: Überschrift

    private func ueberschrift(_ t: StapelTitel) -> some View {
        let breite = Mass.textBreite
        let stil: Stil = mass.niedrig || Stil.titel.zeilen(t.text, in: breite, stufe) > 2 ? .titelKlein : .titel
        let zweite = t.zweite?.text ?? ""
        let zweiterStil: Stil = stil.breite(zweite, stufe) <= breite ? stil : .lage
        return VStack(alignment: .leading, spacing: 0) {
            Getrennt(t.text, stil).foregroundStyle(LageText.farbe(t.ton)).lineLimit(mass.gross ? nil : 3)
            if let lage = t.zweite { Text(zweite).schrift(zweiterStil).foregroundStyle(LageText.farbe(lage.ton)) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(t.vorlesen)
        .accessibilityAddTraits(.isHeader)
        .accessibilityIdentifier("startHeader")
    }

    // MARK: Pakete

    @ViewBuilder
    private func kiste(_ paket: StapelPaket, darunter: Int) -> some View {
        if let s = paket.sendung {
            switch paket.rolle {
            case .oben: oberstes(s, darunter: darunter)
            case .abholung: naechsteAbholung(s).modifier(FlachesPaket(farbe: .abholung, mass: mass))
            case .zeile, .weitere: zeile(s).modifier(FlachesPaket(farbe: .zeile, mass: mass))
            }
        } else if case .weitere(let liste) = paket.rolle {
            weitere(liste).modifier(FlachesPaket(farbe: .zeile, mass: mass))
        }
    }

    /// Text zum Antippen (öffnet die Sendung), darunter der eine Knopf.
    private func oberstes(_ s: Shipment, darunter: Int) -> some View {
        let holen = Ledger.group(of: s, now: nav.heute) == .pickup
        let mitKnopf = holen || s.kommtHeute(now: nav.heute) || s.problemSchritt(now: nav.heute) != nil
        let abstand: CGFloat = mass.niedrig ? 10 : 14
        // Bleibt unter dem Stapel Platz, wächst dieses Paket: Der Raum verteilt sich über und unter dem Text.
        let wachsen: CGFloat = mass.gross ? 0 : mitKnopf ? 70 : 140
        return VStack(alignment: .leading, spacing: 0) {
            Spacer(minLength: 0).frame(maxHeight: wachsen)
            Button { nav.path.append(.sendung(s.uuid)) } label: {
                VStack(alignment: .leading, spacing: mass.niedrig ? 2 : 4) {
                    if holen { AbholOben(sendung: s, riss: riss, mass: mass) } else { nameUndStand(s) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(vorlesen(s, holen: holen))
            .accessibilityHint(T("start.openShipment"))
            .accessibilityIdentifier("stackTop")
            .modifier(SendungsMenue(sendung: s))
            if mitKnopf { Spacer(minLength: abstand).frame(maxHeight: abstand + wachsen) }
            knopf(s, holen: holen)
        }
        .modifier(GrossesPaket(farbe: .oben, mass: mass, band: mass.bandHoch(kurz: holen || darunter > 2),
                               hoehe: mass.vorn(mitKnopf: mitKnopf, darunter: darunter)))
    }

    @ViewBuilder
    private func nameUndStand(_ s: Shipment) -> some View {
        let stand = s.stapelStand(now: nav.heute)
        StapelName(name: s.displayTitle, mass: mass)
        if !stand.isEmpty {
            Text(stand).font(StapelStandSatz.schrift(stufe)).foregroundStyle(Palette.text)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func vorlesen(_ s: Shipment, holen: Bool) -> String {
        if holen { return s.vorlesenAbholung(now: nav.heute) }
        return [s.displayTitle, s.stapelStand(now: nav.heute)].filter { !$0.isEmpty }.joined(separator: ", ")
    }

    @ViewBuilder
    private func knopf(_ s: Shipment, holen: Bool) -> some View {
        if holen {
            if s.codeNoetig {
                // Ohne Code gibt keine Packstation das Paket heraus: Ihn einzutragen ist der nächste Schritt.
                taste(s, T("pickup.enterCode"), kennung: "startEnterCode") {
                    Haptics.tick()
                    nav.waehle(.pickup)
                    nav.codeFuer = s.uuid
                }
            } else {
                taste(s, T("pickup.done.long"), kennung: "startPickedUp") { abgeholt(s) }
            }
        } else if s.kommtHeute(now: nav.heute) {
            taste(s, T("detail.arrived"), kennung: "startArrived") { angekommen(s) }
        } else if let schritt = s.problemSchritt(now: nav.heute) {
            taste(s, schritt.titel, kennung: "startProblem") {
                if let seite = schritt.seite { openURL(seite) } else { nav.path.append(.sendung(s.uuid)) }
            }
            .accessibilityHint(schritt.seite == nil ? "" : T("detail.open.footer", s.carrier.displayName))
        }
    }

    private func taste(_ s: Shipment, _ titel: String, kennung: String, _ aktion: @escaping () -> Void) -> some View {
        Button(titel, action: aktion)
            .buttonStyle(StapelKnopfStil())
            .modifier(BlassNachTipp())
            .accessibilityLabel(T("action.named", s.displayTitle, titel))
            .accessibilityIdentifier(kennung)
    }

    /// Nichts unterwegs: ein blasses Paket ohne Klebeband, darauf der Weg zur ersten Sendung.
    private var leer: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("empty.text")).schrift(.unterzeile).foregroundStyle(Palette.text)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("add.title"), action: anlegen).buttonStyle(StapelKnopfStil()).accessibilityIdentifier("addFirst")
        }
        .modifier(GrossesPaket(farbe: .zeile, mass: mass, band: nil, hoehe: 0))
    }

    /// Name, rechts wie viele Tage bleiben, darunter das Klebeband. Code, Ort und letzter Tag stehen einen Tipp weiter.
    private func naechsteAbholung(_ s: Shipment) -> some View {
        let rest = FristZeile.make(s.pickupDeadline, now: nav.heute)?.stark ?? ""
        let band = FristBand.make(bis: s.pickupDeadline, now: nav.heute)
        return Button { nav.path.append(.sendung(s.uuid)) } label: {
            VStack(alignment: .leading, spacing: 0) {
                SchichtZeile(name: T("start.pickup", s.displayTitle), rechts: rest.isEmpty ? nil : Lage(text: rest), stark: true, mass: mass)
                abholHinweis(s, mitOrt: band == nil)
                if let band {
                    StapelBand(band: band, knapp: Frist(s.pickupDeadline, now: nav.heute).knapp, farbe: .abholung, mass: mass, mitTagen: !mass.gross).padding(.top, mass.niedrig ? 8 : 12)
                }
            }
            .padding(.vertical, mass.niedrig ? 11 : 16)
            .frame(maxWidth: .infinity, minHeight: mass.abholung, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(s.vorlesen(now: nav.heute))
        .accessibilityIdentifier("startCode")
        .modifier(SendungsMenue(sendung: s))
    }

    /// Was der Abholung im Weg steht: abgelaufene Frist, fehlender Code. Ohne Band sonst der Ort.
    @ViewBuilder
    private func abholHinweis(_ s: Shipment, mitOrt: Bool) -> some View {
        let vorbei: String = Frist(s.pickupDeadline, now: nav.heute) == .vorbei ? s.fristKurz(now: nav.heute)?.text ?? "" : ""
        let warnung: String = [vorbei, s.codeNoetig ? T("ticket.noCode") : ""].filter { !$0.isEmpty }.joined(separator: " · ")
        if !warnung.isEmpty {
            NebenText(text: warnung, stark: true, farbe: Palette.text)
        } else if mitOrt {
            NebenText(text: s.placeShortText)
        }
    }

    /// Name und Dienst links, rechts wann. Ist ein Tag bekannt, steht der Tag da und nicht „Unterwegs“ (`Shipment.wann`).
    private func zeile(_ s: Shipment) -> some View {
        let wann = s.wann(now: nav.heute)
        let stark = wann == .heute || wann == .morgen || wann == .klaeren
        return Button { nav.path.append(.sendung(s.uuid)) } label: {
            VStack(alignment: .leading, spacing: 0) {
                SchichtZeile(name: s.displayTitle, rechts: Lage(text: wann.text), stark: stark, mass: mass)
                ZeilenDienst(sendung: s)
            }
            .padding(.vertical, mass.gross ? 14 : 6)
            .frame(maxWidth: .infinity, minHeight: mass.zeile, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(s.vorlesen(now: nav.heute))
        .accessibilityIdentifier("stackRow")
        .modifier(SendungsMenue(sendung: s))
    }

    /// „3 weitere Pakete“, rechts was daran als Nächstes zählt. Dahinter steht die ganze Liste.
    private func weitere(_ liste: [Shipment]) -> some View {
        let worte = Stapel.hinweis(liste, now: nav.heute)
        let name = Mehrzahl("start.rest", liste.count)
        let satz: String = [name, worte.rechts?.text ?? "", worte.unter].filter { !$0.isEmpty }.joined(separator: ", ")
        return Button { nav.path.append(.offene) } label: {
            VStack(alignment: .leading, spacing: 0) {
                SchichtZeile(name: name, rechts: worte.rechts, stark: worte.rechts?.ton == .warnt, mass: mass)
                if !worte.unter.isEmpty { NebenText(text: worte.unter) }
            }
            .padding(.vertical, mass.gross ? 14 : 6)
            .frame(maxWidth: .infinity, minHeight: mass.zeile, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(satz)
        .accessibilityIdentifier("moreParcels")
    }
}

/// Das eine große Paket: Inhalt unten, darüber hängt das Klebeband und berührt keinen Text.
private struct GrossesPaket: ViewModifier {
    let farbe: StapelFarbe
    let mass: StapelMass
    let band: CGFloat?
    let hoehe: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(.top, (band ?? 10) + 10)
            .padding(.bottom, mass.niedrig ? 16 : 20)
            .padding(.leading, mass.rand)
            .padding(.trailing, mass.rand + mass.tiefe)
            .frame(maxWidth: .infinity, minHeight: hoehe, alignment: .bottomLeading)
            .background { PaketGrund(farbe: farbe, mass: mass, band: band) }
            .transition(.opacity)
    }
}

private struct FlachesPaket: ViewModifier {
    let farbe: StapelFarbe
    let mass: StapelMass

    func body(content: Content) -> some View {
        content
            .padding(.leading, mass.rand)
            .padding(.trailing, mass.rand + mass.tiefe)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background { PaketGrund(farbe: farbe, mass: mass) }
            .transition(.opacity)
    }
}

/// Obere Zeile einer Schicht: Name, rechts eine Angabe, Pfeil. Ist es nebeneinander zu eng, steht die Angabe darunter; kein Wort bricht dafür.
private struct SchichtZeile: View {
    let name: String
    let rechts: Lage?
    let stark: Bool
    let mass: StapelMass
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        let angabe = rechts?.text ?? ""
        // Abstand, Pfeil und sein Abstand.
        let pfeil: CGFloat = mass.gross ? 40 : 24
        let breite: CGFloat = Stil.nebenStark.breite(angabe, stufe)
        let platz: CGFloat = mass.inhalt - pfeil - (angabe.isEmpty ? 0 : breite + 12)
        let daneben = !angabe.isEmpty && passt(platz)
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 8) {
                Getrennt(name, .stark, breite: (daneben ? platz : mass.inhalt - pfeil) * StapelRechnung.luftImWort)
                    .foregroundStyle(Palette.text)
                    .multilineTextAlignment(.leading)
                    .lineLimit(mass.gross ? nil : 2)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                if daneben { wort(angabe).lineLimit(1).fixedSize() }
                StapelPfeil()
            }
            if !daneben, !angabe.isEmpty { wort(angabe).fixedSize(horizontal: false, vertical: true) }
        }
    }

    private func passt(_ platz: CGFloat) -> Bool {
        guard !mass.gross, platz > 0 else { return false }
        let zeilen = StapelRechnung.zeilen(name, platz: platz * StapelRechnung.luftImWort) { Stil.stark.breite($0, stufe) }
        return (zeilen ?? 3) <= 2
    }

    private func wort(_ text: String) -> some View {
        NebenText(text: text, stark: stark, farbe: rechts?.ton == .warnt ? Palette.problem : Palette.text)
    }
}

/// Nebentext auf einem Paket. Bei sehr großer Schrift wächst er weniger als Name und Code.
private struct NebenText: View {
    let text: String
    var stark = false
    var farbe: Color = StapelFarbe.neben

    var body: some View {
        Text(text).schrift(stark ? .nebenStark : .neben).foregroundStyle(farbe).multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}

private struct StapelPfeil: View {
    var body: some View { Zeichen(name: "chevron.right", groesse: 14, staerke: .semibold).foregroundStyle(StapelFarbe.neben) }
}

/// „mit DPD“ unter dem großen Namen: 20, mittlere Stärke.
private enum StapelStandSatz {
    @MainActor
    static func schrift(_ stufe: DynamicTypeSize) -> Font {
        .system(size: Stil.lage.satz(min(stufe, .accessibility2)).groesse, weight: .medium)
    }
}

/// Der Name auf dem großen Paket: so groß, wie ganze Wörter es zulassen. Erst wenn es klein würde, bekommt ein langes Wort einen Trennstrich.
private struct StapelName: View {
    let name: String
    let mass: StapelMass
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        let platz: CGFloat = mass.inhalt * StapelRechnung.luftImWort
        let stufen = self.stufen
        let kleinste: CGFloat = stufen.last?.groesse ?? 30
        if let gewaehlt = StapelRechnung.namenStufe(name, stufen, platz: platz, breite: NamenSchrift.breite) {
            text(name, gewaehlt.groesse)
        } else if let getrennt = Silben.getrennt(name, passt: { NamenSchrift.breite($0, kleinste) <= platz }) {
            text(getrennt, kleinste)
        } else {
            // Kunstwort ohne Silben: Das längste Wort bestimmt die Größe.
            let laengstes: CGFloat = name.split(separator: " ").map { NamenSchrift.breite(String($0), kleinste) }.max() ?? platz
            text(name, max(12, kleinste * min(1, platz / max(1, laengstes))))
        }
    }

    private func text(_ wort: String, _ groesse: CGFloat) -> some View {
        Text(wort).font(.system(size: groesse, weight: .semibold)).tracking(NamenSchrift.laufweite(groesse))
            .foregroundStyle(Palette.text)
            .multilineTextAlignment(.leading)
            .lineLimit(mass.gross ? nil : 4)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(name)
    }

    private var stufen: [StapelRechnung.NamenStufe] {
        typealias Stufe = StapelRechnung.NamenStufe
        if mass.gross { return [Stufe(groesse: 54, zeilen: 2), Stufe(groesse: 48, zeilen: 3), Stufe(groesse: 42, zeilen: 5)] }
        // Folgt der Schriftgröße des iPhones, aber gedämpft: Der Name ist schon groß.
        let punkte: CGFloat = Stil.titel.satz(stufe).groesse
        let faktor: CGFloat = min(1.15, max(0.9, punkte / 34))
        let vorlage: [(CGFloat, Int)] = mass.niedrig ? [(40, 1), (36, 1), (33, 2), (29, 2), (27, 3)]
                                                     : [(50, 1), (45, 1), (40, 1), (38, 2), (34, 2), (30, 3)]
        return vorlage.map { Stufe(groesse: ($0.0 * faktor).rounded(), zeilen: $0.1) }
    }
}

/// Schrift des großen Namens, zum Zeichnen und zum Messen dieselbe.
private enum NamenSchrift {
    static func laufweite(_ groesse: CGFloat) -> CGFloat { -0.025 * groesse }

    static func breite(_ text: String, _ groesse: CGFloat) -> CGFloat {
        let merkmale: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: groesse, weight: .semibold), .kern: laufweite(groesse)]
        return (text as NSString).size(withAttributes: merkmale).width
    }
}

/// „DPD“, bei etwas zu Klärendem „DPD · Verzögert“: Nur der Grund trägt Farbe.
private struct ZeilenDienst: View {
    let sendung: Shipment
    @Environment(AppNav.self) private var nav

    var body: some View {
        let grund = sendung.ausnahmeGrund(now: nav.heute)
        let vorn = sendung.hasName && grund != sendung.nachsehen ? sendung.carrier.displayName : ""
        if !grund.isEmpty {
            let anfang = Text(vorn.isEmpty ? "" : vorn + " · ").foregroundStyle(StapelFarbe.neben)
            let ganz: Text = anfang + Text(grund).fontWeight(.semibold).foregroundStyle(Palette.problem)
            ganz.schrift(.neben).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        } else if !vorn.isEmpty {
            NebenText(text: vorn)
        }
    }
}

/// Der Code auf einem Paket: so groß, wie er in eine Zeile passt, sehr lange Codes brechen am Bindestrich um.
private struct StapelCode: View {
    let code: String
    let platz: CGFloat
    let hoechstens: CGFloat

    var body: some View {
        let probe: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 100, weight: .semibold)]
        let breite: CGFloat = (code as NSString).size(withAttributes: probe).width
        if let groesse = StapelRechnung.codeGroesse(breiteBei100: breite, platz: platz, bis: hoechstens) {
            Text(code).font(.system(size: groesse, weight: .semibold)).foregroundStyle(Palette.text).lineLimit(1).minimumScaleFactor(0.8)
        } else {
            Text(CodeSatz.mitTrennstellen(code)).font(.system(size: 28, weight: .semibold)).foregroundStyle(Palette.text)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Oberste Abholung: Ort, Code groß, Frist mit Klebeband. Bei sehr großer Schrift der Code zuerst.
private struct AbholOben: View {
    let sendung: Shipment
    let riss: CGFloat
    let mass: StapelMass
    @Environment(AppNav.self) private var nav

    var body: some View {
        if !mass.gross { ort }
        if !sendung.codeText.isEmpty {
            StapelCode(code: sendung.codeText, platz: mass.inhalt * StapelRechnung.luftImWort, hoechstens: mass.niedrig ? 54 : 76)
        } else if sendung.codeNoetig {
            Text(T("ticket.noCode")).schrift(.lage).foregroundStyle(Palette.text).fixedSize(horizontal: false, vertical: true)
        }
        frist
        if mass.gross { ort }
    }

    private var ort: some View {
        Text(sendung.placeText).schrift(.mittel).foregroundStyle(Palette.text).multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    @ViewBuilder
    private var frist: some View {
        let band = FristBand.make(bis: sendung.pickupDeadline, now: nav.heute)
        let stand = Frist(sendung.pickupDeadline, now: nav.heute)
        let zeile = sendung.stapelFrist(oben: true, now: nav.heute)
        if let band, stand == .letzterTag, let zeile, !mass.gross {
            // Letzter Tag: ein Stück Band, daneben der Tag.
            HStack(spacing: 12) {
                StapelBand(band: band, knapp: true, farbe: .oben, mass: mass, riss: riss, mitTagen: false).fixedSize(horizontal: true, vertical: false)
                StapelFristText(zeile: zeile)
            }
        } else {
            if let zeile { StapelFristText(zeile: zeile) }
            if let band {
                StapelBand(band: band, knapp: stand.knapp, farbe: .oben, mass: mass, riss: riss, mitTagen: !mass.gross).padding(.top, mass.niedrig ? 2 : 4)
            }
        }
    }
}

private struct StapelFristText: View {
    let zeile: FristZeile

    var body: some View {
        let z = zeile.gebunden
        let ganz: Text = Text(z.stark).fontWeight(.semibold) + Text(z.rest)
        ganz.schrift(.unterzeile).foregroundStyle(Palette.text).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
    }
}

/// Klebeband von heute bis zum letzten Abholtag: heute blass, danach ein volles Stück je Tag, der noch bleibt, so viele wie im Satz daneben.
/// Darunter „heute“, die Wochentage und am Ende „bis Fr“. Ruhig blau, erst bei höchstens zwei Tagen in der Farbe des Pakets darüber. VoiceOver liest die Tage aus der Zeile daneben.
private struct StapelBand: View {
    let band: FristBand
    let knapp: Bool
    /// Das Paket darunter scheint zwischen den Stücken durch.
    let farbe: StapelFarbe
    let mass: StapelMass
    var riss: CGFloat = 0
    let mitTagen: Bool
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Klebeband(felder: einzeln ? 1 : band.plaetze, belegt: band.tage.count, riss: ruhig ? 0 : riss, hoehe: mass.niedrig ? 14 : 18, fuge: farbe.vorn,
                      farbe: knapp ? Palette.band : Palette.bandRuhig)
                .overlay(alignment: .leading) {
                    if !einzeln { farbe.vorn.opacity(0.6).frame(width: band.feldBreite(in: mass.inhalt)) }
                }
                .frame(width: einzeln ? band.feldBreite(in: mass.inhalt) : nil)
            if mitTagen { tage }
        }
        .frame(maxWidth: band.breiteste, alignment: .leading)
        .accessibilityHidden(true)
    }

    /// Nur noch ein Tag: ein Stück, so breit wie sonst ein Tag.
    private var einzeln: Bool { band.tage.count == 1 }

    /// Links „heute“, am Ende des Bands „bis Fr“, dazwischen die Wochentage, soweit sie Platz haben.
    private var tage: some View {
        let worte: [String] = self.worte
        let feld: CGFloat = band.feldBreite(in: mass.inhalt)
        let breiten: [CGFloat] = worte.map { Stil.klein.breite($0, min(stufe, .xLarge)) + 2 }
        let gezeigt: Set<Int> = StapelRechnung.tagWorte(breiten: breiten, feld: feld)
        let letztes: Int = worte.count - 1
        return HStack(spacing: 0) {
            ForEach(worte.indices, id: \.self) { i in
                wort(gezeigt.contains(i) ? worte[i] : "", stark: i == letztes)
                    .frame(width: feld, alignment: i == letztes && i > 0 ? .trailing : i == 0 ? .leading : .center)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private var worte: [String] {
        let letztes: Int = band.tage.count - 1
        return band.tage.enumerated().map { i, tag -> String in
            if i == 0 { return T("day.today") }
            if i == letztes { return T("ticket.until", band.jederTagBeschriftet ? name(tag) : tag.shortDay) }
            return band.jederTagBeschriftet ? name(tag) : ""
        }
    }

    private func name(_ tag: Date) -> String { FristBand.tagName(tag, locale: AppLang.locale) }

    private func wort(_ text: String, stark: Bool) -> some View {
        Text(text).fontWeight(stark ? .semibold : .regular).schrift(.klein).foregroundStyle(stark ? Palette.text : StapelFarbe.neben)
            .lineLimit(1).fixedSize()
    }
}
