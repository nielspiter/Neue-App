import SwiftUI

/// Zuhause: Titel wie auf Tagebuch und Ich, rechts ein Plus. Das gewählte Ziel groß und leicht unter seinem Haus, darunter die übrigen Zuhause als
/// ruhige Zeilen; ein Tipp wählt sie als Ziel. Der Knopf liegt unten an derselben Stelle wie auf „Unterwegs“. Gratis 1 Zuhause, mit Plus mehrere.
struct ZuhauseAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    let zeigeEinrichten: () -> Void
    let zeigeBezahlseite: () -> Void
    let bearbeiten: (HomeTunnel) -> Void
    @State private var zuLoeschen: HomeTunnel?
    @Environment(\.htPlatz) private var platz
    @Environment(\.dynamicTypeSize) private var schrift
    private var gross: Bool { schrift.isAccessibilitySize }

    var body: some View {
        NavigationStack {
            HTSeite {
                VStack(alignment: .leading, spacing: 0) {
                    kopf
                    if let home = daten.aktivesZuhause {
                        standardZiel(home)
                            .padding(.top, platz.klein ? 8 : 18)
                    } else {
                        leer
                            .padding(.top, 18)
                    }
                    if !weitere.isEmpty {
                        weitereListe
                            .padding(.top, gross ? 44 : (platz.klein ? 24 : 32))
                    }
                    if !plus.hatPlus {
                        Text(T("homes.footer.free").fest)
                            .ht(.zusatz, HTStyle.Farbe.leise)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, weitere.isEmpty ? 28 : 14)
                    }
                }
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.top, platz.klein ? 2 : 6)
                .padding(.bottom, HTStyle.Mass.eng)
            } fuss: {
                fuss
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, HTStyle.Mass.eng)
                    .padding(.bottom, platz.klein ? 10 : 12)
            }
            .htStatusleiste()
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
        HStack(alignment: .center, spacing: 0) {
            HTTitel(T("tab.homes"))
            Button(action: hinzufuegenTippen) {
                Zeichen(art: .plus, groesse: 26, strich: 1.8)
                    .frame(width: HTStyle.Mass.minZiel, height: HTStyle.Mass.minZiel)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(T("homes.add")))
            .padding(.trailing, -9)
        }
        .frame(minHeight: HTStyle.Mass.minZiel)
    }

    private var leer: some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.abstand) {
            HausBild(licht: false, groesse: hausGroesse)
                .padding(.leading, -2)
            Text(T("homes.empty").fest)
                .ht(.satz, HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Fest über der Menüleiste: verbinden, trennen oder das erste Zuhause einrichten.
    @ViewBuilder private var fuss: some View {
        if let home = daten.aktivesZuhause {
            grosserKnopf(home, nutzbar: istNutzbar(home))
        } else {
            Button(T("start.button.setup"), action: hinzufuegenTippen)
                .buttonStyle(HTHauptKnopf())
        }
    }

    private func istNutzbar(_ home: HomeTunnel) -> Bool { plus.freischaltung.nutzbar(daten.zuhause).contains(home) }

    /// Das Haus ist der Blickfang der Seite; bei sehr großer Schrift geht der Text vor.
    private var hausGroesse: CGFloat { platz.schmal ? 44 : (gross ? 64 : (platz.klein ? 80 : 104)) }

    // MARK: Standard-Ziel

    /// Welches Zuhause bei iOS eingerichtet ist (in Belegbildern das gewählte).
    private var eingerichtet: UUID? {
        tunnel.eingerichteteID ?? (UserDefaults.standard.bool(forKey: "seedDemo") ? daten.aktivesZuhause?.id : nil)
    }

    private func artText(_ home: HomeTunnel) -> String {
        T(home.art.textKey)
    }

    private func standardZiel(_ home: HomeTunnel) -> some View {
        let nutzbar = istNutzbar(home)
        let zustand = zielZustand(home, nutzbar: nutzbar, aktiv: true)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
                Text(T("start.target.yours").fest)
                    .ht(.satz, HTStyle.Farbe.leise)
                Spacer(minLength: HTStyle.Mass.eng)
                WortKnopf(text: T("homes.edit")) { bearbeiten(home) }
                    .accessibilityLabel(Text(T("homes.edit.a11y", home.name)))
            }
            VStack(alignment: .leading, spacing: platz.klein ? 6 : 10) {
                // Dasselbe Haus wie in der Röhre: Licht nur, solange der Tunnel dorthin steht.
                HausBild(licht: zustand.punkt == .gruen, groesse: hausGroesse)
                    .padding(.leading, -2)
                Text(home.name.nurAmLeerzeichen)
                    .ht(.ziel, nutzbar ? HTStyle.Farbe.text : HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(Text(home.name))
                    .accessibilityAddTraits(.isHeader)
            }
            .padding(.top, platz.klein ? 6 : 14)
            .padding(.bottom, 10)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                if let punkt = zustand.punkt { ZustandsPunkt(farbe: punkt.farbe) }
                Text(zustand.wort.fest)
                    .ht(zustand.punkt == .gruen ? .zustand : .satz, HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            Text((artText(home) + " · " + home.serverAdresse).fest)
                .ht(.zusatz, HTStyle.Farbe.leise)
                .lineLimit(2)
                .padding(.top, 2)
            if let rat = ursache(home) {
                Text(rat.fest)
                    .ht(.zusatz, HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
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
            Text(T("homes.more").fest)
                .ht(.zeileStark, HTStyle.Farbe.text)
                .accessibilityAddTraits(.isHeader)
            // Der Satz steht, wo er gebraucht wird: über der Liste.
            if plus.hatPlus {
                Text(T("homes.footer.plus").fest)
                    .ht(.zusatz, HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Color.clear.frame(height: 8)
            ForEach(weitere) { home in
                Haarlinie()
                weitereZeile(home)
            }
            Haarlinie()
        }
    }

    private func weitereZeile(_ home: HomeTunnel) -> some View {
        let nutzbar = istNutzbar(home)
        let zustand = zielZustand(home, nutzbar: nutzbar, aktiv: false)
        // „Nicht geprüft“ steht nur beim gewählten Ziel: Geprüft wird immer nur dieses.
        let unter = zustand.wort == T("homes.state.unchecked") ? artText(home) : zustand.wort + " · " + artText(home)
        return HStack(alignment: .center, spacing: 14) {
            HausBild(licht: zustand.punkt == .gruen, groesse: 34)
            Button {
                if nutzbar {
                    Task { await TunnelBedienung.zielWaehlen(home, daten: daten, tunnel: tunnel, plus: plus) }
                } else {
                    zeigeBezahlseite()
                }
            } label: {
                VStack(alignment: .leading, spacing: 1) {
                    Text(home.name.nurAmLeerzeichen)
                        .ht(.zeile, nutzbar ? HTStyle.Farbe.text : HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(alignment: .firstTextBaseline, spacing: 7) {
                        if let punkt = zustand.punkt { ZustandsPunkt(farbe: punkt.farbe, groesse: 8, zu: .zusatz) }
                        Text(unter.fest)
                            .ht(.zusatz, HTStyle.Farbe.leise)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(verbatim: home.name + ", " + unter))
            .accessibilityHint(Text(T("homes.select.hint")))
            // Nur wenn der Tunnel gerade dorthin führt: Verbunden wird sonst immer mit dem gewählten Ziel oben.
            if aktion(home, nutzbar: nutzbar) == .trennen {
                WortKnopf(text: T("homes.button.disconnect")) { ausfuehren(.trennen, home) }
            }
        }
        .padding(.vertical, gross ? 10 : 8)
        .frame(minHeight: 67)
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
    private func zielZustand(_ home: HomeTunnel, nutzbar: Bool, aktiv: Bool) -> (punkt: LeuchtenFarbe?, wort: String) {
        if !nutzbar { return (nil, T("homes.locked")) }
        if eingerichtet == home.id {
            switch tunnel.zustand {
            case .verbunden: return (.gruen, T("homes.state.connected"))
            case .verbindet: return (nil, T(tunnel.unterbrochen ? "start.title.lost" : "start.state.connecting"))
            case .aus, .nichtEingerichtet, .trennt: break
            }
        }
        guard aktiv, let befund = daten.letzterBefund else { return (nil, T("homes.state.unchecked")) }
        switch befund.zuhause {
        case .erreichbar: return (nil, T("homes.state.ready"))
        case .adresseGefunden: return (nil, T("homes.state.found"))
        case .nichtGefunden: return (.rot, T("homes.state.notfound"))
        case .nichtGeprueft: return (nil, T("homes.state.unchecked"))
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

    /// Kurze Namen nennt der Knopf selbst; ein langer steht schon groß darüber.
    static func verbindenText(_ name: String, eng: Bool) -> String {
        eng || name.count > 18 ? T("start.button.on") : T("homes.connect.named", name)
    }

    /// Großer Knopf für das Standard-Ziel.
    @ViewBuilder
    private func grosserKnopf(_ home: HomeTunnel, nutzbar: Bool) -> some View {
        let a = aktion(home, nutzbar: nutzbar)
        switch a {
        case .verbinden:
            Button(Self.verbindenText(home.name, eng: gross || platz.schmal)) { ausfuehren(a, home) }
                .buttonStyle(HTHauptKnopf(aktiv: !gesperrt(a)))
                .disabled(gesperrt(a))
                .accessibilityHint(Text(T("start.sub.target", home.name)))
        case .trennen:
            Button(T("homes.button.disconnect")) { ausfuehren(a, home) }
                .buttonStyle(HTTrennKnopf())
        case .pruefen:
            Button(T("homes.check.connection")) { ausfuehren(a, home) }
                .buttonStyle(HTHauptKnopf(aktiv: !gesperrt(a)))
                .disabled(gesperrt(a))
        case .plus:
            Button(T("plus.show")) { ausfuehren(a, home) }
                .buttonStyle(HTHauptKnopf())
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
