import SwiftUI
import UIKit

/// Markenzeichen „Der Tunnel“: eine große Röhre, bündig mit der Überschrift, in der linken Öffnung das iPhone, in der rechten das Haus.
/// Jeder Zustand hat ein eigenes Bild und ist ohne Text und ohne Farbe zu erkennen (`RoehrenArt`).
/// Regel: Grün und Licht gibt es nur, wenn der Tunnel wirklich steht, auch nicht während des Aufbaus.
struct StreckeAnsicht: View {
    let art: RoehrenArt
    let groesse: RoehrenGroesse
    let befund: WLANBefund?
    let zuhauseName: String?
    /// Nur das Heimnetz läuft durch den Tunnel, das Internet direkt: schmale Röhre und daneben der offene Weg.
    var nurHeimnetz = false
    /// Vor der Anmeldeseite ohne Schutz: Die Tür steht offen, und etwas dringt hinaus. Sonst ist sie zu.
    var tuerOffen = false
    /// iPhone, WLAN und Ziel unter der Röhre.
    var mitNamen = true
    /// Neue Gestaltung (`LookVariant.bold`): Ohne Tunnel ist die Röhre nur grau vorgezeichnet, und die Daten laufen bis zum gezeichneten Netz.
    var neu = false
    /// Neue Gestaltung: Über den Namen steht, was sie sind: Gerät, WLAN, Ziel.
    var mitRollen = false
    /// Tipp auf den Namen des Ziels. Fehlt er, fehlt auch der Pfeil.
    var zumZiel: (() -> Void)?
    @Environment(\.accessibilityReduceMotion) private var wenigBewegung
    @Environment(\.dynamicTypeSize) private var schriftGroesse
    @Environment(\.htPlatz) private var platz
    @ScaledMetric(relativeTo: .body) private var faktor: CGFloat = 1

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

    /// Belegbilder und „Bewegung reduzieren“: Die Punkte stehen still.
    private var ruhig: Bool { wenigBewegung || UserDefaults.standard.bool(forKey: "seedDemo") }

    var body: some View {
        VStack(spacing: 10) {
            TimelineView(.animation(minimumInterval: 1 / 30, paused: ruhig || !art.bewegt)) { zeit in
                bild(phase: ruhig ? nil : zeit.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 8) / 8)
            }
            // Bewegt sind nur Aufbau, Schließen und die Deckel. Reißt der Tunnel ab, sind Grün und Licht sofort weg.
            .animation(bewegung, value: art)
            .frame(height: groesse.hoehe)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(vorleseText)
            // Die Namen darunter liest VoiceOver nicht einzeln vor.
            .accessibilityValue(Text(mitNamen && art != .tuer ? ortName : ""))
            // Bei sehr großer Schrift passen drei Spalten nicht: Dort steht „Café Hawelka → FRITZ!Box Wien“ in einer Zeile.
            if mitNamen {
                if schriftGroesse.isAccessibilitySize { wegZeile } else { namen }
            }
        }
    }

    private var bewegung: Animation? {
        switch art {
        case .steht: return wenigBewegung ? .easeInOut(duration: 0.3) : .linear(duration: TunnelBild.dauer)
        case .baut: return .easeOut(duration: 0.35)
        case .gesperrt, .hotel: return .easeOut(duration: 0.25)
        case .offen, .unterbrochen, .still, .fehler, .tuer: return nil
        }
    }

    /// Bei „Bewegung reduzieren“ ist jeder Zustand ein eigenes Bild, das überblendet; sonst wächst dasselbe Bild weiter.
    private func bild(phase: Double?) -> some View {
        ZStack {
            TunnelBild(art: art, masse: groesse.masse, zeit: art == .steht ? 1 : 0, deckel: art.hatDeckel ? 1 : 0, phase: phase,
                       rand: wlanOffen ? HTStyle.Farbe.schlecht : HTStyle.Farbe.leise, schmal: nurHeimnetz, mitHaus: zuhauseName != nil, tuerOffen: tuerOffen,
                       netz: neu ? NetzBild.von(befund) : nil)
                .id(wenigBewegung ? "\(art)" : "bewegt")
                .transition(.opacity)
        }
    }

    private var vorleseText: String {
        let ziel = zuhauseName ?? T("route.home")
        switch art {
        case .tuer: return T("route.a11y.door", befund?.name ?? T("route.network"))
        case .steht: return nurHeimnetz ? T("start.sentence.homeonly", ziel) : T("route.a11y.on", ziel)
        case .baut: return T("start.state.connecting")
        case .unterbrochen, .still: return T("route.a11y.lost")
        case .gesperrt, .hotel: return T("start.brake.title")
        case .offen, .fehler: return T("route.a11y.off")
        }
    }

    // MARK: Namen

    /// Name des WLANs, sonst was es ist: „WLAN“, „Mobilfunk“, „Kabel“, „Kein Netz“.
    private var ortName: String { befund?.name ?? T(befund?.netzKey ?? "route.network") }

    /// Was der mittlere Name ist. Heißt er schon „WLAN“ oder „Mobilfunk“, steht darüber „Netz“.
    private var ortRolle: String { T(befund?.name == nil ? "route.role.net" : "route.network") }

    private var namen: some View {
        let ziel = zuhauseName ?? T("route.home")
        let rolleSchrift = HTRolle.stunde.schrift(platz, gross: false, faktor: faktor)
        let rollen: NamenRollen? = mitRollen
            ? NamenRollen(telefon: T("route.role.device"), ort: ortRolle, ziel: T("start.target.yours"), punkt: rolleSchrift.punkt) : nil
        let schrift = HTRolle.name.schrift(platz, gross: false, faktor: faktor)
        let plan = NamenPlan.von(telefon: T("route.phone"), ort: ortName, ziel: ziel, breite: platz.zeile, pfeil: zumZiel == nil ? 0 : NamenReihe.pfeil,
                                 punkt: schrift.punkt, rollen: rollen)
        return NamenReihe(mitTelefon: plan.mitTelefon, zeilenHoehe: schrift.hoehe) {
            if plan.mitTelefon { NamenWort(zeilen: [T("route.phone")], seite: .leading, leise: !mitRollen, rolle: rollen?.telefon) }
            NamenWort(zeilen: plan.ort, seite: plan.mitTelefon ? .center : .leading, rolle: rollen?.ort)
            NamenWort(zeilen: plan.ziel, seite: .trailing, rolle: rollen?.ziel)
            if zumZiel != nil {
                Zeichen(art: .rechts, groesse: 12, strich: 2.2, farbe: HTStyle.Farbe.leise, zu: .name)
            }
        }
        .accessibilityHidden(true)
        .overlay(alignment: .topTrailing) {
            if let zumZiel {
                // Die ganze rechte Spalte führt zu „Zuhause“.
                Button(action: zumZiel) {
                    Color.clear
                        .frame(width: 140, height: HTStyle.Mass.minZiel + (mitRollen ? rolleSchrift.hoehe : 0))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .offset(y: -9)
                .accessibilityLabel(Text(verbatim: ziel + ", " + T("start.target.change.cap")))
            }
        }
    }

    @ViewBuilder private var wegZeile: some View {
        let ziel = zuhauseName ?? T("route.home")
        if let zumZiel {
            Button(action: zumZiel) { wegText(ziel, pfeil: true) }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(verbatim: ziel + ", " + T("start.target.change.cap")))
        } else {
            wegText(ziel, pfeil: false).accessibilityHidden(true)
        }
    }

    private func wegText(_ ziel: String, pfeil: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(mitRollen ? Self.wegMitRollen(rolle: ortRolle, ort: ortName, ziel: T("start.sub.target", ziel.unterRoehre)) : Self.weg(von: ortName, nach: ziel))
                .ht(.name, HTStyle.Farbe.text)
                .lineLimit(mitRollen ? 4 : 3)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            if pfeil { WeiterPfeil(zu: .name) }
        }
        .frame(minHeight: HTStyle.Mass.minZiel)
        .contentShape(Rectangle())
    }

    /// Der Pfeil hängt am Ziel: Bricht die Zeile um, steht er vor dem zweiten Namen.
    static func weg(von ort: String, nach ziel: String) -> String { ort.unterRoehre + " →\u{00A0}" + ziel.unterRoehre }

    /// „WLAN: Café Hawelka“ und darunter „Ziel: FRITZ!Box Wien“.
    static func wegMitRollen(rolle: String, ort: String, ziel: String) -> String { rolle + ": " + ort.unterRoehre + "\n" + ziel }
}

