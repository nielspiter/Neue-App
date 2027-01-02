import SwiftUI

// Neue Gestaltung (`LookVariant.bold`) von zwei Lagen auf „Unterwegs“: noch kein Zuhause eingerichtet, und das Zuhause antwortet nicht.
// Beim ersten Start stehen die Schritte auf der Seite. Antwortet das Zuhause nicht, bleibt die Hauptseite, wie sie ist (`StartAnsicht`), und die
// Schritte stehen einen Tipp weiter in `UrsacheBlatt`.

/// Ein Schritt mit Titel und kurzem Satz, als Schlüssel; `wert` steht statt des Satzes da oder wird in ihn eingesetzt.
struct HilfePunkt: Equatable, Identifiable {
    let titelKey: String
    var satzKey: String?
    var wert: String?
    /// Von der App geprüft und in Ordnung: Haken statt Nummer.
    var erledigt = false
    /// Was auf „Ursache finden“ daneben gezeichnet ist.
    var bild: SchrittBild.Motiv = .iphone

    var id: String { titelKey }

    @MainActor var satz: String? {
        guard let satzKey else { return wert }
        guard let wert else { return T(satzKey) }
        return T(satzKey, wert)
    }
}

@MainActor
enum StartHilfe {
    /// Ohne Tunnel und ohne Störung in einem WLAN ohne Kennwort oder mit alter Verschlüsselung. Bei jeder Störung sagt es `Schutzlage`.
    /// „Wenn der Tunnel steht“ nur, wo er auch das Internet trägt; „noch nicht“, wenn er gleich von selbst kommt.
    /// Der letzte Satz ist der Rat und steht kräftiger da. Was mit dem WLAN ist, steht am gezeichneten Raum (`RaumLage.schildKey`).
    static func warnung(_ lage: StartLage) -> [String] {
        guard lage.hatZuhause, lage.art == .offen, lage.zustand != .trennt, lage.schutz == nil else { return [] }
        let rat: String = lage.startetVonSelbst || lage.nurHeimnetz ? "check.advice.notyet" : "check.advice.bank"
        switch lage.befund?.sicherheit {
        case .offen: return ["start.warn.open", rat]
        case .wep: return [rat]
        case .wpaPersonal, .wpaEnterprise, .keinWLAN, .unbekannt, nil: return []
        }
    }

    /// „Noch ungeschützt“, wo der Tunnel das ändert. Führt er nur ins Heimnetz, bleibt es beim Namen der Lage.
    static func titelKey(_ lage: StartLage) -> String {
        lage.titelKey == "start.title.open" && !lage.nurHeimnetz ? "start.title.unsafe" : lage.titelKey
    }

    /// Vor dem ersten Einrichten: was der Weg nach Hause braucht.
    static let ersterStart: [HilfePunkt] = [
        HilfePunkt(titelKey: "first.pick", satzKey: "first.pick.sub"),
        HilfePunkt(titelKey: "first.access", satzKey: "first.access.sub"),
        HilfePunkt(titelKey: "first.tap", satzKey: "first.tap.sub")
    ]

    /// Das Zuhause antwortet nicht: der Weg von hier bis zum Tunnel, Halt für Halt. Was die WLAN-Prüfung schon gefunden hat, ist abgehakt.
    static func keineAntwort(_ home: HomeTunnel, befund: ZuhauseBefund?) -> [HilfePunkt] {
        var punkte: [HilfePunkt] = []
        let gefunden: Bool = befund == .adresseGefunden || befund == .erreichbar
        let adresse = home.serverAdresse.trimmingCharacters(in: .whitespacesAndNewlines)
        if !adresse.isEmpty {
            punkte.append(HilfePunkt(titelKey: gefunden ? "check.home.found.short" : "fail.address", wert: adresse, erledigt: gefunden))
        }
        if befund == .erreichbar {
            punkte.append(HilfePunkt(titelKey: "fail.router.ok", erledigt: true, bild: .haus))
        } else {
            punkte.append(HilfePunkt(titelKey: "fail.router", satzKey: "fail.router.sub", bild: .haus))
        }
        switch home.art {
        case .fritzIPSec: punkte.append(HilfePunkt(titelKey: "fail.vpn", satzKey: "setup.prep.2.path", bild: .roehre))
        case .wireGuard: punkte.append(HilfePunkt(titelKey: "fail.vpn.wg", satzKey: "fail.vpn.wg.sub", wert: T("setup.wg.path"), bild: .roehre))
        case .ikev2: punkte.append(HilfePunkt(titelKey: "fail.vpn.ike", satzKey: "fail.vpn.ike.sub", bild: .roehre))
        }
        return punkte
    }

