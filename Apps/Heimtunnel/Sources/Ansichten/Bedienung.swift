import SwiftUI

/// Gemeinsame Handgriffe mehrerer Bildschirme (Verbinden, WLAN prüfen). Die Logik selbst liegt in Dienste/Modell.
@MainActor
enum TunnelBedienung {
    /// Die laufende Verbindung wurde in der App von Hand gestartet (für „Von Hand“ / „Automatisch“ im Tagebuch).
    static var vonHandGestartet = false

    static func verbinden(_ home: HomeTunnel, daten: AppDaten, tunnel: TunnelController, plus: PlusStore) async {
        vonHandGestartet = true
        let auto = plus.hatPlus ? daten.autoSchutz : nil
        // Auch nach einer Anmeldung alles neu schreiben: Dann gelten Notbremse und alle Regeln wieder, bevor der Tunnel startet.
        if tunnel.eingerichteteID != home.id || tunnel.anmeldung != nil {
            guard await tunnel.uebernehmen(home, autoSchutz: auto) else {
                vonHandGestartet = false
                return
            }
        }
        await tunnel.verbinden(autoSchutz: auto)
        if tunnel.fehlerKey != nil { vonHandGestartet = false }
    }

    /// War es das eingerichtete, übernimmt das nächste Zuhause den Auto-Schutz: Sonst stünde „an“ da, und iOS täte nichts.
    static func loeschen(_ home: HomeTunnel, daten: AppDaten, tunnel: TunnelController, plus: PlusStore) async {
        let warEingerichtet = tunnel.eingerichteteID == home.id
        daten.entfernen(home)
        if warEingerichtet {
            await tunnel.entfernen()
            if plus.hatPlus, daten.autoSchutz.aktiv, let naechstes = daten.aktivesZuhause {
                await tunnel.uebernehmen(naechstes, autoSchutz: daten.autoSchutz)
            }
        } else if home.art == .wireGuard {
            await tunnel.wireGuardAufraeumen(home.id)
        }
        if home.art == .wireGuard, !daten.zuhause.contains(where: { $0.art == .wireGuard }) { tunnel.bescheidVergessen() }
    }

    /// Neues Ziel gewählt: Auch der Auto-Schutz soll dorthin führen. Eine laufende Verbindung wird dafür nicht gekappt.
    static func zielWaehlen(_ home: HomeTunnel, daten: AppDaten, tunnel: TunnelController, plus: PlusStore) async {
        daten.aktiveID = home.id
        guard autoSchutzZeigtAufAnderes(ziel: home.id, eingerichtet: tunnel.eingerichteteID, autoAn: plus.hatPlus && daten.autoSchutz.aktiv),
              tunnel.zustand == .aus, !tunnel.autoPausiert else { return }
        await tunnel.uebernehmen(home, autoSchutz: daten.autoSchutz)
    }

    /// Wo die Regeln des Auto-Schutzes liegen: immer beim Zuhause, das bei iOS eingerichtet ist, auch wenn schon ein anderes gewählt
    /// ist. Sonst bliebe „aus“ ohne Wirkung und iOS verbände weiter von selbst.
    static func regelZiel(_ zuhause: [HomeTunnel], eingerichtet: UUID?) -> HomeTunnel? {
        zuhause.first { $0.id == eingerichtet }
    }

    /// Schreibt neue Auto-Schutz-Regeln sofort ins iOS-VPN (`nil` = keine). Eine laufende Pause bleibt eine Pause.
    static func regelnSchreiben(_ e: AutoSchutzEinstellungen?, zuhause: [HomeTunnel], tunnel: any RegelSchreiber) async {
        guard let home = regelZiel(zuhause, eingerichtet: tunnel.eingerichteteID) else { return }
        await tunnel.uebernehmen(home, autoSchutz: e, pausiert: tunnel.autoPausiert && e?.aktiv == true)
    }