/// Neue Gestaltung: was die drei Namen unter der Röhre sind, und die Größe dieser kleinen Wörter.
struct NamenRollen: Equatable {
    let telefon: String
    let ort: String
    let ziel: String
    let punkt: CGFloat

    func breite(_ wort: String) -> CGFloat { HTMessung.breite(wort, punkt: punkt, gewicht: .regular) + 1 }
}

/// Neue Gestaltung: das Netz, in dem das iPhone gerade ist, als Zeichen in der Mitte des Wegs.
enum NetzBild: Equatable {
    case wlan, mobilfunk, anderes, keines

    static func von(_ b: WLANBefund?) -> NetzBild {
        guard let b else { return .wlan }
        guard b.sicherheit == .keinWLAN else { return .wlan }
        switch b.netz {
        case .kabel: return .anderes
        case .keines: return .keines
        case .mobilfunk, .wlan, nil: return .mobilfunk
        }
    }
}

/// Namen in höchstens zwei Zeilen, überall nach derselben Regel: Umbruch am Leerzeichen, in einem langen Namen nach „-“ und „_“, nie mitten im
/// Wort. Passt es dann noch nicht, fehlt das Ende.
enum NamenZeilen {
    static func breite(_ s: String, _ punkt: CGFloat) -> CGFloat { HTMessung.breite(s, punkt: punkt, gewicht: .semibold) + 1 }

    static func von(_ name: String, weite: CGFloat, punkt: CGFloat) -> [String] {
        var zeilen: [String] = [], jetzt = ""
        for stueck in stuecke(name, weite: weite, punkt: punkt) {
            let probe = jetzt + stueck
            if jetzt.isEmpty || breite(probe.trimmingCharacters(in: .whitespaces), punkt) <= weite {
                jetzt = probe
            } else if zeilen.isEmpty {
                zeilen.append(jetzt)
                jetzt = stueck
            } else {
                // Alles Weitere gehört zur zweiten Zeile und wird dort am Ende gekürzt.
                jetzt = probe
            }
        }
        zeilen.append(jetzt)
        zeilen = zeilen.map { $0.trimmingCharacters(in: .whitespaces) }
        // Schon das erste Wort ist zu lang: Danach kommt nichts mehr.
        if let erste = zeilen.first, breite(erste, punkt) > weite { return [gekuerzt(erste, weite: weite, punkt: punkt)] }
        return zeilen.map { gekuerzt($0, weite: weite, punkt: punkt) }
    }

    static func istGanz(_ zeilen: [String], _ name: String) -> Bool {
        zeilen.joined().filter { $0 != " " } == name.filter { $0 != " " }
    }

    /// Wörter samt Leerzeichen dahinter; eines, das allein nicht in die Zeile passt, in Teilen nach „-“ und „_“.
    private static func stuecke(_ name: String, weite: CGFloat, punkt: CGFloat) -> [String] {
        let woerter = name.split(separator: " ").map(String.init)
        return woerter.enumerated().flatMap { nr, wort -> [String] in
            var teile = [wort]
            if breite(wort, punkt) > weite {
                teile = [""]
                for z in wort {
                    teile[teile.count - 1].append(z)
                    if z == "-" || z == "_" { teile.append("") }
                }
                teile.removeAll { $0.isEmpty }
            }
            if nr < woerter.count - 1 { teile[teile.count - 1] += " " }
            return teile
        }
    }

    private static func gekuerzt(_ zeile: String, weite: CGFloat, punkt: CGFloat) -> String {
        guard breite(zeile, punkt) > weite else { return zeile }
        var rest = zeile
        while rest.count > 1, breite(rest + "…", punkt) > weite { rest.removeLast() }
        return rest.trimmingCharacters(in: .whitespaces) + "…"
    }
}

/// Was unter der Röhre steht. Passt der Name des WLANs nicht ganz zwischen iPhone und Ziel, entfällt „iPhone“ (es ist gezeichnet), und der Name
/// beginnt am linken Rand.
struct NamenPlan: Equatable {
    let mitTelefon: Bool
    let ort: [String]
    let ziel: [String]

    static func von(telefon: String, ort: String, ziel: String, breite: CGFloat, pfeil: CGFloat, punkt: CGFloat,
                    rollen: NamenRollen? = nil) -> NamenPlan {
        let wort = HTMessung.laengstesWort(ziel, punkt: punkt, gewicht: .semibold) + 1
        var rechtsZeilen = NamenZeilen.von(ziel, weite: NamenReihe.zielPlatz(breite: breite, pfeil: pfeil, wort: wort), punkt: punkt)
        // Bevor am Ziel etwas fehlt, bekommt es die halbe Breite.
        if !NamenZeilen.istGanz(rechtsZeilen, ziel) { rechtsZeilen = NamenZeilen.von(ziel, weite: breite / 2 - pfeil, punkt: punkt) }
        let zielName: CGFloat = rechtsZeilen.map { NamenZeilen.breite($0, punkt) }.max() ?? 0
        let zielBreite: CGFloat = max(zielName, rollen.map { $0.breite($0.ziel) } ?? 0)
        let telefonBreite: CGFloat = max(NamenZeilen.breite(telefon, punkt), rollen.map { $0.breite($0.telefon) } ?? 0)
        let ortRolle: CGFloat = rollen.map { $0.breite($0.ort) } ?? 0
        let rechts = breite - pfeil - zielBreite - NamenReihe.abstand
        let links = telefonBreite + NamenReihe.abstand
        let mitte = NamenZeilen.von(ort, weite: NamenReihe.mitte(breite: breite, links: links, rechts: rechts, eine: breite), punkt: punkt)
        if NamenZeilen.istGanz(mitte, ort), ortRolle <= max(0, rechts - links) || rollen == nil { return NamenPlan(mitTelefon: true, ort: mitte, ziel: rechtsZeilen) }
        return NamenPlan(mitTelefon: false, ort: NamenZeilen.von(ort, weite: rechts, punkt: punkt), ziel: rechtsZeilen)
    }
}

/// Ein Name unter der Röhre: 15 pt halbfett, die Zeilen stehen fest. Das iPhone kennt jeder: Es steht leiser da.
struct NamenWort: View {
    let zeilen: [String]
    let seite: TextAlignment
    var leise = false
    /// Kleines Wort darüber: „Gerät“, „WLAN“, „Dein Ziel“.
    var rolle: String?

    var body: some View {
        if let rolle {
            VStack(alignment: ausrichtung, spacing: 0) {
                Text(rolle).ht(.stunde, HTStyle.Farbe.leise).fixedSize()
                name
            }
        } else {
            name
        }
    }

    private var ausrichtung: HorizontalAlignment {
        switch seite {
        case .leading: return .leading
        case .center: return .center
        case .trailing: return .trailing
        }
    }

    private var name: some View {
        Text(zeilen.joined(separator: "\n"))
            .fontWeight(leise ? .regular : nil)
            .ht(.name, leise ? HTStyle.Farbe.leise : HTStyle.Farbe.text)
            .multilineTextAlignment(seite)
            .fixedSize()
    }
}

