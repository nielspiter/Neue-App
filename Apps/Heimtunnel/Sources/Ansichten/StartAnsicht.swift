import SwiftUI

/// Unterwegs (Start), Entwurf „Ort, Strecke und Zeugnis in Sätzen“ (Fassung 2): Statuspunkt mit Wort, Ort groß und leicht,
/// ein Satz, feine Strecke iPhone · WLAN · Zuhause, drei Prüf-Zeilen mit Herkunft, Ziel-Zeile und breiter Knopf „Nach Hause tunneln“.
/// Zustände desselben Bildschirms (Zweitprüfer): geschützt = „Geschützt seit“ als große leichte Uhrzeit,
/// Pause mit Zeitwahl = verbleibende Zeit als große leichte Zahl. Die ausführliche WLAN-Prüfung öffnet sich von hier.
struct StartAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    @Binding var zeigePruefung: Bool
    let zeigeEinrichten: () -> Void
    let zeigeBezahlseite: () -> Void
    let zeigeZuhause: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    kopf
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, HTStyle.Mass.abstand)
                    StreckeAnsicht(zustand: tunnel.zustand,
                                   befund: daten.letzterBefund,
                                   zuhauseName: daten.aktivesZuhause?.name,
                                   autoText: autoKurz)
                        .padding(.top, 28)
                        .padding(.horizontal, HTStyle.Mass.rand)
                    pruefLeuchten
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, 24)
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

    // MARK: Kopf (drei Zustände)

    /// Auto-Schutz ist pausiert und hat ein Ende (Pause mit Zeitwahl).
    private var pausiertMitZeit: Bool {
        plus.hatPlus && daten.autoSchutz.aktiv && tunnel.autoPausiert && tunnel.pauseBis != nil
    }

    @ViewBuilder
    private var kopf: some View {
        if tunnel.zustand == .verbunden, let seit = tunnel.verbundenSeit {
            geschuetztKopf(seit)
        } else if pausiertMitZeit, let bis = tunnel.pauseBis {
            pauseKopf(bis)
        } else {
            ortKopf
        }
    }

    /// Feiner Statuspunkt immer mit Wort, dahinter die Uhrzeit.
    private func statusZeile(_ farbe: LeuchtenFarbe, _ wort: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            Leuchte(farbe: farbe)
                .alignmentGuide(.firstTextBaseline) { d in d[.bottom] - 1 }
            Text(verbatim: wort + " ·")
                .font(HTStyle.Schrift.abschnitt)
                .foregroundStyle(HTStyle.Farbe.leise)
            Text(Date(), style: .time)
                .font(HTStyle.Schrift.abschnitt)
                .foregroundStyle(HTStyle.Farbe.leise)
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }

    private var ortName: String {
        daten.letzterBefund?.name ?? T(daten.letzterBefund?.sicherheit == .keinWLAN ? "start.place.cellular" : "start.place.unknown")
    }

    private var statusWort: String {
        if tunnel.zustand == .verbindet { return T("start.state.connecting") }
        return satzInhalt.0 == .rot ? T("route.unprotected") : T("tab.start")
    }

    /// Ungeschützt / vertraut / nicht geprüft: Ort groß und leicht, darunter ein Satz.
    private var ortKopf: some View {
        let inhalt = satzInhalt
        return VStack(alignment: .leading, spacing: 10) {
            statusZeile(inhalt.0, statusWort)
            Text(ortName)
                .font(HTStyle.Schrift.ortGross)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(inhalt.1)
                .font(HTStyle.Schrift.satz)
                .foregroundStyle(inhalt.0 == .rot ? HTStyle.Farbe.text : HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Geschützt: „Geschützt seit“ und die Uhrzeit als große leichte Zahl, daneben die Dauer.
    private func geschuetztKopf(_ seit: Date) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            statusZeile(.gruen, T("route.tunnel.on"))
            Text(T("start.protected.since"))
                .font(HTStyle.Schrift.satz)
                .foregroundStyle(HTStyle.Farbe.text)
                .padding(.top, 12)
                .accessibilityAddTraits(.isHeader)
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(verbatim: seit.formatted(.dateTime.hour().minute().locale(AppLanguageChoice.locale)))
                    .font(HTStyle.Schrift.zaehlwerk)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                TimelineView(.everyMinute) { kontext in
                    Text(verbatim: kontext.date.timeIntervalSince(seit).dauerText)
                        .font(HTStyle.Schrift.zeile)
                        .foregroundStyle(HTStyle.Farbe.leise)
                }
            }
            Text(satzInhalt.1)
                .font(HTStyle.Schrift.satz)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
        }
    }

    /// Pause mit Zeitwahl: verbleibende Zeit als große leichte Zahl, darunter bis wann.
    private func pauseKopf(_ bis: Date) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            statusZeile(.bernstein, T("route.phone.autopaused"))
            TimelineView(.everyMinute) { kontext in
                Text(verbatim: bis.timeIntervalSince(kontext.date).dauerText)
                    .font(HTStyle.Schrift.zaehlwerk)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
            .padding(.top, 12)
            Text(T("pause.until", bis.tagUndZeit))
                .font(HTStyle.Schrift.satz)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
        }
    }

    // MARK: Satz

    private var satzInhalt: (LeuchtenFarbe, String) {
        switch tunnel.zustand {
        case .verbunden:
            return (.gruen, T("start.sentence.on", daten.aktivesZuhause?.name ?? T("route.home")))
        case .verbindet:
            return (.bernstein, T("start.state.connecting"))
        default:
            break
        }
        guard let b = daten.letzterBefund else { return (.aus, T("start.sentence.unchecked")) }
        switch b.sicherheit {
        case .offen, .wep: return (.rot, T("start.sentence.open"))
        case .wpaPersonal, .wpaEnterprise:
            return b.vertraut ? (.gruen, T("start.sentence.trusted")) : (.bernstein, T("start.sentence.encrypted"))
        case .unbekannt, .keinWLAN: return (.bernstein, T("start.sentence.direct"))
        }
    }

    // MARK: Prüf-Leuchten

    @ViewBuilder
    private var pruefLeuchten: some View {
        VStack(alignment: .leading, spacing: 0) {
            if daten.pruefungLaeuft {
                Haarlinie()
                HStack(spacing: HTStyle.Mass.eng) {
                    ProgressView()
                    Text(T("check.running")).font(HTStyle.Schrift.zeile).foregroundStyle(HTStyle.Farbe.leise)
                }
                .frame(minHeight: HTStyle.Mass.minZiel)
            } else if let befund = daten.letzterBefund {
                let z = WLANBewertung.zeugnis(befund)
                ForEach(Array(z.zeilen.enumerated()), id: \.offset) { _, zeile in
                    Haarlinie()
                    Button {
                        zeigePruefung = true
                    } label: {
                        PruefLeuchtenZeile(leuchte: LeuchtenFarbe(zeile.ampel),
                                           text: T(WLANBewertung.kurzKey(zeile)),
                                           herkunft: T(WLANBewertung.herkunft(zeile, befund: befund).textKey))
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(Text(T("start.check.details")))
                }
                Haarlinie()
                HStack {
                    Button(T("check.again")) { Task { await pruefen() } }
                        .font(HTStyle.Schrift.kleinStark)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .frame(minHeight: HTStyle.Mass.minZiel)
                    Spacer()
                    Button(T("start.check.details")) { zeigePruefung = true }
                        .font(HTStyle.Schrift.klein)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .frame(minHeight: HTStyle.Mass.minZiel)
                }
            } else {
                Button(T("check.start")) { Task { await pruefen() } }
                    .buttonStyle(HTNebenKnopf())
            }
        }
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
            // Mit gewähltem Ende steht die Pause groß im Kopf; hier nur die Zeitwahl.
            if daten.autoSchutz.aktiv && tunnel.autoPausiert && tunnel.pauseBis == nil {
                pauseWahl
            }
        } else {
            Button(T("start.auto.plus"), action: zeigeBezahlseite)
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.text)
                .multilineTextAlignment(.leading)
                .frame(minHeight: HTStyle.Mass.minZiel, alignment: .leading)
        }
    }

    /// Pause mit Zeitwahl (Katalog B10): „Wieder einschalten in 15 Min. · 1 Std. · 24 Std.“ (das Ende zeigt der Kopf).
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

    // MARK: Ziel + Wippschalter

    private var unten: some View {
        VStack(spacing: 10) {
            if let home = daten.aktivesZuhause {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(T("start.target.label"))
                        .font(HTStyle.Schrift.zeile)
                        .foregroundStyle(HTStyle.Farbe.leise)
                    Text(home.name)
                        .font(HTStyle.Schrift.zeileMittel)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .lineLimit(1)
                    Spacer(minLength: HTStyle.Mass.eng)
                    Button(T("start.target.change"), action: zeigeZuhause)
                        .font(HTStyle.Schrift.zeileMittel)
                        .foregroundStyle(HTStyle.Farbe.akzent)
                        .frame(minHeight: HTStyle.Mass.minZiel)
                }
                .padding(.horizontal, HTStyle.Mass.rand - HTStyle.Mass.randFeld)
            }
            TunnelWippe(zeigeEinrichten: zeigeEinrichten)
        }
        .padding(.horizontal, HTStyle.Mass.randFeld)
        .padding(.top, 6)
        .padding(.bottom, 12)
        .background(HTStyle.Farbe.grund)
    }

    private func pruefen() async {
        await TunnelBedienung.pruefen(daten: daten, tunnel: tunnel, plus: plus)
    }
}
