import SwiftUI

// Neue Gestaltung (`LookVariant.bold`) von zwei Lagen auf „Unterwegs“: noch kein Zuhause eingerichtet, und das Zuhause antwortet nicht.
// Hier stehen die Schritte und ihre Zeichnung; zusammengesetzt wird die Seite in `StartAnsicht`, das Bild darin ist `RaumSzene`.

/// Ein Schritt mit Titel und kurzem Satz, als Schlüssel; `wert` steht statt des Satzes da oder wird in ihn eingesetzt.
struct HilfePunkt: Equatable, Identifiable {
    let titelKey: String
    var satzKey: String?
    var wert: String?
    /// Schon geprüft und in Ordnung: Haken statt Nummer.
    var erledigt = false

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
            punkte.append(HilfePunkt(titelKey: "fail.router.ok", erledigt: true))
        } else {
            punkte.append(HilfePunkt(titelKey: "fail.router", satzKey: "fail.router.sub"))
        }
        switch home.art {
        case .fritzIPSec: punkte.append(HilfePunkt(titelKey: "fail.vpn", satzKey: "setup.prep.2.path"))
        case .wireGuard: punkte.append(HilfePunkt(titelKey: "fail.vpn.wg", satzKey: "fail.vpn.wg.sub", wert: T("setup.wg.path")))
        case .ikev2: punkte.append(HilfePunkt(titelKey: "fail.vpn.ike", satzKey: "fail.vpn.ike.sub"))
        }
        return punkte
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

    /// Nur „Zuhause antwortet nicht“ bekommt die neue Seite. Vor Anmeldeseite, Notbremse im Hotel und ohne Netz bleibt die eigene.
    static func zeigtKeineAntwort(_ lage: StartLage) -> Bool {
        lage.gescheitert && lage.fehlerKey == "error.server.noanswer" && !lage.anmelden && !lage.hotel && lage.schutz != .keinNetz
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
            marke(nummer)
        }
        .frame(width: kreis)
        .accessibilityHidden(true)
    }

    private func marke(_ nummer: Int?) -> some View {
        let jetzt = nummer == 1
        return ZStack {
            Circle().fill(jetzt ? HTStyle.Farbe.akzent : HTStyle.Farbe.grund)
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