/// Unter der Röhre: links das iPhone, rechts das Ziel mit festem Platz für den Pfeil, dazwischen das WLAN, wenn es geht in der Mitte.
/// Nichts ragt über den Rand, und keiner reicht in den Nachbarn.
struct NamenReihe: Layout {
    /// Platz des Pfeils am rechten Rand: 6 breit, 6 Luft.
    static let pfeil: CGFloat = 12
    static let abstand: CGFloat = 12

    /// Breite des WLAN-Namens zwischen linker und rechter Grenze. `eine` = Breite in einer Zeile; passt die nicht, bricht er um.
    static func mitte(breite: CGFloat, links: CGFloat, rechts: CGFloat, eine: CGFloat) -> CGFloat {
        min(eine, max(0, min(breite * 0.4, rechts - links)))
    }

    /// Mitte des WLAN-Namens: unter der Mitte der Röhre. Rückte er dort bis auf weniger als `eng` an einen Nachbarn, steht er mitten im
    /// freien Platz zwischen beiden.
    static let eng: CGFloat = 32
    static func ortMitte(breite: CGFloat, links: CGFloat, rechts: CGFloat, weite: CGFloat) -> CGFloat {
        let luft = min(breite / 2 - weite / 2 - (links - abstand), rechts + abstand - breite / 2 - weite / 2)
        return luft >= eng ? breite / 2 : (links + rechts) / 2
    }

    /// Platz für das Ziel ohne den Pfeil: 45 % der Breite, für ein langes erstes Wort bis zur Hälfte. „Ferienwohnung“ bricht nicht im Wort.
    static func zielPlatz(breite: CGFloat, pfeil: CGFloat, wort: CGFloat) -> CGFloat {
        (max(breite * 0.45 - pfeil, min(wort, breite * 0.5 - pfeil))).rounded(.down)
    }

    /// Ohne Telefon beginnt der Name des WLANs am linken Rand.
    var mitTelefon = true

    private func teile(_ s: Subviews) -> (telefon: LayoutSubview?, ort: LayoutSubview, ziel: LayoutSubview, pfeil: LayoutSubview?)? {
        let ab = mitTelefon ? 1 : 0
        guard s.count >= ab + 2 else { return nil }
        return (mitTelefon ? s[0] : nil, s[ab], s[ab + 1], s.count > ab + 2 ? s[ab + 2] : nil)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        CGSize(width: proposal.width ?? 335, height: subviews.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0)
    }

    func placeSubviews(in rahmen: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let t = teile(subviews) else { return }
        let pfeil = t.pfeil == nil ? 0 : Self.pfeil, ort = t.ort.sizeThatFits(.unspecified), ziel = t.ziel.sizeThatFits(.unspecified)
        var x: CGFloat = 0
        if let telefon = t.telefon {
            telefon.place(at: rahmen.origin, anchor: .topLeading, proposal: .unspecified)
            let links = telefon.sizeThatFits(.unspecified).width + Self.abstand, rechts = rahmen.width - pfeil - ziel.width - Self.abstand
            x = max(links, Self.ortMitte(breite: rahmen.width, links: links, rechts: rechts, weite: ort.width) - ort.width / 2)
        }
        t.ort.place(at: CGPoint(x: rahmen.minX + x, y: rahmen.minY), anchor: .topLeading, proposal: .unspecified)
        t.ziel.place(at: CGPoint(x: rahmen.maxX - pfeil, y: rahmen.minY), anchor: .topTrailing, proposal: .unspecified)
        // An der letzten Zeile des Ziels, Spitze am Rand (im Raster von 24 endet das Zeichen bei 15,5).
        t.pfeil?.place(at: CGPoint(x: rahmen.maxX + 3, y: rahmen.minY + ziel.height - zeilenHoehe / 2), anchor: .trailing, proposal: .unspecified)
    }

    /// Höhe einer Zeile.
    var zeilenHoehe: CGFloat = 20
}

extension String {
    /// „FRITZ!Box Wien“ bricht nur am Leerzeichen, nie nach dem Ausrufezeichen und nie mitten im Wort.
    var nurAmLeerzeichen: String {
        split(separator: " ", omittingEmptySubsequences: false).map { wort in wort.map { String($0) }.joined(separator: "\u{2060}") }.joined(separator: " ")
    }

    /// Namen im Fließtext und in der Zeile bei größter Schrift: Ein kurzes Wort bricht nie, ein langes nur nach Bindestrich und Unterstrich,
    /// solange seine Teile in die Zeile passen.
    var unterRoehre: String {
        split(separator: " ", omittingEmptySubsequences: false).map { wort -> String in
            guard wort.count > 16 else { return String(wort).nurAmLeerzeichen }
            return wort.replacingOccurrences(of: "-", with: "-\u{200B}").replacingOccurrences(of: "_", with: "_\u{200B}")
        }.joined(separator: " ")
    }
}

/// Was die Röhre zeigt.
enum RoehrenArt: Equatable, CaseIterable {
    /// Kein Tunnel: gestrichelt, oben undicht, Punkte entweichen.
    case offen
    /// Im Aufbau: ein Stück in Tinte, der Rest grau gestrichelt.
    case baut
    /// Verbunden: grün, Licht im Haus.
    case steht
    /// Abgerissen: rote Bruchkanten, Punkte entweichen durch die Lücke.
    case unterbrochen
    /// Abgerissen, aber nichts kommt hinaus: Kanten in Tinte, Punkte stauen sich.
    case still
    /// Notbremse: kein Bruch, beide Enden mit einem Deckel verschlossen.
    case gesperrt
    /// Notbremse nach einem Fehlversuch, vielleicht im Hotel: ein Deckel, dahinter der Weg nach Hause gestrichelt.
    case hotel
    /// Fehlversuch: abgebrochene Röhre, Kreuz, graues Haus.
    case fehler
    /// Anmeldeseite: Die Röhre endet an einer Tür.
    case tuer

    /// Geschlossen und grün nur bei `.verbunden`: weder im Aufbau noch beim Trennen oder nach einem Fehler.
    static func von(_ z: TunnelZustand, fehler: Bool, unterbrochen: Bool = false, anmelden: Bool = false, bremse: Bool = false, still: Bool = false) -> RoehrenArt {
        switch z {
        case .verbunden: return .steht
        case .verbindet:
            guard unterbrochen else { return .baut }
            return bremse ? .gesperrt : (still ? .still : .unterbrochen)
        case .trennt: return .offen
        case .aus, .nichtEingerichtet:
            if anmelden { return .tuer }
            if fehler { return bremse ? .hotel : .fehler }
            return bremse ? .gesperrt : .offen
        }
    }

    var istGruen: Bool { self == .steht }
    var hatDeckel: Bool { self == .gesperrt || self == .hotel }
    /// Laufen Punkte oder Striche?
    var bewegt: Bool { self == .offen || self == .baut || self == .steht || self == .unterbrochen }
}

/// Alle Größen der Röhre. Welche gilt, entscheiden Gerät, Schrift und wie viel darunter stehen muss, nie der Zustand allein.
enum RoehrenGroesse: CaseIterable {
    /// `sehrGross` auf Plus und Pro Max, `gross` auf den übrigen und dem iPhone mini, `mittel` auf dem iPhone SE. `halbgross` und `kompakt`
    /// machen Platz, wo mehr darunter steht oder die Schrift sehr groß ist.
    case sehrGross, gross, halbgross, mittel, kompakt, klein, winzig, bau, mini

