import SwiftUI
import UIKit

// Neue Gestaltung (`LookVariant.bold`) von „Unterwegs“: links der Raum, in dem man gerade ist (Café, Hotel, Zug), mit einer klaren Wand. In
// der Wand ist eine Öffnung, aus ihr führt die Röhre hinaus bis an das Haus. Ohne Verbindung ist die Wand zu (`RaumWeg`). Jeder Zustand ist dasselbe Bild mit anderem Inhalt.

/// Was für ein Netz das iPhone gerade hat.
enum NetzBild: Hashable {
    case wlan, mobilfunk, anderes, keines

    static func von(_ b: WLANBefund?) -> NetzBild {
        guard let b, b.sicherheit == .keinWLAN else { return .wlan }
        switch b.netz {
        case .kabel: return .anderes
        case .keines: return .keines
        case .mobilfunk, .wlan, nil: return .mobilfunk
        }
    }
}

/// Zeichen auf dem gezeichneten iPhone. Das geschlossene Schloss gibt es nur, wenn belegt ist, dass alles durch den Tunnel läuft.
enum TelefonZeichen: Hashable {
    case schlossOffen, schlossZu, haken, pause
    case netz(NetzBild)
}

/// Was zwischen Raum und Haus zu sehen ist. Eine ganze Röhre gibt es nur, wenn der Tunnel steht oder gerade gebaut wird.
enum RaumWeg: Hashable {
    /// Die Wand ist zu, draußen steht nur das Haus.
    case keiner
    /// In der Wand ist ein Deckel oder eine Tür, dahinter nichts.
    case verschlossen
    /// Zwei kurze Stücke mit einer breiten Lücke: Hier war eine Verbindung.
    case abgerissen
    case ganz

    static func von(_ art: RoehrenArt) -> RaumWeg {
        switch art {
        case .offen, .fehler: return .keiner
        case .gesperrt, .hotel, .tuer: return .verschlossen
        case .unterbrochen, .still: return .abgerissen
        case .baut, .steht: return .ganz
        }
    }
}

/// Was das Bild zeigt. Rein und getestet: Rot nur, wo Daten offen sind, Grün nur bei stehendem Tunnel.
struct RaumLage: Hashable {
    let art: RoehrenArt
    /// Hier sind Daten offen: Raum und Schloss sind rot.
    let gefahr: Bool
    let zeichen: TelefonZeichen
    /// Nur das Heimnetz läuft hindurch: schmale Röhre.
    let schmal: Bool

    /// Vom iPhone laufen Daten offen in den Raum. Im Aufbau laufen die Punkte stattdessen in die Röhre.
    var offeneDaten: Bool { gefahr && art != .baut }
    var bewegt: Bool { offeneDaten || art == .baut || art == .steht }

    static func istUnsicher(_ b: WLANBefund?) -> Bool { b?.sicherheit == .offen || b?.sicherheit == .wep }

    @MainActor static func von(_ l: StartLage) -> RaumLage {
        let art: RoehrenArt = l.art
        let gefahr: Bool = istGefahr(l, art)
        return RaumLage(art: art, gefahr: gefahr, zeichen: zeichen(l, art, gefahr), schmal: l.nurHeimnetz)
    }

    @MainActor private static func istGefahr(_ l: StartLage, _ art: RoehrenArt) -> Bool {
        let unsicher: Bool = istUnsicher(l.befund)
        if art == .steht { return l.nurHeimnetz && unsicher }
        guard let schutz = l.schutz else { return unsicher }
        return schutz == .direkt ? unsicher : schutz.istRot
    }

    @MainActor private static func zeichen(_ l: StartLage, _ art: RoehrenArt, _ gefahr: Bool) -> TelefonZeichen {
        if gefahr { return .schlossOffen }
        if art == .steht, !l.nurHeimnetz { return l.belegt ? .schlossZu : .haken }
        if l.schutz == .keinNetz { return .netz(.keines) }
        if art.hatDeckel || l.schutz == .angehalten || l.schutz == .still { return .pause }
        return .netz(NetzBild.von(l.befund))
    }

    /// Zweite Zeile am Raum. Sagt Titel oder Zustand schon, was mit dem WLAN ist, steht hier nur der Weg zur Prüfung: nichts doppelt.
    static func schildKey(_ b: WLANBefund?, zustandsZeile: Bool) -> String {
        guard let b else { return "check.start" }
        if zustandsZeile { return "start.check.view" }
        switch b.sicherheit {
        case .offen: return "check.val.open"
        case .wep: return "check.val.weak"
        case .wpaPersonal, .wpaEnterprise, .keinWLAN, .unbekannt: return "start.check.view"
        }
    }

