import SwiftUI

/// Unterwegs (Start): Titel mit Ort und Grund, groß die Röhre iPhone · WLAN · Zuhause (in jedem Zustand an derselben Stelle), eine Zeile
/// Ziel, eine Zeile Prüfung, Hauptknopf. Nach einem gescheiterten Versuch sagt der Titel das, darunter steht, was zu tun ist.
/// Auto-Schutz steht einmal (oben rechts). Weiteres erscheint nur, wenn es gerade gilt: Pause, Fehler, Sperre beim Verbinden.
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
    @Environment(\.dynamicTypeSize) private var schrift
    /// Sehr große Schrift: Bild vor Text, damit die Röhre auf der ersten Seite bleibt.
    private var gross: Bool { schrift.isAccessibilitySize }

    var body: some View {
        NavigationStack {
            GeometryReader { platz in
                ScrollView {
                    inhalt(hoehe: Self.roehrenHoehe(platz.size.height, gross: gross, gescheitert: gescheitert))
                        // Freier Raum verteilt sich über und unter den Zeilen, statt sich unten zu sammeln.
                        .frame(minHeight: platz.size.height, alignment: .top)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .background(HTStyle.Farbe.grund)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                unten
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $zeigePruefung) {
                WLANAnsicht(zeigeEinrichten: zeigeEinrichten, zeigeBezahlseite: zeigeBezahlseite)
            }
            .task {
                if daten.letzterBefund == nil { await pruefen() }
            }
        }
        .tint(HTStyle.Farbe.text)
    }

    /// Auf dem kleinen iPhone die kleine Röhre, wenn der Text viel Platz braucht (größte Schrift, Fehlerfall): Was zu tun ist, muss ohne
    /// Rollen zu lesen sein.
    static func roehrenHoehe(_ platz: CGFloat, gross: Bool, gescheitert: Bool) -> CGFloat {
        platz < 560 && (gross || gescheitert) ? 112 : 176
    }

    private func inhalt(hoehe: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            kopfLeiste
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.top, HTStyle.Mass.eng)
            titelBlock
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.top, HTStyle.Mass.abstand)
            // 48 pt bis zum Bild; seine obersten 24 pt sind schon Luft für die entweichenden Punkte.
            strecke(hoehe: hoehe)
                .padding(.top, gross ? HTStyle.Mass.abstand : 24)
            if gross {
                saetze
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.vertical, HTStyle.Mass.abstand)
            }
            Spacer(minLength: gross ? 0 : HTStyle.Mass.abstand)
            zeilen
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                .padding(.horizontal, HTStyle.Mass.rand)
            Spacer(minLength: gross ? 24 : HTStyle.Mass.abstand)
        }
    }

    @ViewBuilder private var zeilen: some View {
        // Verbunden steht das Ziel im Satz und in der Röhre. Nach einem Fehler führt bei sehr großer Schrift „Zugang prüfen“ dorthin.
        if tunnel.zustand != .verbunden, !(gross && gescheitert) { zielZeile }
        pruefZeile
        if let key = Self.roteZeile(tunnel.zustand, fehlerKey: tunnel.fehlerKey, hatZuhause: daten.aktivesZuhause != nil) {
            Text(T(key))
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.schlecht)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, HTStyle.Mass.eng)
        }
        hinweise
            .padding(.top, HTStyle.Mass.eng)
    }

    private func strecke(hoehe: CGFloat) -> some View {
        StreckeAnsicht(zustand: tunnel.zustand, befund: daten.letzterBefund, zuhauseName: ziel?.name, nurHeimnetz: nurHeimnetz, fehler: gescheitert, hoehe: hoehe)
            // Spürbar, wenn der Tunnel zugeht.
            .sensoryFeedback(trigger: tunnel.zustand) { alt, neu in alt == .verbindet && neu == .verbunden ? .success : nil }
    }

    // MARK: Kopfleiste

    /// „Homevia“ links, rechts der Auto-Schutz-Stand als Link (Plus: zu den Einstellungen, Gratis: zur Bezahlseite).
    private var kopfLeiste: some View {
        HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
            Text(verbatim: "Homevia")
                .lineLimit(1).fixedSize()
                .font(HTStyle.Schrift.zielName)
                .foregroundStyle(HTStyle.Farbe.text)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: HTStyle.Mass.eng)
            Button {
                if autoStand == .nochAn {
                    // Ausgeschaltet, aber iOS hat die Regeln noch: noch einmal löschen.
                    Task { await TunnelBedienung.regelnSchreiben(plus.hatPlus ? daten.autoSchutz : nil, zuhause: daten.zuhause, tunnel: tunnel) }
                } else if autoStand == .nichtEingerichtet, let home = daten.aktivesZuhause {
                    // Einmal bei iOS einrichten (fragt „VPN hinzufügen“), danach stimmt „an“.
                    Task { await tunnel.uebernehmen(home, autoSchutz: daten.autoSchutz) }
                } else if plus.hatPlus {
                    zeigeEinstellungen()
                } else {
                    zeigeBezahlseite()
                }
            } label: {
                Text(verbatim: T(autoStand.kopfKey) + " ›")
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(autoStand.brauchtTipp ? HTStyle.Farbe.schlecht : HTStyle.Farbe.leise)
                    .lineLimit(2)
                    .multilineTextAlignment(.trailing)
                    .minimumScaleFactor(0.8)
                    .frame(minHeight: HTStyle.Mass.minZiel)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        // Kopfzeile bleibt eine Zeile, auch auf dem kleinen iPhone; die Aussage darunter wächst voll mit.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private var autoStand: TunnelBedienung.AutoStand {
        TunnelBedienung.autoStand(plus: plus.hatPlus, schalter: daten.autoSchutz.aktiv,
                                  eingerichtet: tunnel.eingerichteteID ?? (UserDefaults.standard.bool(forKey: "seedDemo") ? daten.aktivesZuhause?.id : nil),
                                  regelnAktiv: tunnel.regelnAktiv, pausiert: tunnel.autoPausiert,
                                  zustand: tunnel.zustand, befund: daten.letzterBefund,
                                  mobilfunk: daten.autoSchutz.mobilfunkSchuetzen, fehler: tunnel.fehlerKey != nil)
    }

    // MARK: Titel und Satz

    /// Auto-Schutz ist pausiert und hat ein Ende (Pause mit Zeitwahl).
    private var pausiertMitZeit: Bool {
        plus.hatPlus && daten.autoSchutz.aktiv && tunnel.autoPausiert && tunnel.pauseBis != nil
    }

    /// Wohin der Tunnel führt (steht er schon, das eingerichtete Zuhause, nicht das neu gewählte).
    private var ziel: HomeTunnel? {
        TunnelBedienung.laufendesZiel(daten.zuhause, gewaehlt: daten.aktivesZuhause, eingerichtet: tunnel.eingerichteteID, zustand: tunnel.zustand)
    }

    private var zielName: String { ziel?.name ?? T("route.home") }

    private var nurHeimnetz: Bool { ziel?.nurHeimnetz == true }

    /// Ohne Tunnel nennt der Titel die Lage („Offenes WLAN“), mit Tunnel den Zustand.
    static func lageKey(_ b: WLANBefund?) -> String {
        switch b?.sicherheit {
        case .offen: return "start.title.open"
        case .wep: return "start.title.weak"
        case .wpaPersonal, .wpaEnterprise: return "start.title.locked"
        case .keinWLAN: return "start.place.cellular"
        case .unbekannt, nil: return "start.title.off"
        }
    }

    /// Zeile unter dem Titel: „Café Hawelka · kein Kennwort“. Ohne Namen (iOS nennt ihn nicht) nur, was sicher ist.
    static func ortZeile(_ b: WLANBefund?) -> String? {
        guard let b, b.sicherheit != .keinWLAN, b.sicherheit != .unbekannt else { return nil }
        guard b.sicherheit == .offen else { return b.name }
        return (b.name ?? T("route.network")) + " · " + T("start.nopassword")
    }

    /// Was der Tunnel hier ändert, soweit es nicht schon in Titel und Ort steht. Führt er nur ins Heimnetz, verspricht der Satz auch nicht mehr.
    static func grundKey(_ b: WLANBefund?, nurHeimnetz: Bool) -> String? {
        guard let b else { return nil }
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

    private var gescheitert: Bool {
        Self.istGescheitert(tunnel.zustand, fehlerKey: tunnel.fehlerKey, hatZuhause: daten.aktivesZuhause != nil)
    }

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

    private var titelText: String {
        if gescheitert, let key = tunnel.fehlerKey { return T(Self.fehlerTexte(key).titel) }
        switch tunnel.zustand {
        case .verbunden: return T("start.title.on")
        case .verbindet: return T(tunnel.unterbrochen ? "start.title.lost" : "start.state.connecting")
        case .trennt: return T("start.state.disconnecting")
        case .aus, .nichtEingerichtet: return T(Self.lageKey(daten.letzterBefund))
        }
    }

    /// Satz nur, wo er etwas Neues sagt: Der getrennte Zustand steht schon in Titel und Röhre.
    private var titelSatz: String? {
        guard daten.aktivesZuhause != nil else { return T("start.title.sub.nohome") }
        if gescheitert, let key = tunnel.fehlerKey { return T(Self.fehlerTexte(key, wireGuard: ziel?.art == .wireGuard).satz) }
        switch tunnel.zustand {
        case .verbunden: return T(nurHeimnetz ? "start.sentence.homeonly" : "start.sentence.on", zielName)
        case .verbindet: return T(tunnel.unterbrochen ? "start.sentence.lost" : "start.title.sub.connecting", zielName)
        case .trennt: return nil
        case .aus, .nichtEingerichtet: return Self.grundKey(daten.letzterBefund, nurHeimnetz: nurHeimnetz).map { T($0) }
        }
    }

    /// „Café Hawelka · kein Kennwort. Der Tunnel startet gleich von selbst.“: Lage und was jetzt passiert, in einem Zug.
    static func lageZeile(ort: String?, autoKey: String?) -> String? {
        guard let auto = autoKey.map({ T($0) }) else { return ort }
        return ort.map { $0 + ". " + auto } ?? auto
    }

    /// Ort nur, solange kein Tunnel steht (danach steht er unter der Röhre).
    private var ort: String? {
        let auto = daten.aktivesZuhause == nil ? nil : autoStand.grundKey
        if gescheitert { return nil }
        switch tunnel.zustand {
        case .aus, .nichtEingerichtet: return Self.lageZeile(ort: Self.ortZeile(daten.letzterBefund), autoKey: auto)
        case .verbunden, .verbindet, .trennt: return nil
        }
    }

    private var titelBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titelText)
                .font(HTStyle.Schrift.ortGross)
                .foregroundStyle(HTStyle.Farbe.text)
                // Lange Wörter („Ungeschütztes“, „Niezabezpieczone“) brächen darüber mitten im Wort.
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if tunnel.zustand == .verbunden, let seit = tunnel.verbundenSeit {
                dauerZeile(seit)
            }
            if !gross { saetze }
        }
    }

    /// Ort, Grund und Pause; bei sehr großer Schrift unter dem Bild und etwas begrenzt, damit beides auf die Seite passt.
    @ViewBuilder private var saetze: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let ort {
                Text(ort)
                    .font(HTStyle.Schrift.satz)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let titelSatz {
                Text(titelSatz)
                    .font(HTStyle.Schrift.satz)
                    .foregroundStyle(gescheitert ? HTStyle.Farbe.text : HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if tunnel.zustand != .verbunden, pausiertMitZeit, let bis = tunnel.pauseBis {
                pauseZeile(bis)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Verbunden: die Dauer groß, einmal (läuft jede Minute weiter).
    private func dauerZeile(_ seit: Date) -> some View {
        TimelineView(.periodic(from: seit, by: 60)) { kontext in
            Text(kontext.date.timeIntervalSince(seit).dauerText)
                .font(HTStyle.Schrift.dauer)
                .foregroundStyle(HTStyle.Farbe.text)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
    }

    /// Pause mit Zeitwahl: verbleibende Zeit und bis wann.
    private func pauseZeile(_ bis: Date) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            TimelineView(.everyMinute) { kontext in
                Text(T("start.pause.left", bis.timeIntervalSince(kontext.date).dauerText))
                    .font(HTStyle.Schrift.zeileMittel)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(T("pause.until", bis.tagUndZeit))
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Dein Ziel

    @ViewBuilder
    private var zielZeile: some View {
        if let home = daten.aktivesZuhause {
            VStack(alignment: .leading, spacing: 0) {
                Haarlinie()
                // Bei sehr großer Schrift untereinander, damit der Name ganz dasteht.
                let anordnung = gross ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(alignment: .center, spacing: HTStyle.Mass.eng))
                anordnung {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("start.target.yours"))
                            .font(HTStyle.Schrift.klein)
                            .foregroundStyle(HTStyle.Farbe.leise)
                        if gross {
                            // Name und Weg zum Ändern in einem: Eine eigene Zeile „Ändern“ läge unter dem Knopf.
                            Button(action: zeigeZuhause) {
                                Text(verbatim: home.name + " ›")
                                    .font(HTStyle.Schrift.zeilenTitel)
                                    .foregroundStyle(HTStyle.Farbe.text)
                                    .multilineTextAlignment(.leading)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(Text(verbatim: home.name + ", " + T("start.target.change.cap")))
                        } else {
                            Text(home.name)
                                .font(HTStyle.Schrift.zeilenTitel)
                                .foregroundStyle(HTStyle.Farbe.text)
                                .lineLimit(2)
                        }
                    }
                    if !gross {
                        Spacer(minLength: HTStyle.Mass.eng)
                        Button(action: zeigeZuhause) {
                            Text(verbatim: T("start.target.change.cap") + " ›")
                                .font(HTStyle.Schrift.zeileMittel)
                                .foregroundStyle(HTStyle.Farbe.text)
                                .frame(minHeight: HTStyle.Mass.minZiel)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
        }
    }

    // MARK: Prüfung in einer Zeile

    /// Punkt und Wort der Prüfzeile. Grün heißt immer „du bist geschützt“, steht also nur bei stehendem Tunnel. Rot nur ohne Tunnel.
    static func pruefStand(_ b: WLANBefund, verbunden: Bool, nurHeimnetz: Bool) -> (farbe: LeuchtenFarbe, key: String) {
        let zeilen = WLANBewertung.zeugnis(b).zeilen
        let rot = zeilen.contains { $0.ampel == .rot }, gelb = zeilen.contains { $0.ampel == .gelb }
        guard verbunden else {
            if rot { return (.rot, "start.check.problems") }
            return gelb ? (.bernstein, "check.light.yellow") : (.aus, "check.light.green")
        }
        // Nur das Heimnetz läuft durch den Tunnel: Das Internet ist hier nicht geschützt.
        if nurHeimnetz { return (rot || gelb ? .bernstein : .aus, "start.check.view") }
        return (.gruen, b.sicherheit == .offen ? "start.check.safe.open" : (b.sicherheit == .wep ? "start.check.safe.weak" : "start.check.view"))
    }

    /// Wort der Zeile: „1 Problem in diesem WLAN“; bei sehr großer Schrift verbunden nur „Du bist geschützt“.
    static func pruefText(_ b: WLANBefund, verbunden: Bool, nurHeimnetz: Bool, kurz: Bool = false) -> String {
        let stand = pruefStand(b, verbunden: verbunden, nurHeimnetz: nurHeimnetz)
        if kurz, stand.farbe == .gruen { return T("start.check.safe") }
        guard stand.key == "start.check.problems" else { return T(stand.key) }
        let zahl = WLANBewertung.zeugnis(b).zeilen.filter { $0.ampel == .rot }.count
        return zahl == 1 ? T("start.check.problem.one") : T(stand.key, zahl)
    }

    /// Was VoiceOver zusätzlich sagt, wo die Zeile nur „Prüfung ansehen“ heißt: dasselbe wie der Punkt, nie mehr und nie das Gegenteil.
    static func pruefVorlesen(_ b: WLANBefund, verbunden: Bool, nurHeimnetz: Bool) -> String {
        let stand = pruefStand(b, verbunden: verbunden, nurHeimnetz: nurHeimnetz)
        guard stand.key == "start.check.view" else { return "" }
        return T(stand.farbe == .gruen ? "start.check.safe" : WLANBewertung.zeugnis(b).ampel.textKey)
    }

    /// Eine Zeile zur Prüfung – die Einzelheiten stehen in der WLAN-Prüfung.
    @ViewBuilder
    private var pruefZeile: some View {
        Haarlinie()
        if daten.pruefungLaeuft {
            HStack(spacing: HTStyle.Mass.eng) {
                ProgressView()
                Text(T("check.running")).font(HTStyle.Schrift.zeile).foregroundStyle(HTStyle.Farbe.leise)
            }
            .frame(minHeight: 56)
        } else if let befund = daten.letzterBefund {
            let verbunden = tunnel.zustand == .verbunden
            let stand = Self.pruefStand(befund, verbunden: verbunden, nurHeimnetz: nurHeimnetz)
            Button {
                zeigePruefung = true
            } label: {
                HStack(spacing: 10) {
                    // Ohne Tunnel steht die Lage schon im Titel: Hier geht es nur noch zur Prüfung.
                    if verbunden { Leuchte(farbe: stand.farbe) }
                    Text(verbunden ? Self.pruefText(befund, verbunden: true, nurHeimnetz: nurHeimnetz, kurz: gross) : T("start.check.row"))
                        .font(HTStyle.Schrift.zeilenTitel)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: HTStyle.Mass.eng)
                    if !gross { Text(verbatim: "›").font(HTStyle.Schrift.zeilenTitel).foregroundStyle(HTStyle.Farbe.text) }
                }
                .frame(minHeight: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityValue(Text(verbunden ? Self.pruefVorlesen(befund, verbunden: true, nurHeimnetz: nurHeimnetz)
                                               : Self.pruefText(befund, verbunden: false, nurHeimnetz: nurHeimnetz)))
            .accessibilityHint(Text(T("start.check.view")))
        } else {
            Button(T("check.start")) { Task { await pruefen() } }
                .buttonStyle(HTNebenKnopf())
                .padding(.top, HTStyle.Mass.eng)
        }
    }

    // MARK: Auto-Schutz

    /// Nur was gerade gilt: anderes Auto-Schutz-Ziel, Sperre beim Verbinden, Zeitwahl nach „Trennen“.
    @ViewBuilder
    private var hinweise: some View {
        if TunnelBedienung.autoSchutzZeigtAufAnderes(ziel: daten.aktivesZuhause?.id, eingerichtet: tunnel.eingerichteteID,
                                                      autoAn: plus.hatPlus && daten.autoSchutz.aktiv),
           let altes = daten.zuhause.first(where: { $0.id == tunnel.eingerichteteID }) {
            hinweis(T("start.auto.other", altes.name))
        }
        if gescheitert, let key = autoStand.grundKey { hinweis(T(key)) }
        if plus.hatPlus && daten.autoSchutz.notbremse && !nurHeimnetz && tunnel.zustand == .verbindet {
            hinweis(T("start.killswitch.note"))
        }
        // Mit gewähltem Ende steht die Pause oben unter dem Titel; hier nur die Zeitwahl.
        if plus.hatPlus && daten.autoSchutz.aktiv && tunnel.autoPausiert && tunnel.pauseBis == nil {
            pauseWahl
                .padding(.top, HTStyle.Mass.eng)
        }
    }

    private func hinweis(_ text: String) -> some View {
        Text(text)
            .font(HTStyle.Schrift.klein)
            .foregroundStyle(HTStyle.Farbe.leise)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 4)
    }

    /// Pause mit Zeitwahl (Katalog B10): „Wieder einschalten in 15 Min. · 1 Std. · 24 Std.“ (das Ende zeigt der Titelblock).
    private var pauseWahl: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("pause.choose"))
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.leise)
            HStack(spacing: HTStyle.Mass.eng) {
                ForEach(AutoPause.wahl, id: \.self) { dauer in
                    Button(dauer.dauerText) { Task { await tunnel.pauseMitZeit(dauer) } }
                        .buttonStyle(HTZeilenKnopf())
                        .accessibilityLabel(T("pause.choose") + " " + dauer.dauerText)
                }
            }
        }
    }

    // MARK: Hauptknopf (mit Zielnamen; ohne Zuhause „Zuhause einrichten“)

    private var unten: some View {
        VStack(spacing: 0) {
            TunnelWippe(zeigeEinrichten: zeigeEinrichten, kommtVonSelbst: autoStand == .startetGleich)
            if gescheitert, let home = daten.aktivesZuhause {
                Button(T("start.fail.access")) { zeigeZugang(home) }
                    .font(HTStyle.Schrift.zeileMittel)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .frame(minHeight: HTStyle.Mass.minZiel)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
        }
            .padding(.horizontal, HTStyle.Mass.randFeld)
            .padding(.top, 6)
            .padding(.bottom, 12)
            .htKnopfBereich()
    }

    private func pruefen() async {
        await TunnelBedienung.pruefen(daten: daten, tunnel: tunnel, plus: plus)
    }
}