    /// Geändertes Zuhause (Name, Zugang) an iOS geben, wenn iOS es kennt. Eine laufende Pause bleibt eine Pause: Wer nur den Namen
    /// ändert, schaltet den Auto-Schutz nicht wieder ein.
    static func aenderungSchreiben(_ home: HomeTunnel, autoSchutz e: AutoSchutzEinstellungen?, tunnel: any RegelSchreiber) async {
        guard tunnel.eingerichteteID == home.id else { return }
        await tunnel.uebernehmen(home, autoSchutz: e, pausiert: tunnel.autoPausiert && e?.aktiv == true)
    }

    /// Zu welchem Zuhause der Tunnel gerade wirklich führt: solange er steht, das eingerichtete, nicht das neu gewählte (N1).
    static func laufendesZiel(_ zuhause: [HomeTunnel], gewaehlt: HomeTunnel?, eingerichtet: UUID?, zustand: TunnelZustand) -> HomeTunnel? {
        switch zustand {
        case .verbunden, .verbindet, .trennt: return zuhause.first { $0.id == eingerichtet } ?? gewaehlt
        case .aus, .nichtEingerichtet: return gewaehlt
        }
    }

    /// Was über den Auto-Schutz gesagt werden darf (N2). Solange kein Tunnel steht, nennt das Wort den Grund und nie „an“.
    enum AutoStand: Equatable {
        case aus, nochAn, pausiert, nichtEingerichtet, an, startetGleich, versucht, vertraut, nurWLAN, amKabel, ruht, bereit

        var key: String {
            switch self {
            case .aus: return "route.phone.autooff"
            case .nochAn: return "route.phone.autostill"
            case .pausiert: return "route.phone.autopaused"
            case .nichtEingerichtet: return "route.phone.automissing"
            case .an: return "route.phone.autoon"
            case .startetGleich: return "route.phone.autosoon"
            case .versucht: return "route.phone.autoretry"
            case .vertraut: return "route.phone.autotrusted"
            case .nurWLAN: return "route.phone.autowifi"
            case .amKabel: return "route.phone.autocable"
            case .ruht: return "route.phone.autorests"
            case .bereit: return "route.phone.autoready"
            }
        }

        /// Wort oben rechts: an, aus oder pausiert. Warum gerade kein Tunnel da ist, steht im Satz unter dem Titel (`grundKey`).
        var kopfKey: String {
            switch self {
            case .aus, .nochAn, .pausiert, .nichtEingerichtet, .ruht: return key
            case .an, .startetGleich, .versucht, .vertraut, .nurWLAN, .amKabel, .bereit: return "route.phone.autoon"
            }
        }

        /// Satz unter dem Titel, solange kein Tunnel steht. Ein vertrautes WLAN erklärt schon `StartAnsicht.grundKey`.
        var grundKey: String? {
            switch self {
            case .startetGleich: return "start.auto.soon"
            case .versucht: return "start.auto.retry"
            case .nurWLAN: return "start.auto.wifi"
            case .amKabel: return "start.auto.cable"
            case .ruht: return "start.auto.rests"
            case .aus, .nochAn, .pausiert, .nichtEingerichtet, .an, .vertraut, .bereit: return nil
            }
        }

        /// Hier hilft ein Tipp sofort (sonst führt er zu den Einstellungen).
        var brauchtTipp: Bool { self == .nichtEingerichtet || self == .nochAn }
    }

    /// „an“ nur, wenn der Tunnel steht und iOS die Regeln eines eingerichteten Zuhauses wirklich eingeschaltet hat; „aus“ nur, wenn iOS keine mehr hat.
    static func autoStand(plus: Bool, schalter: Bool, eingerichtet: UUID?, regelnAktiv: Bool, pausiert: Bool,
                          zustand: TunnelZustand = .verbunden, befund: WLANBefund? = nil, mobilfunk: Bool = false, fehler: Bool = false,
                          ruht: Bool = false) -> AutoStand {
        let beiIOS = regelnAktiv && eingerichtet != nil
        guard plus, schalter else { return beiIOS ? .nochAn : .aus }
        if pausiert { return .pausiert }
        guard beiIOS else { return .nichtEingerichtet }
        if zustand == .verbunden { return .an }
        if ruht { return .ruht }
        if befund?.vertraut == true { return .vertraut }
        if let befund, befund.sicherheit == .keinWLAN {
            // Für das Kabel gibt es bei iOS keine Regel; ohne Netz gibt es nichts zu versuchen.
            if befund.netz == .kabel { return .amKabel }
            if befund.netz == .keines { return .bereit }
            if !mobilfunk { return .nurWLAN }
        }
        if fehler { return .versucht }
        guard zustand == .aus, let befund, befund.sicherheit != .unbekannt else { return .bereit }
        return .startetGleich
    }

