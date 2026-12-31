import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung des Starts (`LookVariant.bold`): blaue, flache Pakete aufeinander. Reihenfolge und Worte: `Stapel.swift`.

/// Farben eines Pakets im Stapel: oben kräftig, die nächste Abholung heller, alles Weitere blass.
struct StapelFarbe {
    let vorn: Color
    let deckel: Color
    let seite: Color

    static let oben = StapelFarbe(vorn: Palette.dynamic(0x86AFF8, 0x2F56A6), deckel: Palette.dynamic(0xA9C8FC, 0x4A72C4), seite: Palette.dynamic(0x6E9AEA, 0x24468A))
    static let abholung = StapelFarbe(vorn: Palette.dynamic(0xB9D1FB, 0x24427F), deckel: Palette.dynamic(0xD3E2FD, 0x34569B), seite: Palette.dynamic(0x9DBBF1, 0x1B3365))
    static let zeile = StapelFarbe(vorn: Palette.dynamic(0xDCE8FC, 0x1A2D54), deckel: Palette.dynamic(0xEDF3FE, 0x27407A), seite: Palette.dynamic(0xC6D8F6, 0x142342))

    /// Nebentext auf allen drei Blautönen.
    static let neben = Palette.dynamic(0x33415C, 0xC9D6EC)

    init(vorn: Color, deckel: Color, seite: Color) {
        self.vorn = vorn
        self.deckel = deckel
        self.seite = seite
    }

    init(_ rolle: StapelPaket.Rolle) {
        switch rolle {
        case .oben: self = .oben
        case .abholung: self = .abholung
        case .zeile, .weitere: self = .zeile
        }
    }
}

/// Maße des Stapels. Alle rechten Kanten laufen gleich: Nur drei Breiten, und nur das oberste Paket zeigt seinen Deckel ganz.
@MainActor
enum StapelMass {
    /// Breite der Seitenfläche rechts.
    static let tiefe: CGFloat = 12
    /// Text aller Pakete beginnt an derselben Linie.
    static let text: CGFloat = 24
    static var deckel: CGFloat { Mass.niedrig ? 9 : 12 }

    static func einzug(_ rolle: StapelPaket.Rolle) -> CGFloat {
        switch rolle {
        case .oben: return 8
        case .abholung: return 4
        case .zeile, .weitere: return 0
        }
    }

    /// Breite für Text und Knopf.
    static var inhalt: CGFloat { Mass.textBreite - 2 * text - tiefe }
    static var zeile: CGFloat { Mass.niedrig ? 50 : 66 }
    static var knopf: CGFloat { Mass.niedrig ? 48 : 54 }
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

private struct PaketGrund: View {
    let farbe: StapelFarbe

    var body: some View {
        let tiefe = StapelMass.tiefe, hoch = StapelMass.deckel
        ZStack(alignment: .bottomLeading) {
            PaketFlaeche(teil: .deckel, tiefe: tiefe, hoch: hoch).fill(farbe.deckel)
            PaketFlaeche(teil: .seite, tiefe: tiefe, hoch: hoch).fill(farbe.seite)
            PaketFlaeche(teil: .vorn, tiefe: tiefe, hoch: hoch).fill(farbe.vorn)
            Rectangle().fill(Palette.grund).frame(height: 1.5).padding(.trailing, tiefe)
        }
        .accessibilityHidden(true)
    }
}

/// Hauptknopf auf dem obersten Paket, auf dem kleinen iPhone flacher.
private struct StapelKnopfStil: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { Flaeche(configuration: configuration) }

    private struct Flaeche: View {
        let configuration: ButtonStyleConfiguration

        var body: some View {
            configuration.label
                .schrift(.knopf)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20).padding(.vertical, 6)
                .frame(maxWidth: .infinity, minHeight: StapelMass.knopf)
                .foregroundStyle(Palette.grund)
                .background(Palette.text, in: Capsule(style: .circular))
                .opacity(configuration.isPressed ? 0.8 : 1)
                .contentShape(Rectangle())
        }
    }
}

