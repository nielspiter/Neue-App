import SwiftUI

/// Unterwegs (Start): Ort + Uhrzeit, Strecke iPhone · WLAN · Zuhause, Satz mit Leuchte, drei Prüf-Leuchten mit Herkunft,
/// Ziel-Zeile und Wippschalter „Nach Hause tunneln“. Die ausführliche WLAN-Prüfung öffnet sich von hier.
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
                    StreckeAnsicht(zustand: tunnel.zustand,
                                   befund: daten.letzterBefund,
                                   zuhauseName: daten.aktivesZuhause?.name,
                                   autoText: autoKurz)
                        .padding(.top, 12)
                        .padding(.horizontal, HTStyle.Mass.randFeld)
                    satz
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, 14)
                    pruefLeuchten
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, HTStyle.Mass.abstand)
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

    // MARK: Kopf

    private var kopf: some View {
        HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
            Text(daten.letzterBefund?.name ?? T(daten.letzterBefund?.sicherheit == .keinWLAN ? "start.place.cellular" : "start.place.unknown"))
                .font(HTStyle.Schrift.ortGross)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: HTStyle.Mass.eng)
            Text(Date(), style: .time)
                .font(HTStyle.Schrift.uhrzeit)
                .foregroundStyle(HTStyle.Farbe.leise)
        }
        .padding(.horizontal, HTStyle.Mass.rand)
        .padding(.top, HTStyle.Mass.abstand)
    }

    // MARK: Satz mit Leuchte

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

    private var satz: some View {
        let inhalt = satzInhalt
        return HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
            Leuchte(farbe: inhalt.0)
                .alignmentGuide(.firstTextBaseline) { d in d[.bottom] - 1 }
            Text(inhalt.1)
                .font(HTStyle.Schrift.satz)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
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
            if daten.autoSchutz.aktiv && tunnel.autoPausiert {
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

    /// Pause mit Zeitwahl (Katalog B10): „Wieder einschalten in 15 Min. · 1 Std. · 24 Std.“ bzw. „pausiert bis …“.
    @ViewBuilder
    private var pauseWahl: some View {
        if let bis = tunnel.pauseBis {
            Text(T("pause.until", bis.tagUndZeit))
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
        } else {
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
    }

    // MARK: Ziel + Wippschalter

    private var unten: some View {
        VStack(spacing: 10) {
            if let home = daten.aktivesZuhause {
                HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
                    Text(T("start.target.label"))
                        .font(HTStyle.Schrift.zeile)
                        .foregroundStyle(HTStyle.Farbe.leise)
                    Text(home.name)
                        .font(HTStyle.Schrift.zeileStark)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                    Button(T("start.target.change"), action: zeigeZuhause)
                        .font(HTStyle.Schrift.zeile)
                        .foregroundStyle(HTStyle.Farbe.leise)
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