    /// iOS verbindet von selbst noch zu einem anderen Zuhause als dem gewählten.
    static func autoSchutzZeigtAufAnderes(ziel: UUID?, eingerichtet: UUID?, autoAn: Bool) -> Bool {
        guard autoAn, let ziel, let eingerichtet else { return false }
        return ziel != eingerichtet
    }

    /// „Tagebuch leeren“ überall gleich: Einträge, Merkzettel des Tunnels und die gemerkte Verbindung.
    static func tagebuchLeeren(daten: AppDaten, tunnel: TunnelController) {
        let laeuft = tunnel.zustand != .aus && tunnel.zustand != .nichtEingerichtet
        daten.tagebuchLeeren(laeuft: laeuft)
        tunnel.uhrVergessen()
    }

    /// Erst den Weg frei machen, dann Safari: Dort erscheint die Anmeldeseite des WLANs.
    static func anmeldeseiteOeffnen(daten: AppDaten, tunnel: TunnelController, plus: PlusStore, oeffnen: (URL) -> Void) async {
        await tunnel.fuerAnmeldungFreigeben(autoSchutz: plus.hatPlus ? daten.autoSchutz : nil, befund: daten.letzterBefund)
        if let seite = WLANPruefung.pruefSeite { oeffnen(seite) }
    }

    /// Nach jeder fertigen Prüfung: Ist die Anmeldung vorbei, schreibt die App alles so, wie es in den Einstellungen steht. Gelingt das nicht,
    /// bleibt die Ausnahme gemerkt, und die nächste Prüfung versucht es wieder.
    static func anmeldungAbschliessen(autoSchutz e: AutoSchutzEinstellungen?, zuhause: [HomeTunnel], tunnel: any RegelSchreiber,
                                      befund: WLANBefund?, jetzt: Date = Date()) async {
        guard let ausnahme = tunnel.anmeldung, ausnahme.istVorbei(befund, jetzt: jetzt), let e else { return }
        await regelnSchreiben(e, zuhause: zuhause, tunnel: tunnel)
    }

    static func pruefen(daten: AppDaten, tunnel: TunnelController, plus: PlusStore) async {
        await daten.wlanPruefen(tunnelAn: tunnel.zustand == .verbunden, tagebuchAn: plus.freischaltung.erlaubt(.tagebuch))
    }
}

/// Was zum Schreiben der Auto-Schutz-Regeln nötig ist. In der App der `TunnelController`; Tests setzen eine Attrappe ein und sehen,
/// welches Zuhause mit welchen Regeln bei iOS ankäme.
@MainActor
protocol RegelSchreiber: AnyObject {
    var eingerichteteID: UUID? { get }
    var autoPausiert: Bool { get }
    /// Ausnahme für eine Anmeldeseite; `uebernehmen` hebt sie auf.
    var anmeldung: AnmeldeAusnahme? { get }
    @discardableResult
    func uebernehmen(_ home: HomeTunnel, autoSchutz: AutoSchutzEinstellungen?, pausiert: Bool) async -> Bool
}

extension RegelSchreiber {
    var anmeldung: AnmeldeAusnahme? { nil }
}

extension TunnelController: RegelSchreiber {}

