import SwiftUI

/// WLAN-Prüfung: das Urteil groß und leicht, darunter WLAN-Name und Prüfzeit, dann je Prüfpunkt Zeichen und Befund; die Quelle steht erst beim
/// Aufklappen. Unten der Knopf. Bei vermuteter Anmeldeseite drei Schritte an einer feinen Linie. Wird von „Unterwegs“ aus geöffnet.
struct WLANAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    let zeigeEinrichten: () -> Void
    let zeigeBezahlseite: () -> Void
    /// Aufgeklappte Prüfpunkte (Titel).
    @State private var offen: Set<String> = []
    @State private var wieOffen = false
    @State private var anmeldenLos = false
    @Environment(\.dismiss) private var zurueck
    @Environment(\.dynamicTypeSize) private var schrift
    @Environment(\.htPlatz) private var platz
    private var gross: Bool { schrift.isAccessibilitySize }

    var body: some View {
        VStack(spacing: 0) {
            leiste
            HTSeite {
                inhalt
            } fuss: {
                unten
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.bottom, platz.klein ? 10 : 12)
            }
        }
        .background(HTStyle.Farbe.grund)
        .toolbar(.hidden, for: .navigationBar)
        // Mit eigenem Kopf fehlt das Wischen von iOS: vom linken Rand nach rechts führt es zurück.
        .simultaneousGesture(DragGesture(minimumDistance: 24, coordinateSpace: .global).onEnded { zug in
            if zug.startLocation.x < 32, zug.translation.width > 80, abs(zug.translation.height) < 80 { zurueck() }
        })
        .accessibilityAction(.escape) { zurueck() }
        .modifier(AnmeldeStart(los: $anmeldenLos))
    }

    private var leiste: some View {
        HStack(spacing: 0) {
            Rundknopf(art: .links, name: T("common.back")) { zurueck() }
                .padding(.leading, -4)
            Spacer(minLength: HTStyle.Mass.eng)
            if daten.letzterBefund != nil {
                WortKnopf(text: T("check.again"), tun: neuPruefen)
                    .disabled(daten.pruefungLaeuft)
                    .opacity(daten.pruefungLaeuft ? 0.4 : 1)
            }
        }
        .frame(minHeight: HTStyle.Mass.minZiel)
        .padding(.horizontal, HTStyle.Mass.rand)
        .padding(.top, platz.klein ? 0 : 3)
        .padding(.bottom, gross && platz.klein ? 0 : (platz.klein ? 4 : 10))
    }

    private var inhalt: some View {
        VStack(alignment: .leading, spacing: 0) {
            HTTitel(titelText)
                // Bei größter Schrift stehen Ort und Uhrzeit nur noch hier zum Vorlesen.
                .accessibilityHint(Text(gross ? ortZeile : ""))
            if daten.pruefungLaeuft {
                HStack(spacing: HTStyle.Mass.eng) {
                    ProgressView()
                    Text(T("check.running")).ht(.satz, HTStyle.Farbe.text)
                }
                .frame(minHeight: HTStyle.Mass.minZiel)
                .padding(.top, 10)
            } else if let befund = daten.letzterBefund {
                if !gross {
                    Text(ortZeile.fest)
                        .ht(.satz, HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                }
                urteil(befund)
                    .padding(.top, platz.schmal ? 6 : 10)
                if befund.anmeldeseite == .vermutet {
                    anmeldeSchritte
                        .padding(.top, 26)
                }
                protokoll(befund)
                    .padding(.top, platz.schmal ? 8 : 18)
                wieGeprueft
                if !vertrauenImDetail(befund) {
                    vertrauenZeile(befund)
                        .padding(.top, HTStyle.Mass.eng)
                }
            } else {
                Text(T("check.intro").fest)
                    .ht(.satz, HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                Button(action: neuPruefen) { HTZeile(titel: T("check.start")) }
                    .buttonStyle(.plain)
                    .padding(.top, 18)
                wieGeprueft
            }
        }
        .padding(.horizontal, HTStyle.Mass.rand)
        .padding(.bottom, HTStyle.Mass.abstand)
    }

    /// „So prüft Homevia“: eine Zeile, die sich öffnet.
    private var wieGeprueft: some View {
        VStack(alignment: .leading, spacing: 4) {
            Button {
                withAnimation(.easeOut(duration: 0.2)) { wieOffen.toggle() }
            } label: {
                HTZeile(titel: T("check.how"))
            }
            .buttonStyle(.plain)
            if wieOffen {
                erklaerung("check.how.enc")
                erklaerung("check.how.portal")
                erklaerung("check.how.home")
                erklaerung("check.how.name")
                if let befund = daten.letzterBefund, vertrauenImDetail(befund) {
                    vertrauenZeile(befund).padding(.top, HTStyle.Mass.eng)
                }
            }
        }
    }

    // MARK: Unten: Hauptknopf oder „Zuerst anmelden“

    /// Anmeldeseite erkannt und kein Tunnel: Der Hauptknopf öffnet sie. Beim Zurückkommen prüft die App von selbst neu, oben rechts geht es auch.
    private var zuerstAnmelden: Bool {
        guard let b = daten.letzterBefund, !daten.pruefungLaeuft else { return false }
        return StartAnsicht.anmeldenZuerst(tunnel.zustand, befund: b)
    }

    /// Ruht oder wartet dafür der Auto-Schutz, steht es vor dem Tipp da.
    private var anmeldeText: String {
        let weg = tunnel.anmeldeWeg(daten.letzterBefund)
        return weg == .frei || daten.aktivesZuhause == nil ? "check.portal.first.text" : weg.satzKey
    }

    @ViewBuilder
    private var unten: some View {
        if zuerstAnmelden {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("check.portal.first").fest)
                    .ht(.zeileStark, HTStyle.Farbe.text)
                    .accessibilityAddTraits(.isHeader)
                Text(T(anmeldeText).fest)
                    .ht(.zusatz, HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 3)
                    .padding(.bottom, 12)
                Button(T("check.portal.step1")) { anmeldenLos = true }
                    .buttonStyle(HTHauptKnopf())
                if let home = daten.aktivesZuhause {
                    Button(T("check.portal.anyway")) {
                        Task { await TunnelBedienung.verbinden(home, daten: daten, tunnel: tunnel, plus: plus) }
                    }
                    .buttonStyle(HTTextKnopf())
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            TunnelWippe(zeigeEinrichten: zeigeEinrichten, kommtVonSelbst: startetVonSelbst)
        }
    }

    private var startetVonSelbst: Bool { TunnelBedienung.lage(daten: daten, tunnel: tunnel, plus: plus, netzDa: true).startetVonSelbst }

    // MARK: Kopf

    private func neuPruefen() {
        Task { await TunnelBedienung.pruefen(daten: daten, tunnel: tunnel, plus: plus) }
    }

    /// Das Urteil ist die Überschrift.
    private var titelText: String {
        guard !daten.pruefungLaeuft, let befund = daten.letzterBefund else { return T("check.title") }
        return T(WLANBewertung.zeugnis(befund).ampel.textKey)
    }

    /// „Café Lindeneck · geprüft um 9:41“.
    private var ortZeile: String {
        let befund = daten.letzterBefund
        let name = (befund?.name ?? T(befund?.netzKey ?? "check.unknownNetwork")).unterRoehre
        guard let zeit = daten.letztePruefung else { return name }
        return name + " · " + T("check.time", zeit.uhrzeit)
    }

    // MARK: Urteil

    /// Der eine Rat. Im offenen und schwachen WLAN kurz: Der Knopf darunter sagt schon, was zu tun ist. Steht der Tunnel, steht das da.
    /// Kommt er gleich von selbst, ist nichts zu tippen.
    static func ratKey(_ befund: WLANBefund, startetVonSelbst: Bool = false) -> String {
        let key = WLANBewertung.zeugnis(befund).empfehlungKey
        if key == "check.advice.tunnel", startetVonSelbst { return "start.auto.soon" }
        return key == "check.advice.tunnelNow" ? "check.advice.bank" : key
    }

    /// Der Rat, wie er dasteht. Nennt er einen Knopf, dann mit dem Wort, das unten wirklich steht: Nach einem Fehlversuch heißt er anders, und
    /// solange der Tunnel entsteht, gibt es nichts zu tippen.
    static func rat(_ befund: WLANBefund, zustand: TunnelZustand, unterbrochen: Bool = false, fehler: Bool = false, hatZuhause: Bool = true,
                    startetVonSelbst: Bool = false) -> String {
        let key = ratKey(befund, startetVonSelbst: startetVonSelbst), text = T(key), nenntKnopf = text.contains(T("start.button.on"))
        if zustand == .verbunden, nenntKnopf || key == "check.advice.bank" { return T("check.val.on").grossAmAnfang + "." }
        guard nenntKnopf else { return text }
        guard hatZuhause else { return T("check.advice.setup") }
        switch zustand {
        case .trennt: return T("start.state.disconnecting")
        case .verbindet where !unterbrochen: return T("check.advice.building")
        case .verbindet, .verbunden, .aus, .nichtEingerichtet: return mitKnopf(text, zustand: zustand, fehler: fehler)
        }
    }

    /// Setzt für „Nach Hause tunneln“ das Wort ein, das der Knopf gerade trägt.
    static func mitKnopf(_ text: String, zustand: TunnelZustand, fehler: Bool) -> String {
        let wort = zustand == .verbindet ? "start.button.reconnect" : TunnelWippe.startKey(fehler: fehler)
        return text.replacingOccurrences(of: T("start.button.on"), with: T(wort))
    }

    /// Was der Tunnel gerade tut, wenn er weder steht noch einfach aus ist. Rot nur, was belegt nicht geht.
    static func status(_ zustand: TunnelZustand, unterbrochen: Bool = false, fehlerKey: String? = nil, hatZuhause: Bool = true) -> (key: String, rot: Bool)? {
        guard hatZuhause else { return nil }
        switch zustand {
        case .verbunden, .trennt: return nil
        case .verbindet: return (key: unterbrochen ? "start.title.lost" : "check.state.building", rot: unterbrochen)
        case .aus, .nichtEingerichtet:
            // Ohne Netz ist nichts gescheitert; das sagt schon das Urteil.
            guard let fehlerKey, fehlerKey != "error.net.none" else { return nil }
            return (key: fehlerKey == "error.auth" ? "setup.done.auth" : StartAnsicht.fehlerTexte(fehlerKey).titel, rot: true)
        }
    }

    /// Der Rat spricht nur vom Warten auf den Tunnel, er nennt keinen anderen Weg.
    static func ersetztRat(_ rat: String) -> Bool { rat == T("check.advice.bank") || rat == T("check.advice.building") }

    /// Was unter „Café Lindeneck · geprüft um 9:41“ steht: kräftig, was der Tunnel tut, darunter, was das für dich heißt.
    /// Der Umriss-Knopf steht nie ohne „startet gleich von selbst“, und nach einem Fehlversuch steht nie nur der Fehler da.
    static func zeilen(status: (key: String, rot: Bool)?, rat: String, fehlerKey: String?, startetVonSelbst: Bool) -> (kopf: (key: String, rot: Bool)?, rat: String?) {
        if let status {
            guard ersetztRat(rat) else { return (kopf: status, rat: rat) }
            guard rat == T("check.advice.bank") else { return (kopf: status, rat: nil) }
            guard status.rot, let fehlerKey else { return (kopf: status, rat: rat) }
            let noch = T("check.advice.notyet")
            return (kopf: status, rat: fehlerKey == "error.server.noanswer" ? noch + " " + T("check.advice.router") : noch)
        }
        guard startetVonSelbst else { return (kopf: nil, rat: rat) }
        return (kopf: (key: "start.auto.soon", rot: false), rat: rat == T("start.auto.soon") ? nil : rat)
    }

    @ViewBuilder
    private func urteil(_ befund: WLANBefund) -> some View {
        let hatZuhause = daten.aktivesZuhause != nil
        let rat = Self.rat(befund, zustand: tunnel.zustand, unterbrochen: tunnel.unterbrochen, fehler: tunnel.fehlerKey != nil,
                           hatZuhause: hatZuhause, startetVonSelbst: startetVonSelbst)
        let z = Self.zeilen(status: Self.status(tunnel.zustand, unterbrochen: tunnel.unterbrochen, fehlerKey: tunnel.fehlerKey, hatZuhause: hatZuhause),
                            rat: rat, fehlerKey: tunnel.fehlerKey, startetVonSelbst: startetVonSelbst)
        ZStack(alignment: .topLeading) {
            // Hält im offenen WLAN den Platz, damit die Liste darunter beim Wechsel nicht springt.
            if !gross, tunnel.zustand != .verbunden, Self.ratKey(befund) == "check.advice.bank" {
                urteilZeilen((key: "start.auto.soon", rot: false), T("check.advice.bank")).hidden()
            }
            urteilZeilen(z.kopf, z.rat)
        }
    }

    private func urteilZeilen(_ kopf: (key: String, rot: Bool)?, _ rat: String?) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            if let kopf { statusZeile(kopf.key, rot: kopf.rot) }
            if let rat { ratZeile(rat) }
        }
    }

    private func ratZeile(_ text: String) -> some View {
        Text(text.fest)
            .ht(platz.schmal ? .zusatz : .satz, HTStyle.Farbe.text)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func statusZeile(_ key: String, rot: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            if rot { ZustandsPunkt(farbe: HTStyle.Farbe.schlecht, groesse: 8, zu: .zeileStark) }
            Text(T(key).fest)
                .ht(.zeileStark, rot ? HTStyle.Farbe.schlecht : HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: Anmeldeseite: drei Schritte

    private var anmeldeSchritte: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("check.portal.yes.short").fest)
                .ht(.zusatz, HTStyle.Farbe.leise)
                .padding(.bottom, 12)
                .accessibilityAddTraits(.isHeader)
            SchrittHalt(stand: .jetzt, nummer: 1) {
                schrittText(T("check.portal.step1"), T("check.portal.step1.text"))
            }
            SchrittHalt(stand: .offen, nummer: 2) {
                schrittText(T("check.portal.step2"), T("check.portal.step2.text"))
            }
            SchrittHalt(stand: .offen, nummer: 3, letzter: true) {
                schrittText(T("check.portal.step3"), Self.mitKnopf(T("check.portal.step3.text"), zustand: .aus, fehler: tunnel.fehlerKey != nil))
            }
        }
    }

    private func schrittText(_ titel: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(titel.fest)
                .ht(.zeile, HTStyle.Farbe.text)
            Text(text.fest)
                .ht(.zusatz, HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 2)
        .accessibilityElement(children: .combine)
    }

    // MARK: Befunde

    private func protokoll(_ befund: WLANBefund) -> some View {
        let z = WLANBewertung.zeugnis(befund)
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(z.zeilen.enumerated()), id: \.offset) { _, zeile in
                protokollZeile(zeichen: Befundzeichen(zeile, befund: befund), titel: T(WLANBewertung.titelKey(zeile.thema)),
                               kurz: T(WLANBewertung.kurzKey(zeile)), text: T(zeile.textKey),
                               herkunft: WLANBewertung.herkunft(zeile, befund: befund))
            }
            protokollZeile(zeichen: .strich, titel: T("check.row.reading"), kurz: T("check.row.reading.short"),
                           text: T("check.row.reading.text"), herkunft: .nichtPruefbar)
        }
    }

    /// Zeichen und Befund in einer Zeile; Antippen klappt Erklärung und Quelle auf.
    private func protokollZeile(zeichen: Befundzeichen, titel: String, kurz: String, text: String, herkunft: Herkunft) -> some View {
        let auf = offen.contains(titel), rot = zeichen == .kreuz
        return Button {
            withAnimation(.easeOut(duration: 0.2)) {
                if auf { offen.remove(titel) } else { offen.insert(titel) }
            }
        } label: {
            VStack(spacing: 0) {
                Haarlinie()
                HStack(alignment: .center, spacing: 0) {
                    Zeichen(art: zeichen.art, groesse: 22, strich: 2.4, farbe: zeichen.farbe)
                        .padding(.trailing, platz.schmal ? 8 : 12)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(kurz.fest)
                            .ht(rot ? .zeileStark : .zeile, HTStyle.Farbe.text)
                        if auf {
                            Text(text.fest).ht(.zusatz, HTStyle.Farbe.leise)
                            Text((T("check.table.origin") + ": " + T(herkunft.textKey)).fest).ht(.zusatz, HTStyle.Farbe.leise)
                        }
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Zeichen(art: .unten, groesse: 16, strich: 2, farbe: HTStyle.Farbe.leise)
                        .rotationEffect(.degrees(auf ? 180 : 0))
                        .padding(.leading, platz.schmal ? 4 : 8)
                }
                .padding(.vertical, platz.schmal ? 5 : (gross && !platz.klein ? 10 : 8))
                .frame(minHeight: platz.schmal ? 43 : 55)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text(verbatim: titel + ": " + kurz + (auf ? ". " + text : "")))
    }

    // MARK: Vertrautes WLAN

    /// Ein offenes WLAN merkt sich kaum jemand als vertraut: Der Knopf steht dann erst unter „So prüft Homevia“.
    private func vertrauenImDetail(_ befund: WLANBefund) -> Bool {
        !befund.vertraut && (befund.sicherheit == .offen || befund.sicherheit == .wep)
    }

    @ViewBuilder
    private func vertrauenZeile(_ befund: WLANBefund) -> some View {
        if let name = befund.name {
            if befund.vertraut {
                Text(T("check.trusted.is", name).fest)
                    .ht(.zusatz, HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
            } else if plus.freischaltung.erlaubt(.autoSchutz) {
                VStack(alignment: .leading, spacing: 2) {
                    Button {
                        daten.vertrautHinzufuegen(name)
                        daten.letzterBefund?.vertraut = true
                    } label: {
                        WortKnopfBild(text: T("check.trusted.add", name))
                    }
                    .buttonStyle(.plain)
                    Text(T("check.trusted.own").fest)
                        .ht(.zusatz, HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                WortKnopf(text: T("check.trusted.plus"), pfeil: true, tun: zeigeBezahlseite)
            }
        }
    }

    private func erklaerung(_ key: String) -> some View {
        Text(T(key).fest)
            .ht(.zusatz, HTStyle.Farbe.leise)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 2)
    }
}

/// Ergebnis eines Prüfpunkts als Zeichen: auch ohne Farbe lesbar.
enum Befundzeichen: Equatable {
    case kreuz, haken, achtung, strich

    init(_ zeile: ZeugnisZeile, befund: WLANBefund) {
        if WLANBewertung.herkunft(zeile, befund: befund) == .nichtPruefbar {
            self = .strich
            return
        }
        switch zeile.ampel {
        case .rot: self = .kreuz
        case .gruen: self = .haken
        case .gelb: self = .achtung
        }
    }

    var art: HTZeichen.Art {
        switch self {
        case .kreuz: return .kreuz
        case .haken: return .haken
        case .achtung: return .ausruf
        case .strich: return .strich
        }
    }

    var farbe: Color {
        switch self {
        case .kreuz: return HTStyle.Farbe.schlecht
        case .haken: return HTStyle.Farbe.gut
        case .achtung: return HTStyle.Farbe.warnung
        case .strich: return HTStyle.Farbe.leise
        }
    }
}