    /// Nur die Adresse lässt sich in der App ändern. Ist sie der erste offene Schritt, führt der Hauptknopf zu den Zugangsdaten; sonst ist zu Hause
    /// etwas zu tun, und danach hilft nur ein neuer Versuch.
    static func zugangZuerst(_ punkte: [HilfePunkt]) -> Bool { punkte.first { !$0.erledigt }?.titelKey == "fail.address" }

    /// Überschrift über einem Schritt, wo die Seite wechselt: erst was die App geprüft hat, dann was der Mensch prüft.
    static func abschnittKey(_ punkte: [HilfePunkt], _ stelle: Int) -> String? {
        let jetzt: Bool = punkte[stelle].erledigt
        if stelle > 0, punkte[stelle - 1].erledigt == jetzt { return nil }
        return jetzt ? "fail.byapp" : "fail.byyou"
    }

    /// Nummern nur für das, was noch zu tun ist.
    static func nummern(_ punkte: [HilfePunkt]) -> [Int?] {
        var zahl = 0
        return punkte.map { punkt -> Int? in
            guard !punkt.erledigt else { return nil }
            zahl += 1
            return zahl
        }
    }

    /// Ohne Zuhause sagt `StartLage` nichts über den Schutz. Offen und schwach steht trotzdem da, so deutlich wie sonst im Titel.
    static func schutzOhneZuhause(_ befund: WLANBefund?) -> Schutzlage? {
        switch befund?.sicherheit {
        case .offen: return .offen
        case .wep: return .schwach
        case .wpaPersonal, .wpaEnterprise, .keinWLAN, .unbekannt, nil: return nil
        }
    }

    /// Die Zeile über dem Knopf: was der Auto-Schutz gleich von selbst tut, sonst nur sein Stand.
    static func autoZeile(_ lage: StartLage) -> String {
        if lage.startetVonSelbst { return "start.auto.line" }
        return zeigtKeineAntwort(lage) && lage.auto == .versucht ? "route.phone.autoretry" : lage.kopfKey
    }

    /// Unter „Zuhause antwortet nicht“: Bank und E-Mail nur, wo gerade wirklich etwas offen ist. Was der Auto-Schutz tut, nur wenn es nicht
    /// schon in seiner Zeile über dem Knopf steht.
    static func saetzeKeineAntwort(_ lage: StartLage, autoUnten: Bool) -> [String] {
        let vorsicht: String? = lage.schutz?.istRot == true ? "check.advice.notyet" : nil
        let auto: String? = autoUnten && lage.auto == .versucht ? nil : lage.auto.grundKey
        return [vorsicht, auto].compactMap { $0 }
    }

    /// Nur bei „Zuhause antwortet nicht“ führt der zweite Knopf zu den Schritten. Anmeldeseite, Notbremse im Hotel und fehlendes
    /// Netz haben ihren eigenen Weg.
    static func zeigtKeineAntwort(_ lage: StartLage) -> Bool {
        lage.gescheitert && lage.fehlerKey == "error.server.noanswer" && !lage.anmelden && !lage.hotel && lage.schutz != .keinNetz
    }
}

/// „Ursache finden“: was nach „Zuhause antwortet nicht“ zu prüfen ist, der Reihe nach, jeder Schritt mit seinem Bild. Der Hauptknopf passt zum
/// ersten offenen Schritt (`StartHilfe.zugangZuerst`), der andere Weg steht leise darunter.
struct UrsacheBlatt: View {
    let punkte: [HilfePunkt]
    let nochmal: () -> Void
    let zumZugang: () -> Void
    @Environment(\.dismiss) private var schliessen
    @Environment(\.htPlatz) private var platz
    @Environment(\.dynamicTypeSize) private var schrift