    var masse: TunnelMasse {
        switch self {
        case .sehrGross: return TunnelMasse(halbBreit: 58, halbHoch: 158, luft: 24, haus: 76, telefon: CGSize(width: 40, height: 71), punkt: 6.5, riss: 27, kante: 10, strich: 3)
        case .gross: return TunnelMasse(halbBreit: 48, halbHoch: 132, luft: 24, haus: 66, telefon: CGSize(width: 34, height: 61), punkt: 6, riss: 26, kante: 10, strich: 3)
        case .halbgross: return TunnelMasse(halbBreit: 40, halbHoch: 96, luft: 24, haus: 54, telefon: CGSize(width: 28, height: 50), punkt: 5.5, riss: 25, kante: 10, strich: 3)
        case .mittel: return TunnelMasse(halbBreit: 38, halbHoch: 90, luft: 20, haus: 49, telefon: CGSize(width: 26, height: 47), punkt: 5, riss: 22, kante: 8, strich: 2.8)
        case .kompakt: return TunnelMasse(halbBreit: 29, halbHoch: 58, luft: 20, haus: 38, telefon: CGSize(width: 20, height: 36), punkt: 4.5, riss: 20, kante: 8, strich: 2.6)
        case .klein: return TunnelMasse(halbBreit: 23, halbHoch: 45, luft: 14, haus: 30, telefon: CGSize(width: 15, height: 27), punkt: 4, riss: 16, kante: 5, strich: 2.4)
        case .winzig: return TunnelMasse(halbBreit: 17, halbHoch: 30, luft: 12, haus: 22, telefon: CGSize(width: 11, height: 20), punkt: 3.5, riss: 14, kante: 4, strich: 2.2)
        case .bau: return TunnelMasse(halbBreit: 21, halbHoch: 37, luft: 2, haus: 28, telefon: CGSize(width: 13, height: 24), punkt: 3.5, riss: 14, kante: 4, strich: 2.4)
        case .mini: return TunnelMasse(halbBreit: 13, halbHoch: 21, luft: 2, haus: 16, telefon: CGSize(width: 8, height: 15), punkt: 3, riss: 10, kante: 3, strich: 2)
        }
    }

    var hoehe: CGFloat { masse.hoehe }

    /// Unterwegs. `mehrDarunter`: Unter der Röhre steht mehr als sonst, zum Beispiel die Bescheid-Frage oder der Hotel-Satz.
    static func start(_ platz: HTPlatz, gross: Bool, mehrDarunter: Bool, steht: Bool) -> RoehrenGroesse {
        if gross {
            guard mehrDarunter else { return platz.klein ? .winzig : .kompakt }
            return platz.schmal && steht ? .mini : (platz.klein ? .winzig : .klein)
        }
        if platz.schmal { return mehrDarunter ? (steht ? .mini : .winzig) : .klein }
        if platz.klein, !platz.hoch { return mehrDarunter ? .kompakt : .mittel }
        if platz.hoch, !platz.klein { return mehrDarunter ? .gross : .sehrGross }
        return mehrDarunter ? .halbgross : .gross
    }

    /// Einrichten.
    static func einrichten(_ platz: HTPlatz, gross: Bool) -> RoehrenGroesse {
        platz.schmal || gross ? .mini : (platz.klein ? .winzig : .bau)
    }
}

/// Lage aller Teile der Zeichnung in pt. Getestet: Kein Zeichen und kein Punkt berührt eine Linie, und die Röhre schließt links und rechts
/// mit dem Text ab, auch auf dem kleinsten iPhone.
struct TunnelMasse: Equatable {
    /// Halbe Breite und halbe Höhe einer Öffnung.
    let halbBreit: CGFloat
    let halbHoch: CGFloat
    /// Luft über der Wand für die entweichenden Punkte.
    let luft: CGFloat
    let haus: CGFloat
    let telefon: CGSize
    let punkt: CGFloat
    /// Halbe Lücke im Dach, durch die ohne Tunnel alles entweicht, und wie weit die gerissenen Kanten hineinragen.
    let riss: CGFloat
    let kante: CGFloat
    let strich: CGFloat

    var oben: CGFloat { luft }
    var mitte: CGFloat { luft + halbHoch }
    var unten: CGFloat { luft + 2 * halbHoch }
    var hoehe: CGFloat { (unten + strich / 2 + 1).rounded() }
    /// Mitte der linken und der rechten Öffnung bei dieser Breite.
    var links: CGFloat { strich / 2 + halbBreit }
    func rechts(_ breite: CGFloat) -> CGFloat { breite - links }
    /// Mitte des ersten und letzten Punkts: 12 pt Luft zu jeder Öffnung.
    var ersterPunkt: CGFloat { links + halbBreit + 12 + punkt }
    func letzterPunkt(_ breite: CGFloat) -> CGFloat { breite - ersterPunkt }
    /// Neue Gestaltung: Breite des Netz-Zeichens in der Mitte, Mitte des letzten Punkts davor (8 pt Luft) und wie viele Punkte dorthin passen.
    var netz: CGFloat { haus * 0.8 }
    func netzPunkt(_ loch: CGFloat) -> CGFloat { loch - netz / 2 - 8 - punkt }
    func netzPunkte(_ loch: CGFloat) -> Int { min(3, max(0, Int((netzPunkt(loch) - ersterPunkt) / (2 * punkt + 5))) + 1) }
    /// Geschlossene Tür mitten im Weg.
    var tuerBreite: CGFloat { halbBreit * 1.15 }
    /// Halbe Lücke des abgerissenen Tunnels.
    var halbeLuecke: CGFloat { halbBreit >= 38 ? 22 : 16 }
    /// Halbe Breite eines Deckels und sein Abstand von der Mitte.
    var deckel: CGFloat { min(24, halbBreit * 0.62) }
    var deckelAbstand: CGFloat { deckel + (halbBreit >= 38 ? 11 : 10) }
    var takt: CGFloat { halbBreit >= 40 ? 8 : 6 }

    /// Abstand einer Stelle zur Linie der Öffnung um `x` (innen positiv), waagrecht gemessen.
    func luft(x: CGFloat, y: CGFloat, um oeffnung: CGFloat) -> CGFloat {
        let anteil = min(1, abs(y - mitte) / halbHoch)
        return halbBreit * (1 - anteil * anteil).squareRoot() - abs(x - oeffnung) - strich / 2
    }
}

/// Das Haus der App: Dach, Wände und ein Fenster mit Kreuz. Licht brennt nur, wenn der Tunnel dorthin steht. Kantenlänge 34 Einheiten.
enum HausForm {
    /// Umriss und Fenster, mittig um `mitte`, `breite` pt breit (Dachüberstand eingerechnet).
    static func umriss(_ mitte: CGPoint, breite: CGFloat) -> Path {
        let s = breite / 34
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: mitte.x + x * s, y: mitte.y + y * s) }
        var haus = Path()
        haus.addLines([p(-16, -2), p(0, -16), p(16, -2)])
        haus.addLines([p(-12, -5), p(-12, 16), p(12, 16), p(12, -5)])
        return haus
    }

    static func fenster(_ mitte: CGPoint, breite: CGFloat) -> CGRect {
        let s = breite / 34
        return CGRect(x: mitte.x - 6.8 * s, y: mitte.y - 2.6 * s, width: 13.6 * s, height: 13.6 * s)
    }

    /// Linie, die zur Größe passt.
    static func linie(_ breite: CGFloat) -> CGFloat { breite >= 40 ? 2.4 : (breite >= 26 ? 2 : 1.6) }

    static func zeichnen(_ ctx: GraphicsContext, mitte: CGPoint, breite: CGFloat, farbe: Color, licht: CGFloat) {
        let w = linie(breite)
        ctx.stroke(umriss(mitte, breite: breite), with: .color(farbe), style: StrokeStyle(lineWidth: w, lineCap: .round, lineJoin: .round))
        let glas = fenster(mitte, breite: breite), scheibe = Path(roundedRect: glas, cornerRadius: glas.width * 0.1)
        if licht > 0 { ctx.fill(scheibe, with: .color(HTStyle.Farbe.licht.opacity(Double(licht)))) }
        ctx.stroke(scheibe, with: .color(farbe), style: StrokeStyle(lineWidth: w * 0.85, lineJoin: .round))
        guard breite >= 26 else { return }
        var kreuz = Path()
        kreuz.addLines([CGPoint(x: glas.midX, y: glas.minY), CGPoint(x: glas.midX, y: glas.maxY)])
        kreuz.addLines([CGPoint(x: glas.minX, y: glas.midY), CGPoint(x: glas.maxX, y: glas.midY)])
        ctx.stroke(kreuz, with: .color(farbe), style: StrokeStyle(lineWidth: w * 0.7, lineCap: .round))
    }
}