    /// Steht der Tunnel und trägt er auch das Internet, steht am offenen oder schwachen WLAN gleich die Entwarnung. „Geschützt“ nur, wo es
    /// belegt ist, sonst „dein Tunnel steht“: dieselben Sätze wie in der Prüf-Zeile.
    @MainActor static func entwarnungKey(_ b: WLANBefund?, verbunden: Bool, nurHeimnetz: Bool, belegt: Bool) -> String? {
        guard let b, verbunden, !nurHeimnetz else { return nil }
        let key: String = StartAnsicht.pruefStand(b, verbunden: true, nurHeimnetz: false, belegt: belegt).key
        return key.hasPrefix("start.check.safe") ? key : nil
    }
}

/// Lage aller Teile in pt. Die Breite ist die zwischen den Rändern der Seite, die Höhe die der Zeichnung zwischen den beiden Namen.
struct RaumMasse: Equatable {
    static let strich: CGFloat = 3
    /// Platz des Pfeils neben dem Namen des Ziels; links bleibt dasselbe frei, damit der Name mittig steht.
    static let pfeil: CGFloat = 14
    static let einzug: CGFloat = 16

    let breite: CGFloat
    let hoehe: CGFloat
    /// Größte Höhe des iPhones in diesem Bild; alles andere richtet sich danach.
    let hochstens: CGFloat
    /// Halbe Breite des Namens unter dem Haus; 0 = kein Name im Bild.
    let zielHalb: CGFloat

    /// Das iPhone und die Röhre sind das Bild der Seite: so groß, wie der Platz es hergibt.
    static func hochstens(klein: Bool) -> CGFloat { klein ? 92 : 150 }
    /// Mitte der rechten Wand. Auf breiten iPhones bekommt der Weg nach draußen mehr Platz, auf schmalen der Name des WLANs.
    static func wand(_ breite: CGFloat) -> CGFloat { max(breite * 0.5, min(breite * 0.55, 186)).rounded() }
    static func ortWeite(_ breite: CGFloat) -> CGFloat { wand(breite) - einzug - 8 }
    static func zielWeite(_ breite: CGFloat) -> CGFloat { breite - wand(breite) - 4 - 2 * pfeil }
    /// Halbe Breite des Hauses mit Dachüberstand.
    static func hausHalb(_ breite: CGFloat) -> CGFloat { (breite - wand(breite)) * 0.31 }
    /// Abstand der Mitte des Hauses vom rechten Rand. Der Name darunter steht auf derselben Mitte.
    static func hausRand(_ breite: CGFloat, zielHalb: CGFloat) -> CGFloat {
        max(hausHalb(breite) + strich / 2, zielHalb > 0 ? zielHalb + pfeil : 0)
    }

    var wand: CGFloat { Self.wand(breite) }
    var hausHalb: CGFloat { Self.hausHalb(breite) }
    private var mass: CGFloat { min(hochstens, hoehe * 0.4) }
    /// Öffnung in der Wand und Röhre dahinter.
    var halbHoch: CGFloat { mass * 0.4 }
    var halbBreit: CGFloat { min(18, mass * 0.15) }
    /// Die Öffnung sitzt genau in der Wand: Dort hört die Linie der Wand auf und geht darunter weiter.
    var links: CGFloat { wand }
    /// Mitte des Hauses.
    var rechts: CGFloat { breite - Self.hausRand(breite, zielHalb: zielHalb) }
    /// Halbe Breite zwischen den Hauswänden, halbe Höhe der Wände und Höhe des Dachs.
    var hausInnen: CGFloat { hausHalb * 0.82 }
    var hausWand: CGFloat { mass * 0.42 + 10 }
    var dach: CGFloat { min(hausHalb * 0.7, mass * 0.85) }
    /// Linke Hauswand: Hier kommt die Röhre an.
    var ankunft: CGFloat { rechts - hausInnen }
    /// Das Haus steht auf dem unteren Rand, direkt darunter sein Name.
    var unten: CGFloat { hoehe - 4 }
    var mitte: CGFloat { unten - hausWand }
    var telefonX: CGFloat { (links - halbBreit) / 2 }
    /// Auch im niedrigen Bild groß genug, dass man das Schloss darauf erkennt.
    var telefon: CGSize {
        let hoch: CGFloat = max(56, mass)
        return CGSize(width: hoch * 0.5, height: hoch)
    }
    var telefonOben: CGFloat { mitte - telefon.height / 2 }
    var punkt: CGFloat { max(3.2, min(4.8, mass * 0.042)) }

    /// Die Werte für den gemeinsamen Zeichenstift.
    var roehre: TunnelMasse {
        TunnelMasse(halbBreit: halbBreit, halbHoch: halbHoch, luft: mitte - halbHoch, haus: hausHalb * 2, telefon: telefon, punkt: punkt,
                    riss: 0, kante: 0, strich: Self.strich)
    }

