import SwiftUI

/// Start: Zustand, Strecke Handy · WLAN · Zuhause, WLAN-Zeugnis, Hauptknopf „Nach Hause tunneln“.
struct StartAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    let zeigeEinrichten: () -> Void
    let zeigeBezahlseite: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: HTStyle.Mass.abstand) {
                    kopf
                    StreckeAnsicht(geschuetzt: tunnel.zustand == .verbunden,
                                   verbindet: tunnel.zustand == .verbindet,
                                   wlanName: daten.letzterBefund?.name,
                                   zuhauseName: daten.aktivesZuhause?.name)
                        .padding(.vertical, HTStyle.Mass.eng)
                    zeugnis
                    hauptknopf
                    if let key = tunnel.fehlerKey {
                        Text(T(key))
                            .font(HTStyle.Schrift.klein)
                            .foregroundStyle(HTStyle.Farbe.schlecht)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    autoZeile
                }
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.bottom, HTStyle.Mass.abstand * 2)
            }
            .background(HTStyle.Farbe.grund)
            .toolbar(.hidden, for: .navigationBar)
            .task {
                if daten.letzterBefund == nil { await pruefen() }
            }
        }
    }

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("app.name"))
                .font(HTStyle.Schrift.abschnitt)
                .foregroundStyle(HTStyle.Farbe.leise)
            Text(T(zustandKey))
                .font(HTStyle.Schrift.zustand)
                .foregroundStyle(HTStyle.Farbe.text)
            Text(unterzeile)
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.leise)
        }
        .padding(.top, HTStyle.Mass.abstand)
        .accessibilityElement(children: .combine)
    }

    private var zustandKey: String {
        switch tunnel.zustand {
        case .verbunden: return "start.state.on"
        case .verbindet: return "start.state.connecting"
        case .trennt: return "start.state.disconnecting"
        case .aus, .nichtEingerichtet: return "start.state.off"
        }
    }

    private var unterzeile: String {
        guard let home = daten.aktivesZuhause else { return T("start.sub.nohome") }
        if tunnel.zustand == .verbunden, let seit = tunnel.verbundenSeit {
            return T("start.sub.since", home.name, Date().timeIntervalSince(seit).dauerText)
        }
        return T("start.sub.target", home.name)
    }

    @ViewBuilder
    private var zeugnis: some View {
        Abschnitt(titel: T("start.report")) {
            if daten.pruefungLaeuft {
                HStack(spacing: HTStyle.Mass.eng) {
                    ProgressView()
                    Text(T("check.running")).font(HTStyle.Schrift.zeile).foregroundStyle(HTStyle.Farbe.leise)
                }
                .frame(minHeight: HTStyle.Mass.minZiel)
            } else if let befund = daten.letzterBefund {
                ZeugnisAnsicht(befund: befund)
                Button(T("check.again")) { Task { await pruefen() } }
                    .font(HTStyle.Schrift.klein.weight(.semibold))
                    .foregroundStyle(HTStyle.Farbe.akzent)
                    .frame(minHeight: HTStyle.Mass.minZiel)
            } else {
                Button(T("check.start")) { Task { await pruefen() } }
                    .buttonStyle(HTNebenKnopf())
            }
        }
    }

    @ViewBuilder
    private var hauptknopf: some View {
        if let home = daten.aktivesZuhause {
            switch tunnel.zustand {
            case .verbunden, .verbindet:
                Button(T("start.button.off")) { Task { await tunnel.trennen() } }
                    .buttonStyle(HTNebenKnopf())
            case .trennt:
                Button(T("start.state.disconnecting")) {}
                    .buttonStyle(HTHauptKnopf(aktiv: false))
                    .disabled(true)
            case .aus, .nichtEingerichtet:
                Button(T("start.button.on")) { Task { await verbinden(home) } }
                    .buttonStyle(HTHauptKnopf())
            }
        } else {
            Button(T("start.button.setup"), action: zeigeEinrichten)
                .buttonStyle(HTHauptKnopf())
        }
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
        } else {
            Button(T("start.auto.plus"), action: zeigeBezahlseite)
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.akzent)
                .frame(minHeight: HTStyle.Mass.minZiel, alignment: .leading)
        }
    }

    private func verbinden(_ home: HomeTunnel) async {
        let auto = plus.hatPlus ? daten.autoSchutz : nil
        if tunnel.eingerichteteID != home.id {
            guard await tunnel.uebernehmen(home, autoSchutz: auto) else { return }
        }
        await tunnel.verbinden(autoSchutz: auto)
    }

    private func pruefen() async {
        await daten.wlanPruefen(tunnelAn: tunnel.zustand == .verbunden, tagebuchAn: plus.freischaltung.erlaubt(.tagebuch))
    }
}