/// Dasselbe Haus klein in Listen, mit Licht nur bei bestehender Verbindung.
struct HausBild: View {
    let licht: Bool
    var groesse: CGFloat = 34

    var body: some View {
        Canvas { ctx, platz in
            HausForm.zeichnen(ctx, mitte: CGPoint(x: platz.width / 2, y: platz.height / 2), breite: groesse - 4, farbe: HTStyle.Farbe.text, licht: licht ? 1 : 0)
        }
        .frame(width: groesse, height: groesse)
        .accessibilityHidden(true)
    }
}

/// Werkzeug für alle Röhren: Linien, Öffnungen, Bruchkanten, iPhone und Haus.
struct RoehrenStift {
    let ctx: GraphicsContext
    let m: TunnelMasse
    /// Niedrigere Röhre bei „nur Heimnetz“.
    let hoch: CGFloat
    let grund: Color
    var lauf: CGFloat = 0

    var oben: CGFloat { m.mitte - hoch }
    var unten: CGFloat { m.mitte + hoch }
    var voll: StrokeStyle { StrokeStyle(lineWidth: m.strich, lineCap: .round, lineJoin: .round) }
    var gestrichelt: StrokeStyle { StrokeStyle(lineWidth: m.strich - 0.4, lineCap: .round, dash: [m.takt, m.takt + 2], dashPhase: lauf) }

    func linie(_ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat, _ farbe: Color, _ stil: StrokeStyle) {
        var p = Path()
        p.move(to: CGPoint(x: x1, y: y1))
        p.addLine(to: CGPoint(x: x2, y: y2))
        ctx.stroke(p, with: .color(farbe), style: stil)
    }

    func wand(_ von: CGFloat, _ bis: CGFloat, _ farbe: Color, _ stil: StrokeStyle) {
        guard bis > von else { return }
        linie(von, oben, bis, oben, farbe, stil)
        linie(von, unten, bis, unten, farbe, stil)
    }

    func ellipse(_ x: CGFloat, _ halb: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x - halb, y: oben, width: 2 * halb, height: 2 * hoch))
    }

    func flaeche(_ von: CGFloat, _ bis: CGFloat, _ farbe: Color) {
        ctx.fill(Path(CGRect(x: von, y: oben, width: max(0, bis - von), height: 2 * hoch)), with: .color(farbe))
    }

    /// Vorderes Ende einer Röhre im Bau, überall mit derselben klaren Kante. Die Fläche danach verdeckt ihre hintere Hälfte.
    func front(_ x: CGFloat, _ innen: Color, rand: Color) {
        let form = ellipse(x, m.halbBreit)
        ctx.fill(form, with: .color(innen))
        ctx.stroke(form, with: .color(rand), style: voll)
    }

    /// `schein`: So hell fällt das Licht aus dem Fenster in die Öffnung.
    func oeffnung(_ x: CGFloat, _ farbe: Color, _ stil: StrokeStyle, schein: CGFloat = 0) {
        let form = ellipse(x, m.halbBreit)
        ctx.fill(form, with: .color(grund))
        if schein > 0 { ctx.fill(form, with: .color(HTStyle.Farbe.schein.opacity(Double(schein)))) }
        ctx.stroke(form, with: .color(farbe), style: stil)
    }

    func punkt(_ x: CGFloat, _ y: CGFloat, _ farbe: Color, _ staerke: Double = 1) {
        let r = m.punkt
        ctx.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)), with: .color(farbe.opacity(staerke)))
    }

    /// Ein Stück Röhre von `anfang` bis zu einer Bruchkante bei `x`; `seite` 1: nach rechts offen, -1: nach links.
    func bruchstueck(von anfang: CGFloat, bis x: CGFloat, _ seite: CGFloat, kante: Color) {
        let z = hoch / 7.5 * seite
        let ecken = [CGPoint(x: x, y: oben), CGPoint(x: x - 0.9 * z, y: oben + hoch * 0.5), CGPoint(x: x + 0.3 * z, y: oben + hoch * 0.9),
                     CGPoint(x: x - 1.1 * z, y: oben + hoch * 1.35), CGPoint(x: x, y: unten)]
        var form = Path()
        form.addLines(ecken + [CGPoint(x: anfang, y: unten), CGPoint(x: anfang, y: oben)])
        form.closeSubpath()
        ctx.fill(form, with: .color(HTStyle.Farbe.roehreBau))
        wand(min(anfang, x), max(anfang, x), HTStyle.Farbe.text, voll)
        var rand = Path()
        rand.addLines(ecken)
        ctx.stroke(rand, with: .color(kante), style: voll)
    }

    /// Voller Deckel in Tinte, `zu` 0…1: Er gleitet von oben herein. Mit Pausenzeichen links.
    func deckel(_ x: CGFloat, zu: CGFloat, pause: Bool) {
        let form = ellipse(x, m.deckel), tinte = HTStyle.Farbe.text, hub = (1 - zu) * 2 * hoch
        var innen = ctx
        innen.clip(to: form)
        innen.translateBy(x: 0, y: -hub)
        innen.fill(form, with: .color(tinte))
        ctx.stroke(form, with: .color(tinte), style: voll)
        guard pause else { return }
        let a = m.halbBreit * 0.17, h = m.halbHoch * 0.15, stil = StrokeStyle(lineWidth: max(3, m.halbBreit * 0.13), lineCap: .round)
        for q in [-a, a] {
            var balken = Path()
            balken.move(to: CGPoint(x: x + q, y: m.mitte - h))
            balken.addLine(to: CGPoint(x: x + q, y: m.mitte + h))
            innen.stroke(balken, with: .color(grund), style: stil)
        }
    }

    func telefon(_ x: CGFloat) {
        let t = m.telefon, w: CGFloat = m.haus >= 38 ? 2.2 : 1.6, stil = StrokeStyle(lineWidth: w, lineCap: .round)
        let rahmen = CGRect(x: x - t.width / 2, y: m.mitte - t.height / 2, width: t.width, height: t.height)
        ctx.stroke(Path(roundedRect: rahmen, cornerRadius: t.width / 4), with: .color(HTStyle.Farbe.text), lineWidth: w)
        linie(x - t.width * 0.14, m.mitte + t.height * 0.35, x + t.width * 0.14, m.mitte + t.height * 0.35, HTStyle.Farbe.text, stil)
    }

    func haus(_ x: CGFloat, grau: Bool, licht: CGFloat) {
        HausForm.zeichnen(ctx, mitte: CGPoint(x: x, y: m.mitte), breite: m.haus, farbe: grau ? HTStyle.Farbe.fern : HTStyle.Farbe.text, licht: licht)
    }
}

/// Zeichnung der Röhre auf „Unterwegs“. `zeit` läuft beim Verbinden von 0 nach 1: in 0,9 s wächst das Grün bis ans Haus, dann geht dort in
/// 0,4 s das Licht an und fällt in die rechte Öffnung: angekommen. `deckel` schließt sie bei gezogener Notbremse.
struct TunnelBild: View, Animatable {
    let art: RoehrenArt
    let masse: TunnelMasse
    var zeit: CGFloat
    var deckel: CGFloat
    /// 0…1, läuft im Kreis: Weg der Punkte und Lauf der Striche im Aufbau. nil: Alles steht still.
    let phase: Double?
    let rand: Color
    let schmal: Bool
    let mitHaus: Bool
    var tuerOffen = false
    /// Neue Gestaltung: Zeichen des Netzes in der Mitte. nil: die bisherige Zeichnung mit der undichten Röhre.
    var netz: NetzBild?
    @Environment(\.htGrund) private var grund