    var body: some View {
        VStack(spacing: 0) {
            BlattKopf(zurueck: nil) { Rundknopf(art: .kreuz, name: T("common.close")) { schliessen() }.padding(.trailing, -4) }
            HTSeite(fuellt: !schrift.isAccessibilitySize) {
                VStack(alignment: .leading, spacing: 0) {
                    HTTitel(T("fail.find"))
                    schritte
                }
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.bottom, HTStyle.Mass.abstand)
            } fuss: {
                knoepfe
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, 8)
                    .padding(.bottom, platz.klein ? 4 : 8)
            }
        }
    }

    /// Die freie Höhe verteilt sich zwischen den Schritten, unten bleibt keine leere Fläche.
    private var schritte: some View {
        let nummern: [Int?] = StartHilfe.nummern(punkte)
        return ForEach(Array(punkte.enumerated()), id: \.element.id) { stelle, punkt in
            if let key = StartHilfe.abschnittKey(punkte, stelle) {
                Spacer(minLength: platz.klein ? 12 : 20)
                Text(T(key)).ht(.zusatz, HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.bottom, 8)
            } else {
                Spacer(minLength: 10)
            }
            UrsacheSchritt(punkt: punkt, nummer: nummern[stelle])
        }
    }

    @ViewBuilder private var knoepfe: some View {
        let zugang: Bool = StartHilfe.zugangZuerst(punkte)
        VStack(spacing: 0) {
            Button(T(zugang ? "start.fail.access" : "start.button.retry"), action: zugang ? zumZugang : nochmal).buttonStyle(HTHauptKnopf())
            Button(T(zugang ? "start.button.retry" : "start.fail.access"), action: zugang ? nochmal : zumZugang).buttonStyle(HTTextKnopf())
        }
    }
}

/// Ein Schritt auf „Ursache finden“: links groß sein Bild mit Nummer oder Haken, rechts was zu prüfen ist.
private struct UrsacheSchritt: View {
    let punkt: HilfePunkt
    let nummer: Int?
    @Environment(\.htPlatz) private var platz
    @Environment(\.dynamicTypeSize) private var schrift
    @ScaledMetric(relativeTo: .body) private var mass: CGFloat = 1

    private var gross: Bool { schrift.isAccessibilitySize }
    private var seite: CGFloat { platz.schmal ? 60 : platz.klein ? 72 : 104 }

    var body: some View {
        HStack(spacing: gross ? 12 : 18) {
            if gross {
                HilfeMarke(nummer: nummer, kreis: 34)
            } else {
                SchrittBild(motiv: punkt.bild, offen: nummer != nil)
                    .frame(width: seite, height: seite)
                    .overlay(alignment: .bottomTrailing) { HilfeMarke(nummer: nummer, kreis: platz.klein ? 24 : 28) }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(T(punkt.titelKey).fest).font(.system(size: titel, weight: .semibold)).foregroundStyle(HTStyle.Farbe.text)
                if let satz = punkt.satz {
                    Text(satz.fest).ht(gross ? .zusatz : .satz, HTStyle.Farbe.text).minimumScaleFactor(0.8)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.bottom, gross ? 16 : 0)
        .accessibilityElement(children: .combine)
    }

    private var titel: CGFloat { min(30, (platz.klein ? 19 : 22) * mass) }
}

/// Die Bilder der Schritte in der Zeichensprache von „Unterwegs“: das iPhone, das Haus, der Anfang der Röhre. Ohne Farbe und ohne Licht:
/// Verbunden ist hier noch nichts.
struct SchrittBild: View {
    enum Motiv: Equatable { case iphone, haus, roehre }
    let motiv: Motiv
    /// Noch zu prüfen: in Tinte. Was die App schon geprüft hat, tritt zurück.
    let offen: Bool

    var body: some View {
        Canvas { ctx, platz in
            let farbe: Color = offen ? HTStyle.Farbe.text : HTStyle.Farbe.fern
            let mitte = CGPoint(x: platz.width / 2, y: platz.height / 2)
            switch motiv {
            case .iphone: iphone(ctx, mitte, platz.height * 0.9, farbe)
            case .haus: HausForm.zeichnen(ctx, mitte: mitte, breite: platz.width * 0.94, farbe: farbe, licht: 0)
            case .roehre: roehre(ctx, mitte, platz, farbe)
            }
        }
        .accessibilityHidden(true)
    }

    private func iphone(_ ctx: GraphicsContext, _ mitte: CGPoint, _ hoch: CGFloat, _ farbe: Color) {
        let breit: CGFloat = hoch * 0.5
        let rahmen = CGRect(x: mitte.x - breit / 2, y: mitte.y - hoch / 2, width: breit, height: hoch)
        ctx.stroke(Path(roundedRect: rahmen, cornerRadius: breit * 0.22), with: .color(farbe), lineWidth: 2.4)
        var strich = Path()
        let y: CGFloat = rahmen.maxY - max(5, hoch * 0.07)
        strich.addLines([CGPoint(x: mitte.x - breit * 0.16, y: y), CGPoint(x: mitte.x + breit * 0.16, y: y)])
        ctx.stroke(strich, with: .color(farbe), style: StrokeStyle(lineWidth: 2, lineCap: .round))
    }

    /// Öffnung vorn, dahinter ein Stück Röhre.
    private func roehre(_ ctx: GraphicsContext, _ mitte: CGPoint, _ platz: CGSize, _ farbe: Color) {
        let halb: CGFloat = platz.height * 0.32, schmal: CGFloat = platz.width * 0.13
        let links: CGFloat = mitte.x - platz.width * 0.3, rechts: CGFloat = mitte.x + platz.width * 0.3
        let stil = StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round)
        let vorn = Path(ellipseIn: CGRect(x: links - schmal, y: mitte.y - halb, width: 2 * schmal, height: 2 * halb))
        let hinten = Path(ellipseIn: CGRect(x: rechts - schmal, y: mitte.y - halb, width: 2 * schmal, height: 2 * halb))
        let wand = CGRect(x: links, y: mitte.y - halb, width: rechts - links, height: 2 * halb)
        ctx.fill(hinten, with: .color(HTStyle.Farbe.roehreBau))
        ctx.stroke(hinten, with: .color(farbe), style: stil)
        ctx.fill(Path(wand), with: .color(HTStyle.Farbe.roehreBau))
        for y in [wand.minY, wand.maxY] {
            var linie = Path()
            linie.addLines([CGPoint(x: links, y: y), CGPoint(x: rechts, y: y)])
            ctx.stroke(linie, with: .color(farbe), style: stil)
        }
        ctx.fill(vorn, with: .color(HTStyle.Farbe.roehreTief))
        ctx.stroke(vorn, with: .color(farbe), style: stil)
    }
}

/// Die Schritte untereinander an einer feinen Linie. Der erste offene ist gefüllt. Kein Grün: Das heißt in dieser App „geschützt“.
struct HilfeListe: View {
    let punkte: [HilfePunkt]
    @ScaledMetric(relativeTo: .body) private var mass: CGFloat = 1
    @Environment(\.dynamicTypeSize) private var schrift

