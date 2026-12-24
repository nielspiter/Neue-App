import SwiftUI

/// Zuhause: Titel wie auf Tagebuch und Ich, rechts ein Plus. Das gewählte Ziel groß und leicht mit dem einzigen Knopf, darunter die übrigen
/// Zuhause als ruhige Zeilen; ein Tipp wählt sie als Ziel. Gratis 1 Zuhause, mit Plus mehrere.
struct ZuhauseAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    let zeigeEinrichten: () -> Void
    let zeigeBezahlseite: () -> Void
    let bearbeiten: (HomeTunnel) -> Void
    @State private var zuLoeschen: HomeTunnel?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    kopf
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, HTStyle.Mass.abstand)

                    if let home = daten.aktivesZuhause {
                        standardZiel(home)
                            .padding(.horizontal, HTStyle.Mass.rand)
                            .padding(.top, 22)
                    } else {
                        leer
                            .padding(.horizontal, HTStyle.Mass.rand)
                            .padding(.top, 22)
                    }

                    if !weitere.isEmpty {
                        weitereListe
                            .padding(.horizontal, HTStyle.Mass.rand)
                            .padding(.top, 36)
                    }

                    Text(plus.hatPlus ? T("homes.footer.plus") : T("homes.footer.free"))
                        .font(HTStyle.Schrift.mini)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, 28)
                    // Astra 3-b: ehrlicher Satz zum Speicherort (Abstimmung Runde 2).
                    Text(T("homes.local.note"))
                        .font(HTStyle.Schrift.mini)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, HTStyle.Mass.eng)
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

    // MARK: Kopf

    private var kopf: some View {
        Text(T("tab.homes"))
            .font(HTStyle.Schrift.ortGross)
            .foregroundStyle(HTStyle.Farbe.text)
            .accessibilityAddTraits(.isHeader)
            .frame(maxWidth: .infinity, alignment: .leading)
            // Als Auflage, damit der Titel genau dort steht wie auf Tagebuch und Ich.
            .overlay(alignment: .trailing) {
                Button(action: hinzufuegenTippen) {
                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .regular))
                        .foregroundStyle(HTStyle.Farbe.text)
                        .frame(width: HTStyle.Mass.minZiel, height: HTStyle.Mass.minZiel)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(T("homes.add")))
                .offset(x: 11)
            }
    }

    private var leer: some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.abstand) {
            Text(T("homes.empty"))
                .font(HTStyle.Schrift.satz)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("start.button.setup"), action: hinzufuegenTippen)
                .buttonStyle(HTHauptKnopf())
        }
    }

    // MARK: Standard-Ziel

    /// Welches Zuhause bei iOS eingerichtet ist (in Belegbildern das gewählte).
    private var eingerichtet: UUID? {
        tunnel.eingerichteteID ?? (UserDefaults.standard.bool(forKey: "seedDemo") ? daten.aktivesZuhause?.id : nil)
    }

    private func artText(_ home: HomeTunnel) -> String {
        T(home.art.textKey)
    }

    private func standardZiel(_ home: HomeTunnel) -> some View {
        let nutzbar = plus.freischaltung.nutzbar(daten.zuhause).contains(home)
        let zustand = zielZustand(home, nutzbar: nutzbar, aktiv: true)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
                Text(T("start.target.yours"))
                    .font(HTStyle.Schrift.abschnitt)
                    .foregroundStyle(HTStyle.Farbe.leise)
                Spacer(minLength: HTStyle.Mass.eng)
                Button { bearbeiten(home) } label: {
                    Text(verbatim: T("homes.edit") + " ›")
                        .font(HTStyle.Schrift.satz)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .lineLimit(1)
                        .frame(minHeight: HTStyle.Mass.minZiel)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(T("homes.edit.a11y", home.name)))
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                // Dasselbe Haus wie in der Röhre: Licht nur, solange der Tunnel dorthin steht.
                HausBild(licht: zustand.0 == .gruen)
                    .alignmentGuide(.firstTextBaseline) { d in d[.bottom] - 1 }
                // Der Name bleibt möglichst in einer Zeile: bis 28 pt kleiner, erst dann bricht er um, und nur am Leerzeichen.
                let name = home.name.nurAmLeerzeichen
                ViewThatFits(in: .horizontal) {
                    Text(name).font(HTStyle.Schrift.zielGross).lineLimit(1).fixedSize()
                    Text(name).font(HTStyle.Schrift.zielMittel).lineLimit(1).fixedSize()
                    Text(name).font(HTStyle.Schrift.ortMittel).lineLimit(1).fixedSize()
                    Text(name).font(HTStyle.Schrift.ortMittel).fixedSize(horizontal: false, vertical: true)
                }
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .foregroundStyle(nutzbar ? HTStyle.Farbe.text : HTStyle.Farbe.leise)
                .accessibilityLabel(Text(home.name))
                .accessibilityAddTraits(.isHeader)
            }
            Text(verbatim: artText(home) + " · " + home.serverAdresse)
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.leise)
                .lineLimit(2)
                .padding(.top, 6)
            HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
                if zustand.0 != .aus {
                    Leuchte(farbe: zustand.0)
                        .alignmentGuide(.firstTextBaseline) { d in d[.bottom] - 1 }
                }
                Text(zustand.1)
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            .padding(.top, 18)
            if let rat = ursache(home) {
                Text(rat)
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
            grosserKnopf(home, nutzbar: nutzbar)
                .padding(.top, 22)
        }
        .contextMenu {
            Button(T("homes.edit")) { bearbeiten(home) }
            Button(T("homes.delete"), role: .destructive) { zuLoeschen = home }
        }
    }

    // MARK: Weitere Zuhause

    private var weitere: [HomeTunnel] {
        let aktivID = daten.aktivesZuhause?.id
        return daten.zuhause.filter { $0.id != aktivID }
    }

    private var weitereListe: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("homes.more"))
                .font(HTStyle.Schrift.abschnitt)
                .foregroundStyle(HTStyle.Farbe.leise)
                .padding(.bottom, 6)
                .accessibilityAddTraits(.isHeader)
            ForEach(weitere) { home in
                Haarlinie()
                weitereZeile(home)
            }
        }
    }

    private func weitereZeile(_ home: HomeTunnel) -> some View {
        let nutzbar = plus.freischaltung.nutzbar(daten.zuhause).contains(home)
        let zustand = zielZustand(home, nutzbar: nutzbar, aktiv: false)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 12) {
                HausBild(licht: zustand.0 == .gruen)
                Button {
                    if nutzbar {
                        Task { await TunnelBedienung.zielWaehlen(home, daten: daten, tunnel: tunnel, plus: plus) }
                    } else {
                        zeigeBezahlseite()
                    }
                } label: {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(home.name)
                            .font(HTStyle.Schrift.zeilenTitel)
                            .foregroundStyle(nutzbar ? HTStyle.Farbe.text : HTStyle.Farbe.leise)
                            .fixedSize(horizontal: false, vertical: true)
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            if zustand.0 != .aus {
                                Leuchte(farbe: zustand.0)
                                    .alignmentGuide(.firstTextBaseline) { d in d[.bottom] - 1 }
                            }
                            Text(verbatim: zustand.1 + " · " + artText(home))
                                .font(HTStyle.Schrift.klein)
                                .foregroundStyle(HTStyle.Farbe.leise)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(Text(T("homes.select.hint")))
                // Nur wenn der Tunnel gerade dorthin führt: Verbunden wird sonst immer mit dem gewählten Ziel oben.
                if aktion(home, nutzbar: nutzbar) == .trennen {
                    Button(T("homes.button.disconnect")) { ausfuehren(.trennen, home) }
                        .font(HTStyle.Schrift.zeileMittel)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .frame(minWidth: HTStyle.Mass.minZiel, minHeight: HTStyle.Mass.minZiel, alignment: .trailing)
                }
            }
            .padding(.vertical, 10)
            .frame(minHeight: 72)
        }
        .contextMenu {
            Button(T("homes.edit")) { bearbeiten(home) }
            Button(T("homes.delete"), role: .destructive) { zuLoeschen = home }
        }
    }

    /// Ein Satz zur wahrscheinlichen Ursache, solange das Zuhause nicht erreichbar ist.
    private func ursache(_ home: HomeTunnel) -> String? {
        guard daten.aktivesZuhause?.id == home.id, daten.letzterBefund?.zuhause == .nichtGefunden else { return nil }
        return T(daten.letzterBefund?.anmeldeseite == .keinInternet ? "check.portal.offline" : "homes.cause.notfound")
    }

    /// Punkt und Wort. Grün nur, wenn der Tunnel dorthin steht; „Adresse gefunden“ ist noch kein Schutz und bleibt ohne Punkt.
    private func zielZustand(_ home: HomeTunnel, nutzbar: Bool, aktiv: Bool) -> (LeuchtenFarbe, String) {
        if !nutzbar { return (.aus, T("homes.locked")) }
        if eingerichtet == home.id {
            switch tunnel.zustand {
            case .verbunden: return (.gruen, T("homes.state.connected"))
            case .verbindet: return (.bernstein, T(tunnel.unterbrochen ? "start.title.lost" : "start.state.connecting"))
            default: break
            }
        }
        guard aktiv, let befund = daten.letzterBefund else { return (.aus, T("homes.state.unchecked")) }
        switch befund.zuhause {
        case .erreichbar: return (.aus, T("homes.state.ready"))
        case .adresseGefunden: return (.aus, T("homes.state.found"))
        case .nichtGefunden: return (.rot, T("homes.state.notfound"))
        case .nichtGeprueft: return (.aus, T("homes.state.unchecked"))
        }
    }

    // MARK: Knöpfe

    /// Was der Knopf eines Zuhauses gerade tut (gleiche Regeln für den großen Knopf und die Zeilen).
    private enum Aktion { case plus, trennen, pruefen, verbinden }

    private func aktion(_ home: HomeTunnel, nutzbar: Bool) -> Aktion {
        if !nutzbar { return .plus }
        if eingerichtet == home.id && (tunnel.zustand == .verbunden || tunnel.zustand == .verbindet) { return .trennen }
        if daten.aktivesZuhause?.id == home.id && daten.letzterBefund?.zuhause == .nichtGefunden { return .pruefen }
        return .verbinden
    }

    private func ausfuehren(_ a: Aktion, _ home: HomeTunnel) {
        switch a {
        case .plus:
            zeigeBezahlseite()
        case .trennen:
            Task { await tunnel.trennen() }
        case .pruefen:
            Task { await TunnelBedienung.pruefen(daten: daten, tunnel: tunnel, plus: plus) }
        case .verbinden:
            daten.aktiveID = home.id
            Task { await TunnelBedienung.verbinden(home, daten: daten, tunnel: tunnel, plus: plus) }
        }
    }

    private func gesperrt(_ a: Aktion) -> Bool {
        switch a {
        case .pruefen: return daten.pruefungLaeuft
        case .verbinden: return tunnel.zustand == .trennt
        case .plus, .trennen: return false
        }
    }

    /// Großer Knopf unter dem Standard-Ziel: „Mit … verbinden“ als Hauptknopf, sonst ein leiser Rahmenknopf.
    @ViewBuilder
    private func grosserKnopf(_ home: HomeTunnel, nutzbar: Bool) -> some View {
        let a = aktion(home, nutzbar: nutzbar)
        switch a {
        case .verbinden:
            Button(T("homes.connect.named", home.name)) { ausfuehren(a, home) }
                .buttonStyle(HTHauptKnopf(aktiv: !gesperrt(a)))
                .disabled(gesperrt(a))
        case .trennen:
            Button(T("homes.button.disconnect")) { ausfuehren(a, home) }
                .buttonStyle(HTNebenKnopf())
        case .pruefen:
            Button(T("homes.check.connection")) { ausfuehren(a, home) }
                .buttonStyle(HTHauptKnopf(aktiv: !gesperrt(a)))
                .disabled(gesperrt(a))
        case .plus:
            Button(T("homes.button.plus")) { ausfuehren(a, home) }
                .buttonStyle(HTNebenKnopf())
        }
    }

    private func hinzufuegenTippen() {
        if plus.freischaltung.darfZuhauseAnlegen(vorhanden: daten.zuhause.count) {
            zeigeEinrichten()
        } else {
            zeigeBezahlseite()
        }
    }

    private func loeschen(_ home: HomeTunnel) async {
        await TunnelBedienung.loeschen(home, daten: daten, tunnel: tunnel, plus: plus)
    }
}