    static let dauer = 1.3
    /// So weit steht die Wand im Aufbau. Kein Fortschritt: Wie weit iOS ist, erfährt die App nicht.
    static let bau: CGFloat = 0.42

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(zeit, deckel) }
        set {
            zeit = newValue.first
            deckel = newValue.second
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
            var stift = RoehrenStift(ctx: ctx, m: masse, hoch: masse.halbHoch * (schmal && art == .steht ? 0.62 : 1), grund: grund)
            // Im Aufbau wandern die Striche zum Haus: Es tut sich etwas, ohne einen Fortschritt vorzugeben.
            if art == .baut, let phase { stift.lauf = -CGFloat(phase) * (masse.takt * 2 + 2) * 10 }
            zeichnen(stift, groesse.width)
        }
    }

    private func zeichnen(_ s: RoehrenStift, _ breite: CGFloat) {
        let links = masse.links, rechts = masse.rechts(breite), loch = breite / 2
        let tinte = HTStyle.Farbe.text, fern = HTStyle.Farbe.fern, rot = HTStyle.Farbe.schlecht
        var linkeFarbe = tinte, rechteFarbe = tinte, linkerStil = s.voll, rechterStil = s.voll
        var rechtsOffen = true, grau = !mitHaus, licht: CGFloat = 0

        switch art {
        case .offen:
            // Neu: Der Tunnel ist nur grau vorgezeichnet, denn es gibt ihn noch nicht.
            if netz == nil { offeneWand(s, links, rechts, loch) } else { s.wand(links, rechts, fern, s.gestrichelt) }
            linkeFarbe = netz == nil ? rand : fern
            rechteFarbe = linkeFarbe
            linkerStil = s.gestrichelt
            rechterStil = s.gestrichelt
        case .baut:
            let ende = links + (rechts - links) * Self.bau
            s.front(ende, HTStyle.Farbe.roehreBau, rand: tinte)
            s.flaeche(links, ende, HTStyle.Farbe.roehreBau)
            s.wand(links, ende, tinte, s.voll)
            s.wand(ende + masse.takt, rechts, fern, s.gestrichelt)
            rechteFarbe = fern
            rechterStil = s.gestrichelt
        case .steht:
            let stand = Self.stand(zeit), fertig = stand.zu > 0.99, gruen = HTStyle.Farbe.gut
            let ende = fertig ? rechts : links + (rechts - links) * (Self.bau + (1 - Self.bau) * stand.zu)
            if !fertig { s.front(ende, HTStyle.Farbe.roehreInnen, rand: gruen) }
            s.flaeche(links, ende, HTStyle.Farbe.roehreInnen)
            s.wand(links, ende, gruen, s.voll)
            if !fertig { s.wand(ende + masse.takt, rechts, fern, s.gestrichelt) }
            linkeFarbe = gruen
            rechteFarbe = fertig ? gruen : fern
            rechterStil = fertig ? s.voll : s.gestrichelt
            licht = stand.licht
            if fertig { verkehr(s, breite) }
        case .unterbrochen, .still:
            let g = masse.halbeLuecke, kante = art == .still ? tinte : rot
            s.bruchstueck(von: links, bis: loch - g, 1, kante: kante)
            s.bruchstueck(von: rechts, bis: loch + g, -1, kante: kante)
        case .gesperrt:
            let g = masse.deckelAbstand
            s.flaeche(links, loch - g, HTStyle.Farbe.roehreBau)
            s.flaeche(loch + g, rechts, HTStyle.Farbe.roehreBau)
            s.wand(links, loch - g, tinte, s.voll)
            s.wand(loch + g, rechts, tinte, s.voll)
            s.deckel(loch - g, zu: deckel, pause: true)
            s.deckel(loch + g, zu: deckel, pause: false)
        case .hotel:
            let ende = loch - masse.halbBreit * 0.1
            s.flaeche(links, ende, HTStyle.Farbe.roehreBau)
            s.wand(links, ende, tinte, s.voll)
            s.wand(ende + masse.deckel + 14, rechts, fern, s.gestrichelt)
            s.deckel(ende, zu: deckel, pause: true)
            rechteFarbe = fern
            rechterStil = s.gestrichelt
            grau = true
        case .fehler:
            let ende = links + (rechts - links) * 0.6
            s.bruchstueck(von: links, bis: ende, 1, kante: tinte)
            let x = (ende + rechts - masse.haus / 2) / 2, q: CGFloat = masse.halbBreit >= 40 ? 11 : (masse.halbBreit >= 29 ? 8 : 5)
            let stil = StrokeStyle(lineWidth: masse.strich + 1, lineCap: .round)
            s.linie(x - q, masse.mitte - q, x + q, masse.mitte + q, rot, stil)
            s.linie(x - q, masse.mitte + q, x + q, masse.mitte - q, rot, stil)
            rechtsOffen = false
            grau = true
        case .tuer:
            tuer(s, links, rechts, loch)
            rechteFarbe = fern
            rechterStil = s.gestrichelt
        }

        s.oeffnung(links, linkeFarbe, linkerStil)
        if rechtsOffen { s.oeffnung(rechts, rechteFarbe, rechterStil, schein: licht) }
        if art == .offen, let netz {
            bisZumNetz(s, loch, netz)
        } else if art == .offen || art == .unterbrochen {
            entweichen(s, loch)
        }
        if art == .still { stau(s, loch) }
        s.telefon(links)
        s.haus(rechts, grau: grau, licht: licht)
    }

    private func offeneWand(_ s: RoehrenStift, _ links: CGFloat, _ rechts: CGFloat, _ loch: CGFloat) {
        let m = masse, rund = StrokeStyle(lineWidth: m.strich - 0.4, lineCap: .round)
        s.linie(links, s.oben, loch - m.riss, s.oben, rand, s.gestrichelt)
        s.linie(loch + m.riss, s.oben, rechts, s.oben, rand, s.gestrichelt)
        s.linie(links, s.unten, rechts, s.unten, rand, s.gestrichelt)
        for q in [CGFloat(-1), 1] {
            s.linie(loch + q * m.riss, s.oben, loch + q * (m.riss - m.kante), s.oben - m.kante * 1.6, rand, rund)
        }
    }

    /// Neue Gestaltung ohne Tunnel: Punkte laufen vom iPhone bis zum Netz und enden dort. Nach Hause führt noch nichts.
    private func bisZumNetz(_ s: RoehrenStift, _ loch: CGFloat, _ netz: NetzBild) {
        let m = masse
        guard netz != .keines else { return }
        netzZeichen(s, CGPoint(x: loch, y: m.mitte), m.netz, netz)
        let von: CGFloat = m.ersterPunkt
        let weg: CGFloat = m.netzPunkt(loch) - von
        let zahl = m.netzPunkte(loch)
        for i in 0..<zahl {
            if let phase {
                let t = (phase * 2 + Double(i) / Double(zahl)).truncatingRemainder(dividingBy: 1)
                // Am Anfang und am Ende blenden sie: Kein Punkt springt.
                s.punkt(von + weg * CGFloat(t), m.mitte, rand, min(1, min(t, 1 - t) * 6))
            } else {
                let t: CGFloat = zahl == 1 ? 0.5 : CGFloat(i) / CGFloat(zahl - 1)
                s.punkt(von + weg * t, m.mitte, rand)
            }
        }
    }

    /// WLAN als Bögen, Mobilfunk als Balken, alles andere als Ring; so breit wie `weite`.
    private func netzZeichen(_ s: RoehrenStift, _ mitte: CGPoint, _ weite: CGFloat, _ netz: NetzBild) {
        let stil = StrokeStyle(lineWidth: max(2, weite * 0.085), lineCap: .round)
        switch netz {
        case .wlan:
            let fuss = CGPoint(x: mitte.x, y: mitte.y + weite * 0.32)
            for r in [weite * 0.3, weite * 0.5, weite * 0.7] {
                var bogen = Path()
                bogen.addArc(center: fuss, radius: r, startAngle: .degrees(225), endAngle: .degrees(315), clockwise: false)
                s.ctx.stroke(bogen, with: .color(rand), style: stil)
            }
            let k = weite * 0.075
            s.ctx.fill(Path(ellipseIn: CGRect(x: fuss.x - k, y: fuss.y - k, width: 2 * k, height: 2 * k)), with: .color(rand))
        case .mobilfunk:
            let unten = mitte.y + weite * 0.3
            for i in 0..<4 {
                let x = mitte.x + (CGFloat(i) - 1.5) * weite * 0.22
                s.linie(x, unten, x, unten - weite * (0.12 + 0.16 * CGFloat(i)), rand, stil)
            }
        case .anderes:
            let r = weite * 0.25
            s.ctx.stroke(Path(ellipseIn: CGRect(x: mitte.x - r, y: mitte.y - r, width: 2 * r, height: 2 * r)), with: .color(rand), style: stil)
        case .keines:
            break
        }
    }

    private func tuer(_ s: RoehrenStift, _ links: CGFloat, _ rechts: CGFloat, _ loch: CGFloat) {
        let m = masse, anfang = loch - m.tuerBreite / 2, blatt = CGRect(x: anfang, y: s.oben, width: m.tuerBreite, height: 2 * s.hoch)
        s.flaeche(links, anfang, HTStyle.Farbe.roehreBau)
        s.wand(links, anfang, HTStyle.Farbe.text, s.voll)
        s.ctx.fill(Path(blatt), with: .color(grund))
        s.ctx.stroke(Path(blatt), with: .color(HTStyle.Farbe.text), style: s.voll)
        let r = m.punkt * 0.8, griffHoehe = m.mitte + s.hoch * 0.06
        if tuerOffen {
            // Rechts angeschlagen, nach hinten geöffnet: Kante und Knauf rot, im Spalt ein Punkt auf dem Weg hinaus.
            let t = TuerSpalt(masse: m, anfang: anfang), rot = HTStyle.Farbe.schlecht, tief = s.hoch * 0.09
            var fluegel = Path()
            fluegel.addLines([CGPoint(x: t.kante, y: s.oben + tief), CGPoint(x: blatt.maxX, y: s.oben), CGPoint(x: blatt.maxX, y: s.unten),
                              CGPoint(x: t.kante, y: s.unten - tief)])
            s.ctx.stroke(fluegel, with: .color(HTStyle.Farbe.text), style: s.voll)
            s.linie(t.kante, s.oben + tief, t.kante, s.unten - tief, rot, StrokeStyle(lineWidth: m.strich + 0.6, lineCap: .round))
            s.ctx.fill(Path(ellipseIn: CGRect(x: t.griff - r, y: griffHoehe - r, width: 2 * r, height: 2 * r)), with: .color(rot))
            s.ctx.fill(Path(ellipseIn: CGRect(x: t.mitte - t.punkt, y: m.mitte - s.hoch * 0.24 - t.punkt, width: 2 * t.punkt, height: 2 * t.punkt)), with: .color(rot))
        } else {
            let griff = CGRect(x: anfang + m.tuerBreite * 0.28 - r, y: griffHoehe - r, width: 2 * r, height: 2 * r)
            s.ctx.fill(Path(ellipseIn: griff), with: .color(HTStyle.Farbe.text))
        }
        s.wand(anfang + m.tuerBreite + m.takt * 1.6, rechts, HTStyle.Farbe.fern, s.gestrichelt)
    }

    /// Vier Punkte unterwegs nach Hause; bei „nur Heimnetz“ daneben der offene Weg des Internets.
    private func verkehr(_ s: RoehrenStift, _ breite: CGFloat) {
        let m = masse, von = m.ersterPunkt, bis = m.letzterPunkt(breite)
        for i in 0..<4 {
            let t: Double
            if let phase { t = (phase + Double(i) / 4).truncatingRemainder(dividingBy: 1) } else { t = (Double(i) + 0.35) / 3.7 }
            s.punkt(von + (bis - von) * CGFloat(t), m.mitte, HTStyle.Farbe.gut)
        }
        guard schmal else { return }
        let y = s.oben - 13, loch = breite / 2
        var weg = Path()
        weg.move(to: CGPoint(x: m.links, y: y))
        weg.addLine(to: CGPoint(x: loch - 14, y: y))
        weg.addQuadCurve(to: CGPoint(x: loch, y: y - 14), control: CGPoint(x: loch, y: y))
        weg.addLine(to: CGPoint(x: loch, y: 4))
        s.ctx.stroke(weg, with: .color(HTStyle.Farbe.fern), style: s.gestrichelt)
    }

    /// Drei Punkte laufen bis zur undichten Stelle und entweichen dort nach oben.
    private func entweichen(_ s: RoehrenStift, _ loch: CGFloat) {
        let m = masse, farbe = art == .offen ? rand : HTStyle.Farbe.schlecht, hoch = m.luft - m.punkt - 1
        guard let phase else {
            if art == .offen {
                s.punkt(m.ersterPunkt + (loch - m.ersterPunkt) * 0.35, m.mitte, farbe)
                s.punkt(loch, m.mitte - s.hoch * 0.12, farbe)
                s.punkt(loch, s.oben - hoch * 0.62, farbe, 0.45)
            } else {
                let von = m.links + m.halbBreit + 12
                s.punkt(von + (loch - m.halbeLuecke - von) * 0.42, m.mitte, farbe)
                s.punkt(loch - 2, m.mitte - s.hoch * 0.16, farbe)
                s.punkt(loch + 2, s.oben - hoch * 0.55, farbe, 0.5)
            }
            return
        }
        for i in 0..<3 {
            let t = (phase * 2 + Double(i) / 3).truncatingRemainder(dividingBy: 1)
            if t < 0.6 {
                s.punkt(m.ersterPunkt + (loch - m.ersterPunkt) * CGFloat(t / 0.6), m.mitte, farbe)
            } else {
                let weg = CGFloat((t - 0.6) / 0.4)
                s.punkt(loch, m.mitte - weg * (m.mitte - m.punkt - 1), farbe, 1 - Double(weg) * 0.7)
            }
        }
    }

    /// Mitte des Punkts `i` vor der Kante; ist es eng, rücken sie zusammen, damit der letzte frei von der linken Öffnung bleibt.
    static func stauPunkt(_ i: Int, _ m: TunnelMasse, loch: CGFloat) -> CGFloat {
        let erster = loch - m.halbeLuecke - 12, letzter = m.links + m.halbBreit + 3 + m.punkt
        return erster - CGFloat(i) * min(m.punkt * 2 + 7, (erster - letzter) / 2)
    }

    /// Drei Punkte in Tinte stehen vor der Kante, keiner kommt hinaus.
    private func stau(_ s: RoehrenStift, _ loch: CGFloat) {
        for i in 0..<3 {
            s.punkt(TunnelBild.stauPunkt(i, masse, loch: loch), masse.mitte, HTStyle.Farbe.text)
        }
    }
}