/// „Anmeldeseite öffnen“ auf allen Bildschirmen gleich. Ruht dafür etwas, bietet die App einmal eine Erinnerung an.
struct AnmeldeKnopf: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    @Environment(\.openURL) private var openURL
    @State private var fragt = false

    var body: some View {
        Button(T("check.portal.step1")) { Task { await tippen() } }
            .alert(T("portal.remind.title"), isPresented: $fragt) {
                Button(T("portal.remind.yes")) { antworten(true) }
                Button(T("portal.remind.no"), role: .cancel) { antworten(false) }
            } message: {
                Text(T("portal.remind.text"))
            }
    }

    private func tippen() async {
        if await tunnel.fragtNachErinnerung(daten.letzterBefund) { fragt = true } else { await oeffnen() }
    }

    private func antworten(_ ja: Bool) {
        Task {
            await tunnel.erinnerungBeantworten(ja)
            await oeffnen()
        }
    }

    private func oeffnen() async {
        await TunnelBedienung.anmeldeseiteOeffnen(daten: daten, tunnel: tunnel, plus: plus) { openURL($0) }
    }
}

/// Der Hauptknopf „Nach Hause tunneln“ mit Zustand des Tunnels (Unterwegs und WLAN-Prüfung). Das Ziel steht in der Röhre.
struct TunnelWippe: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    let zeigeEinrichten: () -> Void
    /// Der Tunnel käme gleich von selbst: Der Knopf ist die Abkürzung, kein Muss.
    var kommtVonSelbst = false

    /// Wort auf dem Hauptknopf ohne Tunnel.
    static func startKey(fehler: Bool, kommtVonSelbst: Bool) -> String {
        fehler ? "start.button.retry" : (kommtVonSelbst ? "start.button.now" : "start.button.on")
    }

    var body: some View {
        if let home = daten.aktivesZuhause {
            switch tunnel.zustand {
            case .verbunden:
                Button(T("start.button.end")) { Task { await tunnel.trennen() } }
                    .buttonStyle(HTTrennKnopf())
            case .verbindet:
                Button(T("common.cancel")) { Task { await tunnel.trennen() } }
                    .buttonStyle(HTTrennKnopf())
            case .trennt:
                Button(T("start.state.disconnecting")) {}
                    .buttonStyle(HTTrennKnopf())
                    .disabled(true)
            case .aus, .nichtEingerichtet:
                Button(T(Self.startKey(fehler: tunnel.fehlerKey != nil, kommtVonSelbst: kommtVonSelbst))) {
                    Task { await TunnelBedienung.verbinden(home, daten: daten, tunnel: tunnel, plus: plus) }
                }
                .buttonStyle(HTHauptKnopf())
                .accessibilityHint(Text(T("start.sub.target", home.name)))
            }
        } else {
            Button(T("start.button.setup"), action: zeigeEinrichten)
                .buttonStyle(HTHauptKnopf())
        }
    }
}

/// Zwei Angaben in einer Zeile; bei sehr großer Schrift untereinander, damit keine abgeschnitten wird.
struct HTZeileOderStapel<Inhalt: View>: View {
    @Environment(\.dynamicTypeSize) private var schrift
    @ViewBuilder let inhalt: () -> Inhalt

    var body: some View {
        if schrift.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 2, content: inhalt).frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng, content: inhalt)
        }
    }
}

/// „Trennen“: weiße Fläche mit kräftigem Rand, damit er klar ein Knopf ist und keine Statuszeile.
struct HTTrennKnopf: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        HTKnopfText(hoehe: 56) { configuration.label }
            .foregroundStyle(HTStyle.Farbe.text)
            .background(configuration.isPressed ? HTStyle.Farbe.flaeche : HTStyle.Farbe.grund)
            .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius, style: .continuous).stroke(HTStyle.Farbe.text, lineWidth: 1.5))
            .contentShape(Rectangle())
    }
}

// MARK: - Menüleiste