    // MARK: Offene Daten: drei Strahlen vom iPhone nach außen

    private var frei: CGFloat { telefonOben - 2 * punkt - 8 }
    /// Punkte je Strahl; wo es eng ist, weniger.
    var reihen: Int { max(1, min(3, Int(frei / (2 * punkt + 3)))) }
    var schritt: CGFloat { min(max(27, mass * 0.25), max(0, frei - 4) / CGFloat(reihen)) }

    /// Mitte des Punkts auf Strahl `strahl` (-1, 0, 1), `weit` in Schritten vom iPhone weg.
    func strahl(_ strahl: Int, _ weit: CGFloat) -> CGPoint {
        let weg: CGFloat = 8 + punkt + weit * schritt
        let amEnde: CGFloat = 22 + punkt + CGFloat(reihen - 1) * schritt
        let platz: CGFloat = max(0, telefonX - punkt - 9)
        let winkel: CGFloat = min(0.59, asin(min(1, platz / amEnde)))
        let schraeg: CGFloat = CGFloat(strahl) * winkel
        return CGPoint(x: telefonX + sin(schraeg) * (weg + 14), y: telefonOben - cos(schraeg) * weg)
    }

    // MARK: Weg durch die Röhre

    var wegVon: CGFloat { telefonX + telefon.width / 2 + 8 + punkt }
    var wegBis: CGFloat { ankunft - 5 - punkt }
    func weg(_ t: CGFloat) -> CGFloat { wegVon + (wegBis - wegVon) * t }
    /// Wo die Punkte stehen, wenn nichts läuft: gleich weit auseinander, einer mitten in der Öffnung, keiner auf ihrem Rand.
    var ruhePunkte: [CGFloat] {
        let abstand: CGFloat = (wand - wegVon) / 2
        let alle: [CGFloat] = (0..<8).map { wegVon + CGFloat($0) * abstand }
        return alle.filter { $0 <= wegBis + 0.01 }
    }
}

/// Schrift der Namen im Bild: nie größer, als dass das längste Wort mit etwas Luft in seine Zeile passt. So bricht kein Wort im Wort.
enum RaumSchrift {
    static func passend(_ text: String, punkt: CGFloat, weite: CGFloat, gewicht: UIFont.Weight) -> CGFloat {
        let wort: CGFloat = HTMessung.laengstesWort(text, punkt: punkt, gewicht: gewicht) * 1.06
        guard wort > weite, wort > 0 else { return punkt }
        return max(11, (punkt * weite / wort * 2).rounded(.down) / 2)
    }
}

/// Raum, Röhre und Haus mit ihren Namen. Tipp auf den Raum: WLAN-Prüfung. Tipp auf das Haus: „Zuhause“.
struct RaumSzene: View {
    let lage: RaumLage
    let ort: String
    /// Zweite Zeile am Raum.
    let schild: String
    let schildRot: Bool
    /// Der Tunnel nimmt dem offenen WLAN die Gefahr, und `schild` sagt es: kräftig und in eigener Zeile.
    let entwarnung: Bool
    let ziel: String
    let zielDa: Bool
    let vorlesen: String
    /// Was VoiceOver am Raum als Ergebnis der Prüfung sagt.
    let ergebnis: String
    /// Feste Höhe der Zeichnung; nil: Sie füllt, was auf der Seite übrig ist.
    var hoehe: CGFloat?
    /// nil: Die Prüfung läuft gerade.
    var zurPruefung: (() -> Void)?
    var zumZiel: (() -> Void)?
    @Environment(\.accessibilityReduceMotion) private var wenigBewegung
    @Environment(\.dynamicTypeSize) private var schriftGroesse
    @Environment(\.htPlatz) private var platz
    @ScaledMetric(relativeTo: .body) private var faktor: CGFloat = 1

    private var gross: Bool { schriftGroesse.isAccessibilitySize }
    private var breite: CGFloat { platz.zeile }
    private var istKlein: Bool { platz.klein || platz.schmal }

    /// Belegbilder und „Bewegung reduzieren“: Alles steht still.
    private var ruhig: Bool { wenigBewegung || UserDefaults.standard.bool(forKey: "seedDemo") }

    var body: some View {
        if gross {
            // Bei sehr großer Schrift passen die Namen nicht ins Bild: Sie stehen als Zeilen darunter.
            VStack(alignment: .leading, spacing: 0) {
                zeichnung(zielHalb: 0)
                    .padding(.vertical, 8)
                    .background(alignment: .topLeading) { raum }
                    .padding(.bottom, 8)
                ortKnopf
                zielKnopf(ziel.unterRoehre, punkt: nil)
            }
        } else {
            mitNamen
        }
    }