/// Maße der offenen Tür: Spalt links, Flügel rechts, im Spalt der Punkt (Halbmesser). Getestet: Er berührt weder Rahmen noch Kante.
struct TuerSpalt {
    let kante: CGFloat
    let mitte: CGFloat
    let punkt: CGFloat
    let griff: CGFloat

    init(masse m: TunnelMasse, anfang: CGFloat) {
        let spalt = m.tuerBreite * 0.4
        kante = anfang + spalt
        mitte = anfang + spalt / 2
        punkt = min(6, (spalt - m.strich - 3) / 2)
        griff = kante + (m.tuerBreite - spalt) * 0.42
    }
}

/// Blick durch den Tunnel nach vorn, auf „Zuhause“: vier Ovale ineinander, hinten das Haus. Steht der Tunnel dorthin, sind sie grün und
/// geschlossen, und im Fenster brennt Licht; sonst sind sie gestrichelt und das Fenster dunkel.
struct TunnelBlick: View {
    let steht: Bool
    var mitHaus = true
    let hoehe: CGFloat
    @Environment(\.accessibilityReduceMotion) private var wenigBewegung

    var body: some View {
        BlickBild(zeit: steht ? 1 : 0, mitHaus: mitHaus)
            // Nur das Ankommen ist bewegt. Endet der Tunnel, sind Grün und Licht sofort weg.
            .animation(steht && !wenigBewegung ? .linear(duration: BlickBild.dauer) : nil, value: steht)
            .frame(height: hoehe)
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }
}