/// Eigene Linien-Symbole der Menüleiste (Ansichtsfeld 24 × 24, 2-pt-Strich, runde Enden).
struct MenueSymbol: Shape {
    enum Art { case weg, haus, heft, person }
    let art: Art

    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        let ox = rect.minX + (rect.width - 24 * s) / 2
        let oy = rect.minY + (rect.height - 24 * s) / 2
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: ox + x * s, y: oy + y * s) }
        func kreis(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> CGRect {
            CGRect(x: ox + (x - r) * s, y: oy + (y - r) * s, width: 2 * r * s, height: 2 * r * s)
        }
        var p = Path()
        switch art {
        case .weg:
            p.addEllipse(in: kreis(4, 18, 2))
            p.addEllipse(in: kreis(20, 6, 2))
            p.move(to: pt(6, 18))
            p.addLine(to: pt(11, 18))
            p.addQuadCurve(to: pt(14, 15), control: pt(14, 18))
            p.addLine(to: pt(14, 9))
            p.addQuadCurve(to: pt(17, 6), control: pt(14, 6))
            p.addLine(to: pt(18, 6))
        case .haus:
            p.move(to: pt(3, 11))
            p.addLine(to: pt(12, 4))
            p.addLine(to: pt(21, 11))
            p.move(to: pt(6, 9))
            p.addLine(to: pt(6, 20))
            p.addLine(to: pt(18, 20))
            p.addLine(to: pt(18, 9))
            p.move(to: pt(12, 14))
            p.addLine(to: pt(12, 17))
        case .heft:
            p.addRoundedRect(in: CGRect(x: ox + 5 * s, y: oy + 3 * s, width: 14 * s, height: 18 * s),
                             cornerSize: CGSize(width: s, height: s))
            p.move(to: pt(9, 8)); p.addLine(to: pt(15, 8))
            p.move(to: pt(9, 12)); p.addLine(to: pt(15, 12))
            p.move(to: pt(9, 16)); p.addLine(to: pt(12, 16))
        case .person:
            p.addEllipse(in: kreis(12, 8, 3.5))
            p.move(to: pt(5, 20))
            p.addCurve(to: pt(12, 14), control1: pt(6, 16), control2: pt(9, 14))
            p.addCurve(to: pt(19, 20), control1: pt(15, 14), control2: pt(18, 16))
        }
        return p
    }
}

/// Ein Reiter der Menüleiste.
struct MenueEintrag: Identifiable {
    let id: String
    let titelKey: String
    let symbol: MenueSymbol.Art
}

/// Menüleiste Unterwegs · Zuhause · Tagebuch · Ich. Aktiver Reiter: fett + kurzer Strich darüber.
struct MenueLeiste: View {
    @Binding var auswahl: String
    let eintraege: [MenueEintrag]

    var body: some View {
        VStack(spacing: 0) {
            Haarlinie()
            HStack(spacing: 0) {
                ForEach(eintraege) { e in
                    reiter(e)
                }
            }
            .padding(.horizontal, 6)
            .padding(.top, 4)
        }
        .background(HTStyle.Farbe.grund.ignoresSafeArea(edges: .bottom))
    }

    private func reiter(_ e: MenueEintrag) -> some View {
        let aktiv = auswahl == e.id
        return Button {
            auswahl = e.id
        } label: {
            VStack(spacing: 2) {
                // Kein Grün: Das heißt in dieser App immer „geschützt“.
                Capsule()
                    .fill(aktiv ? HTStyle.Farbe.text : Color.clear)
                    .frame(width: 16, height: 2)
                MenueSymbol(art: e.symbol)
                    .stroke(style: StrokeStyle(lineWidth: HTStyle.Mass.symbolStrich, lineCap: .round, lineJoin: .round))
                    .frame(width: HTStyle.Mass.symbol, height: HTStyle.Mass.symbol)
                Text(T(e.titelKey))
                    .font(aktiv ? HTStyle.Schrift.reiterAktiv : HTStyle.Schrift.reiter)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(aktiv ? HTStyle.Farbe.text : HTStyle.Farbe.leise)
            .frame(maxWidth: .infinity, minHeight: HTStyle.Mass.reiterHoehe)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(T(e.titelKey)))
        .accessibilityAddTraits(aktiv ? [.isButton, .isSelected] : [.isButton])
    }
}