    private var mitNamen: some View {
        let weite: CGFloat = RaumMasse.zielWeite(breite)
        let normal: CGFloat = HTRolle.name.schrift(platz, gross: false, faktor: faktor).punkt
        let punkt: CGFloat = RaumSchrift.passend(ziel, punkt: normal, weite: weite, gewicht: .semibold)
        let zeilen: [String] = NamenZeilen.von(ziel, weite: weite, punkt: punkt)
        let lang: CGFloat = zeilen.map { NamenZeilen.breite($0, punkt) }.max() ?? 0
        let halb: CGFloat = max(24, min(weite, lang) / 2)
        return VStack(alignment: .leading, spacing: 0) {
            ortKnopf
                .padding(.leading, RaumMasse.einzug)
                .padding(.top, 8)
                .frame(width: RaumMasse.wand(breite) - 4, alignment: .leading)
            zeichnung(zielHalb: halb)
            zielKnopf(zeilen.joined(separator: "\n"), punkt: punkt)
                // Genau so breit, dass seine Mitte unter dem Haus liegt.
                .frame(width: 2 * RaumMasse.hausRand(breite, zielHalb: halb))
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .background(alignment: .topLeading) { raum }
    }

    // MARK: Raum

    private var raum: some View {
        let form = RoundedRectangle(cornerRadius: 24, style: .continuous)
        return form
            .fill(lage.gefahr ? HTStyle.Farbe.raumRot : HTStyle.Farbe.flaeche)
            .overlay(form.strokeBorder(HTStyle.Farbe.text, lineWidth: RaumMasse.strich))
            .frame(width: RaumMasse.wand(breite) + RaumMasse.strich / 2)
            .accessibilityHidden(true)
    }

    private func zeichnung(zielHalb: CGFloat) -> some View {
        let mindestens: CGFloat = istKlein ? 130 : 160
        return TimelineView(.animation(minimumInterval: 1 / 30, paused: ruhig || !lage.bewegt)) { zeit in
            let sekunden: Double = zeit.date.timeIntervalSinceReferenceDate
            let phase: Double? = ruhig ? nil : sekunden.truncatingRemainder(dividingBy: 8) / 8
            ZStack {
                RaumBild(lage: lage, hochstens: RaumMasse.hochstens(klein: istKlein), zielHalb: zielHalb, zielDa: zielDa, phase: phase)
                    .id(lage)
                    .transition(.opacity)
            }
        }
        // Nur der Aufbau und das Ankommen blenden über. Endet der Tunnel, sind Grün und Licht sofort weg.
        .animation(lage.art == .steht || lage.art == .baut ? .easeInOut(duration: 0.3) : nil, value: lage)
        .frame(minHeight: hoehe ?? mindestens, maxHeight: hoehe ?? .infinity)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(vorlesen))
    }

    // MARK: Namen

    private var schildFarbe: Color {
        schildRot ? HTStyle.Farbe.raumRotText : HTStyle.Farbe.text
    }

    @ViewBuilder private var ortKnopf: some View {
        if let zurPruefung {
            Button(action: zurPruefung) { ortText(pfeil: true) }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityAddTraits(.isButton)
                .accessibilityLabel(Text(verbatim: ort + ", " + T("start.check.row")))
                .accessibilityValue(Text(ergebnis))
                .accessibilityHint(Text(T("start.check.view")))
                .accessibilityAction { zurPruefung() }
        } else {
            ortText(pfeil: false)
                .accessibilityElement(children: .combine)
        }
    }