/// Überschrift und Stapel. Bei den Bedienungshilfen-Größen zeigt `ShipmentsView` den bisherigen Aufbau.
struct StapelStart: View {
    let inhalt: StartInhalt
    /// So weit ist das Klebeband der obersten Abholung abgerissen.
    var riss: CGFloat = 0
    let angekommen: (Shipment) -> Void
    let abgeholt: (Shipment) -> Void
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var stufe
    @Environment(\.openURL) private var openURL

    var body: some View {
        let pakete = inhalt.stapel(now: nav.heute)
        let titel = StapelTitel(inhalt.kopf, now: nav.heute)
        VStack(alignment: .leading, spacing: 0) {
            ueberschrift(titel)
                .padding(.bottom, (Mass.niedrig ? 10 : 20) + StapelMass.deckel)
            ForEach(Array(pakete.enumerated()), id: \.element.id) { i, paket in
                kiste(paket, nenntOberstes: titel.nenntOberstes)
                    .padding(.horizontal, StapelMass.einzug(paket.rolle))
                    // Jedes Paket steht auf dem nächsten und verdeckt dessen Deckel.
                    .zIndex(Double(pakete.count - i))
            }
        }
    }

    // MARK: Überschrift

    private func ueberschrift(_ t: StapelTitel) -> some View {
        let text = t.text.zahlMitWort.zahlBleibt
        let breite = Mass.textBreite
        let stil: Stil = Mass.niedrig || Stil.titel.zeilen(text, in: breite, stufe) > 2 ? .titelKlein : .titel
        let zweite = t.zweite?.text ?? ""
        let zweiterStil: Stil = stil.breite(zweite, stufe) <= breite ? stil : .lage
        return VStack(alignment: .leading, spacing: 0) {
            Getrennt(text, stil).foregroundStyle(Palette.text).lineLimit(3)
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
    private func kiste(_ paket: StapelPaket, nenntOberstes: Bool) -> some View {
        let farbe = StapelFarbe(paket.rolle)
        let rand: CGFloat = StapelMass.text - StapelMass.einzug(paket.rolle)
        Group {
            if let s = paket.sendung {
                switch paket.rolle {
                case .oben: oberstes(s, mitName: !nenntOberstes)
                case .abholung: naechsteAbholung(s)
                case .zeile, .weitere: zeile(s)
                }
            } else if case .weitere(let n) = paket.rolle {
                weitere(n)
            }
        }
        .padding(.leading, rand)
        .padding(.trailing, rand + StapelMass.tiefe)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { PaketGrund(farbe: farbe) }
        .transition(.opacity)
    }

    /// Text zum Antippen (öffnet die Sendung), darunter der eine Knopf.
    private func oberstes(_ s: Shipment, mitName: Bool) -> some View {
        let holen = Ledger.group(of: s, now: nav.heute) == .pickup
        return VStack(alignment: .leading, spacing: Mass.niedrig ? 10 : 16) {
            Button { nav.path.append(.sendung(s.uuid)) } label: {
                VStack(alignment: .leading, spacing: Mass.niedrig ? 2 : 6) {
                    if mitName { NameText(name: s.displayTitle, stil: .lage) }
                    if holen { AbholOben(sendung: s, riss: riss) } else { stand(s) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(vorlesen(s, holen: holen, mitName: mitName))
            .accessibilityHint(T("start.openShipment"))
            .accessibilityIdentifier("stackTop")
            .modifier(SendungsMenue(sendung: s))
            knopf(s, holen: holen)
        }
        .padding(.top, Mass.niedrig ? 12 : 20)
        .padding(.bottom, Mass.niedrig ? 12 : 16)
    }

    private func stand(_ s: Shipment) -> some View {
        let worte = s.stapelStand(now: nav.heute)
        let stark = Text(worte.stark).fontWeight(.semibold)
        let ganz: Text = stark + Text(worte.rest).fontWeight(.regular)
        return ganz.schrift(.lage).foregroundStyle(Palette.text).fixedSize(horizontal: false, vertical: true)
    }

    private func vorlesen(_ s: Shipment, holen: Bool, mitName: Bool) -> String {
        if holen { return s.vorlesenAbholung(now: nav.heute) }
        let worte = s.stapelStand(now: nav.heute)
        return [mitName ? s.displayTitle : "", worte.stark, s.hasName && !worte.rest.isEmpty ? s.carrier.displayName : ""]
            .filter { !$0.isEmpty }.joined(separator: ", ")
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

    private func naechsteAbholung(_ s: Shipment) -> some View {
        Button { nav.path.append(.sendung(s.uuid)) } label: {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    NameText(name: T("start.pickup", s.displayTitle), stil: .stark, breite: StapelMass.inhalt - 24)
                    Spacer(minLength: 0)
                    StapelPfeil()
                }
                AbholZeilen(sendung: s)
            }
            .padding(.vertical, Mass.niedrig ? 10 : 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(s.vorlesen(now: nav.heute))
        .accessibilityIdentifier("startCode")
        .modifier(SendungsMenue(sendung: s))
    }

    /// Name und Dienst links, rechts wann. Ist ein Tag bekannt, steht der Tag da und nicht „Unterwegs“ (`Shipment.wann`).
    private func zeile(_ s: Shipment) -> some View {
        let wann = s.wann(now: nav.heute)
        let platz: CGFloat = StapelMass.inhalt - Stil.nebenStark.breite(wann.text, stufe) - 40
        return Button { nav.path.append(.sendung(s.uuid)) } label: {
            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 0) {
                    NameText(name: s.displayTitle, stil: .stark, breite: platz)
                    ZeilenDienst(sendung: s)
                }
                Spacer(minLength: 4)
                Text(wann.text).schrift(wann == .heute || wann == .morgen || wann == .klaeren ? .nebenStark : .neben)
                    .foregroundStyle(Palette.text).lineLimit(1).fixedSize()
                StapelPfeil()
            }
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: StapelMass.zeile, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(s.vorlesen(now: nav.heute))
        .accessibilityIdentifier("stackRow")
        .modifier(SendungsMenue(sendung: s))
    }

    private func weitere(_ n: Int) -> some View {
        Button { nav.waehle(.pickup) } label: {
            HStack(spacing: 8) {
                Text(n == 1 ? T("start.pickup.more.one") : T("start.pickup.more", n)).schrift(.stark).foregroundStyle(Palette.text)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 4)
                StapelPfeil()
            }
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: StapelMass.zeile, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("morePickups")
    }
}

private struct StapelPfeil: View {
    var body: some View { Zeichen(name: "chevron.right", groesse: 14, staerke: .semibold).foregroundStyle(StapelFarbe.neben) }
}

/// Name auf einem Paket, höchstens zwei Zeilen; lange Wörter bekommen einen Trennstrich.
private struct NameText: View {
    let name: String
    let stil: Stil
    var breite: CGFloat? = nil

    var body: some View {
        Getrennt(name, stil, breite: breite ?? StapelMass.inhalt)
            .foregroundStyle(Palette.text)
            .multilineTextAlignment(.leading)
            .lineLimit(2)
            .fixedSize(horizontal: false, vertical: true)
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
        } else if !vorn.isEmpty {
            Text(vorn).schrift(.neben).foregroundStyle(StapelFarbe.neben)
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

/// Oberste Abholung: Ort, Code groß, Frist mit Klebeband.
private struct AbholOben: View {
    let sendung: Shipment
    let riss: CGFloat
    @Environment(AppNav.self) private var nav

    var body: some View {
        let band = FristBand.make(bis: sendung.pickupDeadline, now: nav.heute)
        let frist = sendung.stapelFrist(oben: true, now: nav.heute)
        Text(sendung.placeText).schrift(.mittel).foregroundStyle(Palette.text).multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        if !sendung.codeText.isEmpty {
            StapelCode(code: sendung.codeText, platz: StapelMass.inhalt, hoechstens: Mass.niedrig ? 54 : 76)
        } else if sendung.codeNoetig {
            Text(T("ticket.noCode")).schrift(.lage).foregroundStyle(Palette.text)
        }
        if let band, band.tage.count == 1, let frist {
            // Letzter Tag: ein Stück Band, daneben der Tag.
            HStack(spacing: 12) {
                StapelBand(band: band, farbe: .oben, riss: riss, mitTagen: false).fixedSize(horizontal: true, vertical: false)
                StapelFristText(zeile: frist)
            }
        } else {
            if let frist { StapelFristText(zeile: frist) }
            if let band { StapelBand(band: band, farbe: .oben, riss: riss, mitTagen: true).padding(.top, Mass.niedrig ? 2 : 4) }
        }
    }
}

/// Nächste Abholung im zweiten Paket: Code, daneben „noch 6 Tage“, darunter Ort und letzter Tag, dann das Klebeband.
private struct AbholZeilen: View {
    let sendung: Shipment
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        let vorbei: Lage? = Frist(sendung.pickupDeadline, now: nav.heute) == .vorbei ? sendung.fristKurz(now: nav.heute) : nil
        let rest: String = FristZeile.make(sendung.pickupDeadline, now: nav.heute)?.stark ?? ""
        let restBreite: CGFloat = rest.isEmpty ? 0 : Stil.stark.breite(rest, stufe) + 16
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 16) {
                if !sendung.codeText.isEmpty {
                    StapelCode(code: sendung.codeText, platz: StapelMass.inhalt - restBreite, hoechstens: Mass.niedrig ? 34 : 40)
                } else if sendung.codeNoetig {
                    Text(T("ticket.noCode")).schrift(.stark).foregroundStyle(Palette.text)
                }
                if !rest.isEmpty { Text(rest).schrift(.stark).foregroundStyle(Palette.text).lineLimit(1).fixedSize() }
            }
            Text(ortUndTag).schrift(.neben).foregroundStyle(StapelFarbe.neben).multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            if let vorbei { Text(vorbei.text).schrift(.nebenStark).foregroundStyle(Palette.text) }
            if let band = FristBand.make(bis: sendung.pickupDeadline, now: nav.heute) {
                StapelBand(band: band, farbe: .abholung, mitTagen: band.tage.count > 1).padding(.top, Mass.niedrig ? 6 : 10)
            }
        }
    }

    /// „Packstation 127 · bis Di. 29. Dez.“; nach Ablauf und ohne Tag nur der Ort.
    private var ortUndTag: String {
        guard let tag = sendung.pickupDeadline, Frist(tag, now: nav.heute) != .vorbei else { return sendung.placeShortText }
        return sendung.placeShortText + " · " + T("ticket.until", tag.shortDay).replacingOccurrences(of: " ", with: "\u{00A0}")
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

/// Klebeband: ein Stück je Abholtag, heute links abgerissen, darunter die Wochentage. VoiceOver liest die Tage aus der Zeile daneben.
private struct StapelBand: View {
    let band: FristBand
    /// Das Paket darunter scheint zwischen den Stücken durch.
    let farbe: StapelFarbe
    var riss: CGFloat = 0
    let mitTagen: Bool
    @Environment(\.accessibilityReduceMotion) private var ruhig

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Klebeband(felder: einzeln ? 1 : band.plaetze, belegt: band.tage.count, riss: ruhig ? 0 : riss, hoehe: Mass.niedrig ? 14 : 18, fuge: farbe.vorn)
                .frame(width: einzeln ? band.feldBreite(in: StapelMass.inhalt) : nil)
            if mitTagen { tage }
        }
        .frame(maxWidth: band.breiteste, alignment: .leading)
        .accessibilityHidden(true)
    }

    /// Nur noch heute: ein Stück, so breit wie sonst ein Tag.
    private var einzeln: Bool { band.tage.count == 1 }

    private var tage: some View {
        HStack(spacing: 0) {
            if band.jederTagBeschriftet {
                ForEach(Array(band.tage.enumerated()), id: \.offset) { i, tag in
                    wort(FristBand.tagName(tag, locale: AppLang.locale), stark: i == band.tage.count - 1).frame(maxWidth: .infinity)
                }
                ForEach(band.tage.count..<band.plaetze, id: \.self) { _ in Color.clear.frame(maxWidth: .infinity, maxHeight: 1) }
            } else if let erster = band.tage.first, let letzter = band.tage.last {
                wort(FristBand.tagName(erster, locale: AppLang.locale), stark: false)
                Spacer(minLength: 0)
                wort(letzter.shortDay, stark: true)
            }
        }
        // Acht Wörter nebeneinander: Mehr passt nicht.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private func wort(_ text: String, stark: Bool) -> some View {
        Text(text).fontWeight(stark ? .semibold : .regular).schrift(.klein).foregroundStyle(stark ? Palette.text : StapelFarbe.neben)
            .lineLimit(1).fixedSize()
    }
}
