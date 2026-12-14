import SwiftUI

/// Unterwegs (Start) nach Abstimmung Runde 2: Astra 1-a. Oben „Homevia“ und der Auto-Schutz-Stand als Link, Titel groß und leicht
/// „Nicht verbunden“ / „Verbunden“ mit einem Satz, die feine Strecke iPhone · WLAN · Zuhause, die Zeile „Dein Ziel … Ändern ›“,
/// darunter der WLAN-Name mit drei Prüfaussagen samt Herkunft (gemessen / vermutet, aus Start-2) und unten der Hauptknopf mit Zielnamen.
/// Pause mit Zeitwahl, Notbremse-Hinweis und Fehlertext bleiben. Die ausführliche WLAN-Prüfung öffnet sich von hier.
struct StartAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    @Binding var zeigePruefung: Bool
    let zeigeEinrichten: () -> Void
    let zeigeBezahlseite: () -> Void
    let zeigeZuhause: () -> Void
    let zeigeEinstellungen: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    kopfLeiste
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, HTStyle.Mass.eng)
                    titelBlock
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, 22)
                    StreckeAnsicht(zustand: tunnel.zustand,
                                   befund: daten.letzterBefund,
                                   zuhauseName: daten.aktivesZuhause?.name,
                                   autoText: autoKurz)
                        .padding(.top, 26)
                        .padding(.horizontal, HTStyle.Mass.rand)
                    zielZeile
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, 22)
                    wlanBlock
                        .padding(.horizontal, HTStyle.Mass.rand)
                    if let key = tunnel.fehlerKey {
                        Text(T(key))
                            .font(HTStyle.Schrift.klein)
                            .foregroundStyle(HTStyle.Farbe.schlecht)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, HTStyle.Mass.rand)
                            .padding(.top, HTStyle.Mass.eng)
                    }
                    autoZeile
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, HTStyle.Mass.eng)
                }
                .padding(.bottom, HTStyle.Mass.abstand)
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

    // MARK: Kopfleiste

    /// „Homevia“ links, rechts der Auto-Schutz-Stand als Link (Plus: zu den Einstellungen, Gratis: zur Bezahlseite).
    private var kopfLeiste: some View {
        HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
            Text(verbatim: "Homevia")
                .font(HTStyle.Schrift.zielName)
                .foregroundStyle(HTStyle.Farbe.text)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: HTStyle.Mass.eng)
            Button {
                if plus.hatPlus {
                    zeigeEinstellungen()
                } else {
                    zeigeBezahlseite()
                }
            } label: {
                Text(verbatim: kopfAuto + " ›")
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(minHeight: HTStyle.Mass.minZiel)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private var kopfAuto: String {
        plus.hatPlus ? autoKurz : T("route.phone.autooff")
    }

    // MARK: Titel und Satz

    /// Auto-Schutz ist pausiert und hat ein Ende (Pause mit Zeitwahl).
    private var pausiertMitZeit: Bool {
        plus.hatPlus && daten.autoSchutz.aktiv && tunnel.autoPausiert && tunnel.pauseBis != nil
    }

    private var zielName: String {
        daten.aktivesZuhause?.name ?? T("route.home")
    }

    private var titelText: String {
        switch tunnel.zustand {
        case .verbunden: return T("start.title.on")
        case .verbindet: return T("start.state.connecting")
        case .trennt: return T("start.state.disconnecting")
        case .aus, .nichtEingerichtet: return T("start.title.off")
        }
    }

    private var titelSatz: String {
        guard daten.aktivesZuhause != nil else { return T("start.title.sub.nohome") }
        switch tunnel.zustand {
        case .verbunden: return T("start.sentence.on", zielName)
        case .verbindet: return T("start.title.sub.connecting", zielName)
        case .trennt, .aus, .nichtEingerichtet: return T("start.title.sub.off", zielName)
        }
    }

    private var titelBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                if tunnel.zustand == .verbunden {
                    Leuchte(farbe: .gruen)
                        .alignmentGuide(.firstTextBaseline) { d in d[.bottom] - 4 }
                }
                Text(titelText)
                    .font(HTStyle.Schrift.ortGross)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            Text(titelSatz)
                .font(HTStyle.Schrift.satz)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
            if tunnel.zustand == .verbunden, let seit = tunnel.verbundenSeit {
                seitZeile(seit)
            } else if pausiertMitZeit, let bis = tunnel.pauseBis {
                pauseZeile(bis)
            }
        }
    }

    /// Verbunden: „Seit 12:06 · 42 Min.“ (läuft jede Minute weiter).
    private func seitZeile(_ seit: Date) -> some View {
        TimelineView(.everyMinute) { kontext in
            Text(T("start.since.line",
                   seit.formatted(.dateTime.hour().minute().locale(AppLanguageChoice.locale)),
                   kontext.date.timeIntervalSince(seit).dauerText))
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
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
                HStack(alignment: .center, spacing: HTStyle.Mass.eng) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("start.target.yours"))
                            .font(HTStyle.Schrift.klein)
                            .foregroundStyle(HTStyle.Farbe.leise)
                        Text(home.name)
                            .font(HTStyle.Schrift.zeilenTitel)
                            .foregroundStyle(HTStyle.Farbe.text)
                            .lineLimit(2)
                    }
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
                .padding(.vertical, 10)
                .accessibilityElement(children: .combine)
            }
        }
    }

    // MARK: WLAN mit drei Prüfaussagen

    private var ortName: String {
        daten.letzterBefund?.name ?? T(daten.letzterBefund?.sicherheit == .keinWLAN ? "start.place.cellular" : "start.place.unknown")
    }

    private var wlanBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            Haarlinie()
            HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
                Text(ortName)
                    .font(HTStyle.Schrift.regelStark)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: HTStyle.Mass.eng)
                Button {
                    zeigePruefung = true
                } label: {
                    Text(verbatim: T("start.check.open") + " ›")
                        .font(HTStyle.Schrift.zeileMittel)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .frame(minHeight: HTStyle.Mass.minZiel)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(Text(T("start.check.details")))
            }
            .padding(.top, 6)
            pruefAussagen
        }
    }

    @ViewBuilder
    private var pruefAussagen: some View {
        if daten.pruefungLaeuft {
            HStack(spacing: HTStyle.Mass.eng) {
                ProgressView()
                Text(T("check.running")).font(HTStyle.Schrift.zeile).foregroundStyle(HTStyle.Farbe.leise)
            }
            .frame(minHeight: HTStyle.Mass.minZiel)
        } else if let befund = daten.letzterBefund {
            let z = WLANBewertung.zeugnis(befund)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(z.zeilen.enumerated()), id: \.offset) { _, zeile in
                    pruefZeile(zeile, befund: befund)
                }
                Button(T("check.again")) { Task { await pruefen() } }
                    .font(HTStyle.Schrift.kleinStark)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .frame(minHeight: HTStyle.Mass.minZiel)
            }
        } else {
            Button(T("check.start")) { Task { await pruefen() } }
                .buttonStyle(HTNebenKnopf())
                .padding(.top, HTStyle.Mass.eng)
        }
    }

    /// Eine Prüfaussage: Statuspunkt, kurzer Satz (rot, wenn schlecht), rechts die Herkunft als Wort.
    private func pruefZeile(_ zeile: ZeugnisZeile, befund: WLANBefund) -> some View {
        let istRot: Bool = zeile.ampel == .rot
        let herkunft: Herkunft = WLANBewertung.herkunft(zeile, befund: befund)
        return Button {
            zeigePruefung = true
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Leuchte(farbe: LeuchtenFarbe(zeile.ampel), groesse: 7)
                    .alignmentGuide(.firstTextBaseline) { d in d[.bottom] - 1 }
                Text(T(WLANBewertung.kurzKey(zeile)))
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(istRot ? HTStyle.Farbe.schlecht : HTStyle.Farbe.text)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: HTStyle.Mass.eng)
                Text(T(herkunft.textKey))
                    .font(HTStyle.Schrift.herkunft)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .lineLimit(1)
            }
            .padding(.vertical, 5)
            .frame(minHeight: HTStyle.Mass.minZiel)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text(T("start.check.details")))
    }

    // MARK: Auto-Schutz

    private var autoKurz: String {
        guard plus.hatPlus else { return T("route.phone.manual") }
        if !daten.autoSchutz.aktiv { return T("route.phone.autooff") }
        if tunnel.autoPausiert { return T("route.phone.autopaused") }
        return T("route.phone.autoon")
    }

    @ViewBuilder
    private var autoZeile: some View {
        if plus.hatPlus {
            let text: String = {
                if !daten.autoSchutz.aktiv { return T("start.auto.off") }
                if tunnel.autoPausiert { return T("start.auto.paused") }
                return T("start.auto.on")
            }()
            Text(text)
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
            if daten.autoSchutz.notbremse {
                Text(T("start.killswitch.note"))
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
            // Mit gewähltem Ende steht die Pause oben unter dem Titel; hier nur die Zeitwahl.
            if daten.autoSchutz.aktiv && tunnel.autoPausiert && tunnel.pauseBis == nil {
                pauseWahl
                    .padding(.top, HTStyle.Mass.eng)
            }
        } else {
            Button(T("start.auto.plus"), action: zeigeBezahlseite)
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.text)
                .multilineTextAlignment(.leading)
                .frame(minHeight: HTStyle.Mass.minZiel, alignment: .leading)
        }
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
        TunnelWippe(zeigeEinrichten: zeigeEinrichten)
            .padding(.horizontal, HTStyle.Mass.randFeld)
            .padding(.top, 6)
            .padding(.bottom, 12)
            .background(HTStyle.Farbe.grund)
    }

    private func pruefen() async {
        await TunnelBedienung.pruefen(daten: daten, tunnel: tunnel, plus: plus)
    }
}