    private func ortText(pfeil: Bool) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            if gross {
                Text(ort.unterRoehre).ht(.name, HTStyle.Farbe.text)
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    Text(schild.grossAmAnfang.fest).ht(.zusatz, schildRot ? HTStyle.Farbe.schlecht : schildFarbe)
                    if pfeil { WeiterPfeil(zu: .zusatz) }
                }
            } else {
                ortName
                schildZeile(pfeil: pfeil)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: HTStyle.Mass.minZiel, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var ortName: some View {
        let weite: CGFloat = RaumMasse.ortWeite(breite)
        let normal: CGFloat = HTRolle.zeileStark.schrift(platz, gross: false, faktor: faktor).punkt
        let zeilen: [String] = NamenZeilen.von(ort, weite: weite, punkt: normal)
        return Text(zeilen.joined(separator: "\n"))
            .font(.system(size: normal, weight: .semibold))
            .foregroundStyle(HTStyle.Farbe.text)
    }

    private func schildZeile(pfeil: Bool) -> some View {
        let weite: CGFloat = RaumMasse.ortWeite(breite) - RaumMasse.pfeil - 2
        let fein: CGFloat = HTRolle.zusatz.schrift(platz, gross: false, faktor: faktor).punkt
        // So groß wie der Name darüber, damit die Zeile als Weg zur Prüfung auffällt. Auf kleinen iPhones bliebe sonst weniger fürs Bild.
        let normal: CGFloat = entwarnung || istKlein ? fein : HTRolle.zeileStark.schrift(platz, gross: false, faktor: faktor).punkt
        // „WLAN offen, / dein Tunnel steht“: Die Entwarnung bekommt ihre eigene Zeile.
        let text: String = entwarnung ? schild.grossAmAnfang.replacingOccurrences(of: ", ", with: ",\n") : schild.grossAmAnfang
        let punkt: CGFloat = RaumSchrift.passend(schild.grossAmAnfang, punkt: normal, weite: weite, gewicht: entwarnung ? .semibold : .medium)
        return HStack(alignment: .lastTextBaseline, spacing: 0) {
            Text(text.fest)
                .font(.system(size: punkt, weight: entwarnung ? .semibold : .medium))
                .foregroundStyle(schildFarbe)
            if pfeil { Zeichen(art: .rechts, groesse: 16, strich: 2.4, farbe: schildFarbe, zu: .zusatz).padding(.leading, 4).padding(.trailing, -4) }
        }
    }

    @ViewBuilder private func zielKnopf(_ text: String, punkt: CGFloat?) -> some View {
        if let zumZiel {
            Button(action: zumZiel) { zielText(text, punkt: punkt, pfeil: true) }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(verbatim: ziel + ", " + T("start.target.change.cap")))
        } else {
            zielText(text, punkt: punkt, pfeil: false)
                .accessibilityHidden(true)
        }
    }

    @ViewBuilder private func zielText(_ text: String, punkt: CGFloat?, pfeil: Bool) -> some View {
        if let punkt {
            Text(text)
                .font(.system(size: punkt, weight: .semibold))
                .foregroundStyle(zielDa ? HTStyle.Farbe.text : HTStyle.Farbe.leise)
                .multilineTextAlignment(.center)
                .fixedSize()
                // Der Pfeil hängt rechts daneben und verschiebt die Mitte nicht.
                .overlay(alignment: .bottomTrailing) {
                    if pfeil { Zeichen(art: .rechts, groesse: 14, strich: 2, farbe: HTStyle.Farbe.leise).offset(x: 15, y: -2) }
                }
                .padding(.top, 3)
                .frame(maxWidth: .infinity, minHeight: HTStyle.Mass.minZiel, alignment: .top)
                .padding(.bottom, 4)
                .contentShape(Rectangle())
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(T("start.sub.target", text))
                    .ht(.name, HTStyle.Farbe.text)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if pfeil { WeiterPfeil(zu: .name) }
            }
            .frame(minHeight: HTStyle.Mass.minZiel)
            .contentShape(Rectangle())
        }
    }
}

/// Die Zeichnung: Öffnung in der Wand und Röhre bis ans Haus, solange es eine Verbindung gibt, iPhone im Raum, Punkte für die Daten.
struct RaumBild: View {
    let lage: RaumLage
    let hochstens: CGFloat
    let zielHalb: CGFloat
    let zielDa: Bool
    /// 0…1, läuft im Kreis. nil: Alles steht still.
    let phase: Double?
    @Environment(\.htGrund) private var grund

    var body: some View {
        Canvas { ctx, groesse in
            let m = RaumMasse(breite: groesse.width, hoehe: groesse.height, hochstens: hochstens, zielHalb: zielHalb)
            let hoch: CGFloat = m.halbHoch * (lage.schmal && lage.art == .steht ? 0.62 : 1)
            let s = RoehrenStift(ctx: ctx, m: m.roehre, hoch: hoch, grund: grund)
            roehre(s, m)
            daten(s, m)
            telefon(s, m)
        }
    }

    // MARK: Röhre

    private func roehre(_ s: RoehrenStift, _ m: RaumMasse) {
        let tinte = HTStyle.Farbe.text
        let steht: Bool = lage.art == .steht
        let farbe: Color = steht ? HTStyle.Farbe.gut : tinte
        /// Was von der Röhre zwischen Öffnung und Hauswand zu sehen ist.
        let anfang: CGFloat = m.wand + m.halbBreit
        let frei: CGFloat = m.ankunft - anfang
        let weg: RaumWeg = RaumWeg.von(lage.art)
        switch weg {
        case .abgerissen:
            let kante: Color = lage.art == .still ? tinte : HTStyle.Farbe.schlecht
            let loch: CGFloat = anfang + frei / 2
            let halb: CGFloat = frei * 0.28
            s.bruchstueck(von: m.links, bis: loch - halb, 1, kante: kante)
            s.bruchstueck(von: m.ankunft, bis: loch + halb, -1, kante: kante)
        case .keiner:
            // Ohne Verbindung bleibt die Wand geschlossen; nach einem Fehlversuch steht ein Kreuz mitten im leeren Weg.
            if lage.art == .fehler { kreuz(s, m, x: (m.wand + m.ankunft) / 2, q: min(11, frei * 0.17)) }
        case .verschlossen:
            break
        case .ganz:
            s.flaeche(m.links, m.ankunft, steht ? HTStyle.Farbe.roehreInnen : HTStyle.Farbe.roehreBau)
            s.wand(m.links, m.ankunft, farbe, s.voll)
        }
        if weg != .keiner { eingang(s, m, farbe) }
        haus(s, m, grau: !zielDa || lage.art == .fehler || lage.art == .hotel, licht: steht)
    }

