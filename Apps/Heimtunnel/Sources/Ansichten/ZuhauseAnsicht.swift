import SwiftUI

/// Meine Zuhause als Netzplan: senkrechte Leitung ab „Dieses iPhone“, je Ziel ein Abzweig mit Name, Leuchte, Zustand,
/// Router-Art und Knopf „Verbinden“ (bzw. „Prüfen“ bei rot). Am Ende ein gestrichelter Abzweig „+ Zuhause hinzufügen“.
/// Gratis 1 Zuhause, mit Plus mehrere.
struct ZuhauseAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    let zeigeEinrichten: () -> Void
    let zeigeBezahlseite: () -> Void
    @State private var zuLoeschen: HomeTunnel?

    /// Linker Einzug des Netzplans (Leitung bei 10 pt, Abzweige bis 36 pt).
    private let einzug: CGFloat = 40

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("homes.title"))
                            .font(HTStyle.Schrift.titel)
                            .foregroundStyle(HTStyle.Farbe.text)
                            .accessibilityAddTraits(.isHeader)
                        Spacer()
                        Text(T("homes.count", String(daten.zuhause.count)))
                            .font(HTStyle.Schrift.klein)
                            .foregroundStyle(HTStyle.Farbe.leise)
                    }
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, HTStyle.Mass.abstand)

                    netzplan
                        .padding(.leading, HTStyle.Mass.rand)
                        .padding(.trailing, HTStyle.Mass.randFeld)
                        .padding(.top, 18)

                    Text(plus.hatPlus ? T("homes.footer.plus") : T("homes.footer.free"))
                        .font(HTStyle.Schrift.klein)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, HTStyle.Mass.abstand)
                }
                .padding(.bottom, HTStyle.Mass.abstand * 2)
            }
            .background(HTStyle.Farbe.grund)
            .toolbar(.hidden, for: .navigationBar)
            .confirmationDialog(T("homes.delete.title"), isPresented: Binding(get: { zuLoeschen != nil },
                                                                              set: { if !$0 { zuLoeschen = nil } }),
                                titleVisibility: .visible) {
                Button(T("homes.delete.confirm"), role: .destructive) {
                    if let home = zuLoeschen { Task { await loeschen(home) } }
                    zuLoeschen = nil
                }
                Button(T("common.cancel"), role: .cancel) { zuLoeschen = nil }
            } message: {
                Text(T("homes.delete.message"))
            }
        }
    }

    // MARK: Netzplan

    private var netzplan: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                RoundedRectangle(cornerRadius: HTStyle.Mass.radiusTaste)
                    .fill(HTStyle.Farbe.linie)
                    .frame(width: 18, height: 18)
                    .padding(.leading, 2)
                    .frame(width: einzug, alignment: .leading)
                Text(T("homes.thisphone"))
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.leise)
            }
            .padding(.bottom, HTStyle.Mass.eng)
            if daten.zuhause.isEmpty {
                Text(T("homes.empty"))
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, einzug)
                    .padding(.vertical, HTStyle.Mass.eng)
                    .background(alignment: .leading) { leitung(bisUnten: true) }
            }
            ForEach(daten.zuhause) { home in
                ziel(home)
                    .background(alignment: .topLeading) { abzweig(letzter: false) }
            }
            hinzufuegen
        }
    }

    /// Senkrechte Leitung links über die ganze Zeilenhöhe.
    private func leitung(bisUnten: Bool) -> some View {
        Rectangle()
            .fill(HTStyle.Farbe.linie)
            .frame(width: HTStyle.Mass.strecke)
            .frame(maxHeight: .infinity)
            .padding(.leading, 10 - HTStyle.Mass.strecke / 2 + 1)
            .accessibilityHidden(true)
    }

    /// Leitung + waagrechter Abzweig auf Höhe des Namens.
    private func abzweig(letzter: Bool) -> some View {
        ZStack(alignment: .topLeading) {
            leitung(bisUnten: !letzter)
            Rectangle()
                .fill(HTStyle.Farbe.linie)
                .frame(width: 26, height: HTStyle.Mass.strecke)
                .padding(.leading, 10)
                .padding(.top, 24)
        }
        .accessibilityHidden(true)
    }

    private func ziel(_ home: HomeTunnel) -> some View {
        let nutzbar = plus.freischaltung.nutzbar(daten.zuhause).contains(home)
        let aktiv = daten.aktivesZuhause?.id == home.id
        let zustand = zielZustand(home, nutzbar: nutzbar, aktiv: aktiv)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: HTStyle.Mass.eng) {
                Button {
                    if nutzbar { daten.aktiveID = home.id } else { zeigeBezahlseite() }
                } label: {
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text(home.name)
                                .font(HTStyle.Schrift.zielName)
                                .foregroundStyle(nutzbar ? HTStyle.Farbe.text : HTStyle.Farbe.leise)
                                .fixedSize(horizontal: false, vertical: true)
                            if aktiv {
                                HerkunftsEtikett(text: T("homes.standard"))
                            }
                        }
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Leuchte(farbe: zustand.0)
                                .alignmentGuide(.firstTextBaseline) { d in d[.bottom] - 1 }
                            Text(verbatim: "\(zustand.1) · \(T(home.art == .fritzIPSec ? "kind.fritz" : "kind.ikev2"))")
                                .font(HTStyle.Schrift.klein)
                                .foregroundStyle(HTStyle.Farbe.text)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Text(home.serverAdresse)
                            .font(HTStyle.Schrift.klein)
                            .foregroundStyle(HTStyle.Farbe.leise)
                            .lineLimit(2)
                    }
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(aktiv ? .isSelected : [])
                .accessibilityHint(Text(T("homes.select.hint")))
                zielKnopf(home, nutzbar: nutzbar)
            }
            Button(T("homes.delete")) { zuLoeschen = home }
                .font(HTStyle.Schrift.mini)
                .foregroundStyle(HTStyle.Farbe.leise)
                .frame(minHeight: HTStyle.Mass.minZiel, alignment: .leading)
                .accessibilityLabel(Text(T("homes.delete.a11y", home.name)))
            Haarlinie()
        }
        .padding(.leading, einzug)
        .padding(.top, 12)
        .contextMenu {
            Button(T("homes.delete"), role: .destructive) { zuLoeschen = home }
        }
    }

    private func zielZustand(_ home: HomeTunnel, nutzbar: Bool, aktiv: Bool) -> (LeuchtenFarbe, String) {
        if !nutzbar { return (.aus, T("homes.locked")) }
        if tunnel.eingerichteteID == home.id {
            switch tunnel.zustand {
            case .verbunden: return (.gruen, T("homes.state.connected"))
            case .verbindet: return (.bernstein, T("start.state.connecting"))
            default: break
            }
        }
        guard aktiv, let befund = daten.letzterBefund else { return (.aus, T("homes.state.unchecked")) }
        switch befund.zuhause {
        case .erreichbar: return (.gruen, T("homes.state.ready"))
        case .adresseGefunden: return (.gruen, T("homes.state.found"))
        case .nichtGefunden: return (.rot, T("homes.state.notfound"))
        case .nichtGeprueft: return (.aus, T("homes.state.unchecked"))
        }
    }

    @ViewBuilder
    private func zielKnopf(_ home: HomeTunnel, nutzbar: Bool) -> some View {
        if !nutzbar {
            Button(T("homes.button.plus"), action: zeigeBezahlseite)
                .buttonStyle(HTZeilenKnopf())
        } else if tunnel.eingerichteteID == home.id && (tunnel.zustand == .verbunden || tunnel.zustand == .verbindet) {
            Button(T("homes.button.disconnect")) { Task { await tunnel.trennen() } }
                .buttonStyle(HTZeilenKnopf())
        } else if daten.aktivesZuhause?.id == home.id && daten.letzterBefund?.zuhause == .nichtGefunden {
            Button(T("homes.button.check")) {
                Task { await TunnelBedienung.pruefen(daten: daten, tunnel: tunnel, plus: plus) }
            }
            .buttonStyle(HTZeilenKnopf())
            .disabled(daten.pruefungLaeuft)
        } else {
            Button(T("homes.button.connect")) {
                daten.aktiveID = home.id
                Task { await TunnelBedienung.verbinden(home, daten: daten, tunnel: tunnel, plus: plus) }
            }
            .buttonStyle(HTZeilenKnopf())
            .disabled(tunnel.zustand == .trennt)
        }
    }

    private var hinzufuegen: some View {
        Button(action: hinzufuegenTippen) {
            HStack(spacing: 0) {
                GestrichelteLinie()
                    .stroke(HTStyle.Farbe.haar, style: StrokeStyle(lineWidth: HTStyle.Mass.strecke, dash: [6, 4]))
                    .frame(width: 26, height: HTStyle.Mass.strecke)
                    .padding(.leading, 10)
                    .frame(width: einzug, alignment: .leading)
                Text(T("homes.add.plus"))
                    .font(HTStyle.Schrift.zeileStark)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .frame(minHeight: HTStyle.Mass.minZiel)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.top, 6)
        .accessibilityLabel(Text(T("homes.add")))
    }

    private func hinzufuegenTippen() {
        if plus.freischaltung.darfZuhauseAnlegen(vorhanden: daten.zuhause.count) {
            zeigeEinrichten()
        } else {
            zeigeBezahlseite()
        }
    }

    private func loeschen(_ home: HomeTunnel) async {
        let warEingerichtet = tunnel.eingerichteteID == home.id
        daten.entfernen(home)
        if warEingerichtet { await tunnel.entfernen() }
    }
}