    private var kreis: CGFloat { min(34, 22 * mass) }

    var body: some View {
        let nummern = StartHilfe.nummern(punkte)
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(punkte.enumerated()), id: \.element.id) { stelle, punkt in
                schritt(punkt, nummer: nummern[stelle], letzter: stelle == punkte.count - 1)
            }
        }
    }

    private func schritt(_ punkt: HilfePunkt, nummer: Int?, letzter: Bool) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(T(punkt.titelKey).fest).ht(.zeileStark, HTStyle.Farbe.text)
            if let satz = punkt.satz { Text(satz.fest).ht(schrift.isAccessibilitySize ? .zusatz : .satz, HTStyle.Farbe.text) }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: kreis, alignment: .topLeading)
        .padding(.leading, kreis + 12)
        .padding(.bottom, letzter ? 0 : 16)
        .background(alignment: .topLeading) { linie(nummer, letzter: letzter) }
        .accessibilityElement(children: .combine)
    }

    private func linie(_ nummer: Int?, letzter: Bool) -> some View {
        ZStack(alignment: .top) {
            if !letzter {
                Rectangle().fill(HTStyle.Farbe.linie).frame(width: HTStyle.Mass.linie).frame(maxHeight: .infinity)
            }
            HilfeMarke(nummer: nummer, kreis: kreis)
        }
        .frame(width: kreis)
        .accessibilityHidden(true)
    }
}

/// Nummer oder Haken eines Schritts. Der erste offene ist gefüllt.
struct HilfeMarke: View {
    let nummer: Int?
    let kreis: CGFloat
    @Environment(\.htGrund) private var grund

    var body: some View {
        let jetzt = nummer == 1
        return ZStack {
            Circle().fill(jetzt ? HTStyle.Farbe.akzent : grund)
            Circle().strokeBorder(jetzt ? HTStyle.Farbe.akzent : HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.linie)
            if let nummer {
                Text(verbatim: "\(nummer)")
                    .font(.system(size: kreis * 0.6, weight: .semibold))
                    .foregroundStyle(jetzt ? HTStyle.Farbe.aufAkzent : HTStyle.Farbe.leise)
            } else {
                HTZeichen(art: .haken)
                    .stroke(HTStyle.Farbe.text, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    .frame(width: kreis * 0.65, height: kreis * 0.65)
            }
        }
        .frame(width: kreis, height: kreis)
    }
}