    /// Das Haus, an dessen Wand die Röhre ankommt: dieselbe Form wie überall in der App, nur groß. Licht brennt nur bei stehendem Tunnel.
    private func haus(_ s: RoehrenStift, _ m: RaumMasse, grau: Bool, licht: Bool) {
        let farbe: Color = grau ? HTStyle.Farbe.fern : HTStyle.Farbe.text
        let x: CGFloat = m.rechts, w: CGFloat = m.hausInnen
        let traufe: CGFloat = m.mitte - m.hausWand
        let first: CGFloat = traufe - m.dach
        /// Wo die Wand das Dach trifft.
        let knie: CGFloat = first + m.dach * w / m.hausHalb
        var koerper = Path()
        koerper.addLines([CGPoint(x: x - w, y: m.unten), CGPoint(x: x - w, y: knie), CGPoint(x: x, y: first), CGPoint(x: x + w, y: knie),
                          CGPoint(x: x + w, y: m.unten)])
        koerper.closeSubpath()
        s.ctx.fill(koerper, with: .color(grund))
        if licht { s.ctx.fill(koerper, with: .color(HTStyle.Farbe.schein)) }
        s.ctx.stroke(koerper, with: .color(farbe), style: s.voll)
        var dach = Path()
        dach.addLines([CGPoint(x: x - m.hausHalb, y: traufe), CGPoint(x: x, y: first), CGPoint(x: x + m.hausHalb, y: traufe)])
        s.ctx.stroke(dach, with: .color(farbe), style: s.voll)

        let q: CGFloat = min(w * 0.45, m.hausWand * 0.5)
        let glas = CGRect(x: x - q, y: m.mitte - q, width: 2 * q, height: 2 * q)
        let scheibe = Path(roundedRect: glas, cornerRadius: q * 0.2)
        if licht { s.ctx.fill(scheibe, with: .color(HTStyle.Farbe.licht)) }
        s.ctx.stroke(scheibe, with: .color(farbe), lineWidth: 2.4)
        let fein = StrokeStyle(lineWidth: 2, lineCap: .round)
        s.linie(x, glas.minY, x, glas.maxY, farbe, fein)
        s.linie(glas.minX, m.mitte, glas.maxX, m.mitte, farbe, fein)
    }

    /// Öffnung in der Wand: leer und dunkel, offen und hell, oder verschlossen.
    private func eingang(_ s: RoehrenStift, _ m: RaumMasse, _ farbe: Color) {
        let form = s.ellipse(m.links, m.halbBreit)
        let tinte = HTStyle.Farbe.text
        switch lage.art {
        case .gesperrt, .hotel:
            s.ctx.fill(form, with: .color(tinte))
            pause(s, CGPoint(x: m.links, y: m.mitte), halb: max(3.4, m.halbBreit * 0.24), hoch: m.halbHoch * 0.24, dick: 3, grund)
        case .tuer:
            s.ctx.fill(form, with: .color(grund))
            let b: CGFloat = m.halbBreit * 0.72, h: CGFloat = s.hoch * 0.82
            let blatt = Path(ellipseIn: CGRect(x: m.links - b, y: m.mitte - h, width: 2 * b, height: 2 * h))
            s.ctx.fill(blatt, with: .color(HTStyle.Farbe.roehreBau))
            s.ctx.stroke(blatt, with: .color(tinte), lineWidth: 2)
            let r: CGFloat = max(2.5, m.halbBreit * 0.13), x: CGFloat = m.links - m.halbBreit * 0.4
            s.ctx.fill(Path(ellipseIn: CGRect(x: x - r, y: m.mitte - r, width: 2 * r, height: 2 * r)), with: .color(tinte))
        case .steht:
            s.ctx.fill(form, with: .color(grund))
        case .offen, .baut, .unterbrochen, .still, .fehler:
            s.ctx.fill(form, with: .color(HTStyle.Farbe.roehreTief))
        }
        s.ctx.stroke(form, with: .color(farbe), style: s.voll)
    }

