import SwiftUI

/// Unterwegs (Start): Titel mit Ort und Grund, groß die Röhre iPhone · WLAN · Zuhause, eine Zeile Prüfung, Hauptknopf. Die Röhre steht in jedem
/// Zustand an derselben Stelle: Der Text darüber hat einen festen Platz, was nicht hineinpasst, steht unter dem Bild. Bei jeder Störung sagt
/// die erste Zeile unter dem Titel, ob du gerade geschützt bist (`Schutzlage`).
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
    /// WLAN oder Mobilfunk ist da.
    let netzDa: Bool
    /// Wächst mit der Schrift (1 bei normaler Einstellung).
    @ScaledMetric(relativeTo: .body) private var mass: CGFloat = 1
    @Environment(\.dynamicTypeSize) private var schrift
    @Environment(\.openURL) private var openURL
    /// Sehr große Schrift: niedrigere Röhre, der ganze Text darüber in derselben Reihenfolge wie sonst.
    private var gross: Bool { schrift.isAccessibilitySize }

    var body: some View {
        GeometryReader { ganz in
            seite(klein: Self.istKlein(ganz.size.height))
        }
    }

    private func seite(klein: Bool) -> some View {
        NavigationStack {
            GeometryReader { platz in
                ScrollView {
                    inhalt(klein: klein)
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

    /// Höhe der Röhre: in jedem Zustand gleich, nur Gerät und Schrift entscheiden.
    static func roehrenHoehe(klein: Bool, gross: Bool) -> CGFloat {
        gross ? 84 : (klein ? 136 : 176)
    }

    /// Platz für den Text über der Röhre. Er bleibt frei, auch wenn der Text kürzer ist.
    static func textHoehe(klein: Bool, gross: Bool, mass: CGFloat) -> CGFloat {
        gross ? 110 : (klein ? 112 : 122) * mass
    }

    private func inhalt(klein: Bool) -> some View {
        // Kleines iPhone mit zwei Knöpfen unten: Der Hinweis unter der Prüfung passt nur, wenn die Zeile enger steht.
        let knapp = klein && !gross && gescheitert
        return VStack(alignment: .leading, spacing: 0) {
            kopfLeiste
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.top, HTStyle.Mass.eng)
            titelBlock(klein: klein)
                .frame(maxWidth: .infinity, minHeight: Self.textHoehe(klein: klein, gross: gross, mass: mass), alignment: .topLeading)
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.top, HTStyle.Mass.abstand)
            // Die obersten 24 pt des Bilds sind schon Luft für die entweichenden Punkte.
            strecke(hoehe: Self.roehrenHoehe(klein: klein, gross: gross))
                .background(RoehrenLage())
                .padding(.top, gross ? 0 : 24)
            unterBild
                .padding(.horizontal, HTStyle.Mass.rand)
            Spacer(minLength: gross ? 0 : (knapp ? 0 : HTStyle.Mass.eng))
            zeilen(knapp: knapp)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                .padding(.horizontal, HTStyle.Mass.rand)
            Spacer(minLength: gross ? 24 : (knapp ? 0 : HTStyle.Mass.abstand))
        }
    }

    /// Unter der Röhre: „Ändern“ rechts unter dem Haus, dann alles, was oben keinen Platz hat. Bei sehr großer Schrift steht alles oben.
    @ViewBuilder private var unterBild: some View {
        if gross {
            Color.clear.frame(height: HTStyle.Mass.abstand)
        } else {
            let mitAendern = tunnel.zustand != .verbunden && daten.aktivesZuhause != nil
            if mitAendern { aendernKnopf }
            let rest = Self.aufteilen(texte).unten
            if !rest.isEmpty || zeigtPause {
                saetze(rest)
                    .padding(.top, mitAendern ? 4 : HTStyle.Mass.abstand)
            }
        }
    }

    /// Der Name steht schon unter dem Haus; hier nur der Weg zu einem anderen Ziel.
    private var aendernKnopf: some View {
        HStack(spacing: 0) {
            Spacer(minLength: 0)
            Button(action: zeigeZuhause) {
                Text(verbatim: T("start.target.change.cap") + " ›")
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .frame(minWidth: HTStyle.Mass.minZiel, minHeight: HTStyle.Mass.minZiel, alignment: .trailing)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(verbatim: zielName + ", " + T("start.target.change.cap")))
        }
        .padding(.top, -8)
    }

    @ViewBuilder private func zeilen(knapp: Bool) -> some View {
        // Verbunden steht das Ziel im Satz und in der Röhre. Nach einem Fehler führt bei sehr großer Schrift „Zugang prüfen“ dorthin.
        if gross, tunnel.zustand != .verbunden, !gescheitert { zielZeile }
        // Die Frage steht einmal da, wo sonst die Prüfung steht: So bleibt sie auch auf dem kleinen iPhone ganz über dem Knopf.
        if tunnel.fragtNachBescheid { bescheidFrage } else { pruefZeile(hoehe: knapp ? HTStyle.Mass.minZiel : 56) }
        if let key = Self.roteZeile(tunnel.zustand, fehlerKey: tunnel.fehlerKey, hatZuhause: daten.aktivesZuhause != nil) {
            Text(T(key))
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.schlecht)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, HTStyle.Mass.eng)
        }
        hinweise
            // Rückt in die Luft unter dem Wort „WLAN-Prüfung“: So steht der Hinweis über dem weichen Rand des Knopfs.
            .padding(.top, knapp ? -12 : HTStyle.Mass.eng)
    }

    private func strecke(hoehe: CGFloat) -> some View {
        StreckeAnsicht(zustand: tunnel.zustand, befund: daten.letzterBefund, zuhauseName: ziel?.name, nurHeimnetz: nurHeimnetz, fehler: gescheitert,
                       unterbrochen: tunnel.unterbrochen, anmelden: anmelden, hoehe: hoehe)
            // Spürbar, wenn der Tunnel zugeht.
            .sensoryFeedback(trigger: tunnel.zustand) { alt, neu in alt == .verbindet && neu == .verbunden ? .impact(weight: .light) : nil }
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

    /// „Geschützt“ sagt Homevia nur, wenn nachweislich alles durch den Tunnel läuft: WireGuard mit IPv4 und IPv6, oder iOS lässt mit
    /// Notbremse nichts daneben zu. Sonst heißt es „Tunnel steht“.
    static func istBelegt(_ ziel: HomeTunnel?, notbremseAktiv: Bool) -> Bool {
        guard let ziel, ziel.nurHeimnetz != true else { return false }
        return ziel.vollerTunnel == true || notbremseAktiv
    }

    private var belegt: Bool { Self.istBelegt(ziel, notbremseAktiv: tunnel.notbremseAktiv) }

    private var haelt: Bool {
        Schutzlage.haelt(notbremse: tunnel.notbremseAktiv, nurHeimnetz: nurHeimnetz, zustand: tunnel.zustand, auto: autoStand)
    }

    private var schutz: Schutzlage? {
        guard daten.aktivesZuhause != nil else { return nil }
        return Schutzlage.von(tunnel.zustand, unterbrochen: tunnel.unterbrochen, gescheitert: gescheitert, haelt: haelt, belegt: belegt,
                              nurHeimnetz: nurHeimnetz, netzDa: netzDa, befund: daten.letzterBefund)
    }

    /// Vor dem Tunnel wartet hier vermutlich eine Anmeldeseite (Hotel, Zug): Die geht vor.
    static func anmeldenZuerst(_ z: TunnelZustand, befund: WLANBefund?) -> Bool {
        (z == .aus || z == .nichtEingerichtet) && befund?.anmeldeseite == .vermutet
    }

    private var anmelden: Bool { daten.aktivesZuhause != nil && Self.anmeldenZuerst(tunnel.zustand, befund: daten.letzterBefund) }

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

    private func fehlerSatz(_ key: String) -> String { T(Self.fehlerTexte(key, wireGuard: ziel?.art == .wireGuard).satz) }

    /// Mit Notbremse kann die Anmeldeseite eines Hotels der Grund sein.
    private var hotel: Bool { Schutzlage.fragtNachHotel(schutz, gescheitert: gescheitert, befund: daten.letzterBefund) }

    private var titelText: String {
        if anmelden { return T("check.portal.first") }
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
        if anmelden { return T(tunnel.anmeldeWeg.satzKey) }
        if hotel { return T("start.fail.brake") }
        if gescheitert, let key = tunnel.fehlerKey { return fehlerSatz(key) }
        switch tunnel.zustand {
        case .verbunden: return T(belegt ? "start.sentence.on" : "start.sentence.tunnel", zielName)
        case .verbindet:
            guard tunnel.unterbrochen else { return T("start.title.sub.connecting", zielName) }
            let key = Self.unterbrochenKey(netzDa: netzDa, haelt: haelt, wireGuard: ziel?.art == .wireGuard, nurHeimnetz: nurHeimnetz)
            return key == "start.lost.release" || key == "start.lost.nonet" ? T(key) : T(key, zielName)
        case .trennt: return nil
        case .aus, .nichtEingerichtet: return Self.grundKey(daten.letzterBefund, nurHeimnetz: nurHeimnetz).map { T($0) }
        }
    }

    /// Was über der Röhre steht: höchstens ein Text von zwei Zeilen. Alles Weitere und alles Längere kommt darunter.
    static let zweiZeilen = 80
    static func aufteilen(_ texte: [String]) -> (oben: String?, unten: [String]) {
        guard let erster = texte.first, erster.count <= zweiZeilen else { return (nil, texte) }
        return (erster, Array(texte.dropFirst()))
    }

    private var texte: [String] { [ort, titelSatz].compactMap { $0 } }

    /// „Café Hawelka · kein Kennwort. Der Tunnel startet gleich von selbst.“: Lage und was jetzt passiert, in einem Zug.
    static func lageZeile(ort: String?, autoKey: String?) -> String? {
        guard let auto = autoKey.map({ T($0) }) else { return ort }
        return ort.map { $0 + ". " + auto } ?? auto
    }

    /// Ort nur, solange kein Tunnel steht (danach steht er unter der Röhre).
    private var ort: String? {
        let auto = daten.aktivesZuhause == nil || anmelden ? nil : autoStand.grundKey
        if gescheitert { return nil }
        switch tunnel.zustand {
        case .aus, .nichtEingerichtet: return Self.lageZeile(ort: Self.ortZeile(daten.letzterBefund), autoKey: auto)
        case .verbunden, .verbindet, .trennt: return nil
        }
    }

    private var steht: Bool { tunnel.zustand == .verbunden && tunnel.verbundenSeit != nil }

    private func titelBlock(klein: Bool) -> some View {
        VStack(alignment: .leading, spacing: steht ? 2 : (gross ? 8 : 6)) {
            Text(titelText)
                .font(steht ? HTStyle.Schrift.zustandKlein : (klein && !gross ? HTStyle.Schrift.ortMittel : HTStyle.Schrift.ortGross))
                .foregroundStyle(HTStyle.Farbe.text)
                // Lange Wörter („Ungeschütztes“, „Niezabezpieczone“) brächen darüber mitten im Wort.
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .lineLimit(gross ? 2 : 1)
                .minimumScaleFactor(0.75)
                .accessibilityAddTraits(.isHeader)
            if steht, let seit = tunnel.verbundenSeit {
                dauerZeile(seit)
            }
            if !gross {
                if let schutz { schutzZeile(schutz) }
                if let oben = Self.aufteilen(texte).oben { satz(oben) }
            } else {
                if let schutz { schutzZeile(schutz) }
                // Mit der Schutz-Zeile eine Stufe kleiner, damit auf dem kleinen iPhone Rat und Röhre über dem Knopf stehen.
                saetze(texte).dynamicTypeSize(...(schutz == nil ? DynamicTypeSize.accessibility2 : .accessibility1))
            }
        }
    }

    /// „Gerade ungeschützt im offenen WLAN“: Punkt und Wort, nie nur Farbe.
    private func schutzZeile(_ s: Schutzlage) -> some View {
        let farbe = s.istRot ? HTStyle.Farbe.schlecht : HTStyle.Farbe.text
        return HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
            Circle()
                .fill(farbe)
                .frame(width: 8, height: 8)
                .alignmentGuide(.firstTextBaseline) { d in d[.bottom] + 2 }
            Text(T(gross ? s.kurzKey : s.key))
                .font(HTStyle.Schrift.schutz)
                .foregroundStyle(farbe)
                .lineLimit(gross ? 2 : 1)
                .minimumScaleFactor(0.75)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityElement(children: .combine)
    }

    private func satz(_ text: String) -> some View {
        Text(text.replacingOccurrences(of: zielName, with: zielName.nurAmLeerzeichen))
            .accessibilityLabel(Text(text))
            .font(HTStyle.Schrift.satz)
            .foregroundStyle(gescheitert || anmelden ? HTStyle.Farbe.text : HTStyle.Farbe.leise)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var zeigtPause: Bool { tunnel.zustand != .verbunden && pausiertMitZeit && tunnel.pauseBis != nil }

    /// Sätze unter dem Bild; bei sehr großer Schrift etwas begrenzt, damit Bild und Text auf die Seite passen.
    private func saetze(_ texte: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(texte, id: \.self) { satz($0) }
            if zeigtPause, let bis = tunnel.pauseBis { pauseZeile(bis) }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Verbunden: die Dauer groß, einmal (läuft jede Minute weiter).
    private func dauerZeile(_ seit: Date) -> some View {
        TimelineView(.periodic(from: seit, by: 60)) { kontext in
            Text(kontext.date.timeIntervalSince(seit).dauerKurz)
                .font(HTStyle.Schrift.dauer)
                .monospacedDigit()
                .foregroundStyle(HTStyle.Farbe.text)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .accessibilityLabel(kontext.date.timeIntervalSince(seit).dauerText)
        }
    }

    /// Pause mit Zeitwahl: verbleibende Zeit und bis wann.
    private func pauseZeile(_ bis: Date) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            TimelineView(.everyMinute) { kontext in
                Text(T("start.pause.left", bis.timeIntervalSince(kontext.date).dauerKurz))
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

    /// Nur bei sehr großer Schrift: Dort steht unter der Röhre kein Name. Name und Weg zum Ändern in einem.
    @ViewBuilder
    private var zielZeile: some View {
        if let home = daten.aktivesZuhause {
            VStack(alignment: .leading, spacing: 0) {
                Haarlinie()
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("start.target.yours"))
                        .font(HTStyle.Schrift.klein)
                        .foregroundStyle(HTStyle.Farbe.leise)
                    Button(action: zeigeZuhause) {
                        Text(verbatim: home.name.nurAmLeerzeichen + " ›")
                            .font(HTStyle.Schrift.zeilenTitel)
                            .foregroundStyle(HTStyle.Farbe.text)
                            .multilineTextAlignment(.leading)
                            .frame(minHeight: HTStyle.Mass.minZiel)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(verbatim: home.name + ", " + T("start.target.change.cap")))
                }
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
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
        let zahl = WLANBewertung.zeugnis(b).zeilen.filter { $0.ampel == .rot }.count
        return zahl == 1 ? T("start.check.problem.one") : T(stand.key, zahl)
    }

    /// Was VoiceOver zusätzlich sagt, wo die Zeile nur „Prüfung ansehen“ heißt: dasselbe wie der Punkt, nie mehr und nie das Gegenteil.
    static func pruefVorlesen(_ b: WLANBefund, verbunden: Bool, nurHeimnetz: Bool, belegt: Bool = true) -> String {
        let stand = pruefStand(b, verbunden: verbunden, nurHeimnetz: nurHeimnetz, belegt: belegt)
        guard stand.key == "start.check.view" else { return "" }
        return T(stand.farbe == .gruen ? (belegt ? "start.check.safe" : "start.check.safe.tunnel") : WLANBewertung.zeugnis(b).ampel.textKey)
    }

    /// Eine Zeile zur Prüfung – die Einzelheiten stehen in der WLAN-Prüfung.
    @ViewBuilder
    private func pruefZeile(hoehe: CGFloat) -> some View {
        Haarlinie()
        if daten.pruefungLaeuft {
            HStack(spacing: HTStyle.Mass.eng) {
                ProgressView()
                Text(T("check.running")).font(HTStyle.Schrift.zeile).foregroundStyle(HTStyle.Farbe.leise)
            }
            .frame(minHeight: hoehe)
        } else if let befund = daten.letzterBefund {
            let verbunden = tunnel.zustand == .verbunden
            let stand = Self.pruefStand(befund, verbunden: verbunden, nurHeimnetz: nurHeimnetz, belegt: belegt)
            Button {
                zeigePruefung = true
            } label: {
                HStack(spacing: 10) {
                    // Ohne Tunnel steht die Lage schon im Titel: Hier geht es nur noch zur Prüfung.
                    if verbunden { Leuchte(farbe: stand.farbe) }
                    Text(verbunden ? Self.pruefText(befund, verbunden: true, nurHeimnetz: nurHeimnetz, belegt: belegt, kurz: gross) : T("start.check.row"))
                        .font(HTStyle.Schrift.zeilenTitel)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: HTStyle.Mass.eng)
                    Text(verbatim: "›").font(HTStyle.Schrift.zeilenTitel).foregroundStyle(HTStyle.Farbe.text)
                }
                .frame(minHeight: hoehe)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityValue(Text(verbunden ? Self.pruefVorlesen(befund, verbunden: true, nurHeimnetz: nurHeimnetz, belegt: belegt)
                                               : Self.pruefText(befund, verbunden: false, nurHeimnetz: nurHeimnetz)))
            .accessibilityHint(Text(T("start.check.view")))
        } else {
            Button(T("check.start")) { Task { await pruefen() } }
                .buttonStyle(HTNebenKnopf())
                .padding(.top, HTStyle.Mass.eng)
        }
    }

    // MARK: Bescheid, wenn der Schutz endet

    /// Nach dem ersten gelungenen Verbinden, einmal. Erst ein „Ja“ löst die Abfrage von iOS aus, ein „Nein“ gilt.
    private var bescheidFrage: some View {
        VStack(alignment: .leading, spacing: 4) {
            Haarlinie()
            Text(T("lost.ask"))
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
            HTZeileOderStapel {
                bescheidKnopf("lost.ask.yes", true)
                Spacer(minLength: HTStyle.Mass.eng)
                bescheidKnopf("lost.ask.no", false)
            }
        }
    }

    private func bescheidKnopf(_ key: String, _ ja: Bool) -> some View {
        Button { Task { await tunnel.bescheidSetzen(ja) } } label: {
            Text(T(key))
                .font(HTStyle.Schrift.zeileStark)
                .foregroundStyle(ja ? HTStyle.Farbe.text : HTStyle.Farbe.leise)
                .frame(minWidth: HTStyle.Mass.minZiel, minHeight: HTStyle.Mass.minZiel, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Auto-Schutz

    /// Nur was gerade gilt: anderes Auto-Schutz-Ziel, Tunnel nur ins Heimnetz, Zeitwahl nach „Trennen“.
    @ViewBuilder
    private var hinweise: some View {
        if TunnelBedienung.autoSchutzZeigtAufAnderes(ziel: daten.aktivesZuhause?.id, eingerichtet: tunnel.eingerichteteID,
                                                      autoAn: plus.hatPlus && daten.autoSchutz.aktiv),
           let altes = daten.zuhause.first(where: { $0.id == tunnel.eingerichteteID }) {
            hinweis(T("start.auto.other", altes.name))
        }
        // Der Satz oben gilt dem Hotel; die gewöhnliche Ursache bleibt hier stehen.
        if hotel, let key = tunnel.fehlerKey { hinweis(fehlerSatz(key)) }
        if gescheitert, !anmelden, !hotel, let key = autoStand.grundKey { hinweis(T(key)) }
        if tunnel.zustand == .verbunden, nurHeimnetz { hinweis(T("start.why.homeonly")) }
        // Mit gewähltem Ende steht die Pause oben unter dem Titel; hier nur die Zeitwahl.
        if plus.hatPlus && daten.autoSchutz.aktiv && tunnel.autoPausiert && tunnel.pauseBis == nil, !anmelden {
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
            if anmelden, let home = daten.aktivesZuhause {
                Button(T("check.portal.step1")) {
                    Task { await TunnelBedienung.anmeldeseiteOeffnen(tunnel: tunnel) { openURL($0) } }
                }
                .buttonStyle(HTHauptKnopf())
                textKnopf("start.portal.done") {
                    Task { await TunnelBedienung.verbinden(home, daten: daten, tunnel: tunnel, plus: plus) }
                }
            } else {
                TunnelWippe(zeigeEinrichten: zeigeEinrichten, kommtVonSelbst: autoStand == .startetGleich)
                if hotel {
                    textKnopf("start.fail.brake.open", zeigeEinstellungen)
                } else if gescheitert, let home = daten.aktivesZuhause {
                    textKnopf("start.fail.access") { zeigeZugang(home) }
                }
            }
        }
            .padding(.horizontal, HTStyle.Mass.randFeld)
            .padding(.top, 6)
            .padding(.bottom, 12)
            .htKnopfBereich()
    }

    /// Zweiter Weg unter dem Hauptknopf.
    private func textKnopf(_ key: String, _ tun: @escaping () -> Void) -> some View {
        Button(T(key), action: tun)
            .font(HTStyle.Schrift.zeileMittel)
            .foregroundStyle(HTStyle.Farbe.text)
            .frame(minHeight: HTStyle.Mass.minZiel)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private func pruefen() async {
        await TunnelBedienung.pruefen(daten: daten, tunnel: tunnel, plus: plus)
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
