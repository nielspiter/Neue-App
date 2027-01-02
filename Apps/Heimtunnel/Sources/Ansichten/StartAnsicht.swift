import SwiftUI

/// Unterwegs (Start): Titel mit Ort und Grund, groß in der Mitte die Röhre iPhone · WLAN · Zuhause, unten fest die Zeile zur Prüfung und
/// der Knopf. Die Röhre steht in jedem Zustand an derselben Stelle: Der Text darüber hat einen festen Platz, was nicht hineinpasst, steht unter
/// dem Bild. Bei jeder Störung sagt die Zeile unter dem Titel, ob du gerade geschützt bist (`Schutzlage`).
struct StartAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    @Binding var zeigePruefung: Bool
    let zeigeEinrichten: () -> Void
    let zeigeBezahlseite: () -> Void
    let zeigeZuhause: () -> Void
    /// Zugangsdaten des Zuhauses öffnen (nach einem gescheiterten Versuch).
    let zeigeZugang: (HomeTunnel) -> Void
    let zeigeEinstellungen: () -> Void
    /// WLAN oder Mobilfunk ist da.
    let netzDa: Bool
    /// Wächst mit der Schrift (1 bei normaler Einstellung).
    @ScaledMetric(relativeTo: .body) private var mass: CGFloat = 1
    @Environment(\.dynamicTypeSize) private var schrift
    /// Bisherige oder neue Gestaltung (nur in Testversionen wählbar).
    @AppStorage(LookVariant.storageKey) private var gestaltung = LookVariant.classic.rawValue
    @State private var anmeldenLos = false
    @State private var bremseFragt = UserDefaults.standard.bool(forKey: "demoFrage")
    /// Die Schritte nach „Zuhause antwortet nicht“ (neue Gestaltung).
    @State private var zeigeUrsache = UserDefaults.standard.bool(forKey: "demoUrsache")
    /// Aus den Schritten weiter: Das nächste Blatt geht erst auf, und der neue Versuch beginnt erst, wenn dieses zu ist.
    @State private var danach: NachUrsache?
    private enum NachUrsache { case zugang, nochmal }
    /// Sehr große Schrift: niedrigere Röhre, der ganze Text darüber in derselben Reihenfolge wie sonst.
    private var gross: Bool { schrift.isAccessibilitySize }

    var body: some View {
        GeometryReader { ganz in
            let platz = Self.platz(ganz.size)
            seite(platz, hoehe: ganz.size.height)
                .environment(\.htPlatz, platz)
        }
        .modifier(AnmeldeStart(los: $anmeldenLos))
        .modifier(BremseFrage(fragt: $bremseFragt, los: $anmeldenLos))
        .sheet(isPresented: $zeigeUrsache, onDismiss: nachUrsache) {
            if let home = daten.aktivesZuhause {
                UrsacheBlatt(punkte: StartHilfe.keineAntwort(home, befund: daten.letzterBefund?.zuhause), nochmal: { nachher(.nochmal) }, zumZugang: { nachher(.zugang) })
                .htBlatt()
            }
        }
    }

    private func seite(_ platz: HTPlatz, hoehe: CGFloat) -> some View {
        NavigationStack {
            HTSeite(fuellt: gross || istNeu) {
                if let neu = neueLage {
                    neuerInhalt(neu, platz)
                } else {
                    inhalt(platz, luft: Self.luftUeber(platz, hoehe: hoehe, mass: mass))
                }
            } fuss: {
                if neueLage == .ersterStart {
                    ersterFuss(platz)
                } else {
                    unten(platz)
                }
            }
            .htStatusleiste()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $zeigePruefung) {
                WLANAnsicht(zeigeEinrichten: zeigeEinrichten, zeigeBezahlseite: zeigeBezahlseite)
                    .environment(\.htPlatz, platz)
            }
            .task {
                if daten.letzterBefund == nil { await pruefen() }
            }
            // Nach einem Fehlversuch neu messen: Oft wartet hier eine Anmeldeseite.
            .onChange(of: gescheitert) { _, neu in
                guard neu, !UserDefaults.standard.bool(forKey: "seedDemo") else { return }
                Task { await pruefen() }
            }
        }
        .tint(HTStyle.Farbe.text)
    }

    /// Kleines iPhone (SE, mini): gemessen von oben bis zur Menüleiste, der Knopf zählt mit, damit alle Zustände dieselbe Antwort bekommen.
    static func istKlein(_ hoehe: CGFloat) -> Bool { hoehe < 680 }

    static func platz(_ groesse: CGSize) -> HTPlatz {
        var p = HTPlatz(klein: istKlein(groesse.height), schmal: groesse.width < 360)
        p.breite = groesse.width
        p.hoch = !p.schmal && (p.klein ? groesse.height >= 640 : groesse.height >= 770 && groesse.width >= 420)
        return p
    }

    /// Platz für Kopfleiste und Fuß (Prüf-Zeile und ein Knopf), so wie sie ohne Störung stehen.
    static func kopfUndFuss(_ platz: HTPlatz) -> CGFloat { platz.klein ? 44 + 126 : 47 + 132 }

    /// Abstand vom Textplatz zur Röhre: Sie steht mittig zwischen Text und Prüf-Zeile. Gerechnet für den ruhigen Zustand, nie für den
    /// gerade gezeigten, sonst spränge sie. Über ihr sind vom Textplatz im Mittel schon einige Punkte frei, dazu ihre eigene Luft.
    static func luftUeber(_ platz: HTPlatz, hoehe: CGFloat, mass: CGFloat) -> CGFloat {
        let m = RoehrenGroesse.start(platz, gross: false, mehrDarunter: false, steht: false).masse
        let schonFrei: CGFloat = (platz.schmal ? 47 : (platz.klein ? 24 : 28)) + m.luft
        let rest = hoehe - kopfUndFuss(platz) * mass - textHoehe(platz, mass: mass) - m.hoehe - 38 * mass
        return max(0, ((rest - schonFrei) / 2).rounded())
    }

    /// Platz für den Text über der Röhre. Er bleibt frei, auch wenn der Text kürzer ist.
    static func textHoehe(_ platz: HTPlatz, mass: CGFloat) -> CGFloat {
        (platz.schmal ? 128 : (platz.klein ? 112 : 130)) * mass
    }

    private func inhalt(_ platz: HTPlatz, luft: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            kopfLeiste(platz)
                .padding(.top, platz.klein ? 0 : 3)
            Textplatz(hoehe: ohneFestenPlatz(platz) ? 0 : Self.textHoehe(platz, mass: mass)) {
                titelBlock(platz)
                    .padding(.top, platz.klein ? 4 : 9)
                    .padding(.bottom, ohneFestenPlatz(platz) ? 14 : 0)
            }
            // Bei sehr großer Schrift hat der Text keinen festen Platz: Dort teilt sich die Röhre, was übrig ist.
            if gross { Spacer(minLength: 0) }
            strecke(platz)
                .background(RoehrenLage())
                .padding(.top, gross ? 0 : luft)
            WennInhalt(oben: HTStyle.Mass.abstand) { unterBild }
            if gross { Spacer(minLength: 0) }
        }
        .padding(.horizontal, HTStyle.Mass.rand)
        // Bei sehr großer Schrift endet die Seite mit der Zeile „WLAN → Zuhause“: Sie klebt nicht an der Linie der Frage.
        .padding(.bottom, gross ? 16 : HTStyle.Mass.eng)
    }

    private var istNeu: Bool { LookVariant.shown(gestaltung) == .bold }

    // MARK: Neue Gestaltung (`LookVariant.bold`): der Raum mit der Röhre und der erste Start

    private enum NeueLage: Equatable {
        case haupt
        case ersterStart
    }

    private var neueLage: NeueLage? {
        guard istNeu else { return nil }
        guard !tunnel.fragtNachBescheid, daten.aktivesZuhause == nil else { return .haupt }
        return tunnel.zustand == .aus || tunnel.zustand == .nichtEingerichtet ? .ersterStart : .haupt
    }

    @ViewBuilder
    private func neuerInhalt(_ neu: NeueLage, _ platz: HTPlatz) -> some View {
        switch neu {
        case .haupt: hauptSeite(platz)
        case .ersterStart: ersteSeite(platz)
        }
    }

    /// Vor dem ersten Einrichten: das Bild niedrig, darunter die drei Schritte.
    private func ersteSeite(_ platz: HTPlatz) -> some View {
        let klein: Bool = platz.klein || platz.schmal
        let schutz: Schutzlage? = StartHilfe.schutzOhneZuhause(daten.letzterBefund)
        return VStack(alignment: .leading, spacing: 0) {
            Group {
                if autoStand.brauchtTipp { kopfLeiste(platz) } else { markenZeile }
            }
            .padding(.top, platz.klein ? 0 : 3)
            HTTitel(T("first.title"))
                .padding(.top, platz.klein ? 4 : 9)
            if let schutz { schutzBlock(schutz, platz).padding(.top, 6) }
            // Niedrig, damit die Schritte darunter zu sehen sind.
            raum(schutz: schutz, hoehe: klein || gross ? 96 : 128)
                .padding(.top, klein ? 10 : 16)
            HilfeListe(punkte: StartHilfe.ersterStart)
                .padding(.top, klein ? 16 : 24)
            WennInhalt(oben: HTStyle.Mass.abstand) { neueHinweise }
        }
        .padding(.horizontal, HTStyle.Mass.rand)
        .padding(.bottom, HTStyle.Mass.eng)
    }

    /// Die Seite im Alltag: Titel, was es heißt und was zu lassen ist, darunter füllt der Raum mit der Röhre alles, was frei ist. Er steht
    /// unten fest, damit die Röhre beim Wechsel des Zustands nicht springt.
    private func hauptSeite(_ platz: HTPlatz) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Group {
                if autoUnten { markenZeile } else { kopfLeiste(platz) }
            }
            .padding(.top, platz.klein ? 0 : 3)
            neuerKopf(platz)
                .padding(.top, platz.klein ? 0 : 4)
            WennInhalt(oben: 8) { neueHinweise }
            raum(schutz: lage.schutzZeile, hoehe: nil)
                .padding(.top, platz.klein ? 12 : 20)
        }
        .padding(.horizontal, HTStyle.Mass.rand)
        .padding(.bottom, HTStyle.Mass.eng)
    }

    private func neuerKopf(_ platz: HTPlatz) -> some View {
        let l: StartLage = lage
        let warnung: [String] = StartHilfe.warnung(l)
        return VStack(alignment: .leading, spacing: 0) {
            // Das Urteil steht immer zuerst und am größten, auch verbunden; die Dauer ist der Zusatz.
            if gross {
                HTTitel(T(StartHilfe.titelKey(l)))
            } else {
                Text(T(StartHilfe.titelKey(l)).fest)
                    .ht(.ziel, HTStyle.Farbe.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .accessibilityAddTraits(.isHeader)
            }
            if steht, let seit = tunnel.verbundenSeit { seitZeile(seit).padding(.top, 4) }
            if let schutz = l.schutzZeile { schutzBlock(schutz, platz).padding(.top, 6) }
            ForEach(warnung, id: \.self) { key in
                Text(T(key).fest)
                    .ht(key == warnung.last ? .zustand : .satz, HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, key == warnung.first ? 4 : 0)
            }
            ForEach(ruhigeSaetze(l), id: \.self) { text in
                // Trägt der Tunnel alles, ist dieser Satz die Entwarnung und steht so kräftig da wie sonst die Warnung.
                satz(text, stark: steht && !nurHeimnetz).padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Was sonst noch gilt. Was der Auto-Schutz gleich tut, steht unten in seiner Zeile; der Name des WLANs steht im Raum.
    private func ruhigeSaetze(_ l: StartLage) -> [String] {
        if StartHilfe.zeigtKeineAntwort(l) {
            return StartHilfe.saetzeKeineAntwort(l, autoUnten: autoUnten).map { T($0) }
        }
        let auto: String? = l.startetVonSelbst && autoUnten ? nil : l.autoKey
        // Steht die Entwarnung schon am Raum, sagt der Satz „Der Tunnel zu … steht“ nichts Neues; das Ziel steht unter dem Haus.
        let doppelt: Bool = l.satzKey == "start.sentence.tunnel" && entwarnungKey != nil
        return [auto.map { T($0) }, doppelt ? nil : titelSatz].compactMap { $0 }
    }

    private var entwarnungKey: String? {
        RaumLage.entwarnungKey(daten.letzterBefund, verbunden: tunnel.zustand == .verbunden, nurHeimnetz: nurHeimnetz, belegt: belegt)
    }

    /// Verbunden: „Seit 42 Min.“, läuft jede Minute weiter.
    private func seitZeile(_ seit: Date) -> some View {
        TimelineView(.periodic(from: seit, by: 60)) { kontext in
            let dauer: TimeInterval = kontext.date.timeIntervalSince(seit)
            Text(T("start.since", dauer.dauerKurz))
                .ht(.satz, HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel(Text(T("start.since", dauer.dauerText)))
        }
    }

    /// Der Raum, in dem man ist, mit der Röhre nach Hause.
    private func raum(schutz: Schutzlage?, hoehe: CGFloat?) -> some View {
        let l: StartLage = lage
        let bild: RaumLage = RaumLage.von(l)
        let b: WLANBefund? = daten.letzterBefund
        let verbunden: Bool = tunnel.zustand == .verbunden
        let gut: String? = daten.pruefungLaeuft ? nil : entwarnungKey
        let sonst: String = daten.pruefungLaeuft ? "check.running" : RaumLage.schildKey(b, zustandsZeile: schutz != nil)
        let schild: String = gut ?? sonst
        let istWarnung: Bool = bild.gefahr && schild.hasPrefix("check.val.")
        return RaumSzene(lage: bild, ort: b?.name ?? T(b?.netzKey ?? "route.network"), schild: T(schild), schildRot: istWarnung, entwarnung: gut != nil,
                         ziel: ziel?.name ?? T("route.home"), zielDa: ziel != nil || daten.aktivesZuhause != nil,
                         vorlesen: StreckeAnsicht.vorlesen(bild.art, ziel: ziel?.name, befund: b, nurHeimnetz: nurHeimnetz),
                         ergebnis: b.map { vorlesen($0, verbunden: verbunden) } ?? "",
                         hoehe: hoehe,
                         zurPruefung: daten.pruefungLaeuft ? nil : pruefungOeffnen,
                         zumZiel: daten.aktivesZuhause == nil ? nil : zeigeZuhause)
            // Spürbar, wenn der Tunnel zugeht.
            .sensoryFeedback(trigger: tunnel.zustand) { alt, neu in alt == .verbindet && neu == .verbunden ? .impact(weight: .light) : nil }
    }

    private func pruefungOeffnen() {
        if daten.letzterBefund == nil {
            Task { await pruefen() }
        } else {
            zeigePruefung = true
        }
    }

    /// Der Auto-Schutz steht über dem Knopf. Wo unten schon eine Frage oder die Kosten stehen und bei sehr großer Schrift, steht er oben.
    private var autoUnten: Bool { !gross && !tunnel.fragtNachBescheid && !lage.hotel && daten.aktivesZuhause != nil }

    private var autoZeile: some View {
        Button(action: autoTippen) {
            // Eine Zeile wie in einer Liste: Schrift in voller Größe links, der Pfeil ganz rechts.
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T(StartHilfe.autoZeile(lage)).fest)
                    .ht(.zeile, autoStand.brauchtTipp ? HTStyle.Farbe.schlecht : HTStyle.Farbe.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                Zeichen(art: .rechts, groesse: 16, strich: 2.4, farbe: HTStyle.Farbe.text, zu: .zeile)
            }
            .frame(maxWidth: .infinity, minHeight: HTStyle.Mass.minZiel)
            .overlay(alignment: .top) { Haarlinie() }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Ohne Auto-Schutz in der Zeile über dem Knopf steht oben nur der Name.
    private var markenZeile: some View {
        Text(verbatim: "Homevia")
            .ht(.marke, HTStyle.Farbe.text)
            .lineLimit(1).fixedSize()
            .accessibilityAddTraits(.isHeader)
            .frame(maxWidth: .infinity, minHeight: HTStyle.Mass.minZiel, alignment: .leading)
    }

    /// Dieselben Hinweise wie in der bisherigen Gestaltung unter der Röhre, dazu der Rat für das eigene WLAN.
    private var neueHinweise: some View {
        VStack(alignment: .leading, spacing: 8) {
            if StartHilfe.zeigtKeineAntwort(lage), daten.letzterBefund?.vertraut == true { hinweis(T("fail.trusted")) }
            if zeigtPause, let bis = tunnel.pauseBis { pauseZeile(bis) }
            if let key = Self.roteZeile(tunnel.zustand, fehlerKey: tunnel.fehlerKey, hatZuhause: daten.aktivesZuhause != nil) {
                Text(T(key).fest)
                    .ht(.zusatz, HTStyle.Farbe.schlecht)
                    .fixedSize(horizontal: false, vertical: true)
            }
            hinweise
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func ersterFuss(_ platz: HTPlatz) -> some View {
        VStack(spacing: 0) {
            Text(T("setup.pick.lead").fest)
                .ht(.zusatz, HTStyle.Farbe.leise)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 10)
            // Dieselben Knöpfe wie bisher.
            knoepfe(lage)
        }
        .padding(.horizontal, HTStyle.Mass.rand)
        .padding(.bottom, platz.klein ? 10 : 12)
    }

    /// Sehr große Schrift, und die Zeitwahl der Pause auf 320 Breite: Da rückt die Röhre an den Text heran, damit alles darunter zu sehen ist.
    private func ohneFestenPlatz(_ platz: HTPlatz) -> Bool { gross || (platz.schmal && zeigtPauseWahl) }

    /// Unter der Röhre nur, was oben keinen Platz hat oder gerade zusätzlich gilt; sonst bleibt die Fläche frei.
    private var unterBild: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !gross {
                ForEach(Self.aufteilen(texte).unten, id: \.self) { satz($0) }
                if zeigtPause, let bis = tunnel.pauseBis { pauseZeile(bis) }
            }
            if let key = Self.roteZeile(tunnel.zustand, fehlerKey: tunnel.fehlerKey, hatZuhause: daten.aktivesZuhause != nil) {
                Text(T(key).fest)
                    .ht(.zusatz, HTStyle.Farbe.schlecht)
                    .fixedSize(horizontal: false, vertical: true)
            }
            hinweise
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func strecke(_ platz: HTPlatz) -> some View {
        let l = lage
        return StreckeAnsicht(art: l.art, groesse: RoehrenGroesse.start(platz, gross: gross, mehrDarunter: mehrDarunter, steht: l.art == .steht),
                              befund: daten.letzterBefund, zuhauseName: ziel?.name, nurHeimnetz: nurHeimnetz,
                              tuerOffen: l.schutz?.istRot == true,
                              zumZiel: daten.aktivesZuhause == nil ? nil : zeigeZuhause)
            // Spürbar, wenn der Tunnel zugeht.
            .sensoryFeedback(trigger: tunnel.zustand) { alt, neu in alt == .verbindet && neu == .verbunden ? .impact(weight: .light) : nil }
            // Im Hotel weicht die Prüf-Zeile dem Satz über die Kosten; ein Tipp auf das Bild führt weiter zur Prüfung.
            .modifier(TippZurPruefung(an: l.hotel) { zeigePruefung = true })
    }

    /// Steht unter der Röhre mehr als sonst (Bescheid-Frage, Hotel, Pause, Hinweise), macht sie Platz; ihre Oberkante bleibt.
    private var mehrDarunter: Bool {
        if tunnel.fragtNachBescheid || lage.hotel { return true }
        guard !gross else { return false }
        return !Self.aufteilen(texte).unten.isEmpty || zeigtPause || zeigtPauseWahl || !hinweisTexte.isEmpty
    }

    // MARK: Kopfleiste

    /// „Homevia“ links, rechts der Auto-Schutz-Stand als Link (Plus: zu den Einstellungen, Gratis: zur Bezahlseite).
    private func kopfLeiste(_ platz: HTPlatz) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(verbatim: "Homevia")
                .ht(.marke, HTStyle.Farbe.text)
                .lineLimit(1).fixedSize()
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 12)
            Button(action: autoTippen) {
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    Text(T(lage.kopfKey).fest)
                        .ht(.kopf, autoStand.brauchtTipp ? HTStyle.Farbe.schlecht : HTStyle.Farbe.leise)
                        .lineLimit(2)
                        .multilineTextAlignment(.trailing)
                        .minimumScaleFactor(0.8)
                    WeiterPfeil(zu: .kopf)
                }
                .frame(minHeight: HTStyle.Mass.minZiel)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .frame(minHeight: HTStyle.Mass.minZiel)
    }

    private func autoTippen() {
        if autoStand == .nochAn {
            // Ausgeschaltet, aber iOS hat die Regeln noch: noch einmal löschen.
            Task { await TunnelBedienung.regelnSchreiben(plus.hatPlus ? daten.autoSchutz : nil, zuhause: daten.zuhause, tunnel: tunnel) }
        } else if autoStand == .nichtEingerichtet, let home = ziel {
            // Einmal bei iOS einrichten (fragt „VPN hinzufügen“), danach stimmt „an“.
            Task { await tunnel.uebernehmen(home, autoSchutz: daten.autoSchutz) }
        } else if plus.hatPlus {
            zeigeEinstellungen()
        } else {
            zeigeBezahlseite()
        }
    }

    private var autoStand: TunnelBedienung.AutoStand { TunnelBedienung.stand(daten: daten, tunnel: tunnel, plus: plus) }

    /// Alle Sätze der Seite, als Schlüssel (`StartLage`).
    private var lage: StartLage {
        TunnelBedienung.lage(daten: daten, tunnel: tunnel, plus: plus, netzDa: netzDa)
    }

    // MARK: Titel und Satz

    /// Auto-Schutz ist pausiert und hat ein Ende (Pause mit Zeitwahl).
    private var pausiertMitZeit: Bool {
        plus.hatPlus && daten.autoSchutz.aktiv && tunnel.autoPausiert && tunnel.pauseBis != nil
    }

    /// Wohin der Tunnel führt (steht er schon, sein Zuhause, nicht das neu gewählte).
    private var ziel: HomeTunnel? {
        TunnelBedienung.ziel(daten: daten, tunnel: tunnel)
    }

    private var zielName: String { ziel?.name ?? T("route.home") }

    private var nurHeimnetz: Bool { ziel?.nurHeimnetz == true }

    /// „Geschützt“ sagt Homevia nur, wenn nachweislich alles durch den Tunnel läuft: WireGuard mit IPv4 und IPv6, oder iOS lässt mit
    /// Notbremse nichts daneben zu. Sonst heißt es „Tunnel steht“.
    static func istBelegt(_ ziel: HomeTunnel?, notbremseAktiv: Bool) -> Bool {
        guard let ziel, ziel.nurHeimnetz != true else { return false }
        return ziel.vollerTunnel == true || notbremseAktiv
    }

    private var belegt: Bool { lage.belegt }

    /// Vor dem Tunnel wartet hier vermutlich eine Anmeldeseite (Hotel, Zug): Die geht vor.
    static func anmeldenZuerst(_ z: TunnelZustand, befund: WLANBefund?) -> Bool {
        (z == .aus || z == .nichtEingerichtet) && befund?.anmeldeseite == .vermutet && befund?.sicherheit != .keinWLAN
    }

    private var anmelden: Bool { lage.anmelden }

    /// Der Satz zu „Unterbrochen“: was gerade geht und was als Nächstes passiert. Bei WireGuard gibt die Erweiterung nach einer Minute auf
    /// (`HandschlagWaechter.sollAufgeben`); mit Notbremse bleibt das Internet auch dann angehalten.
    static func unterbrochenKey(netzDa: Bool, haelt: Bool, wireGuard: Bool, nurHeimnetz: Bool) -> String {
        if !netzDa { return "start.lost.nonet" }
        if haelt || nurHeimnetz { return "start.sentence.lost" }
        return wireGuard ? "start.lost.release" : "start.lost.ios"
    }

    /// Ohne Tunnel nennt der Titel die Lage („Offenes WLAN“), mit Tunnel den Zustand.
    static func lageKey(_ b: WLANBefund?) -> String {
        switch b?.sicherheit {
        case .offen: return "start.title.open"
        case .wep: return "start.title.weak"
        case .wpaPersonal, .wpaEnterprise: return "start.title.locked"
        case .keinWLAN: return b?.netzKey ?? "start.place.cellular"
        case .unbekannt, nil: return "start.title.off"
        }
    }

    /// Name des WLANs im Satz unter dem Titel. Dass es offen ist, steht im Titel und in der Zeile zur Prüfung; ein sehr langer Name nur unter
    /// der Röhre.
    static func ortZeile(_ b: WLANBefund?) -> String? {
        guard let b, b.sicherheit != .keinWLAN, b.sicherheit != .unbekannt, let name = b.name, name.count <= 22 else { return nil }
        return name
    }

    /// Was der Tunnel hier ändert, soweit es nicht schon in Titel und Ort steht. Führt er nur ins Heimnetz, verspricht der Satz auch nicht mehr.
    static func grundKey(_ b: WLANBefund?, nurHeimnetz: Bool) -> String? {
        guard let b, b.netz != .keines else { return nil }
        if nurHeimnetz { return "start.why.homeonly" }
        switch b.sicherheit {
        case .wep: return "start.why.weak"
        case .wpaPersonal, .wpaEnterprise: return b.vertraut ? "start.sentence.trusted" : "start.sentence.encrypted"
        case .offen, .keinWLAN, .unbekannt: return nil
        }
    }

    /// Der letzte Versuch ist gescheitert und gerade läuft keiner.
    static func istGescheitert(_ z: TunnelZustand, fehlerKey: String?, hatZuhause: Bool) -> Bool {
        fehlerKey != nil && hatZuhause && (z == .aus || z == .nichtEingerichtet)
    }

    private var gescheitert: Bool { lage.gescheitert }

    /// Kleine rote Zeile für einen Fehler, den Titel und Satz nicht schon nennen. Nie, während ein Tunnel steht oder gebaut wird.
    static func roteZeile(_ z: TunnelZustand, fehlerKey: String?, hatZuhause: Bool) -> String? {
        guard z == .aus || z == .nichtEingerichtet, !istGescheitert(z, fehlerKey: fehlerKey, hatZuhause: hatZuhause) else { return nil }
        return fehlerKey
    }

    /// Titel und Satz nach einem Fehlversuch: erst was los ist, dann was zu tun ist, nichts doppelt.
    static func fehlerTexte(_ key: String, wireGuard: Bool = false) -> (titel: String, satz: String) {
        guard key == "error.server.noanswer" else { return ("start.fail.title", key) }
        return ("start.fail.noanswer", wireGuard ? "start.fail.noanswer.wg" : "start.fail.noanswer.why")
    }

    private var titelText: String { T(lage.titelKey) }

    /// Der Name des Ziels steht in einigen Sätzen; die anderen lassen ihn aus.
    private var titelSatz: String? { lage.satzKey.map { T($0, zielName) } }

    /// Was über der Röhre steht: höchstens ein Text von zwei Zeilen. Alles Weitere und alles Längere kommt darunter.
    static let zweiZeilen = 80
    static func aufteilen(_ texte: [String]) -> (oben: String?, unten: [String]) {
        guard let erster = texte.first, erster.count <= zweiZeilen else { return (nil, texte) }
        return (erster, Array(texte.dropFirst()))
    }

    /// Ort und was jetzt passiert in einem Zug, danach der Grund. Ohne beides bleibt der Ort allein.
    private var texte: [String] {
        guard daten.aktivesZuhause != nil else { return [Self.lageZeile(ort: ort, autoKey: lage.satzKey)].compactMap { $0 } }
        let auto = lage.autoKey
        // „Startet gleich von selbst“ steht allein und kräftig da; der Name des WLANs steht unter der Röhre.
        if lage.startetVonSelbst { return [auto.map { T($0) }, titelSatz].compactMap { $0 } }
        if auto == nil, let titelSatz { return [titelSatz] }
        return [Self.lageZeile(ort: ort, autoKey: auto), titelSatz].compactMap { $0 }
    }

    /// „Café Lindeneck. Der Tunnel startet gleich von selbst.“
    static func lageZeile(ort: String?, autoKey: String?) -> String? {
        guard let auto = autoKey.map({ T($0) }) else { return ort }
        return ort.map { $0 + ". " + auto } ?? auto
    }

    /// Ort nur, solange kein Tunnel steht (danach steht er unter der Röhre).
    private var ort: String? {
        guard !gescheitert, !lage.bremseHaelt, tunnel.zustand == .aus || tunnel.zustand == .nichtEingerichtet else { return nil }
        return Self.ortZeile(daten.letzterBefund)
    }

    private var steht: Bool { tunnel.zustand == .verbunden && tunnel.verbundenSeit != nil }

    @ViewBuilder
    private func titelBlock(_ platz: HTPlatz) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if steht, let seit = tunnel.verbundenSeit {
                Text(titelText)
                    .ht(.verbunden, HTStyle.Farbe.text)
                    .accessibilityAddTraits(.isHeader)
                dauerZeile(seit)
            } else if gross {
                HTTitel(titelText)
            } else {
                Text(titelText.fest)
                    .ht(.titel, HTStyle.Farbe.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .accessibilityAddTraits(.isHeader)
            }
            if let schutz = lage.schutzZeile {
                schutzBlock(schutz, platz)
                    .padding(.top, 6)
            }
            let oben = gross ? texte : [Self.aufteilen(texte).oben].compactMap { $0 }
            ForEach(Array(oben.enumerated()), id: \.offset) { nr, text in
                satz(text, stark: nr == 0 && lage.startetVonSelbst)
                    .padding(.top, satzAbstand(nr, platz))
            }
            if gross, zeigtPause, let bis = tunnel.pauseBis { pauseZeile(bis).padding(.top, 8) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func satzAbstand(_ nr: Int, _ platz: HTPlatz) -> CGFloat {
        if steht { return 2 }
        if nr > 0 { return 8 }
        return lage.schutzZeile == nil && !platz.klein ? 6 : 4
    }

    /// Auf 320 Breite der ganze Satz nur, wenn er in eine Zeile passt.
    @ViewBuilder
    private func schutzBlock(_ s: Schutzlage, _ platz: HTPlatz) -> some View {
        if platz.schmal, !gross {
            ViewThatFits(in: .horizontal) {
                schutzZeile(s, kurz: false).fixedSize()
                schutzZeile(s, kurz: true)
            }
        } else {
            schutzZeile(s, kurz: gross)
        }
    }

    /// „Gerade ungeschützt im offenen WLAN“: Punkt und Wort, nie nur Farbe.
    private func schutzZeile(_ s: Schutzlage, kurz: Bool) -> some View {
        let farbe = s.istRot ? HTStyle.Farbe.schlecht : HTStyle.Farbe.text
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            ZustandsPunkt(farbe: farbe)
            Text(T(kurz ? s.kurzKey : s.key).fest)
                .ht(.zustand, farbe)
                .lineLimit(gross ? 2 : 1)
                .minimumScaleFactor(0.75)
        }
        .accessibilityElement(children: .combine)
    }

    /// Störung und Anmeldung in Tinte, alles Ruhige grau.
    private var satzFarbe: Color {
        lage.schutz != nil || gescheitert || anmelden ? HTStyle.Farbe.text : HTStyle.Farbe.leise
    }

    private func satz(_ text: String, stark: Bool = false) -> some View {
        Text(text.replacingOccurrences(of: zielName, with: zielName.unterRoehre).fest)
            .ht(stark ? .zustand : .satz, stark ? HTStyle.Farbe.text : satzFarbe)
            .accessibilityLabel(Text(text))
            .fixedSize(horizontal: false, vertical: true)
    }

    private var zeigtPause: Bool { tunnel.zustand != .verbunden && pausiertMitZeit && tunnel.pauseBis != nil }

    /// Verbunden: die Dauer groß, einmal (läuft jede Minute weiter).
    private func dauerZeile(_ seit: Date) -> some View {
        TimelineView(.periodic(from: seit, by: 60)) { kontext in
            Text(kontext.date.timeIntervalSince(seit).dauerKurz)
                .ht(.zahl, HTStyle.Farbe.text)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .accessibilityLabel(kontext.date.timeIntervalSince(seit).dauerText)
        }
    }

    /// Pause mit Zeitwahl: verbleibende Zeit und bis wann.
    private func pauseZeile(_ bis: Date) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            TimelineView(.everyMinute) { kontext in
                Text(T("start.pause.left", bis.timeIntervalSince(kontext.date).dauerKurz).fest)
                    .ht(.zeile, HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(T("pause.until", bis.tagUndZeit).fest)
                .ht(.zusatz, HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Prüfung in einer Zeile

    /// Punkt und Wort der Prüfzeile. Grün gibt es nur bei stehendem Tunnel, Rot nur ohne. „Geschützt“ steht da nur, wenn belegt ist, dass
    /// alles durch den Tunnel läuft (`istBelegt`), sonst „Tunnel steht“.
    static func pruefStand(_ b: WLANBefund, verbunden: Bool, nurHeimnetz: Bool, belegt: Bool = true) -> (farbe: LeuchtenFarbe, key: String) {
        let zeilen = WLANBewertung.zeugnis(b).zeilen
        let rot = zeilen.contains { $0.ampel == .rot }, gelb = zeilen.contains { $0.ampel == .gelb }
        guard verbunden else {
            if rot { return (.rot, "start.check.problems") }
            return gelb ? (.bernstein, "check.light.yellow") : (.aus, "check.light.green")
        }
        // Nur das Heimnetz läuft durch den Tunnel: Das Internet ist hier nicht geschützt.
        if nurHeimnetz { return (rot || gelb ? .bernstein : .aus, "start.check.view") }
        let ende = belegt ? "" : ".tunnel"
        switch b.sicherheit {
        case .offen: return (.gruen, "start.check.safe.open" + ende)
        case .wep: return (.gruen, "start.check.safe.weak" + ende)
        case .wpaPersonal, .wpaEnterprise, .keinWLAN, .unbekannt: return (.gruen, "start.check.view")
        }
    }

    /// Wort der Zeile: „1 Problem in diesem WLAN“; bei sehr großer Schrift verbunden nur „Du bist geschützt“ oder „Tunnel steht“.
    static func pruefText(_ b: WLANBefund, verbunden: Bool, nurHeimnetz: Bool, belegt: Bool = true, kurz: Bool = false) -> String {
        let stand = pruefStand(b, verbunden: verbunden, nurHeimnetz: nurHeimnetz, belegt: belegt)
        if kurz, stand.farbe == .gruen { return T(belegt ? "start.check.safe" : "start.check.safe.tunnel") }
        guard stand.key == "start.check.problems" else { return T(stand.key) }
        // Nicht in einem WLAN: Dann nennt die Zeile das Problem selbst statt „in diesem WLAN“.
        if b.sicherheit == .keinWLAN, let erste = WLANBewertung.zeugnis(b).zeilen.first(where: { $0.ampel == .rot }) {
            return T(WLANBewertung.kurzKey(erste))
        }
        let zahl = WLANBewertung.zeugnis(b).zeilen.filter { $0.ampel == .rot }.count
        return zahl == 1 ? T("start.check.problem.one") : T(stand.key, zahl)
    }

    /// Was VoiceOver zusätzlich sagt, wo die Zeile nur „Prüfung ansehen“ heißt: dasselbe wie der Punkt, nie mehr und nie das Gegenteil.
    static func pruefVorlesen(_ b: WLANBefund, verbunden: Bool, nurHeimnetz: Bool, belegt: Bool = true) -> String {
        let stand = pruefStand(b, verbunden: verbunden, nurHeimnetz: nurHeimnetz, belegt: belegt)
        guard stand.key == "start.check.view" else { return "" }
        return T(stand.farbe == .gruen ? (belegt ? "start.check.safe" : "start.check.safe.tunnel") : WLANBewertung.zeugnis(b).ampel.textKey)
    }

    /// Ergebnis rechts in der Zeile, gleich zu lesen. Grün nur, wenn der Tunnel steht und auch das Internet hindurchläuft.
    static func pruefWert(_ b: WLANBefund, verbunden: Bool, nurHeimnetz: Bool) -> (key: String, gruen: Bool) {
        if verbunden, !nurHeimnetz { return ("check.val.on", true) }
        if b.sicherheit == .keinWLAN { return ("check.val.none", false) }
        if b.anmeldeseite == .vermutet { return ("check.val.portal", false) }
        switch b.sicherheit {
        case .offen: return ("check.val.open", false)
        case .wep: return ("check.val.weak", false)
        case .wpaPersonal, .wpaEnterprise: return ("check.val.locked", false)
        case .keinWLAN: return ("check.val.none", false)
        case .unbekannt: return ("check.val.unknown", false)
        }
    }

    /// Eine Zeile zur Prüfung – die Einzelheiten stehen in der WLAN-Prüfung.
    @ViewBuilder private var pruefZeile: some View {
        if daten.pruefungLaeuft {
            HTZeile(titel: T("start.check.row"), pfeil: false)
                .overlay(alignment: .trailing) { ProgressView() }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(T("check.running")))
        } else if let befund = daten.letzterBefund {
            let verbunden = tunnel.zustand == .verbunden
            let wert = Self.pruefWert(befund, verbunden: verbunden, nurHeimnetz: nurHeimnetz)
            Button {
                zeigePruefung = true
            } label: {
                HTZeile(titel: T("start.check.row"), wert: T(wert.key), punkt: wert.gruen ? HTStyle.Farbe.gut : nil)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityAddTraits(.isButton)
            .accessibilityLabel(Text(T("start.check.row")))
            .accessibilityValue(Text(vorlesen(befund, verbunden: verbunden)))
            .accessibilityHint(Text(T("start.check.view")))
            .accessibilityAction { zeigePruefung = true }
        } else {
            Button { Task { await pruefen() } } label: { HTZeile(titel: T("check.start")) }
                .buttonStyle(.plain)
        }
    }

    private func vorlesen(_ b: WLANBefund, verbunden: Bool) -> String {
        let text = Self.pruefText(b, verbunden: verbunden, nurHeimnetz: nurHeimnetz, belegt: belegt)
        let mehr = verbunden ? Self.pruefVorlesen(b, verbunden: true, nurHeimnetz: nurHeimnetz, belegt: belegt) : ""
        return mehr.isEmpty ? text : mehr
    }

    // MARK: Bescheid, wenn der Schutz endet

    /// Nach dem ersten gelungenen Verbinden, einmal, an der Stelle der Prüf-Zeile. Beide Antworten sind nur Wörter und gleich stark, die einzige
    /// Knopfform hat „Trennen“. Erst ein „Ja“ löst die Abfrage von iOS aus, ein „Nein“ gilt.
    private func bescheidFrage(_ platz: HTPlatz) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Haarlinie()
            Text(T(nurHeimnetz ? "lost.ask.title.homeonly" : "lost.ask.title").fest)
                .ht(.frage, HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 13)
                .accessibilityAddTraits(.isHeader)
            if Self.erklaertBescheid(platz, gross: gross) {
                Text(T("lost.ask.text").fest)
                    .ht(.zusatz, HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 3)
            }
            HStack(spacing: HTStyle.Mass.eng) {
                bescheidKnopf("lost.ask.yes", true)
                    .accessibilityHint(Text(T("lost.ask.text")))
                bescheidKnopf("lost.ask.no", false)
            }
            .padding(.top, platz.klein ? 8 : 10)
            .padding(.bottom, platz.klein ? 10 : 14)
            // Linie und Luft: „Trennen“ gehört nicht zur Frage, und ein Tipp neben „Nein“ beendet nicht den Schutz.
            Haarlinie()
                .padding(.bottom, platz.klein ? 12 : 16)
        }
    }

    /// Die Frage erklärt sich selbst: Wo der Platz knapp ist, geht vor, wohin der Tunnel führt. VoiceOver liest die Erklärung bei „Ja“ vor.
    static func erklaertBescheid(_ platz: HTPlatz, gross: Bool) -> Bool { !platz.schmal && !gross }

    private func bescheidKnopf(_ key: String, _ ja: Bool) -> some View {
        Button(T(key)) { Task { await tunnel.bescheidSetzen(ja) } }
            .buttonStyle(HTAntwortKnopf())
    }

    // MARK: Auto-Schutz

    /// Nur was gerade gilt: anderes Auto-Schutz-Ziel, Tunnel nur ins Heimnetz, Zeitwahl nach „Trennen“.
    private var hinweisTexte: [String] {
        var alle: [String] = []
        if TunnelBedienung.autoSchutzZeigtAufAnderes(ziel: daten.aktivesZuhause?.id, eingerichtet: tunnel.eingerichteteID,
                                                     autoAn: plus.hatPlus && daten.autoSchutz.aktiv),
           let altes = daten.zuhause.first(where: { $0.id == tunnel.eingerichteteID }) {
            alle.append(T("start.auto.other", altes.name))
        }
        if let key = lage.autoHinweisKey { alle.append(T(key)) }
        if tunnel.zustand == .verbunden, nurHeimnetz { alle.append(T("start.why.homeonly")) }
        return alle
    }

    /// Mit gewähltem Ende steht hier die Restzeit statt der Zeitwahl.
    private var zeigtPauseWahl: Bool {
        plus.hatPlus && daten.autoSchutz.aktiv && tunnel.autoPausiert && tunnel.pauseBis == nil && !anmelden
    }

    @ViewBuilder
    private var hinweise: some View {
        ForEach(hinweisTexte, id: \.self) { hinweis($0) }
        if zeigtPauseWahl { pauseWahl }
    }

    private func hinweis(_ text: String) -> some View {
        Text(text.fest)
            .ht(.zusatz, HTStyle.Farbe.leise)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Pause mit Zeitwahl (Katalog B10): „Wieder einschalten in 15 Min. · 1 Std. · 24 Std.“
    private var pauseWahl: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("pause.choose").fest)
                .ht(.zusatz, HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: HTStyle.Mass.eng) {
                ForEach(AutoPause.wahl, id: \.self) { dauer in
                    Button { Task { await tunnel.pauseMitZeit(dauer) } } label: {
                        Text(dauer.dauerText)
                            .ht(.antwort, HTStyle.Farbe.text)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .padding(.horizontal, 6)
                            .frame(maxWidth: .infinity, minHeight: HTStyle.Mass.minZiel)
                            .background(HTStyle.Farbe.antwort)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("pause.choose") + " " + dauer.dauerText)
                }
            }
        }
    }

    // MARK: Unten: Zeile, Hauptknopf, zweiter Weg

    private func unten(_ platz: HTPlatz) -> some View {
        let l = lage
        return VStack(spacing: 0) {
            if tunnel.fragtNachBescheid {
                bescheidFrage(platz)
            } else if let kosten = l.kostenKey {
                VStack(alignment: .leading, spacing: 0) {
                    Haarlinie()
                    Text(T(kosten).mitFett)
                        .ht(.kosten, HTStyle.Farbe.text)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, platz.schmal ? 10 : 14)
                        .padding(.bottom, platz.schmal ? 12 : 16)
                }
            } else if istNeu {
                if autoUnten { autoZeile } else { Color.clear.frame(height: 8) }
            } else {
                pruefZeile
                    .padding(.bottom, gross ? 8 : 10)
            }
            knoepfe(l)
        }
        .padding(.horizontal, HTStyle.Mass.rand)
        .padding(.bottom, platz.klein ? 10 : 12)
    }

    @ViewBuilder
    private func knoepfe(_ l: StartLage) -> some View {
        if l.anmelden, let home = daten.aktivesZuhause {
            Button(T("check.portal.step1")) { anmeldenLos = true }.buttonStyle(HTHauptKnopf())
            Button(T("start.portal.done")) { verbinden(home) }.buttonStyle(HTTextKnopf())
        } else if l.hotel, let home = daten.aktivesZuhause {
            // Dasselbe wie „Anmeldeseite öffnen“: erst den Weg frei machen, dann Safari. Was es kostet, steht direkt darüber.
            Button(T("start.brake.free")) { anmeldenLos = true }.buttonStyle(HTHauptKnopf())
            Button(T("start.button.retry")) { verbinden(home) }.buttonStyle(HTTextKnopf())
        } else {
            TunnelWippe(zeigeEinrichten: zeigeEinrichten, kommtVonSelbst: l.startetVonSelbst, betont: istNeu,
                        bremseFragen: l.bremseHaelt ? fragen : nil, netzDa: netzDa)
            if istNeu, StartHilfe.zeigtKeineAntwort(l) {
                Button(T("fail.find")) { zeigeUrsache = true }.buttonStyle(HTTextKnopf())
            } else if l.gescheitert, let home = daten.aktivesZuhause {
                Button(T("start.fail.access")) { zeigeZugang(home) }.buttonStyle(HTTextKnopf())
            }
        }
    }

    private func fragen() { bremseFragt = true }

    private func nachUrsache() {
        guard let ziel = danach else { return }
        danach = nil
        guard let home = daten.aktivesZuhause else { return }
        switch ziel {
        case .zugang: zeigeZugang(home)
        case .nochmal:
            // Hat der Auto-Schutz inzwischen selbst begonnen, läuft der Versuch schon.
            if tunnel.zustand == .aus || tunnel.zustand == .nichtEingerichtet { verbinden(home) }
        }
    }

    private func nachher(_ ziel: NachUrsache) {
        danach = ziel
        zeigeUrsache = false
    }

    private func verbinden(_ home: HomeTunnel) {
        Task { await TunnelBedienung.verbinden(home, daten: daten, tunnel: tunnel, plus: plus) }
    }

    private func pruefen() async {
        await TunnelBedienung.pruefen(daten: daten, tunnel: tunnel, plus: plus)
    }
}

/// Fester Platz für den Text über der Röhre. Ein paar Punkte mehr dürfen in die Luft über der Röhre ragen; ist der Text wirklich länger,
/// rückt sie nach unten, statt ihn zu verdecken.
struct Textplatz: Layout {
    static let spiel: CGFloat = 8
    let hoehe: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let text = subviews.first else { return .zero }
        let g = text.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
        guard hoehe > 0 else { return g }
        return CGSize(width: g.width, height: max(hoehe, g.height - Self.spiel))
    }

    func placeSubviews(in rahmen: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: rahmen.origin, anchor: .topLeading, proposal: ProposedViewSize(width: rahmen.width, height: nil))
    }
}

/// Tipp auf das Bild und eine VoiceOver-Aktion, die beide die WLAN-Prüfung öffnen.
private struct TippZurPruefung: ViewModifier {
    let an: Bool
    let tun: () -> Void

    func body(content: Content) -> some View {
        if an {
            content
                .contentShape(Rectangle())
                .onTapGesture(perform: tun)
                .accessibilityAction(named: Text(T("start.check.view")), tun)
        } else {
            content
        }
    }
}

/// Meldet die Oberkante der Röhre auf dem Bildschirm, falls jemand zuhört. Der Test misst damit an der echten Seite, dass sie in keinem
/// Zustand springt; in der App hört niemand zu.
struct RoehrenLage: View {
    @Environment(\.roehrenLage) private var melden

    var body: some View {
        if let melden {
            GeometryReader { g in
                Color.clear
                    .onAppear { melden(g.frame(in: .global).minY) }
                    .onChange(of: g.frame(in: .global).minY) { _, neu in melden(neu) }
            }
        }
    }
}

private struct RoehrenLageKey: EnvironmentKey {
    static let defaultValue: ((CGFloat) -> Void)? = nil
}

extension EnvironmentValues {
    var roehrenLage: ((CGFloat) -> Void)? {
        get { self[RoehrenLageKey.self] }
        set { self[RoehrenLageKey.self] = newValue }
    }
}