    private func kreuz(_ s: RoehrenStift, _ m: RaumMasse, x: CGFloat, q: CGFloat) {
        let stil = StrokeStyle(lineWidth: RaumMasse.strich + 1, lineCap: .round)
        s.linie(x - q, m.mitte - q, x + q, m.mitte + q, HTStyle.Farbe.schlecht, stil)
        s.linie(x - q, m.mitte + q, x + q, m.mitte - q, HTStyle.Farbe.schlecht, stil)
    }

    private func pause(_ s: RoehrenStift, _ mitte: CGPoint, halb: CGFloat, hoch: CGFloat, dick: CGFloat, _ farbe: Color) {
        let stil = StrokeStyle(lineWidth: dick, lineCap: .round)
        for x in [mitte.x - halb, mitte.x + halb] { s.linie(x, mitte.y - hoch, x, mitte.y + hoch, farbe, stil) }
    }

    // MARK: Daten

    private func daten(_ s: RoehrenStift, _ m: RaumMasse) {
        if lage.offeneDaten { strahlen(s, m) }
        switch lage.art {
        case .steht:
            fluss(s, m, farbe: HTStyle.Farbe.gut)
        case .baut:
            tasten(s, m)
        case .still:
            // Drei Punkte warten übereinander vor der Öffnung, nichts kommt hinaus.
            let x: CGFloat = (m.telefonX + m.telefon.width / 2 + m.links - m.halbBreit) / 2
            for i in -1...1 { s.punkt(x, m.mitte + CGFloat(i) * (2 * m.punkt + 4), HTStyle.Farbe.text) }
        case .offen, .unterbrochen, .gesperrt, .hotel, .fehler, .tuer:
            break
        }
    }

    /// Drei Strahlen vom iPhone in den Raum, nach außen blasser: Diese Daten sind offen.
    private func strahlen(_ s: RoehrenStift, _ m: RaumMasse) {
        let reihen: Int = m.reihen
        let ruhe: [Double] = [1, 0.65, 0.35]
        for strahl in -1...1 {
            for i in 0..<reihen {
                var weit: CGFloat = CGFloat(i)
                var staerke: Double = ruhe[i]
                if let phase {
                    let t: Double = (phase * 2 + Double(i) / Double(reihen)).truncatingRemainder(dividingBy: 1)
                    weit = CGFloat(t) * CGFloat(reihen - 1)
                    staerke = min(1, t * 8) * (1 - t)
                }
                let p: CGPoint = m.strahl(strahl, weit)
                s.punkt(p.x, p.y, HTStyle.Farbe.schlecht, staerke)
            }
        }
    }

    /// Verbunden: Punkte vom iPhone durch die Röhre bis ans Haus.
    private func fluss(_ s: RoehrenStift, _ m: RaumMasse, farbe: Color) {
        guard let phase else {
            for x in m.ruhePunkte { s.punkt(x, m.mitte, farbe) }
            return
        }
        for i in 0..<5 {
            let t: Double = (phase + Double(i) / 5).truncatingRemainder(dividingBy: 1)
            s.punkt(m.weg(CGFloat(t)), m.mitte, farbe, min(1, min(t, 1 - t) * 10))
        }
    }

    /// Aufbau: Punkte in Tinte laufen hinein und verblassen, bevor sie ankommen. Kein Fortschritt: Wie weit iOS ist, erfährt die App nicht.
    private func tasten(_ s: RoehrenStift, _ m: RaumMasse) {
        guard let phase else {
            for (i, x) in m.ruhePunkte.prefix(4).enumerated() { s.punkt(x, m.mitte, HTStyle.Farbe.text, 1 - Double(i) / 4) }
            return
        }
        for i in 0..<4 {
            let t: Double = (phase * 2 + Double(i) / 4).truncatingRemainder(dividingBy: 1)
            s.punkt(m.weg(CGFloat(t)), m.mitte, HTStyle.Farbe.text, min(1, t * 10) * (1 - t))
        }
    }

    // MARK: iPhone

    private func telefon(_ s: RoehrenStift, _ m: RaumMasse) {
        let t: CGSize = m.telefon
        let rahmen = CGRect(x: m.telefonX - t.width / 2, y: m.telefonOben, width: t.width, height: t.height)
        let form = Path(roundedRect: rahmen, cornerRadius: t.width * 0.22)
        let w: CGFloat = t.height >= 70 ? 2.8 : 2
        s.ctx.fill(form, with: .color(grund))
        s.ctx.stroke(form, with: .color(HTStyle.Farbe.text), lineWidth: w)
        let strich: CGFloat = t.width * 0.16, y: CGFloat = rahmen.maxY - max(5, t.height * 0.06)
        s.linie(m.telefonX - strich, y, m.telefonX + strich, y, HTStyle.Farbe.text, StrokeStyle(lineWidth: w - 0.4, lineCap: .round))
        zeichen(s, CGPoint(x: m.telefonX, y: m.mitte - t.height * 0.02), t.width * 0.48)
    }