/// Zeichnung dazu. `zeit` läuft von 0 nach 1: In 0,8 s schließen sich die Ovale von außen nach innen, dann geht das Licht an.
struct BlickBild: View, Animatable {
    var zeit: CGFloat
    let mitHaus: Bool

    static let dauer = 1.1
    static let zahl = 4

    var animatableData: CGFloat {
        get { zeit }
        set { zeit = newValue }
    }

    /// Wie weit Oval `n` geschlossen ist (0 = außen) und wie hell das Licht.
    static func zu(_ n: Int, zeit: CGFloat) -> CGFloat { min(1, max(0, (zeit * CGFloat(dauer) - 0.2 * CGFloat(n)) / 0.2)) }
    static func licht(_ zeit: CGFloat) -> CGFloat { min(1, max(0, (zeit * CGFloat(dauer) - 0.8) / 0.3)) }

    /// Die Ovale von außen nach innen. Nach hinten sinkt ihre Mitte etwas: So liest man einen Weg hinein und kein Ziel.
    static func ovale(_ g: CGSize) -> [CGRect] {
        let aussen = CGSize(width: g.width - 2, height: g.height - 2), innen = CGSize(width: g.height * 0.45, height: g.height * 0.52)
        return (0..<zahl).map { n in
            let t = CGFloat(n) / CGFloat(zahl - 1), q = 1 - pow(1 - t, 1.35)
            let b = aussen.width + (innen.width - aussen.width) * q, h = aussen.height + (innen.height - aussen.height) * t
            return CGRect(x: (g.width - b) / 2, y: (g.height - h) / 2 + g.height * 0.1 * t, width: b, height: h)
        }
    }

    var body: some View {
        Canvas { ctx, groesse in
            let alle = Self.ovale(groesse)
            for (n, feld) in alle.enumerated() {
                let form = Path(ellipseIn: feld), zu = Self.zu(n, zeit: zeit)
                if zu < 1 { ctx.stroke(form, with: .color(HTStyle.Farbe.fern), style: StrokeStyle(lineWidth: 1.8, lineCap: .round, dash: [6, 7])) }
                guard zu > 0 else { continue }
                let hell = n == alle.count - 1 ? HTStyle.Farbe.schein : HTStyle.Farbe.roehreInnen
                ctx.fill(form, with: .color(hell.opacity(Double(zu))))
                ctx.stroke(form.trimmedPath(from: 0, to: zu), with: .color(HTStyle.Farbe.gut), style: StrokeStyle(lineWidth: 2, lineCap: .round))
            }
            guard let hinten = alle.last else { return }
            HausForm.zeichnen(ctx, mitte: CGPoint(x: hinten.midX, y: hinten.midY), breite: hinten.width * 0.62,
                              farbe: mitHaus ? HTStyle.Farbe.text : HTStyle.Farbe.fern, licht: Self.licht(zeit))
        }
    }
}

/// Röhre beim Einrichten: Je fertigem Schritt steht ein Abschnitt mehr, in Tinte und ohne Licht. Eingerichtet ist noch nicht verbunden.
/// Erst wenn der Tunnel zum ersten Mal wirklich steht, wird sie grün, und im Fenster geht das Licht an (`angekommen`).
struct BauRoehre: View, Animatable {
    /// So viele Schritte sind fertig, von `schritte`.
    var stand: CGFloat
    let schritte: Int
    let groesse: RoehrenGroesse
    var mitHaus = true
    /// 0 = in Tinte, 1 = grün, 2 = grün mit Licht.
    var angekommen: CGFloat = 0
    @Environment(\.htGrund) private var grund

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(stand, angekommen) }
        set {
            stand = newValue.first
            angekommen = newValue.second
        }
    }

    var body: some View {
        Canvas { ctx, platz in
            let m = groesse.masse, s = RoehrenStift(ctx: ctx, m: m, hoch: m.halbHoch, grund: grund)
            zeichnen(s, platz.width)
            guard angekommen > 0 else { return }
            var darueber = ctx
            darueber.opacity = Double(min(1, angekommen))
            gruen(RoehrenStift(ctx: darueber, m: m, hoch: m.halbHoch, grund: grund), platz.width, licht: max(0, min(1, angekommen - 1)))
        }
        .frame(height: groesse.hoehe)
        .accessibilityHidden(true)
    }

    private func zeichnen(_ s: RoehrenStift, _ breite: CGFloat) {
        let m = s.m, links = m.links, rechts = m.rechts(breite), teil = (rechts - links) / CGFloat(max(1, schritte)), ende = links + teil * stand
        let tinte = HTStyle.Farbe.text, fern = HTStyle.Farbe.fern, fertig = stand >= CGFloat(schritte) - 0.001
        if !fertig { s.wand(max(ende + m.takt, links), rechts, fern, s.gestrichelt) }
        if stand > 0.01 {
            if !fertig {
                s.front(ende, HTStyle.Farbe.roehreBau, rand: tinte)
            }
            s.flaeche(links, ende, HTStyle.Farbe.roehreBau)
            s.wand(links, ende, tinte, s.voll)
            for i in 1..<max(2, schritte) where CGFloat(i) < stand - 0.01 { ring(s, links + teil * CGFloat(i)) }
        }
        s.oeffnung(links, tinte, s.voll)
        s.oeffnung(rechts, fertig ? tinte : fern, fertig ? s.voll : s.gestrichelt)
        s.telefon(links)
        s.haus(rechts, grau: !mitHaus, licht: 0)
    }

    /// Dieselbe Röhre, verbunden: so wie auf „Unterwegs“.
    private func gruen(_ s: RoehrenStift, _ breite: CGFloat, licht: CGFloat) {
        let links = s.m.links, rechts = s.m.rechts(breite), farbe = HTStyle.Farbe.gut
        s.flaeche(links, rechts, HTStyle.Farbe.roehreInnen)
        s.wand(links, rechts, farbe, s.voll)
        s.oeffnung(links, farbe, s.voll)
        s.oeffnung(rechts, farbe, s.voll, schein: licht)
        s.telefon(links)
        s.haus(rechts, grau: false, licht: licht)
    }

    /// Feiner halber Ring, wo ein Abschnitt an den nächsten stößt.
    private func ring(_ s: RoehrenStift, _ x: CGFloat) {
        var halb = s.ctx
        halb.clip(to: Path(CGRect(x: x, y: s.oben - 2, width: s.m.halbBreit + 4, height: 2 * s.hoch + 4)))
        halb.stroke(s.ellipse(x, s.m.halbBreit), with: .color(HTStyle.Farbe.fern), lineWidth: 1.2)
    }
}