    private func zeichen(_ s: RoehrenStift, _ mitte: CGPoint, _ weite: CGFloat) {
        switch lage.zeichen {
        case .schlossOffen: schloss(s, mitte, weite, offen: true, HTStyle.Farbe.schlecht)
        case .schlossZu: schloss(s, mitte, weite, offen: false, HTStyle.Farbe.gut)
        case .haken:
            let e: CGFloat = weite / 20
            var p = Path()
            p.move(to: CGPoint(x: mitte.x - 9 * e, y: mitte.y + e))
            p.addLine(to: CGPoint(x: mitte.x - 2.5 * e, y: mitte.y + 7.5 * e))
            p.addLine(to: CGPoint(x: mitte.x + 10 * e, y: mitte.y - 7 * e))
            s.ctx.stroke(p, with: .color(HTStyle.Farbe.gut), style: StrokeStyle(lineWidth: max(2, 3.2 * e), lineCap: .round, lineJoin: .round))
        case .pause:
            pause(s, mitte, halb: weite * 0.19, hoch: weite * 0.34, dick: max(2.4, weite * 0.15), HTStyle.Farbe.text)
        case .netz(let netz):
            netzZeichen(s, mitte, weite * 1.35, netz)
        }
    }

    private func schloss(_ s: RoehrenStift, _ mitte: CGPoint, _ weite: CGFloat, offen: Bool, _ farbe: Color) {
        let e: CGFloat = weite / 20
        let koerper = CGRect(x: mitte.x - 10 * e, y: mitte.y - 2 * e, width: 20 * e, height: 15 * e)
        s.ctx.fill(Path(roundedRect: koerper, cornerRadius: 3.5 * e), with: .color(farbe))
        var buegel = Path()
        let hoehe: CGFloat = mitte.y - (offen ? 10 : 7) * e
        buegel.move(to: CGPoint(x: mitte.x - 6 * e, y: koerper.minY + e))
        buegel.addLine(to: CGPoint(x: mitte.x - 6 * e, y: hoehe))
        buegel.addArc(center: CGPoint(x: mitte.x, y: hoehe), radius: 6 * e, startAngle: .degrees(180), endAngle: .degrees(offen ? 335 : 360), clockwise: false)
        if !offen { buegel.addLine(to: CGPoint(x: mitte.x + 6 * e, y: koerper.minY + e)) }
        s.ctx.stroke(buegel, with: .color(farbe), style: StrokeStyle(lineWidth: max(1.8, 2.8 * e), lineCap: .round, lineJoin: .round))
    }

    /// WLAN als Bögen, Mobilfunk als Balken, Kabel als Ring; ohne Netz ein Strich durch die Bögen.
    private func netzZeichen(_ s: RoehrenStift, _ mitte: CGPoint, _ weite: CGFloat, _ netz: NetzBild) {
        let farbe = HTStyle.Farbe.leise
        let stil = StrokeStyle(lineWidth: max(2, weite * 0.07), lineCap: .round)
        switch netz {
        case .wlan, .keines:
            let fuss = CGPoint(x: mitte.x, y: mitte.y + weite * 0.32)
            for r in [weite * 0.27, weite * 0.48, weite * 0.69] {
                var bogen = Path()
                bogen.addArc(center: fuss, radius: r, startAngle: .degrees(225), endAngle: .degrees(315), clockwise: false)
                s.ctx.stroke(bogen, with: .color(farbe), style: stil)
            }
            let k: CGFloat = max(1.5, weite * 0.055)
            s.ctx.fill(Path(ellipseIn: CGRect(x: fuss.x - k, y: fuss.y - k, width: 2 * k, height: 2 * k)), with: .color(farbe))
            guard netz == .keines else { return }
            let q: CGFloat = weite * 0.38
            s.linie(mitte.x - q, mitte.y - q, mitte.x + q, mitte.y + q, HTStyle.Farbe.text, stil)
        case .mobilfunk:
            let unten: CGFloat = mitte.y + weite * 0.3
            for i in 0..<4 {
                let x: CGFloat = mitte.x + (CGFloat(i) - 1.5) * weite * 0.2
                let hoch: CGFloat = weite * (0.12 + 0.16 * CGFloat(i))
                s.linie(x, unten, x, unten - hoch, farbe, stil)
            }
        case .anderes:
            let r: CGFloat = weite * 0.25
            s.ctx.stroke(Path(ellipseIn: CGRect(x: mitte.x - r, y: mitte.y - r, width: 2 * r, height: 2 * r)), with: .color(farbe), style: stil)
        }
    }
}
